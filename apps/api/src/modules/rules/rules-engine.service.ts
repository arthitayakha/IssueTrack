import { Injectable, Logger } from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { In, IsNull, Repository } from "typeorm";
import { getTriggerByKey, type RuleContext, type RuleOperator } from "@kanban/shared";
import { Issue } from "../issues/entities/issue.entity";
import { Comment } from "../comments/entities/comment.entity";
import { User } from "../auth/entities/user.entity";
import { Label } from "../labels/entities/label.entity";
import { Position } from "../positions/position.entity";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { Category } from "../categories/entities/category.entity";
import { ActivityLog } from "../activity-logs/entities/activity-log.entity";
import { WorkSession } from "../work-sessions/entities/work-session.entity";
import { AppCompany } from "../apps/entities/app-company.entity";
import { NotificationsService } from "../notifications/notifications.service";
import { daysBetween, toIsoDate, todayIso } from "../../common/dates";
import { DONE_STATUS_ID } from "../../common/done-moves";
import { Rule } from "./entities/rule.entity";

/** Triggers the engine listens for — one per hook placed in the services. */
export type EngineTrigger =
  | "issue.created"
  | "issue.priority_changed"
  | "issue.category_changed"
  | "issue.moved"
  | "issue.assigned"
  | "work_session.started"
  | "work_session.stopped"
  | "ma.depleted"
  | "ma.expired";

/** What an action did — `reason` explains a skip and is stored on the run. */
interface ActionResult {
  applied: boolean;
  reason?: string;
}

/** Statuses covered by the active rules behind one card field each. */
export interface StatusGates {
  timer: Set<number>;
  analysis: Set<number>;
  resolution: Set<number>;
  /** statuses frozen by an active `issue.lock` rule — cards there can't move */
  locked: Set<number>;
  /**
   * statuses an active `issue.require_task_type` rule names (its
   * `actionConfig.status` or step ①'s status condition) — **every** one of
   * them, never filtered by the `statusIds` asked for: an empty set must keep
   * meaning "no rule active" so `canEditTaskType` can fail open, while a rule
   * naming ANOTHER status must still read as "a rule exists" (and therefore
   * locks the field).
   */
  taskType: Set<number>;
  /**
   * true while an active `issue.require_task_type` rule names NO status at all
   * (e.g. the `moved_any` rule the wizard creates): "no column selected" means
   * EVERY column — an untyped card cannot leave whichever status it sits in,
   * and the ประเภทงาน field stays editable everywhere so it can be filled in.
   * `false` while no rule is active / only status-specific rules exist, so the
   * empty `taskType` set can still mean "no rule" and fail open.
   */
  taskTypeGlobal: boolean;
}

/**
 * Runs automation rules when a hook fires.
 *
 * Every action it can run is implemented below — including the time actions
 * (`work_session.start` / `.stop` / `.reset`, `issue.allow_time_entry`); only
 * `issue.set_time` is still parked. Actions write through repositories
 * directly, so a rule-driven change never re-enters the hooks; the `running`
 * counter is a second line of defence. A failing rule must never break the
 * caller's request.
 */
@Injectable()
export class RulesEngineService {
  private readonly logger = new Logger(RulesEngineService.name);
  /** > 0 while actions are running — nested hook calls are ignored. */
  private running = 0;

  constructor(
    @InjectRepository(Rule) private readonly rules: Repository<Rule>,
    @InjectRepository(Issue) private readonly issues: Repository<Issue>,
    @InjectRepository(Comment) private readonly comments: Repository<Comment>,
    @InjectRepository(User) private readonly users: Repository<User>,
    @InjectRepository(Label) private readonly labels: Repository<Label>,
    @InjectRepository(Position) private readonly positions: Repository<Position>,
    @InjectRepository(IssueStatus) private readonly statuses: Repository<IssueStatus>,
    @InjectRepository(IssuePriority) private readonly priorities: Repository<IssuePriority>,
    @InjectRepository(Category) private readonly categories: Repository<Category>,
    @InjectRepository(ActivityLog) private readonly activityLogs: Repository<ActivityLog>,
    @InjectRepository(WorkSession) private readonly workSessions: Repository<WorkSession>,
    // MA-exhaustion labels are attached to every live card of a depleted
    // app×company pair, so the engine needs the pair rows (latest = latch)
    @InjectRepository(AppCompany) private readonly appCompanies: Repository<AppCompany>,
    // rule-driven moves/assigns notify through the SAME policy as manual ones,
    // so a card finished by automation still reaches the customer
    private readonly notifications: NotificationsService,
  ) {}

  async evaluate(triggerKey: EngineTrigger, ctx: RuleContext): Promise<void> {
    try {
      if (this.running > 0) return;
      const active = await this.rules.find({
        where: { triggerKey, isActive: true },
        order: { createdAt: "ASC" },
      });
      if (active.length === 0) return;

      this.running++;
      try {
        // Timer actions are order-sensitive within one event: a reset must
        // wipe the old total before anything starts, and leaving one timed
        // status for another must stop before it starts again (5 → 3 resets
        // then counts fresh; a → b leaves two clean sessions). Everything
        // else keeps its original creation order in between — sort is stable.
        const rank = (key: string): number =>
          key === "work_session.reset" ? 0 : key === "work_session.stop" ? 1 : key === "work_session.start" ? 3 : 2;
        for (const rule of [...active].sort((a, b) => rank(a.actionKey) - rank(b.actionKey))) {
          // conditions that do not pass mean the rule simply does not run
          if (!this.conditionsPass(rule, triggerKey, ctx)) continue;

          let failed = false;
          try {
            await this.runAction(rule, triggerKey, ctx);
          } catch (err) {
            failed = true;
            const detail = err instanceof Error ? err.message : String(err);
            this.logger.warn(`rule #${rule.id} "${rule.name}" failed: ${detail}`);
          }

          if (failed && rule.stopOnError) break;
        }
      } finally {
        this.running--;
      }
    } catch (err) {
      // evaluating rules must never break the request that triggered it
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`rule evaluation failed for ${triggerKey}: ${message}`);
    }
  }

  /**
   * Which statuses an *active* rule currently covers — asked **when the card
   * is read**, not only when an event fires. A rule created after a card
   * entered its status therefore applies to that card right away (the card
   * detail shows the สาเหตุ / วิธีแก้ไข fields without waiting for the next
   * move), and editing or disabling the rule changes the answer immediately.
   *
   * Only the rules' `to_status` conditions are checked: anything else
   * (actor, role …) varies per request and must not hide a field; a rule
   * without a status condition covers every status.
   *
   * `timer` feeds the card's ⏱ box, `analysis` / `resolution` the two
   * fill-in fields — the card detail shows them from an opening column
   * onward (board order) and lets the value change only inside exactly an
   * opening status (`IssuesService.toResponse()` / `assertFieldEditable()`).
   * The engine still stamps the legacy `is_*_open` flags when it fires,
   * but those no longer drive the display.
   * `locked` freezes a whole status: an active `issue.lock` rule that names
   * its statuses locks every card there (see `IssuesService.move()`), while
   * a lock rule *without* a status condition stays a per-card event lock.
   */
  async statusGates(statusIds: Array<number | null>): Promise<StatusGates> {
    const gates: StatusGates = {
      timer: new Set<number>(),
      analysis: new Set<number>(),
      resolution: new Set<number>(),
      locked: new Set<number>(),
      taskType: new Set<number>(),
      taskTypeGlobal: false,
    };
    const candidates = [...new Set(statusIds.filter((id): id is number => id != null))];
    if (candidates.length === 0) return gates;

    const buckets: Record<string, Set<number>> = {
      "work_session.start": gates.timer,
      "issue.open_analysis": gates.analysis,
      "issue.open_resolution": gates.resolution,
      "issue.lock": gates.locked,
    };
    const rules = await this.rules.find({ where: { isActive: true } });
    for (const rule of rules) {
      // the task-type gate names its status in step ①'s condition (legacy
      // rules still carry it in `actionConfig`) — the SAME parser `IssuesService
      // .move()` and move-policy read — and the id is collected unfiltered
      // (see the field's doc) so "no rule" and "a rule on another status" stay
      // distinguishable
      if (rule.actionKey === "issue.require_task_type") {
        const gateId = this.taskTypeGateStatus(rule);
        if (gateId != null) gates.taskType.add(gateId);
        else gates.taskTypeGlobal = true; // no status named = gate every column
        continue;
      }
      const target = buckets[rule.actionKey];
      if (!target) continue; // actions without a status gate drive no field
      const statusConditions = (rule.conditions ?? []).filter((c) => c.field === "to_status");
      if (statusConditions.length === 0) {
        // a lock rule with no status filter is a per-card event lock
        // ("created → lock" freezes that one card) — it must never freeze
        // every column on the board; every other gate covers any status
        if (rule.actionKey !== "issue.lock") candidates.forEach((id) => target.add(id));
        continue;
      }
      for (const id of candidates) {
        if (statusConditions.every((c) => this.compare(c.operator as RuleOperator, c.value, id))) {
          target.add(id);
        }
      }
    }
    return gates;
  }

  /** Whether an active allow-time-entry rule requires actual time before entering Completed. */
  async requiresActualTimeBeforeLeaving(statusId: number | null, targetStatusId: number | null): Promise<boolean> {
    if (statusId == null || targetStatusId !== DONE_STATUS_ID) return false;
    try {
      const rules = await this.rules.find({
        where: { actionKey: "issue.allow_time_entry", isActive: true },
      });
      return rules.some((rule) => {
      if (rule.actionKey !== "issue.allow_time_entry") return false;
      const conditions = (rule.conditions ?? []).filter((condition) =>
        condition.field === "to_status" || condition.field === "from_status" || condition.field === "status",
      );
      return conditions.length === 0 || conditions.every((condition) =>
        this.compare(condition.operator as RuleOperator, condition.value, statusId),
      );
      });
    } catch (err) {
      this.logger.error(`actual-time gate lookup failed: ${(err as Error).message}`);
      return false;
    }
  }

  /** Status ids exposed to the board's move preview for the same rule. */
  async actualTimeRequiredStatusIds(): Promise<number[]> {
    try {
      const rules = await this.rules.find({
        where: { actionKey: "issue.allow_time_entry", isActive: true },
      });
      const ids = new Set<number>();
      for (const rule of rules) {
      if (rule.actionKey !== "issue.allow_time_entry") continue;
      for (const condition of rule.conditions ?? []) {
        if (condition.field !== "to_status" && condition.field !== "from_status" && condition.field !== "status") continue;
        if (condition.operator !== "=" && condition.operator !== "in") continue;
        for (const raw of condition.operator === "in" ? String(condition.value).split(",") : [condition.value]) {
          const id = Number(raw);
          if (Number.isInteger(id) && id > 0) ids.add(id);
        }
      }
      }
      return [...ids];
    } catch (err) {
      this.logger.error(`actual-time policy lookup failed: ${(err as Error).message}`);
      return [];
    }
  }

  async actualTimeRequiredAll(): Promise<boolean> {
    try {
      const rules = await this.rules.find({
        where: { actionKey: "issue.allow_time_entry", isActive: true },
      });
      return rules.some((rule) => {
      if (rule.actionKey !== "issue.allow_time_entry") return false;
      return !(rule.conditions ?? []).some((condition) =>
        condition.field === "to_status" || condition.field === "from_status" || condition.field === "status",
      );
      });
    } catch (err) {
      this.logger.error(`actual-time global policy lookup failed: ${(err as Error).message}`);
      return false;
    }
  }

  /** Statuses an active "start timer" rule would time (see `statusGates`). */
  async startTimerApplies(statusIds: Array<number | null>): Promise<Set<number>> {
    return (await this.statusGates(statusIds)).timer;
  }

  /** The label an active `ma.* → issue.add_label` rule names (fail-open). */
  private async activeMaLabel(triggerKey: "ma.depleted" | "ma.expired"): Promise<Label | null> {
    try {
      const rule = await this.rules.findOne({
        where: { triggerKey, actionKey: "issue.add_label", isActive: true },
        order: { id: "ASC" },
      });
      if (!rule) return null;
      const labelId = Number(rule.actionConfig?.label);
      if (!Number.isFinite(labelId)) return null;
      return await this.labels.findOne({ where: { id: labelId } });
    } catch (error) {
      this.logger.warn(`${triggerKey} label lookup failed: ${(error as Error).message}`);
      return null;
    }
  }

  /**
   * Every label any `ma.* → issue.add_label` rule names, INCLUDING paused
   * rules. Used when a card reaches เสร็จสิ้น: the label must be removed from
   * the DB even if its rule has since been paused, otherwise it would stick
   * around forever. No label name or id is hardcoded; fail-open on any error.
   */
  private async maRuleLabels(): Promise<Label[]> {
    try {
      const rules = await this.rules.find({
        where: {
          triggerKey: In(["ma.depleted", "ma.expired"]),
          actionKey: "issue.add_label",
        },
      });
      const ids = [
        ...new Set(
          rules
            .map((rule) => Number(rule.actionConfig?.label))
            .filter((id) => Number.isFinite(id) && id > 0),
        ),
      ];
      if (ids.length === 0) return [];
      return await this.labels.find({ where: { id: In(ids) } });
    } catch (error) {
      this.logger.warn(`ma label lookup failed: ${(error as Error).message}`);
      return [];
    }
  }

  /**
   * The label an active `ma.depleted → issue.add_label` rule names — the
   * single source of truth for which master-data label means "MA หมด" on a
   * card. Read at query time like `statusGates()`: creating/pausing/retargeting
   * the rule changes the chip without a redeploy, and **no label name or id is
   * hardcoded** here. Fail-open: no rule / bad config / missing label / lookup
   * error → `null` (the board simply draws no chip).
   */
  async maDepletedLabel(): Promise<{ id: number; name: string; color: string } | null> {
    const label = await this.activeMaLabel("ma.depleted");
    return label ? { id: label.id, name: label.name, color: label.color } : null;
  }

  /** Same contract as `maDepletedLabel`, for the separate expiry rule. */
  async maExpiredLabel(): Promise<{ id: number; name: string; color: string } | null> {
    const label = await this.activeMaLabel("ma.expired");
    return label ? { id: label.id, name: label.name, color: label.color } : null;
  }

  /** Attach/detach one label on one already-loaded card, idempotently. */
  private async setCardLabel(issue: Issue, label: Label, attach: boolean): Promise<void> {
    const current = issue.labels ?? [];
    const has = current.some((l) => l.id === label.id);
    if (attach === has) return;
    if (attach) {
      issue.labels = [...current, label];
      if (issue.labelId == null) issue.labelId = label.id;
    } else {
      issue.labels = current.filter((l) => l.id !== label.id);
      if (issue.labelId === label.id) issue.labelId = null;
    }
    await this.issues.save(issue);
  }

  /** Latest (non-cancelled) row of a pair, or null — the pair's current state. */
  private async latestPair(
    appId: number,
    companyId: number,
  ): Promise<AppCompany | null> {
    const rows = await this.appCompanies.find({
      where: { appId, companyId },
      order: { id: "DESC" },
    });
    return rows.find((row) => row.cancelledAt == null) ?? null;
  }

  /**
   * Has the pair's latest contract reached its due date? Same formula as
   * `syncMaExpiredLabels` and `AppsService.isPeriodExpired` — the expiry day
   * itself already counts as expired (`daysLeft <= 0`). Used to make the two
   * MA labels MUTUALLY EXCLUSIVE: once the contract is over, "ชั่วโมง MA หมด"
   * must go away, because buying hours is no longer the remedy (renewal is).
   */
  private isExpiredPair(link: AppCompany): boolean {
    if (!link.expiresAt) return false;
    return daysBetween(todayIso(), toIsoDate(link.expiresAt)) <= 0;
  }

  /**
   * Sync the "MA hours depleted" label on ONE card — called when its task type
   * changes. The card carries the label while its pair is latched as depleted,
   * the contract is NOT yet expired and the card is not a bug: clearing the
   * task type (NULL) puts it back, switching to a bug or reaching the due date
   * takes it off. An expired pair keeps only the "MA หมดอายุ" label, because
   * buying hours is no longer possible there (renewal / cancellation is).
   * Never throws into an edit request.
   */
  async syncMaDepletedLabel(issueId: number): Promise<void> {
    try {
      const label = await this.activeMaLabel("ma.depleted");
      if (!label) return;
      const issue = await this.issues.findOne({
        where: { id: issueId },
        relations: ["labels", "customer"],
      });
      if (!issue || issue.deletedAt != null) return;
      let attach = false;
      // เสร็จสิ้น = งานปิด → ลบป้ายออกจาก DB จริง ไม่ใช่แค่ซ่อนบนบอร์ด
      if (
        issue.statusId !== DONE_STATUS_ID &&
        issue.appId != null &&
        issue.customer?.companyId != null &&
        issue.taskType !== "bug"
      ) {
        const pair = await this.latestPair(issue.appId, issue.customer.companyId);
        attach = pair != null && pair.maNotifiedAt != null && !this.isExpiredPair(pair);
      }
      await this.setCardLabel(issue, label, attach);
    } catch (error) {
      this.logger.warn(`ma-depleted label sync failed: ${(error as Error).message}`);
    }
  }

  /**
   * Single-card twin of `syncMaExpiredLabels()` — used when a card leaves
   * เสร็จสิ้น so its own expiry label comes back without touching its siblings.
   */
  async syncMaExpiredLabel(issueId: number): Promise<void> {
    try {
      const label = await this.activeMaLabel("ma.expired");
      if (!label) return;
      const issue = await this.issues.findOne({
        where: { id: issueId },
        relations: ["labels", "customer"],
      });
      if (!issue || issue.deletedAt != null) return;
      let attach = false;
      if (
        issue.statusId !== DONE_STATUS_ID &&
        issue.appId != null &&
        issue.customer?.companyId != null
      ) {
        const pair = await this.latestPair(issue.appId, issue.customer.companyId);
        attach = pair != null && this.isExpiredPair(pair);
      }
      await this.setCardLabel(issue, label, attach);
    } catch (error) {
      this.logger.warn(`ma-expired label sync failed: ${(error as Error).message}`);
    }
  }

  /**
   * Move hook: a card that REACHES เสร็จสิ้น loses every `ma.*` label for real
   * (issue_labels + the legacy label_id); leaving the column re-syncs them
   * from the live rules. Called from manual drags AND `issue.move_status`.
   * Fail-open and never throws into a move.
   */
  async syncMaLabelsOnStatus(issueId: number, statusId: number | null): Promise<void> {
    try {
      const issue = await this.issues.findOne({
        where: { id: issueId },
        relations: ["labels", "customer"],
      });
      if (!issue || issue.deletedAt != null) return;
      if (statusId === DONE_STATUS_ID) {
        for (const label of await this.maRuleLabels()) {
          await this.setCardLabel(issue, label, false);
        }
        return;
      }
      await this.syncMaDepletedLabel(issueId);
      await this.syncMaExpiredLabel(issueId);
    } catch (error) {
      this.logger.warn(`ma label status sync failed: ${(error as Error).message}`);
    }
  }

  /**
   * Attach/detach the "MA hours depleted" label on every live card of every
   * pair — called when MA runs out (one pair) and when the rule is saved or
   * enabled (all pairs). Bug cards and EXPIRED pairs are excluded; a pair that
   * is no longer latched loses the label. Idempotent and fail-open, never
   * throws. An expired pair loses the label even while the latch is still set
   * — the two MA labels must never appear together on one card.
   */
  async ensureMaDepletedLabels(filter?: {
    appId: number;
    companyId: number;
  }): Promise<void> {
    try {
      const label = await this.activeMaLabel("ma.depleted");
      if (!label) return;

      const links = await this.appCompanies.find(
        filter ? { where: { appId: filter.appId, companyId: filter.companyId } } : {},
      );
      const latest = new Map<string, AppCompany>();
      for (const row of links) {
        if (row.cancelledAt != null) continue;
        const key = `${row.appId}:${row.companyId}`;
        const prev = latest.get(key);
        if (!prev || row.id > prev.id) latest.set(key, row);
      }

      for (const link of latest.values()) {
        // วันหมดอายุชนะ: once the contract is over the hours label is retired —
        // the only remedy left is renewal (or cancelling the contract).
        const depleted = link.maNotifiedAt != null && !this.isExpiredPair(link);
        const issues = await this.issues.find({
          where: { appId: link.appId, deletedAt: IsNull() },
          relations: ["labels", "customer"],
        });
        for (const issue of issues) {
          // a card belongs to ONE reporter company — don't tag the whole app
          if (issue.customer?.companyId !== link.companyId) continue;
          // a finished card never carries an MA label — not even hidden on the
          // board: it is removed from issue_labels by the move hook.
          const done = issue.statusId === DONE_STATUS_ID;
          await this.setCardLabel(
            issue,
            label,
            !done && depleted && issue.taskType !== "bug",
          );
        }
      }
      // a filtered pair can be gone entirely (holder deleted) — clear its cards
      if (filter && !latest.has(`${filter.appId}:${filter.companyId}`)) {
        const issues = await this.issues.find({
          where: { appId: filter.appId, deletedAt: IsNull() },
          relations: ["labels", "customer"],
        });
        for (const issue of issues) {
          if (issue.customer?.companyId !== filter.companyId) continue;
          await this.setCardLabel(issue, label, false);
        }
      }
    } catch (error) {
      this.logger.warn(`ma-depleted label sync failed: ${(error as Error).message}`);
    }
  }

  /**
   * Sync the "MA contract expired" label — SEPARATE from hours: it appears on
   * the expiry day (`daysLeft <= 0`) and stays until a RENEWAL moves the date;
   * buying hours copies the same dates and therefore cannot clear it. Called
   * from the expiry sweep/reconcile and from the contract writes. An expired
   * pair also has its "ชั่วโมง MA หมด" label removed here, so existing cards
   * converge on ONE label without waiting for an admin to touch a rule.
   * Idempotent, fail-open, never throws.
   */
  async syncMaExpiredLabels(filter?: {
    appId: number;
    companyId: number;
  }): Promise<void> {
    try {
      const label = await this.activeMaLabel("ma.expired");
      if (!label) return;
      const depletedLabel = await this.activeMaLabel("ma.depleted");

      const links = await this.appCompanies.find(
        filter ? { where: { appId: filter.appId, companyId: filter.companyId } } : {},
      );
      const latest = new Map<string, AppCompany>();
      for (const row of links) {
        if (row.cancelledAt != null) continue;
        const key = `${row.appId}:${row.companyId}`;
        const prev = latest.get(key);
        if (!prev || row.id > prev.id) latest.set(key, row);
      }

      for (const link of latest.values()) {
        const expired = this.isExpiredPair(link);
        const issues = await this.issues.find({
          where: { appId: link.appId, deletedAt: IsNull() },
          relations: ["labels", "customer"],
        });
        for (const issue of issues) {
          if (issue.customer?.companyId !== link.companyId) continue;
          // เสร็จสิ้น = ป้ายถูกถอดจริงจาก move hook; กันไม่ให้ sweep / renew / buy
          // เอากลับมาใส่การ์ดที่ปิดงานไปแล้ว
          const done = issue.statusId === DONE_STATUS_ID;
          await this.setCardLabel(issue, label, expired && !done);
          // วันหมดอายุชนะ — never leave both MA labels on the same card. When
          // the contract is renewed (`expired === false`) the hours label is
          // left alone: the separate depleted sync decides whether it applies.
          // A finished card drops BOTH.
          if ((expired || done) && depletedLabel && depletedLabel.id !== label.id) {
            await this.setCardLabel(issue, depletedLabel, false);
          }
        }
      }
      if (filter && !latest.has(`${filter.appId}:${filter.companyId}`)) {
        const issues = await this.issues.find({
          where: { appId: filter.appId, deletedAt: IsNull() },
          relations: ["labels", "customer"],
        });
        for (const issue of issues) {
          if (issue.customer?.companyId !== filter.companyId) continue;
          await this.setCardLabel(issue, label, false);
          if (depletedLabel && depletedLabel.id !== label.id) {
            await this.setCardLabel(issue, depletedLabel, false);
          }
        }
      }
    } catch (error) {
      this.logger.warn(`ma-expired label sync failed: ${(error as Error).message}`);
    }
  }

  /**
   * Is any "unlock card" rule active? The board only offers the one-shot
   * release button on a locked card while at least one `issue.unlock` rule
   * is switched on — without it a locked status stays sealed and admins
   * release cards by pausing the lock rule (ระบบอัตโนมัติ tab in /master-data) instead.
   * Lookup errors fail closed (no button) so a hiccup never hands out
   * unlocks the rules do not allow.
   */
  async isUnlockRuleActive(): Promise<boolean> {
    try {
      const rule = await this.rules.findOne({
        where: { actionKey: "issue.unlock", isActive: true },
      });
      return Boolean(rule);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`unlock rule lookup failed: ${message}`);
      return false;
    }
  }

  /**
   * Is the "one column at a time" drag guard on? One active rule with this
   * action key acts as the switch: pause it in the ระบบอัตโนมัติ tab and cards can be
   * dragged across columns freely again. The rule's conditions are ignored on
   * purpose so the board's drop preview and the server's check in
   * `IssuesService.move()` always agree on a single flag. Lookup errors fail
   * open (free dragging) rather than blocking every move.
   */
  async isStepOnlyMoveActive(): Promise<boolean> {
    try {
      const rule = await this.rules.findOne({
        where: { actionKey: "issue.move_step_only", isActive: true },
      });
      return Boolean(rule);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`move guard lookup failed: ${message}`);
      return false;
    }
  }

  /**
   * Which statuses an active `issue.require_task_type` rule gates — the
   * status named in step ① or `actionConfig.status` of every such rule, read
   * fresh like `isStepOnlyMoveActive()` (pause/edit applies on the next drag).
   * A card sitting in one of these statuses whose `task_type` is still NULL
   * cannot leave it (`IssuesService.move()` refuses before writing); the board
   * gets the same set through move-policy so its drop preview agrees.
   *
   * A rule that names NO status is NOT skipped: it means "every status" and is
   * reported separately by `taskTypeRequiredAll()` (the wizard's `moved_any`
   * rule has no status slot, and the user's ruling is that such a rule still
   * blocks untyped cards everywhere). Only a read error fails open — an empty
   * set here must keep meaning "no rule / no gated status" so nothing wedges
   * the board on a DB hiccup.
   */
  async taskTypeGateStatuses(): Promise<Set<number>> {
    const { gated } = await this.taskTypeGateState();
    return gated;
  }

  /**
   * Is an active `issue.require_task_type` rule a GLOBAL gate — one that names
   * no status at all (no status condition and no `actionConfig.status`)?
   * "No column selected" means EVERY column: while it is on, an untyped card
   * cannot be dragged out of any status, and the ประเภทงาน field is editable
   * anywhere so the user can fix it in place. Pausing the rule (or having no
   * rule at all) frees the board again. Fail open when the lookup throws.
   */
  async taskTypeRequiredAll(): Promise<boolean> {
    const { global } = await this.taskTypeGateState();
    return global;
  }

  /**
   * One reader behind both `taskTypeGateStatuses()` and
   * `taskTypeRequiredAll()` so the move guard, the field lock and move-policy
   * can never disagree about what an active rule means.
   */
  private async taskTypeGateState(): Promise<{ gated: Set<number>; global: boolean }> {
    try {
      const rules = await this.rules.find({
        where: { actionKey: "issue.require_task_type", isActive: true },
      });
      const gated = new Set<number>();
      let global = false;
      for (const rule of rules) {
        const gateId = this.taskTypeGateStatus(rule);
        if (gateId != null) gated.add(gateId);
        else global = true;
      }
      return { gated, global };
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`task-type gate lookup failed: ${message}`);
      return { gated: new Set<number>(), global: false };
    }
  }

  /**
   * Statuses where a customer may permanently delete their own card. Two
   * sources, in this order:
   *
   *   1. an active `issue.customer_delete_status` rule — the explicit switch,
   *      whose status comes from STEP ①'s `to_status` / `from_status` condition;
   *   2. else the "where new cards land" rule — an active `issue.move_status`
   *      on `issue.created` (rule 166 locally) — via `actionConfig.targetStatus`.
   *      Changing that rule changes BOTH where new cards land and where a
   *      customer may delete, so the board's button and the server agree.
   *
   * Candidates are checked against `issue_statuses` before being returned: a
   * status that was deleted must never survive as a stale id. Empty (no rule,
   * bad/deleted target, broken lookup) → `IssuesService` falls back to the
   * entry column — fail-safe, never "anywhere".
   */
  async customerDeleteStatuses(): Promise<number[]> {
    return this.customerScopeStatuses("issue.customer_delete_status", "customer-delete");
  }

  /**
   * Statuses where a customer may edit the title / description of their own
   * card. The separate `issue.customer_edit_status` switch — pausing it never
   * changes where a customer may delete. Same shape as the delete switch: the
   * status comes from step ①'s condition, and the entry column is the fallback
   * (fail-safe, never "anywhere").
   */
  async customerEditStatuses(): Promise<number[]> {
    return this.customerScopeStatuses("issue.customer_edit_status", "customer-edit");
  }

  /** The single parser behind both customer status switches. */
  private async customerScopeStatuses(
    actionKey: "issue.customer_delete_status" | "issue.customer_edit_status",
    label: string,
  ): Promise<number[]> {
    let configured: number[] = [];
    try {
      const rules = await this.rules.find({
        where: { actionKey, isActive: true },
      });
      configured = rules
        .flatMap((rule) => rule.conditions ?? [])
        .filter((c) => c.field === "to_status" || c.field === "from_status" || c.field === "status")
        .map((c) => Number(c.value))
        .filter((id) => Number.isInteger(id) && id > 0);
      if (configured.length > 0) return [...new Set(configured)];
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`${label} status lookup failed: ${message}`);
    }

    // Fallback source: the rule that decides where a newly reported card lands.
    try {
      const landingRules = await this.rules.find({
        where: { actionKey: "issue.move_status", triggerKey: "issue.created", isActive: true },
      });
      const candidates = landingRules
        .map((rule) => Number((rule.actionConfig ?? {}).targetStatus))
        .filter((id) => Number.isInteger(id) && id > 0);
      const valid: number[] = [];
      for (const id of [...new Set(candidates)]) {
        const status = await this.statuses.findOne({ where: { id } });
        if (status) valid.push(id);
      }
      return valid;
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`${label} landing-status lookup failed: ${message}`);
      return [];
    }
  }

  /**
   * The status one `issue.require_task_type` rule gates — the `to_status`
   * condition picked in step ①, falling back to the `actionConfig.status` of
   * rules seeded before the wizard had a single dropdown. An integer id, or
   * null when both are missing/garbage. The single parser behind BOTH readers
   * (the field lock in `statusGates()` and the move guard in
   * `taskTypeGateStatuses()`), so the two can never drift apart; an unusable
   * value is skipped rather than gating everything.
   */
  private taskTypeGateStatus(rule: Rule): number | null {
    const condition = (rule.conditions ?? []).find(
      (c) => c.field === "to_status" || c.field === "from_status" || c.field === "status",
    );
    const candidates = condition
      ? [condition.value, rule.actionConfig?.status]
      : [rule.actionConfig?.status];
    for (const raw of candidates) {
      const id = Number(raw);
      if (Number.isInteger(id) && id > 0) return id;
    }
    return null;
  }

  /**
   * The board's stale policy — every *active* `issue.notify_stale` rule as a
   * `{ statusId, days }` pair, read fresh (pause/edit applies on the next
   * read, no per-card flag). Two consumers: the daily 09:00 sweep
   * (stale-cards.service) rings the bell, and the board/folder draw the red
   * border (move-policy → frontend). Each rule's sentence carries the status
   * and the day count as conditions; rules missing either value are skipped,
   * and an unreadable rules table returns [] (fail open — nothing happens).
   */
  async staleRules(): Promise<Array<{ statusId: number; days: number }>> {
    return this.policyRules("issue.notify_stale");
  }

  /**
   * The other half of the board policy — every *active*
   * `issue.hide_from_board` rule as `{ statusId, days }`. Two consumers:
   * `IssuesService.findAll` cuts those rows out when the board's fetch
   * carries `hideStaleDone=1`, and the folder filters client-side off the
   * same pairs in the move-policy payload. Fail open exactly like
   * `staleRules()`: no rule, a rule missing its status/days, or an
   * unreadable rules table → [] → nothing hides.
   */
  async hideStaleRules(): Promise<Array<{ statusId: number; days: number }>> {
    return this.policyRules("issue.hide_from_board");
  }

  /** Both board-policy actions share one shape: the sentence's status + days. */
  private async policyRules(
    actionKey: "issue.notify_stale" | "issue.hide_from_board",
  ): Promise<Array<{ statusId: number; days: number }>> {
    try {
      const rules = await this.rules.find({
        where: { actionKey, isActive: true },
      });
      const out: Array<{ statusId: number; days: number }> = [];
      for (const rule of rules) {
        const statusId = Number(rule.conditions?.find((c) => c.field === "status")?.value);
        const days = Number(rule.conditions?.find((c) => c.field === "days")?.value);
        if (Number.isInteger(statusId) && statusId > 0 && Number.isFinite(days) && days >= 1) {
          out.push({ statusId, days: Math.floor(days) });
        }
      }
      return out;
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`policy rule lookup failed (${actionKey}): ${message}`);
      return [];
    }
  }

  /** All conditions are AND-combined (the wizard has no OR UI yet). */
  private conditionsPass(rule: Rule, triggerKey: string, ctx: RuleContext): boolean {
    const conditions = [...(rule.conditions ?? [])].sort((a, b) => a.position - b.position);
    if (conditions.length === 0) return true;

    const trigger = getTriggerByKey(triggerKey);
    for (const condition of conditions) {
      const fieldDef = trigger?.fields.find((f) => f.key === condition.field);
      const actual = fieldDef ? ctx[fieldDef.contextKey] : undefined;
      const ok = this.compare(condition.operator as RuleOperator, condition.value, actual);
      if (!ok) return false;
    }
    return true;
  }

  private compare(operator: RuleOperator, expected: string | null, actual: unknown): boolean {
    const value = actual == null ? "" : String(actual);
    const target = expected == null ? "" : String(expected);
    switch (operator) {
      case "=":
        return value === target;
      case "!=":
        return value !== target;
      case "in":
        return splitList(target).includes(value);
      case "not_in":
        return !splitList(target).includes(value);
      case "contains":
        return value.includes(target);
      case "not_contains":
        return !value.includes(target);
      case "is_empty":
        return value === "";
      case "is_not_empty":
        return value !== "";
      case ">":
      case ">=":
      case "<":
      case "<=": {
        const a = Number(value);
        const b = Number(target);
        if (Number.isNaN(a) || Number.isNaN(b)) return false;
        if (operator === ">") return a > b;
        if (operator === ">=") return a >= b;
        if (operator === "<") return a < b;
        return a <= b;
      }
      default:
        return false;
    }
  }

  private async runAction(
    rule: Rule,
    triggerKey: EngineTrigger,
    ctx: RuleContext,
  ): Promise<ActionResult> {
    const issueId = Number(ctx.issueId);
    if (!Number.isFinite(issueId) || issueId <= 0) {
      return { applied: false, reason: "no issue in context" };
    }
    const config = (rule.actionConfig ?? {}) as Record<string, unknown>;
    const applied = (message: string): ActionResult => {
      this.logger.log(`rule "${rule.name}": ${message}`);
      return { applied: true };
    };

    switch (rule.actionKey) {
      case "issue.move_step_only":
        // not an event action — `IssuesService.move()` consults it before the
        // write via isStepOnlyMoveActive(); returning early here keeps a rule
        // with this key harmless when the engine runs after a real move
        return { applied: false, reason: "checked before the move, not on it" };
      case "issue.require_task_type":
        // same deal as the step-only guard: the status gate is read before the
        // write via taskTypeGateStatuses(), so nothing runs on the event itself
        return { applied: false, reason: "checked before the move, not on it" };
      case "issue.customer_delete_status":
        // not an event action — `IssuesService.remove()` consults the status
        // list (customerDeleteStatuses()) before deleting, so nothing runs
        // when an event happens to fire on such a rule
        return { applied: false, reason: "checked before the delete, not on an event" };
      case "issue.customer_edit_status":
        // same deal for the edit switch — `IssuesService.update()` consults
        // customerEditStatuses() before writing, nothing runs on an event
        return { applied: false, reason: "checked before the edit, not on an event" };
      case "issue.notify_stale":
        // policy, not an event: the daily 09:00 sweep (stale-cards.service)
        // notifies once per sitting and the board/folder draw the red border
        // from these rules — nothing to do when an event happens to fire
        return { applied: false, reason: "checked by the daily sweep, not on the event" };
      case "issue.hide_from_board":
        // policy, not an event: the list query (`hideStaleDone=1`) and the
        // folder's client-side filter read these rules — nothing to do here
        return { applied: false, reason: "checked at query time, not on the event" };
      case "issue.set_priority": {
        const priorityId = Number(config.priority);
        if (!Number.isFinite(priorityId)) return { applied: false, reason: "no priority configured" };
        await this.issues.update(issueId, { priorityId });
        return applied(`set priority ${priorityId} on #${issueId}`);
      }
      case "issue.set_category": {
        const categoryId = Number(config.category);
        if (!Number.isFinite(categoryId)) return { applied: false, reason: "no category configured" };
        await this.issues.update(issueId, { categoryId });
        return applied(`set category ${categoryId} on #${issueId}`);
      }
      case "issue.move_status": {
        const statusId = Number(config.targetStatus);
        if (!Number.isFinite(statusId)) return { applied: false, reason: "no target status configured" };
        const status = await this.statuses.findOne({ where: { id: statusId } });
        if (!status) return { applied: false, reason: `status ${statusId} not found` };
        const issue = await this.issues.findOne({ where: { id: issueId }, relations: ["category"] });
        if (!issue) return { applied: false, reason: `issue ${issueId} not found` };
        const statusChanged = issue.statusId !== statusId;
        if (
          statusChanged &&
          (issue.actualFixDuration == null || issue.actualFixDuration <= 0) &&
          (await this.requiresActualTimeBeforeLeaving(issue.statusId, statusId))
        ) {
          return {
            applied: false,
            reason: "actual time is required before leaving the current status",
          };
        }
        await this.issues.update(issueId, {
          statusId,
          ...(statusChanged ? { timeEntryUnlocked: false } : {}),
          // landing in a *new* status restarts the "sitting" clock — the same
          // stamp a manual drag writes; a no-op move leaves the clock alone
          ...(statusChanged
            ? { statusChangedAt: new Date(), staleNotifiedAt: null }
            : {}),
        });
        // same recipient policy as a manual drag — a card finished by a rule
        // still reaches the customer + admins; a no-op move stays silent
        if (statusChanged) {
          await this.notifications.notifyStatusChange({
            issue,
            statusId,
            statusName: status.name,
            actor: this.actorFrom(ctx),
          });
          // same MA-label contract as a manual drag: finishing a card removes
          // the labels from the DB; leaving เสร็จสิ้น syncs them back
          void this.syncMaLabelsOnStatus(issueId, statusId);
        }
        return applied(`moved #${issueId} to status "${status.name}"`);
      }
      case "issue.assign": {
        const positionId = Number(config.position);
        if (!Number.isFinite(positionId)) return { applied: false, reason: "no position configured" };
        const user = await this.users.findOne({
          where: { positionId, isActive: true },
          order: { id: "ASC" },
        });
        if (!user) {
          return { applied: false, reason: `no active user holds position ${positionId}` };
        }
        const issue = await this.issues.findOne({ where: { id: issueId }, relations: ["category"] });
        const previousAssigneeId = issue?.programmerId ?? null;
        await this.issues.update(issueId, { programmerId: user.id });
        // the assignee hears about a rule-driven assign exactly like a manual one
        if (issue) {
          await this.notifications.notifyAssignmentChange({
            issue,
            assigneeId: user.id,
            previousAssigneeId,
            actor: this.actorFrom(ctx),
          });
        }
        return applied(`assigned #${issueId} to ${user.name} (position ${positionId})`);
      }
      case "issue.unassign": {
        const issue = await this.issues.findOne({ where: { id: issueId }, relations: ["category"] });
        const previousAssigneeId = issue?.programmerId ?? null;
        await this.issues.update(issueId, { programmerId: null });
        // the person who lost the card + the admins get told to reassign
        if (issue) {
          await this.notifications.notifyAssignmentChange({
            issue,
            assigneeId: null,
            previousAssigneeId,
            actor: this.actorFrom(ctx),
          });
        }
        return applied(`unassigned #${issueId}`);
      }
      case "issue.add_label":
      case "issue.remove_label": {
        const labelId = Number(config.label);
        if (!Number.isFinite(labelId)) return { applied: false, reason: "no label configured" };
        const issue = await this.issues.findOne({ where: { id: issueId }, relations: ["labels"] });
        if (!issue) return { applied: false, reason: `issue ${issueId} not found` };
        const current = issue.labels ?? [];
        const has = current.some((l) => l.id === labelId);
        if (rule.actionKey === "issue.add_label") {
          if (has) return { applied: false, reason: "label already present" };
          const label = await this.labels.findOne({ where: { id: labelId } });
          if (!label) return { applied: false, reason: `label ${labelId} not found` };
          issue.labels = [...current, label];
          await this.issues.save(issue);
          // legacy single-label column still drives some board views
          if (issue.labelId == null) await this.issues.update(issueId, { labelId });
          return applied(`added label ${labelId} to #${issueId}`);
        }
        if (!has) return { applied: false, reason: "label not present" };
        issue.labels = current.filter((l) => l.id !== labelId);
        await this.issues.save(issue);
        if (issue.labelId === labelId) await this.issues.update(issueId, { labelId: null });
        return applied(`removed label ${labelId} from #${issueId}`);
      }
      case "issue.lock":
        // a lock rule that *names statuses* is a status lock: the gate in
        // `statusGates()` freezes those columns at read/move time, and a
        // per-card flag would outlive pausing the rule — only condition-less
        // rules ("created → lock this card") write the flag.
        if ((rule.conditions ?? []).some((c) => c.field === "to_status")) {
          return { applied: false, reason: "status lock is enforced at read time, not per card" };
        }
        await this.issues.update(issueId, { isLocked: true });
        return applied(`locked #${issueId}`);
      case "issue.unlock":
        // clears the per-card flag and grants the one-shot release, so a
        // rule can free a card from a status lock the same way the unlock
        // button on the board does (the next move consumes the exemption)
        await this.issues.update(issueId, { isLocked: false, lockExempted: true });
        return applied(`unlocked #${issueId}`);
      // The status gate for these two lives in the trigger's conditions
      // (e.g. "card moved to สถานะ X" picked in step ①), so the action itself
      // just flips the lock the moment the rule fires.
      case "issue.open_analysis":
        await this.issues.update(issueId, { isAnalysisOpen: true });
        return applied(`opened analysis field on #${issueId}`);
      case "issue.open_resolution":
        await this.issues.update(issueId, { isResolutionOpen: true });
        return applied(`opened resolution field on #${issueId}`);
      case "issue.delete": {
        const existing = await this.issues.findOne({ where: { id: issueId } });
        if (!existing) return { applied: false, reason: `issue ${issueId} not found` };
        if (existing.deletedAt) return { applied: false, reason: "already deleted" };
        await this.issues.update(issueId, { deletedAt: new Date(), deletedBy: null });
        return applied(`deleted #${issueId}`);
      }
      case "issue.restore": {
        const existing = await this.issues.findOne({ where: { id: issueId } });
        if (!existing?.deletedAt) return { applied: false, reason: "not in trash" };
        await this.issues.update(issueId, { deletedAt: null, deletedBy: null });
        return applied(`restored #${issueId}`);
      }
      case "issue.comment": {
        const text = typeof config.text === "string" ? config.text : "";
        if (!text.trim()) return { applied: false, reason: "no message configured" };
        const issue = await this.issues.findOne({ where: { id: issueId } });
        if (!issue) return { applied: false, reason: `issue ${issueId} not found` };
        const content = await this.renderMessage(text, triggerKey, issue, ctx);
        const author = await this.resolveCommentAuthor(rule, ctx);
        if (!author) return { applied: false, reason: "no user available to own the comment" };
        const saved = await this.comments.save(
          this.comments.create({ issueId, comment: content, userId: author.id }),
        );
        await this.activityLogs.save(
          this.activityLogs.create({
            action: "comment.created",
            entityId: issueId,
            detail: JSON.stringify({ commentId: saved.id, automated: true }),
            // only the id is stored — name/role come off `users` at read time
            actorId: author.id,
          }),
        );
        return applied(`commented on #${issueId}`);
      }
      // ── time actions (rule-driven — the card itself has no buttons) ──
      case "work_session.start": {
        const open = await this.workSessions.findOne({ where: { issueId, endedAt: IsNull() } });
        if (open) return { applied: false, reason: "timer already running" };
        const owner = await this.resolveTimerOwner(issueId, rule, ctx);
        if (!owner) {
          return { applied: false, reason: "no user to own the timer (assign the card first)" };
        }
        await this.workSessions.save(
          this.workSessions.create({
            issueId,
            programmerId: owner.id,
            startedAt: new Date(),
            duration: 0,
          }),
        );
        return applied(`started timer on #${issueId} for ${owner.name}`);
      }
      case "work_session.stop": {
        const open = await this.workSessions.findOne({ where: { issueId, endedAt: IsNull() } });
        if (!open) return { applied: false, reason: "no running timer" };
        open.endedAt = new Date();
        open.duration = Math.max(
          0,
          Math.floor((open.endedAt.getTime() - open.startedAt.getTime()) / 1000),
        );
        await this.workSessions.save(open);
        await this.recalculateTrackedDuration(issueId);
        return applied(`stopped timer on #${issueId} after ${open.duration}s`);
      }
      case "work_session.reset": {
        // wipe every session (a still-running one included) so the next start
        // counts from zero — e.g. a fix bounced back from the "done" status
        const result = await this.workSessions.delete({ issueId });
        await this.issues.update(issueId, { trackedDuration: 0 });
        return applied(
          `reset time on #${issueId} (${result.affected ?? 0} session(s) removed)`,
        );
      }
      case "issue.allow_time_entry": {
        // the *unlocked* flag is cleared again on every move/create, so this
        // grant lasts exactly while the card sits in the status the rule matched
        await this.issues.update(issueId, {
          timeEntryUnlocked: true,
          timeEntryEverGranted: true,
        });
        return applied(`unlocked actual time entry on #${issueId}`);
      }
      default:
        return {
          applied: false,
          reason: `action ${rule.actionKey} is not supported yet`,
        };
    }
  }

  /**
   * `RuleContext.actorId` arrives as `unknown` — only a real id may become an
   * actor, so a missing / zero / garbage value yields `null` instead of a
   * bogus one. Same shape `NotificationActor` expects.
   */
  private actorFrom(ctx: RuleContext): { actorId: number } | null {
    const actorId = Number(ctx.actorId);
    return Number.isFinite(actorId) && actorId > 0 ? { actorId } : null;
  }

  /**
   * Owner of a rule-started session: whoever the card is assigned to, then
   * whoever triggered the rule, then the rule's author. The column is NOT
   * NULL and FK-checked, so the user must actually exist.
   */
  private async resolveTimerOwner(
    issueId: number,
    rule: Rule,
    ctx: RuleContext,
  ): Promise<User | null> {
    const issue = await this.issues.findOne({ where: { id: issueId } });
    const actorId = Number(ctx.actorId);
    const candidates = [
      issue?.programmerId ?? null,
      Number.isFinite(actorId) && actorId > 0 ? actorId : null,
      Number(rule.createdBy) || null,
    ].filter((id): id is number => id != null);
    for (const id of candidates) {
      const user = await this.users.findOne({ where: { id } });
      if (user) return user;
    }
    return null;
  }

  /** `tracked_duration` = the sum of every finished session of the card. */
  private async recalculateTrackedDuration(issueId: number): Promise<void> {
    const sessions = await this.workSessions.find({ where: { issueId } });
    const total = sessions.reduce((sum, s) => sum + (s.duration ?? 0), 0);
    await this.issues.update(issueId, { trackedDuration: total });
  }

  /** Comment author = who triggered the rule, falling back to the rule's owner. */
  private async resolveCommentAuthor(rule: Rule, ctx: RuleContext): Promise<User | null> {
    const candidates = [Number(ctx.actorId), Number(rule.createdBy)].filter(
      (id) => Number.isFinite(id) && id > 0,
    );
    for (const id of candidates) {
      const user = await this.users.findOne({ where: { id }, relations: ["role"] });
      if (user) return user;
    }
    return null;
  }

  /**
   * Replace the Thai placeholder tokens the wizard offers. Unknown tokens are
   * left untouched so a half-supported message still reads sensibly.
   */
  private async renderMessage(
    text: string,
    triggerKey: EngineTrigger,
    issue: Issue,
    ctx: RuleContext,
  ): Promise<string> {
    if (!text.includes("{")) return text;
    const out = new Map<string, string>();
    const has = (token: string) => text.includes(token);

    if (has("{ชื่อการ์ด}")) out.set("{ชื่อการ์ด}", issue.title ?? "");
    if (has("{ผู้กระทำ}")) {
      const actorId = Number(ctx.actorId);
      const actor =
        Number.isFinite(actorId) && actorId > 0
          ? await this.users.findOne({ where: { id: actorId } })
          : null;
      out.set("{ผู้กระทำ}", actor?.name ?? "");
    }
    if (has("{สถานะเดิม}")) {
      out.set("{สถานะเดิม}", (await this.statusName(Number(ctx.fromStatusId))) ?? "");
    }
    if (has("{สถานะใหม่}")) {
      out.set("{สถานะใหม่}", (await this.statusName(Number(ctx.toStatusId))) ?? "");
    }
    if (has("{ตำแหน่ง}")) {
      const positionId = Number(ctx.assigneePositionId);
      const position =
        Number.isFinite(positionId) && positionId > 0
          ? await this.positions.findOne({ where: { id: positionId } })
          : null;
      out.set("{ตำแหน่ง}", position?.name ?? "");
    }
    if (has("{ความสำคัญใหม่}") && triggerKey === "issue.priority_changed") {
      out.set("{ความสำคัญใหม่}", (await this.priorityName(Number(ctx.newValue))) ?? "");
    }
    if (has("{หมวดหมู่ใหม่}") && triggerKey === "issue.category_changed") {
      out.set("{หมวดหมู่ใหม่}", (await this.categoryName(Number(ctx.newValue))) ?? "");
    }
    if (has("{ระยะเวลา}")) out.set("{ระยะเวลา}", String(ctx.durationMinutes ?? ""));

    return text.replace(/\{[^{}]+\}/g, (token) => out.get(token) ?? token);
  }

  private async statusName(id: number): Promise<string | null> {
    if (!Number.isFinite(id) || id <= 0) return null;
    const status = await this.statuses.findOne({ where: { id } });
    return status?.name ?? null;
  }

  private async priorityName(id: number): Promise<string | null> {
    if (!Number.isFinite(id) || id <= 0) return null;
    const priority = await this.priorities.findOne({ where: { id } });
    return priority?.name ?? null;
  }

  private async categoryName(id: number): Promise<string | null> {
    if (!Number.isFinite(id) || id <= 0) return null;
    const category = await this.categories.findOne({ where: { id } });
    return category?.name ?? null;
  }
}

function splitList(target: string): string[] {
  return target
    .split(",")
    .map((part) => part.trim())
    .filter((part) => part !== "");
}
