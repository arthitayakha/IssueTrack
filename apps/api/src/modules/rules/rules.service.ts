import { BadRequestException, ConflictException, Injectable, Logger, NotFoundException } from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { Between, Brackets, FindOptionsWhere, In, LessThanOrEqual, Like, MoreThanOrEqual, Not, Repository } from "typeorm";
import type {
  RuleActivityDto,
  RuleCondition as RuleConditionDto,
  RuleDto,
  RuleOperator,
} from "@kanban/shared";
import {
  isActionCompatible,
  getActionByKey,
  labelActionConflict,
  opposingLabelRuleConflict,
  timerActionConflict,
  ruleSignature,
  UNIQUE_ACTIVE_ACTIONS,
  type RuleSignatureInput,
} from "@kanban/shared";
import { normalizePagination, type Paginated } from "../../common/pagination";
import { Rule, type RuleConditionEntry } from "./entities/rule.entity";
import { ActivityLog } from "../activity-logs/entities/activity-log.entity";
import type { ActorInfo } from "../activity-logs/activity-logs.service";
import { NotificationsService } from "../notifications/notifications.service";
import { RulesEngineService } from "./rules-engine.service";
import { RuleNameResolver } from "./rule-name-resolver";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { Position } from "../positions/position.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { Category } from "../categories/entities/category.entity";
import { Label } from "../labels/entities/label.entity";
import { User } from "../auth/entities/user.entity";

/**
 * Silent switches: seeded/read by the engine but never listed in the
 * automation tab or offered by the wizard. Kept out of `findAll`/`findPage`
 * so the tab's counts, rows and search agree with what an admin can act on.
 */
const HIDDEN_RULE_ACTION_KEYS = [
  "issue.customer_edit_status",
  "issue.customer_delete_status",
] as const;

/** Shape of the body the wizard sends (create and update share it). */
export interface RuleInput {
  name?: string;
  triggerKey?: string;
  templateKey?: string | null;
  category?: string;
  actionKey?: string;
  actionConfig?: Record<string, unknown>;
  conditions?: Array<{ field?: string; operator?: string; value?: string; position?: number }>;
  isActive?: boolean;
  stopOnError?: boolean;
}

@Injectable()
export class RulesService {
  private readonly logger = new Logger(RulesService.name);

  constructor(
    @InjectRepository(Rule)
    private readonly rules: Repository<Rule>,
    @InjectRepository(ActivityLog)
    private readonly activityLogs: Repository<ActivityLog>,
    private readonly notifications: NotificationsService,
    // saving/enabling an `ma.depleted → add_label` rule must tag cards that
    // were ALREADY depleted before the rule existed
    private readonly engine: RulesEngineService,
    // reference lists for live rule-title regeneration — the stored `name`
    // is a snapshot, so a renamed status must not keep showing its old name
    @InjectRepository(IssueStatus) private readonly statuses: Repository<IssueStatus>,
    @InjectRepository(Position) private readonly positions: Repository<Position>,
    @InjectRepository(IssuePriority) private readonly priorities: Repository<IssuePriority>,
    @InjectRepository(Category) private readonly categories: Repository<Category>,
    @InjectRepository(Label) private readonly labels: Repository<Label>,
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {}

  private async loadNameResolver(): Promise<RuleNameResolver> {
    return RuleNameResolver.load({
      statuses: this.statuses,
      positions: this.positions,
      priorities: this.priorities,
      categories: this.categories,
      labels: this.labels,
      users: this.users,
    });
  }

  /** Backfill the real label after an MA rule is saved or toggled on. */
  private backfillMaLabels(rule: Pick<Rule, "triggerKey" | "actionKey" | "isActive">): void {
    if (!rule.isActive || rule.actionKey !== "issue.add_label") {
      return;
    }
    if (rule.triggerKey === "ma.depleted") {
      void this.engine.ensureMaDepletedLabels().catch((error) => {
        this.logger.warn(`ma-depleted label backfill failed: ${(error as Error).message}`);
      });
    } else if (rule.triggerKey === "ma.expired") {
      void this.engine.syncMaExpiredLabels().catch((error) => {
        this.logger.warn(`ma-expired label backfill failed: ${(error as Error).message}`);
      });
    }
  }

  /**
   * `resolver` is passed by `findAll()` so the six reference lists are read
   * once per request, not once per rule. Other reads keep the stored name —
   * create/update responses must echo back exactly what the caller saved.
   */
  private toDto(rule: Rule, resolver?: RuleNameResolver, includeDisplay = false): RuleDto {
    const conditions: RuleConditionDto[] = [...(rule.conditions ?? [])]
      .sort((a, b) => a.position - b.position)
      .map((c) => ({
        field: c.field,
        operator: (c.operator ?? "=") as RuleOperator,
        value: c.value,
        position: c.position,
        ...(resolver && includeDisplay ? { displayValue: resolver.resolve(c.field, c.value) } : {}),
      }));
    return {
      id: rule.id,
      name: resolver ? resolver.nameFor(rule) : rule.name,
      triggerKey: rule.triggerKey,
      templateKey: rule.templateKey,
      category: rule.category ?? "",
      actionKey: rule.actionKey,
      actionConfig: (rule.actionConfig ?? {}) as Record<string, unknown>,
      actionConfigDisplay: resolver && includeDisplay
        ? Object.fromEntries(
            Object.entries(rule.actionConfig ?? {}).map(([key, value]) => [
              key,
              resolver.resolveActionValue(key, value),
            ]),
          )
        : undefined,
      conditions,
      isActive: rule.isActive,
      stopOnError: rule.stopOnError,
      createdBy: rule.createdBy,
      createdAt: new Date(rule.createdAt).toISOString(),
      updatedAt: new Date(rule.updatedAt).toISOString(),
    };
  }

  async findAll(): Promise<RuleDto[]> {
    const [rules, resolver] = await Promise.all([
      this.rules.find({
        where: { actionKey: Not(In([...HIDDEN_RULE_ACTION_KEYS])) },
        order: { createdAt: "DESC" },
      }),
      this.loadNameResolver(),
    ]);
    // regenerate titles from current reference names: renaming a status in
    // master-data must update every rule that mentions it, even an old row
    // whose stored snapshot still says "Review"
    return rules.map((rule) => this.toDto(rule, resolver));
  }

  async findPage(query: {
    page?: string;
    limit?: string;
    isActive?: string;
    search?: string;
    category?: string;
    actionKey?: string;
  }): Promise<Paginated<RuleDto> & { counts: { all: number; active: number; inactive: number } }> {
    const params = normalizePagination(query);
    const search = query.search?.trim().toLowerCase();
    const category = query.category && query.category !== "all" ? query.category : undefined;
    const actionKey = query.actionKey && query.actionKey !== "all" ? query.actionKey : undefined;
    const active = query.isActive === "true" ? true : query.isActive === "false" ? false : undefined;

    const applyFilters = (qb: ReturnType<Repository<Rule>["createQueryBuilder"]>, includeActive: boolean) => {
      qb.andWhere("rule.action_key NOT IN (:...hiddenKeys)", { hiddenKeys: HIDDEN_RULE_ACTION_KEYS });
      if (includeActive && active !== undefined) qb.andWhere("rule.is_active = :active", { active });
      if (category) qb.andWhere("rule.category = :category", { category });
      if (actionKey) qb.andWhere("rule.action_key = :actionKey", { actionKey });
      if (search) {
        qb.andWhere(
          new Brackets((where) =>
            where
              .where("LOWER(rule.name) LIKE :search", { search: `%${search}%` })
              .orWhere("LOWER(rule.trigger_key) LIKE :search", { search: `%${search}%` })
              .orWhere("LOWER(rule.action_key) LIKE :search", { search: `%${search}%` }),
          ),
        );
      }
      return qb;
    };

    const base = () => applyFilters(this.rules.createQueryBuilder("rule"), true);
    const countBase = () => applyFilters(this.rules.createQueryBuilder("rule"), false);
    const [rows, total, all, activeCount, inactiveCount, resolver] = await Promise.all([
      base().orderBy("rule.created_at", "DESC").skip((params.page - 1) * params.limit).take(params.limit).getMany(),
      base().getCount(),
      countBase().getCount(),
      countBase().andWhere("rule.is_active = true").getCount(),
      countBase().andWhere("rule.is_active = false").getCount(),
      this.loadNameResolver(),
    ]);
    return {
      data: rows.map((rule) => this.toDto(rule, resolver, true)),
      total,
      page: params.page,
      limit: params.limit,
      totalPages: Math.max(1, Math.ceil(total / params.limit)),
      counts: { all, active: activeCount, inactive: inactiveCount },
    };
  }

  async findOne(id: number): Promise<RuleDto> {
    const rule = await this.rules.findOne({ where: { id } });
    if (!rule) throw new NotFoundException(`Rule ${id} not found`);
    return this.toDto(rule);
  }

  /**
   * The wizard's condition rows, normalised for the JSONB column — the full
   * set is stored on the rule itself (no separate table since migration 0036).
   */
  private buildConditions(input: RuleInput): RuleConditionEntry[] {
    return (input.conditions ?? []).map((c, index) => ({
      field: c.field ?? "",
      operator: c.operator ?? "=",
      value: c.value ?? null,
      position: c.position ?? index,
    }));
  }

  /**
   * Audit trail for the history page — who created/edited/deleted a rule.
   * Written to the shared `activity_logs` table (`rule.*` actions) and never
   * allowed to break the CRUD call itself.
   */
  private async logRuleAction(
    action: "rule.created" | "rule.updated" | "rule.deleted",
    ruleId: number,
    ruleName: string,
    actor: ActorInfo,
  ): Promise<void> {
    try {
      await this.activityLogs.save(
        this.activityLogs.create({
          action,
          entityId: ruleId,
          detail: JSON.stringify({ ruleName }),
          // only the id is stored — name/role come off `users` at read time
          actorId: actor.actorId,
        }),
      );
    } catch (err) {
      this.logger.warn(`could not record ${action} for rule ${ruleId}: ${String(err)}`);
    }
  }

  /**
   * Board-wide heads-up for automation changes — every active admin sees who
   * created/edited/deleted a rule. Deep-links to the wizard edit page.
   * Best-effort: wrapped in try/catch so a notification bug never breaks the
   * CRUD call.
   */
  private async notifyRuleChange(
    action: "rule_created" | "rule_updated" | "rule_deleted",
    ruleId: number,
    ruleName: string,
    actor: ActorInfo,
  ): Promise<void> {
    try {
      await this.notifications.notifyAdmins({
        action,
        title: ruleName,
        link: `/automation/${ruleId}`,
        actor: { actorId: actor.actorId },
      });
    } catch (err) {
      this.logger.warn(`could not send ${action} notification for rule ${ruleId}: ${String(err)}`);
    }
  }

  /**
   * Duplicate guard — a rule is a copy of another when its trigger, template,
   * picked condition values (the status in `to_status`, the chosen user, …)
   * and its action + config all match, i.e. when `ruleSignature()` agrees.
   *
   * Paused rules count too: the row still exists, so a second copy would just
   * be noise — edit or delete the original instead. `excludeId` lets PUT save
   * a rule without colliding with itself (name-only edits stay legal).
   *
   * The rules table is small and hand-maintained, so a full read beats a
   * JSONB query we would have to keep in sync with the normalisation rules.
   */
  private async assertNotDuplicate(rule: RuleSignatureInput, excludeId?: number): Promise<void> {
    const signature = ruleSignature(rule);
    const existing = await this.rules.find();
    const duplicate = existing.find((r) => r.id !== excludeId && ruleSignature(r) === signature);
    if (duplicate) {
      throw new ConflictException(
        `Duplicate rule: same trigger, conditions and action as rule #${duplicate.id}`,
      );
    }
  }

  private async assertNoLabelRuleConflict(rule: RuleSignatureInput, excludeId?: number): Promise<void> {
    if (rule.actionKey !== "issue.add_label" && rule.actionKey !== "issue.remove_label") return;
    const existing = await this.rules.find();
    const conflict = existing.find(
      (candidate) => candidate.id !== excludeId && candidate.isActive && labelActionConflict(rule, candidate),
    );
    if (conflict) {
      throw new ConflictException("A label action already exists for the same status");
    }
  }

  private async assertNoTimerActionConflict(rule: RuleSignatureInput, isActive: boolean, excludeId?: number): Promise<void> {
    if (!isActive) return;
    const existing = await this.rules.find({ where: { isActive: true } });
    const conflict = existing.find(
      (candidate) => candidate.id !== excludeId && timerActionConflict(rule, candidate),
    );
    if (conflict) {
      throw new ConflictException("Only one timer action is allowed for the same event and status");
    }
  }

  private assertActionCompatible(
    triggerKey: string,
    templateKey: string | null | undefined,
    actionKey: string,
  ): void {
    const action = getActionByKey(actionKey);
    if (!action || action.status !== "supported") {
      throw new BadRequestException("This action is not available");
    }
    if (!isActionCompatible(triggerKey, actionKey, templateKey)) {
      throw new BadRequestException("This action is not available for the selected event");
    }
  }

  private async assertUniqueActiveAction(actionKey: string, isActive: boolean, excludeId?: number): Promise<void> {
    if (!isActive || !UNIQUE_ACTIVE_ACTIONS.has(actionKey)) return;
    const existing = await this.rules.find({ where: { actionKey, isActive: true } });
    if (existing.some((rule) => rule.id !== excludeId)) {
      throw new ConflictException(`Only one active rule is allowed for action ${actionKey}`);
    }
  }

  async create(input: RuleInput, actor: ActorInfo): Promise<RuleDto> {
    if (!input.triggerKey?.trim()) throw new BadRequestException("triggerKey is required");
    if (!input.actionKey?.trim()) throw new BadRequestException("actionKey is required");
    this.assertActionCompatible(
      input.triggerKey.trim(),
      input.templateKey ?? null,
      input.actionKey.trim(),
    );
    await this.assertUniqueActiveAction(input.actionKey.trim(), input.isActive ?? true);
    await this.assertNoTimerActionConflict(
      {
        triggerKey: input.triggerKey,
        templateKey: input.templateKey ?? null,
        actionKey: input.actionKey,
        actionConfig: input.actionConfig ?? {},
        conditions: input.conditions ?? [],
      },
      input.isActive ?? true,
    );
    await this.assertNotDuplicate({
      triggerKey: input.triggerKey,
      templateKey: input.templateKey ?? null,
      actionKey: input.actionKey,
      actionConfig: input.actionConfig ?? {},
      conditions: input.conditions ?? [],
    });
    await this.assertNoLabelRuleConflict({
      triggerKey: input.triggerKey,
      templateKey: input.templateKey ?? null,
      actionKey: input.actionKey,
      actionConfig: input.actionConfig ?? {},
      conditions: input.conditions ?? [],
    });

    const rule = this.rules.create({
      name: (input.name?.trim() || "Untitled rule").slice(0, 150),
      triggerKey: input.triggerKey.trim(),
      templateKey: input.templateKey ?? null,
      category: input.category ?? null,
      actionKey: input.actionKey.trim(),
      actionConfig: input.actionConfig ?? {},
      conditions: this.buildConditions(input),
      isActive: input.isActive ?? true,
      stopOnError: input.stopOnError ?? false,
      createdBy: actor.actorId,
    });
    const saved = await this.rules.save(rule);
    this.backfillMaLabels(saved);
    await this.logRuleAction("rule.created", saved.id, saved.name, actor);
    await this.notifyRuleChange("rule_created", saved.id, saved.name, actor);
    return this.findOne(saved.id);
  }

  async update(id: number, input: RuleInput, actor: ActorInfo): Promise<RuleDto> {
    const existing = await this.rules.findOne({ where: { id } });
    if (!existing) throw new NotFoundException(`Rule ${id} not found`);
    if (input.triggerKey !== undefined && !input.triggerKey.trim()) {
      throw new BadRequestException("triggerKey is required");
    }
    if (input.actionKey !== undefined && !input.actionKey.trim()) {
      throw new BadRequestException("actionKey is required");
    }
    const nextTriggerKey = input.triggerKey !== undefined ? input.triggerKey.trim() : existing.triggerKey;
    const nextTemplateKey = input.templateKey !== undefined ? input.templateKey : existing.templateKey;
    const nextActionKey = input.actionKey !== undefined ? input.actionKey.trim() : existing.actionKey;
    const identityChanged =
      nextTriggerKey !== existing.triggerKey ||
      nextTemplateKey !== existing.templateKey ||
      nextActionKey !== existing.actionKey;
    // Preserve legacy rules that predate template-level filtering, but reject
    // any newly selected trigger/template/action combination.
    if (identityChanged) this.assertActionCompatible(nextTriggerKey, nextTemplateKey, nextActionKey);
    await this.assertUniqueActiveAction(nextActionKey, input.isActive ?? existing.isActive, id);
    await this.assertNoTimerActionConflict(
      {
        triggerKey: nextTriggerKey,
        templateKey: nextTemplateKey,
        actionKey: nextActionKey,
        actionConfig: input.actionConfig ?? existing.actionConfig,
        conditions: input.conditions !== undefined ? input.conditions : existing.conditions,
      },
      input.isActive ?? existing.isActive,
      id,
    );
    // A partial body must still be checked as the rule it WILL be — fall back
    // to the stored values exactly the way the assignments below do, and never
    // compare the rule against itself (a rename alone must not 409).
    await this.assertNotDuplicate(
      {
        triggerKey: input.triggerKey !== undefined ? input.triggerKey : existing.triggerKey,
        templateKey: input.templateKey !== undefined ? input.templateKey : existing.templateKey,
        actionKey: input.actionKey !== undefined ? input.actionKey : existing.actionKey,
        actionConfig: input.actionConfig ?? existing.actionConfig,
        conditions: input.conditions !== undefined ? input.conditions : existing.conditions,
      },
      id,
    );
    await this.assertNoLabelRuleConflict(
      {
        triggerKey: nextTriggerKey,
        templateKey: nextTemplateKey,
        actionKey: nextActionKey,
        actionConfig: input.actionConfig ?? existing.actionConfig,
        conditions: input.conditions !== undefined ? input.conditions : existing.conditions,
      },
      id,
    );

    existing.name = (input.name ?? existing.name).slice(0, 150);
    existing.triggerKey = input.triggerKey?.trim() ?? existing.triggerKey;
    existing.templateKey = input.templateKey !== undefined ? input.templateKey : existing.templateKey;
    existing.category = input.category !== undefined ? input.category : existing.category;
    existing.actionKey = input.actionKey?.trim() ?? existing.actionKey;
    existing.actionConfig = input.actionConfig ?? existing.actionConfig;
    // conditions are replaced wholesale — the wizard always sends the full set
    if (input.conditions !== undefined) existing.conditions = this.buildConditions(input);
    existing.isActive = input.isActive ?? existing.isActive;
    existing.stopOnError = input.stopOnError ?? existing.stopOnError;
    await this.rules.save(existing);
    this.backfillMaLabels(existing);

    await this.logRuleAction("rule.updated", id, existing.name, actor);
    await this.notifyRuleChange("rule_updated", id, existing.name, actor);
    return this.findOne(id);
  }

  async toggle(id: number, isActive: boolean, actor: ActorInfo): Promise<RuleDto> {
    const existing = await this.rules.findOne({ where: { id } });
    if (!existing) throw new NotFoundException(`Rule ${id} not found`);
    if (isActive) {
      await this.assertNoTimerActionConflict(
        {
          triggerKey: existing.triggerKey,
          templateKey: existing.templateKey,
          actionKey: existing.actionKey,
          actionConfig: existing.actionConfig,
          conditions: existing.conditions,
        },
        true,
        id,
      );
      await this.assertNoLabelRuleConflict(
        {
          triggerKey: existing.triggerKey,
          templateKey: existing.templateKey,
          actionKey: existing.actionKey,
          actionConfig: existing.actionConfig,
          conditions: existing.conditions,
        },
        id,
      );
    }
    await this.rules.update(id, { isActive });
    this.backfillMaLabels({ ...existing, isActive });
    await this.logRuleAction("rule.updated", id, existing.name, actor);
    await this.notifyRuleChange("rule_updated", id, existing.name, actor);
    return this.findOne(id);
  }

  async remove(id: number, actor: ActorInfo): Promise<{ deleted: boolean }> {
    // capture the name first — the row is gone after the delete
    const existing = await this.rules.findOne({ where: { id } });
    if (!existing) throw new NotFoundException(`Rule ${id} not found`);
    const result = await this.rules.delete(id); // conditions live on the row itself
    if (!result.affected) throw new NotFoundException(`Rule ${id} not found`);
    await this.logRuleAction("rule.deleted", id, existing.name, actor);
    // same admin fan-out as create/update — a missing rule is board news too
    await this.notifyRuleChange("rule_deleted", id, existing.name, actor);
    return { deleted: true };
  }

  /**
   * Rule audit trail for /automation/runs and the reports page — who
   * created/edited/deleted a rule, newest first, optionally filtered to one
   * rule, actor, action and/or a date range (createdFrom/createdTo, yyyy-mm-dd).
   * Reads the shared `activity_logs` table; only `rule.*` rows (card activity
   * lives there too).
   */
  async findActivity(query: {
    ruleId?: string;
    page?: string;
    limit?: string;
    action?: string;
    actorId?: string;
    createdFrom?: string;
    createdTo?: string;
  }): Promise<Paginated<RuleActivityDto>> {
    const params = normalizePagination(query);
    const ruleId = Number(query.ruleId);
    const actorId = Number(query.actorId);
    const allowedActions = new Set(["rule.created", "rule.updated", "rule.deleted"]);
    const action =
      typeof query.action === "string" && allowedActions.has(query.action)
        ? query.action
        : undefined;

    const where: FindOptionsWhere<ActivityLog> = { action: action ?? Like("rule.%") };
    if (query.ruleId !== undefined && Number.isFinite(ruleId)) where.entityId = ruleId;
    if (query.actorId !== undefined && Number.isFinite(actorId)) where.actorId = actorId;

    const dayStart = (v?: string): Date | null => {
      if (!v || !/^\d{4}-\d{2}-\d{2}$/.test(v)) return null;
      const d = new Date(`${v}T00:00:00`);
      return Number.isNaN(d.getTime()) ? null : d;
    };
    const dayEnd = (v?: string): Date | null => {
      if (!v || !/^\d{4}-\d{2}-\d{2}$/.test(v)) return null;
      const d = new Date(`${v}T23:59:59.999`);
      return Number.isNaN(d.getTime()) ? null : d;
    };
    const from = dayStart(query.createdFrom);
    const to = dayEnd(query.createdTo);
    if (from && to) where.createdAt = Between(from, to);
    else if (from) where.createdAt = MoreThanOrEqual(from);
    else if (to) where.createdAt = LessThanOrEqual(to);

    const [rows, total] = await this.activityLogs.findAndCount({
      where,
      order: { createdAt: "DESC", id: "DESC" },
      skip: (params.page - 1) * params.limit,
      take: params.limit,
      // name/role are read off `users` (+`roles`) — nothing is stored per row
      relations: ["actor", "actor.role"],
    });

    const data: RuleActivityDto[] = rows.map((log) => {
      let ruleName: string | null = null;
      try {
        const parsed = JSON.parse(log.detail ?? "{}") as { ruleName?: string };
        ruleName = parsed.ruleName ?? null;
      } catch {
        // detail is free text — leave the name empty
      }
      return {
        id: log.id,
        action: log.action,
        ruleId: log.entityId,
        ruleName,
        actorId: log.actorId ?? log.actor?.id ?? null,
        actorName: log.actor?.name ?? null,
        actorRole: log.actor?.role?.name ?? null,
        createdAt: new Date(log.createdAt).toISOString(),
      };
    });

    return {
      data,
      total,
      page: params.page,
      limit: params.limit,
      totalPages: Math.max(1, Math.ceil(total / params.limit)),
    };
  }

  /**
   * Distinct performers who appear in the rule audit trail — used by the
   * run-history actor filter. Guarded by automation.view like the activity
   * endpoint itself, so it does not depend on user.view.
   */
  async findActivityActors(): Promise<Array<{ id: number; name: string; role: string | null }>> {
    const rows = await this.activityLogs
      .createQueryBuilder("log")
      .innerJoin("log.actor", "actor")
      .leftJoin("actor.role", "role")
      .select("actor.id", "id")
      .addSelect("actor.name", "name")
      .addSelect("role.name", "role")
      .where("log.action LIKE :prefix", { prefix: "rule.%" })
      .andWhere("log.actor_id IS NOT NULL")
      .groupBy("actor.id")
      .addGroupBy("actor.name")
      .addGroupBy("role.name")
      .orderBy("actor.name", "ASC")
      .getRawMany<{ id: number | string; name: string; role: string | null }>();

    return rows.map((row) => ({
      id: Number(row.id),
      name: row.name,
      role: row.role ?? null,
    }));
  }
}
