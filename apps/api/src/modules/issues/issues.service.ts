import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
  ForbiddenException,
  UnprocessableEntityException,
} from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { DeepPartial, In, Repository, type SelectQueryBuilder } from "typeorm";
import { Issue } from "./entities/issue.entity";
import { ActivityLog } from "../activity-logs/entities/activity-log.entity";
import { User } from "../auth/entities/user.entity";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { Category } from "../categories/entities/category.entity";
import { Label } from "../labels/entities/label.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { WorkSessionsService } from "../work-sessions/work-sessions.service";
import { WorkSession } from "../work-sessions/entities/work-session.entity";
import { AttachmentsService } from "../attachments/attachments.service";
import { ActorInfo } from "../activity-logs/activity-logs.service";
import { PermissionsService } from "../permissions/permissions.service";
import { RulesEngineService, type StatusGates } from "../rules/rules-engine.service";
import { NotificationsService } from "../notifications/notifications.service";
import { MaUsageService } from "../apps/ma-usage.service";
import { AppsService } from "../apps/apps.service";
import { PaginationParams } from "../../common/pagination";
import { AuthUser } from "../auth/auth-user";
import {
  assertIssueVisible,
  canViewAllIssues,
  loadVisibleIssue,
} from "./issue-access";
import { completedInRange, DONE_STATUS_ID } from "../../common/done-moves";

const ISSUE_DETAIL_RELATIONS = [
  "status",
  "priority",
  "category",
  "app",
  "label",
  "labels",
  "programmer",
  // `customer.company` — the reporter's company, shown read-only in the card
  // detail popup ("บริษัท"). Dot notation is already used elsewhere here
  // (`actor.role`), no schema change: `users.company_id` → `companies`.
  "customer",
  "customer.company",
];

/**
 * ค่าที่ `issues.task_type` รับได้ — whitelist ตอนรับจาก client (400 ถ้าอื่น)
 * `null` = ล้างค่ากลับเป็น "ยังไม่ระบุ" (ไม่หัก MA) ซึ่ง `update()` รับผ่าน
 * เงื่อนไข `!== undefined` ด้านล่าง ไม่ต้องอยู่ในลิสต์นี้
 */
const TASK_TYPES = ["bug", "ma", "requirement"] as const;
type TaskType = (typeof TASK_TYPES)[number];

/** The master-data label an active `ma.depleted` rule chose for the card chip. */
export interface MaDepletedLabel {
  id: number;
  name: string;
  color: string;
}

/** The master-data label an active `ma.expired` rule chose (contract expiry). */
export type MaExpiredLabel = MaDepletedLabel;

/** Work-session aggregates attached per page by `?withTimeline=1`. */
interface WorkTimeline {
  workStartedAt: string | null;
  workEndedAt: string | null;
  durationSeconds: number;
  operatorNames: string[];
}

/**
 * Report/list sorting — whitelist mapping (never interpolate raw query input).
 * `assigneeName` needs the `sortUser` join, which findAll() adds only when
 * that sort is requested.
 */
const SORT_COLUMNS: Record<string, string> = {
  createdAt: "issue.createdAt",
  updatedAt: "issue.updatedAt",
  title: "issue.title",
  receivedAt: "issue.receivedAt",
  hoursActual: "issue.trackedDuration",
  hoursEntered: "issue.actualFixDuration",
  assigneeName: "sortUser.name",
  /**
   * "entered this column when" — the board's Kanban columns ask for it
   * (`?sortBy=statusChangedAt&sortOrder=desc`), so a card that was just
   * dragged in lands on TOP of its new column instead of falling back to its
   * creation date. The stamp is written on create, on move and by the rules
   * engine's `issue.move_status`, and migration 1806 backfilled the old rows,
   * so NULLs are a rare gap — the shared `NULLS LAST` puts them at the
   * bottom (the web comparator mirrors exactly that).
   *
   * ⚠️ It is also the "sitting clock" of the stale rules (`notify_stale` /
   * `hide_from_board`), which is why a drag INSIDE one column must never
   * re-stamp it: nudging a card would reset its stale counter.
   */
  statusChangedAt: "issue.statusChangedAt",
  /** The folder view's "ความสำคัญ" criterion — `priority.sortOrder` ASC = สำคัญมากก่อน. */
  prioritySortOrder: "priority.sortOrder",
};

/**
 * วันที่เริ่มรับเรื่อง — a card counts as received once it lands in this
 * status ("รอดำเนินการ"). Addressed by id: the status names get renamed
 * (Backlog/Todo → รอรับเรื่อง/รอดำเนินการ), ids do not move.
 */
const RECEIVED_STATUS_ID = 2;

/** yyyy-mm-dd → Date at local midnight / end of day; null when malformed. */
function dayStart(value?: string): Date | null {
  if (!value || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return null;
  const d = new Date(`${value}T00:00:00`);
  return Number.isNaN(d.getTime()) ? null : d;
}

function dayEnd(value?: string): Date | null {
  if (!value || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return null;
  const d = new Date(`${value}T23:59:59.999`);
  return Number.isNaN(d.getTime()) ? null : d;
}

/**
 * Every condition `GET /issues` understands. Shared by the paged list and by
 * `GET /issues/counts` so a folder tile can never count a different set of
 * cards than the page it opens.
 */
export interface FindAllFilters {
  priorityIds?: number[];
  categoryIds?: number[];
  appIds?: number[];
  /** NULL slices are OR-parts of their own dimension, never ANDed with ids. */
  noApp?: boolean;
  noCategory?: boolean;
  noPriority?: boolean;
  /** `issue.status_id IS NULL` — the folder's "ไม่มีสถานะ" bucket. */
  noStatus?: boolean;
  /** `issue.category_id IS NULL AND issue.custom_category IN (...)`. */
  customCategories?: string[];
  /** The "อื่น ๆ" filter: OR every free-text category into the category slice. */
  allCustomCategories?: boolean;
  companyIds?: number[];
  assigneeIds?: number[];
  reporterIds?: number[];
  taskTypes?: string[];
  noTaskType?: boolean;
  notDone?: boolean;
  /**
   * Board filter panel — "สถานะงาน". Each flag mirrors the EXACT predicate
   * that draws that signal on a card, so a filtered list never disagrees with
   * the badges on screen. Tick several → OR (the UNION of the signals), not
   * AND: a stale card OR an MA-depleted card OR a contract-expired card …
   */
  /** Amber "ค้าง N วัน" badge — active `issue.notify_stale` rules + the sitting clock. */
  stale?: boolean;
  /** "ชั่วโมง MA หมด" — depleted pair latch AND an active label rule. */
  maDepleted?: boolean;
  /** "MA หมดอายุ" — the pair's latest due date has been reached (`daysLeft <= 0`). */
  maExpired?: boolean;
  /** Red 1–7-day contract border — the pair's latest period, excluding done cards. */
  expiring?: boolean;
  createdFrom?: string;
  createdTo?: string;
  completedFrom?: string;
  completedTo?: string;
  sortBy?: string;
  sortOrder?: string;
  /** Board/folder hide policy; the table never sets it. */
  hideStaleDone?: boolean;
}

@Injectable()
export class IssuesService {
  private readonly logger = new Logger(IssuesService.name);

  constructor(
    @InjectRepository(Issue)
    private readonly issues: Repository<Issue>,
    @InjectRepository(ActivityLog)
    private readonly activityLogs: Repository<ActivityLog>,
    @InjectRepository(User)
    private readonly users: Repository<User>,
    @InjectRepository(IssueStatus)
    private readonly issueStatuses: Repository<IssueStatus>,
    @InjectRepository(IssuePriority)
    private readonly issuePriorities: Repository<IssuePriority>,
    @InjectRepository(Category)
    private readonly categories: Repository<Category>,
    @InjectRepository(Label)
    private readonly labels: Repository<Label>,
    private readonly workSessions: WorkSessionsService,
    private readonly permissions: PermissionsService,
    private readonly rulesEngine: RulesEngineService,
    private readonly notifications: NotificationsService,
    // กรอกเวลาจริง = จังหวะเดียวที่ "ใช้ไป" ขยับ → ตรวจว่า MA ของคู่หมดแล้วหรือยัง
    private readonly maUsage: MaUsageService,
    // ตาข่าย "MA หมดอายุ → รับงาน MA/Requirement ไม่ได้" — ถามอายุสัญญาคู่
    // (แอป × บริษัทผู้แจ้ง) ผ่าน `AppsService.isPairExpired()` (AppsModule ส่งออก
    // อยู่แล้ว ไม่มีวงกลม: AppsModule ไม่ได้ import IssuesModule)
    private readonly apps: AppsService,
    // permanent customer deletes must remove attachment FILES as well as rows
    private readonly attachments: AttachmentsService,
  ) {}

async findAll(
  params: PaginationParams,
  statuses: number[] = [],
  user?: AuthUser | null,
  search?: string,
  filters: FindAllFilters = {},
  withTimeline = false,
) {
  const { qb, sortKey, sortDir } = await this.buildFindAllQuery(statuses, user, search, filters);
  return this.finishFindAll(params, qb, sortKey, sortDir, withTimeline);
}

/**
 * ONE search box serves every issue list — the board views (server-side)
 * and the recycle bin (now server-side too so its pages are correct). It
 * must find a card by ANYTHING the user can see: issue number/id, every
 * text field, status/priority/category/app/labels, reporter/programmer/
 * company names, task type and dates. The extra joins are all many-to-one
 * (apart from `labels`, which is either already joined by the caller or
 * added here), so `getCount()`/DISTINCT stay exact.
 *
 * `labelAliasesJoined` avoids a duplicate `labels`/`label` alias when the
 * recycle bin already selected them for its response; `trashFields` adds
 * the two trash-only columns (who cancelled it, when).
 */
private applyIssueSearch(
  qb: SelectQueryBuilder<Issue>,
  search: string | undefined,
  options: { labelAliasesJoined?: boolean; trashFields?: boolean } = {},
): void {
  if (!search || !search.trim()) return;
  if (!options.labelAliasesJoined) {
    qb.leftJoin("issue.labels", "labels").leftJoin("issue.label", "label");
  }
  qb.leftJoin("issue.status", "searchStatus")
    .leftJoin("issue.priority", "searchPriority")
    .leftJoin("issue.category", "searchCategory")
    .leftJoin("issue.app", "searchApp")
    .leftJoin("issue.programmer", "searchProgrammer")
    .leftJoin("issue.customer", "searchCustomer")
    .leftJoin("searchCustomer.company", "searchCustomerCompany");
  const parts = [
    "issue.title ILIKE :q",
    "issue.description ILIKE :q",
    "issue.analysis_cause ILIKE :q",
    "issue.resolution ILIKE :q",
    "issue.issue_number ILIKE :q",
    "CAST(issue.id AS TEXT) ILIKE :q",
    "issue.custom_category ILIKE :q",
    "issue.task_type ILIKE :q",
    "labels.name ILIKE :q",
    "label.name ILIKE :q",
    "searchStatus.name ILIKE :q",
    "searchPriority.name ILIKE :q",
    "searchCategory.name ILIKE :q",
    "searchApp.name ILIKE :q",
    "searchProgrammer.name ILIKE :q",
    "searchCustomer.name ILIKE :q",
    "searchCustomerCompany.name ILIKE :q",
    "CAST(issue.created_at AS TEXT) ILIKE :q",
    "CAST(issue.updated_at AS TEXT) ILIKE :q",
    "CAST(issue.status_changed_at AS TEXT) ILIKE :q",
  ];
  if (options.trashFields) {
    parts.push("deletedByUser.name ILIKE :q", "CAST(issue.deleted_at AS TEXT) ILIKE :q");
  }
  qb.andWhere(`(${parts.join(" OR ")})`, { q: `%${search.trim()}%` });
}

/**
 * The WHERE/JOIN/SORT half of `findAll`, extracted so the grouped count
 * endpoint can reuse it byte-for-byte. No pagination happens here.
 */
private async buildFindAllQuery(
  statuses: number[],
  user: AuthUser | null | undefined,
  search: string | undefined,
  filters: FindAllFilters,
): Promise<{ qb: SelectQueryBuilder<Issue>; sortKey: string; sortDir: "ASC" | "DESC" }> {
    const qb = this.issues.createQueryBuilder("issue").where("issue.deleted_at IS NULL");

    if (statuses.length > 0) {
      qb.andWhere("issue.status_id IN (:...statuses)", { statuses });
    }
    /**
     * The folder's "ไม่มีสถานะ" bucket — cards with no status at all. There is
     * no id to send, so it rides as its own flag (same idea as `noApp`).
     */
    if (filters.noStatus) {
      qb.andWhere("issue.status_id IS NULL");
    }
    /**
     * Custom category folders (`x:<name>`): a free-text category on a card
     * whose `category_id` is NULL. Exact match, not ILIKE, so two similarly
     * named folders never bleed into each other.
     */
    if (filters.customCategories && filters.customCategories.length > 0) {
      qb.andWhere("issue.category_id IS NULL AND issue.custom_category IN (:...customCategories)", {
        customCategories: filters.customCategories,
      });
    }

    const canViewAll = await canViewAllIssues(this.permissions, user);
    if (user && !canViewAll) {
      qb.andWhere(
        "(issue.programmer_id = :uid OR issue.customer_id = :uid)",
        { uid: Number(user.id) },
      );
    }

    this.applyIssueSearch(qb, search);

    if (filters.priorityIds && filters.priorityIds.length > 0) {
      qb.andWhere(
        filters.noPriority
          ? "(issue.priority_id IS NULL OR issue.priority_id IN (:...priorityIds))"
          : "issue.priority_id IN (:...priorityIds)",
        { priorityIds: filters.priorityIds },
      );
    } else if (filters.noPriority) {
      qb.andWhere("issue.priority_id IS NULL");
    }
    /**
     * "อื่น ๆ" is one OR-part of the category dimension, alongside `noCategory`
     * and the specific `customCategories`: cards bound to the real row plus
     * cards that only carry free text (`category_id IS NULL`) must both match.
     */
    const anyCustom = filters.allCustomCategories
      ? "(issue.category_id IS NULL AND issue.custom_category IS NOT NULL)"
      : null;
    if (filters.categoryIds && filters.categoryIds.length > 0) {
      const parts = [
        filters.noCategory ? "issue.category_id IS NULL" : null,
        "issue.category_id IN (:...categoryIds)",
        anyCustom,
      ].filter((part): part is string => part !== null);
      // Keep the exact old SQL when nothing is ORed in (tests + plan caching).
      qb.andWhere(parts.length === 1 ? parts[0] : `(${parts.join(" OR ")})`, {
        categoryIds: filters.categoryIds,
      });
    } else if (anyCustom && !filters.noCategory) {
      qb.andWhere(anyCustom);
    } else if (filters.noCategory) {
      qb.andWhere("issue.category_id IS NULL");
    }
    if (filters.appIds && filters.appIds.length > 0) {
      qb.andWhere(
        filters.noApp ? "(issue.app_id IS NULL OR issue.app_id IN (:...appIds))" : "issue.app_id IN (:...appIds)",
        { appIds: filters.appIds },
      );
    } else if (filters.noApp) {
      qb.andWhere("issue.app_id IS NULL");
    }
    /**
     * Company filter — a card reaches a company **through its reporter**
     * (`issues.customer_id` → `users.company_id`, migration 1816): the company
     * on the user form says who belongs to it, so picking a company means
     * "cards reported by that company's people". The old path
     * (card → app → `app_companies`) is gone from the board on purpose: an app
     * linked to every company made every selection return the same cards.
     *
     * `EXISTS` and not a JOIN: this query runs `DISTINCT` and `getCount()`,
     * and a join would multiply every card once per matching member.
     *
     * **No reporter, or a reporter with no company → the card is hidden** (an
     * `EXISTS` over `u.id = issue.customer_id` can never match a NULL
     * customer_id). Same rule the web applies in memory — see
     * `boards/page.tsx` → `companyReporterIds`.
     *
     * Scope: the **board and `/reports` alike** — `reports.service.ts` runs
     * the same `EXISTS` now that its บริษัท column follows the reporter too.
     * Only the report's `company` (ตามบริษัท) view still walks card → app →
     * `app_companies`, and there it labels a contract row, not a person.
     */
    if (filters.companyIds && filters.companyIds.length > 0) {
      qb.andWhere(
        "EXISTS (SELECT 1 FROM users u WHERE u.id = issue.customer_id AND u.company_id IN (:...companyIds))",
        { companyIds: filters.companyIds },
      );
    }
    if (filters.assigneeIds && filters.assigneeIds.length > 0) {
      qb.andWhere("issue.programmer_id IN (:...assigneeIds)", { assigneeIds: filters.assigneeIds });
    }
    if (filters.reporterIds && filters.reporterIds.length > 0) {
      qb.andWhere("issue.customer_id IN (:...reporterIds)", { reporterIds: filters.reporterIds });
    }
    /**
     * **ประเภทงาน** — OR-part ของ dimension เดียวกัน เหมือน `noApp` /
     * `noCategory` ด้านบน: ติ๊ก `bug` + "ไม่ระบุ" ได้ `task_type IN (bug) OR
     * task_type IS NULL` ไม่ใช่ AND ที่จะว่างเสมอ · ไม่ส่งอะไร = ไม่มี clause
     * เลย (งานทุก type โชว์ครบ เหมือนเดิม) · ใช้ทั้งมุมมอง "รายการปัญหา" บน
     * หน้ารายงาน และ `GET /issues` ที่หน้าอื่นเรียก — ไม่ส่ง param ก็ไม่เปลี่ยน
     * พฤติกรรมเดิมแม้แต่นิดเดียว
     */
    if (filters.taskTypes && filters.taskTypes.length > 0) {
      qb.andWhere(
        filters.noTaskType
          ? "(issue.task_type IN (:...taskTypes) OR issue.task_type IS NULL)"
          : "issue.task_type IN (:...taskTypes)",
        { taskTypes: filters.taskTypes },
      );
    } else if (filters.noTaskType) {
      qb.andWhere("issue.task_type IS NULL");
    }

    /**
     * **Current-status cohort** for the dashboard's pending bar — every status
     * other than the done column, including cards with no status at all.
     * Combined with `createdFrom/To` (always sent by the new trend link), this
     * list adds up to the "รอดำเนินการ" bar; the done bar uses `statuses=[4]`.
     */
    if (filters.notDone) {
      qb.andWhere("(issue.status_id <> :doneStatusId OR issue.status_id IS NULL)", {
        doneStatusId: DONE_STATUS_ID,
      });
    }

    /**
     * "สถานะงาน" filters — the board panel's checkboxes. Applied here (not in
     * the browser) because columns page 20 cards at a time and `/issues/counts`
     * reuses this builder. Ticking several is an **OR / union**, never an AND:
     * a card matching ANY selected signal shows up. All clauses are collected
     * and joined into ONE `andWhere(... OR ...)`, so a pair-state lookup can
     * contribute an `issue.id IN (...)` alongside the stale SQL condition.
     */
    if (filters.stale || filters.maDepleted || filters.maExpired || filters.expiring) {
      const orClauses: Array<{ sql: string; params: Record<string, unknown> }> = [];

      if (filters.stale) {
        const rules = await this.rulesEngine.staleRules();
        // No active rule = this signal contributes nothing. A positive filter
        // must not silently fall back to "everything" the way the hide policy
        // does — `1 = 0` OR'd with the other selected signals is exactly that.
        if (rules.length === 0) {
          orClauses.push({ sql: "1 = 0", params: {} });
        } else {
          const params: Record<string, unknown> = {};
          const clauses = rules.map((rule, i) => {
            params[`staleStatus${i}`] = rule.statusId;
            params[`staleCutoff${i}`] = new Date(Date.now() - rule.days * 86_400_000);
            return (
              `(issue.status_id = :staleStatus${i} ` +
              `AND issue.status_changed_at IS NOT NULL ` +
              `AND issue.status_changed_at <= :staleCutoff${i})`
            );
          });
          orClauses.push({ sql: `(${clauses.join(" OR ")})`, params });
        }
      }

      if (filters.maDepleted || filters.maExpired || filters.expiring) {
        /**
         * Pair signals live on the app×reporter-company pair and are computed
         * by AppsService AFTER paging (that is what feeds the card badges). To
         * keep one source of truth, collect candidate rows with every OTHER
         * filter already applied, ask AppsService for the pair states, then
         * narrow by id. One lean query per filtered list — no duplicated
         * expiry/depletion logic in SQL.
         */
        const candidates = await qb
          .clone()
          .select("issue.id", "id")
          .addSelect("issue.app_id", "appId")
          .addSelect("issue.status_id", "statusId")
          .addSelect("issue.task_type", "taskType")
          .addSelect("customer.company_id", "companyId")
          .leftJoin("issue.customer", "customer")
          .getRawMany<{
            id: number;
            appId: number | null;
            statusId: number | null;
            taskType: TaskType | null;
            companyId: number | null;
          }>();
        const pairs = candidates.map((row) => ({
          appId: row.appId,
          companyId: row.companyId,
        }));
        const [depleted, depletedLabel, daysLeft] = await Promise.all([
          filters.maDepleted
            ? this.apps.maDepletedPairs(pairs).catch(() => new Set<string>())
            : Promise.resolve(new Set<string>()),
          filters.maDepleted
            ? this.rulesEngine.maDepletedLabel().catch(() => null)
            : Promise.resolve(null),
          filters.maDepleted || filters.maExpired || filters.expiring
            ? this.apps.daysLeftForPairs(pairs).catch(() => new Map<string, number>())
            : Promise.resolve(new Map<string, number>()),
        ]);
        const matchingIds = candidates
          .filter((row) => {
            const key = `${row.appId}:${row.companyId}`;
            const left = daysLeft.get(key);
            // The expiry day itself already counts as expired. วันหมดอายุชนะ:
            // an expired pair MUST NOT match "ชั่วโมง MA หมด" — buying hours is
            // impossible there, so no card can carry that label either.
            const expired = left != null && left <= 0;
            // "ชั่วโมง MA หมด" needs the latch AND a live label rule AND a
            // contract that has not reached its due date. Done cards are
            // excluded just like the "ใกล้หมดอายุ" border: finishing a card
            // doesn't restore the pair's hours, but a finished card no longer
            // needs triage — the badge itself stays a pair-level signal.
            const depletedHit =
              filters.maDepleted &&
              row.statusId !== DONE_STATUS_ID &&
              row.taskType !== "bug" &&
              !expired &&
              depletedLabel != null &&
              depleted.has(key);
            // "MA หมดอายุ" is JUST the due date (the rule only draws a label).
            const expiredHit = filters.maExpired && expired;
            // "ใกล้หมดอายุ (1–7 วัน)" — done cards never carry the red border.
            const expiringHit =
              filters.expiring &&
              row.statusId !== DONE_STATUS_ID &&
              left != null &&
              left >= 1 &&
              left <= 7;
            return depletedHit || expiredHit || expiringHit;
          })
          .map((row) => Number(row.id));
        // `IN ()` is invalid SQL — an empty match set must match no rows at all.
        orClauses.push({
          sql: "issue.id IN (:...matchingIds)",
          params: { matchingIds: matchingIds.length > 0 ? matchingIds : [-1] },
        });
      }

      const params: Record<string, unknown> = {};
      for (const clause of orClauses) Object.assign(params, clause.params);
      qb.andWhere(`(${orClauses.map((c) => c.sql).join(" OR ")})`, params);
    }

    // report date range — both bounds are yyyy-mm-dd (validated above)
    const from = dayStart(filters.createdFrom);
    if (from) qb.andWhere("issue.created_at >= :createdFrom", { createdFrom: from });
    const to = dayEnd(filters.createdTo);
    if (to) qb.andWhere("issue.created_at <= :createdTo", { createdTo: to });

    /**
     * Completed-bar window — the report link from the trend chart's second
     * bar sends `completedFrom`/`completedTo` instead of `createdFrom/To`, so
     * the list adds up to the number on that bar: a card is in when a
     * `card.moved` event into เสร็จสิ้น happened inside the window, regardless
     * of when the card itself was born. Reuses the exact matcher as the
     * dashboard's completed count (common/done-moves.ts).
     */
    const completedFrom = dayStart(filters.completedFrom);
    const completedTo = dayEnd(filters.completedTo);
    if (completedFrom || completedTo) {
      const clause = completedInRange(completedFrom, completedTo);
      qb.andWhere(clause.sql, clause.params);
    }

    /**
     * Stale-hide policy — `?hideStaleDone=1` cuts the rows an active
     * `issue.hide_from_board` rule covers out of the response (data, count
     * and search alike, since they all ride this builder). Each rule hides
     * "this status, sitting longer than N days" so the rules OR together
     * inside one NOT: a card stays visible unless SOME rule matches it.
     * Fail open both ways — no active rule → no clause at all; a card with
     * an unknown age (`status_changed_at IS NULL`, backfill gap) never hides.
     */
    if (filters.hideStaleDone) {
      const hideRules = await this.rulesEngine.hideStaleRules();
      if (hideRules.length > 0) {
        const params: Record<string, unknown> = {};
        const clauses = hideRules.map((rule, i) => {
          params[`hideStatus${i}`] = rule.statusId;
          params[`hideCutoff${i}`] = new Date(Date.now() - rule.days * 86_400_000);
          return (
            `(issue.status_id = :hideStatus${i} ` +
            `AND issue.status_changed_at IS NOT NULL ` +
            `AND issue.status_changed_at < :hideCutoff${i})`
          );
        });
        qb.andWhere(`NOT (${clauses.join(" OR ")})`, params);
      }
    }

    // sort — whitelisted above; join early so count/id/data clones all see it
    const sortKey = SORT_COLUMNS[filters.sortBy ?? ""] ?? "issue.createdAt";
    const sortDir: "ASC" | "DESC" = filters.sortOrder === "asc" ? "ASC" : "DESC";
    if (sortKey === "sortUser.name") {
      qb.leftJoin("issue.programmer", "sortUser");
    }
    if (sortKey === "priority.sortOrder") {
      qb.leftJoin("issue.priority", "priority");
    }

    return { qb, sortKey, sortDir };
  }

  private async finishFindAll(
    params: PaginationParams,
    qb: SelectQueryBuilder<Issue>,
    sortKey: string,
    sortDir: "ASC" | "DESC",
    withTimeline: boolean,
  ) {
    const total = await qb.clone().getCount();

    // Postgres requires every ORDER BY expression to appear in the SELECT
    // DISTINCT list — mirror the chosen sort column there (issue columns and
    // the optional `sortUser.name` join both land in the select list).
    let idQb = qb
      .clone()
      .distinct(true)
      .select("issue.id", "id")
      .addSelect("issue.createdAt", "createdAt");
    if (sortKey !== "issue.createdAt") {
      idQb = idQb.addSelect(sortKey, "sortValue");
    }
    const idRows = await idQb
      .orderBy(sortKey, sortDir, "NULLS LAST")
      .addOrderBy("issue.createdAt", "DESC")
      .addOrderBy("issue.id", "DESC")
      .offset((params.page - 1) * params.limit)
      .limit(params.limit)
      .getRawMany();
    const ids = idRows.map((row) => Number(row.id));

    const totalPages = Math.max(1, Math.ceil(total / params.limit));

    if (ids.length === 0) {
      return { data: [], total, page: params.page, limit: params.limit, totalPages };
    }

    let dataQb = this.issues
      .createQueryBuilder("issue")
      .leftJoinAndSelect("issue.status", "status")
      .leftJoinAndSelect("issue.priority", "priority")
      .leftJoinAndSelect("issue.category", "category")
      .leftJoinAndSelect("issue.app", "app")
      .leftJoinAndSelect("issue.label", "label")
      .leftJoinAndSelect("issue.labels", "labels")
      .leftJoinAndSelect("issue.programmer", "programmer")
      .leftJoinAndSelect("issue.customer", "customer")
      // the reporter's company for the detail popup's "บริษัท" cell (see toResponse)
      .leftJoinAndSelect("customer.company", "customerCompany")
      .leftJoinAndSelect("issue.attachments", "attachments")
      .loadRelationCountAndMap("issue.commentCount", "issue.comments")
      .where("issue.id IN (:...ids)", { ids });
    if (sortKey === "sortUser.name") {
      dataQb = dataQb.leftJoin("issue.programmer", "sortUser");
    }
    const issues = await dataQb
      .orderBy(sortKey, sortDir, "NULLS LAST")
      .addOrderBy("issue.createdAt", "DESC")
      .addOrderBy("issue.id", "DESC")
      .getMany();

    // one rules query for the whole page feeds `timerRuleApplies` and the
    // analysis/resolution gates on every row (the column order rides along)
    const gates = await this.rulesEngine.statusGates(issues.map((i) => i.statusId ?? null));
    const order = await this.fieldOrder(gates);
    // ธง maExpired สำหรับป๊อปอัพบนบอร์ด — ถามผ่าน AppsService.isPairExpired()
    // ตัวเดียวกับตาข่าย 400 ตอนตั้งประเภทงาน (สองฝั่งตรงกันเป๊ะ) · fail-open
    // ทุกกรณี: ไม่มีแอป / ไม่มีบริษัท / lookup พัง → false
    const maExpiredFlags = await Promise.all(
      issues.map((i) =>
        i.appId == null || i.customer?.companyId == null
          ? Promise.resolve(false)
          : this.apps.isPairExpired(i.appId, i.customer.companyId).catch(() => false),
      ),
    );
    /** วันเหลือของแต่ละคู่ (กรอบแดง 7 วันสุดท้ายบนการ์ด) — query เดียวต่อหน้า */
    const daysLeftByPair = await this.apps
      .daysLeftForPairs(
        issues.map((i) => ({ appId: i.appId, companyId: i.customer?.companyId ?? null })),
      )
      .catch(() => new Map<string, number>());
    /** คู่ที่ MA หมด + ป้ายที่กฎ active เลือกไว้ — เรียงตาม latch เดียวกับกระดิ่ง */
    const pairs = issues.map((i) => ({
      appId: i.appId,
      companyId: i.customer?.companyId ?? null,
    }));
    const [maDepletedPairs, maDepletedLabel, maExpiredLabel] = await Promise.all([
      this.apps.maDepletedPairs(pairs).catch(() => new Set<string>()),
      this.rulesEngine.maDepletedLabel().catch(() => null),
      this.rulesEngine.maExpiredLabel().catch(() => null),
    ]);
    const rows = await Promise.all(
      issues.map((i, idx) =>
        this.toResponse(
          i,
          gates,
          order,
          maExpiredFlags[idx],
          daysLeftByPair.get(`${i.appId}:${i.customer?.companyId}`),
          // วันหมดอายุชนะ — the hours chip is suppressed whenever this card's
          // contract is expired, even if the depletion latch is still set.
          // A finished card carries NO MA chips (the labels were deleted from
          // the DB on the move into เสร็จสิ้น).
          i.statusId !== DONE_STATUS_ID &&
          i.taskType !== "bug" &&
          !maExpiredFlags[idx] &&
          maDepletedPairs.has(`${i.appId}:${i.customer?.companyId}`)
            ? maDepletedLabel
            : null,
          i.statusId !== DONE_STATUS_ID && maExpiredFlags[idx] ? maExpiredLabel : null,
        ),
      ),
    );
    const data = withTimeline ? await this.attachWorkTimeline(rows) : rows;
    return {
      data,
      total,
      page: params.page,
      limit: params.limit,
      totalPages,
    };
  }

  /**
   * Folder tiles need one count per sibling at the current drill level
   * without downloading every card. Uses the SAME where-builder as `findAll`,
   * so a filter can never mean one thing in the tile and another in the page
   * it opens. `COUNT(DISTINCT issue.id)` keeps numbers exact when `search`
   * added the to-many `labels` join. NULL is the `-1` bucket; custom
   * categories are `x:<name>` so the web's `FolderPath` uses them verbatim.
   */
  async groupCounts(
    groupBy:
      | "app"
      | "category"
      | "priority"
      | "status"
      | "assignee"
      | "reporter"
      | "company",
    statuses: number[],
    user: AuthUser | null | undefined,
    search: string | undefined,
    filters: FindAllFilters,
  ): Promise<{ total: number; counts: Record<string, number> }> {
    const { qb } = await this.buildFindAllQuery(statuses, user, search, filters);
    /**
     * The company lives on the reporter (`issue.customer → users.company`),
     * not on the issue. Join it only for this grouping so every other count
     * keeps its existing, lean query.
     */
    if (groupBy === "company") {
      qb.leftJoin("issue.customer", "groupCustomer").leftJoin(
        "groupCustomer.company",
        "groupCompany",
      );
    }
    const total = await qb.clone().getCount();
    const column = {
      app: "issue.app_id",
      category: "issue.category_id",
      priority: "issue.priority_id",
      status: "issue.status_id",
      assignee: "issue.programmer_id",
      reporter: "issue.customer_id",
      company: "groupCompany.id",
    }[groupBy];

    const counts: Record<string, number> = {};
    if (groupBy === "category") {
      const rows = await qb
        .clone()
        .select("issue.category_id", "categoryId")
        .addSelect("issue.custom_category", "customCategory")
        .addSelect("COUNT(DISTINCT issue.id)::int", "count")
        .groupBy("issue.category_id")
        .addGroupBy("issue.custom_category")
        .getRawMany<{ categoryId: number | null; customCategory: string | null; count: number }>();
      for (const row of rows) {
        const key =
          row.categoryId != null
            ? String(row.categoryId)
            : row.customCategory != null
              ? `x:${row.customCategory}`
              : "-1";
        counts[key] = Number(row.count);
      }
    } else {
      const rows = await qb
        .clone()
        .select(column, "key")
        .addSelect("COUNT(DISTINCT issue.id)::int", "count")
        .groupBy(column)
        .getRawMany<{ key: number | null; count: number }>();
      for (const row of rows) {
        counts[row.key == null ? "-1" : String(row.key)] = Number(row.count);
      }
    }
    return { total, counts };
  }

  /**
   * Report-only enrichment (`?withTimeline=1`): per-issue work-session
   * aggregates — first start, last end, total seconds and every operator.
   * One grouped query for the whole page; the board never passes the flag.
   */
  private async attachWorkTimeline<T extends { id: number }>(
    rows: T[],
  ): Promise<Array<T & WorkTimeline>> {
    if (rows.length === 0) return rows as Array<T & WorkTimeline>;
    const raw: Array<{
      issueId: number;
      workStartedAt: Date | string | null;
      workEndedAt: Date | string | null;
      durationSeconds: string | number;
      operatorNames: string | null;
    }> = await this.issues.manager.query(
      `SELECT ws.issue_id AS "issueId",
              MIN(ws.started_at) AS "workStartedAt",
              MAX(ws.ended_at) AS "workEndedAt",
              COALESCE(SUM(ws.duration), 0) AS "durationSeconds",
              COALESCE(STRING_AGG(DISTINCT u.name, ', ' ORDER BY u.name), '') AS "operatorNames"
       FROM work_sessions ws
       LEFT JOIN users u ON u.id = ws.programmer_id
       WHERE ws.issue_id = ANY($1)
       GROUP BY ws.issue_id`,
      [rows.map((r) => r.id)],
    );

    const byIssue = new Map<number, WorkTimeline>();
    for (const r of raw) {
      byIssue.set(Number(r.issueId), {
        workStartedAt: r.workStartedAt
          ? new Date(r.workStartedAt).toISOString()
          : null,
        workEndedAt: r.workEndedAt ? new Date(r.workEndedAt).toISOString() : null,
        durationSeconds: Number(r.durationSeconds ?? 0),
        operatorNames: (r.operatorNames ?? "")
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean),
      });
    }

    for (const row of rows) {
      const t = byIssue.get(row.id);
      Object.assign(row, {
        workStartedAt: t?.workStartedAt ?? null,
        workEndedAt: t?.workEndedAt ?? null,
        durationSeconds: t?.durationSeconds ?? 0,
        operatorNames: t?.operatorNames ?? [],
      });
    }
    return rows as Array<T & WorkTimeline>;
  }

  /**
   * `GET /issues/:id` — **ขอบเขตเดียวกับ list** (ดู `issue-access.ts`):
   * ส่ง `user` เข้ามา = เช็ค `issue.all.view` / ผู้รับผิดชอบ-ผู้แจ้งก่อนคืน
   * (กัน IDOR — เดิมเส้นนี้โหลดด้วย id ล้วน)
   *
   * `user` **optional เพื่อเทสต์/ผู้เรียกภายในเท่านั้น** — เส้น HTTP ทุกเส้น
   * ต้องส่ง ( controller ส่งเสมอ) การไม่ส่ง = ข้ามการเช็ค = ไว้ใจ internal เท่านั้น
   */
  async findOne(id: number, user?: AuthUser) {
    const issue = await this.issues.findOne({
      where: { id },
      relations: ISSUE_DETAIL_RELATIONS,
    });
    if (!issue || issue.deletedAt) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    if (user) await assertIssueVisible(issue, this.permissions, user);
    // deep link `?issue=<id>` เปิดการ์ดผ่าน route นี้ จึงต้องส่งธง maExpired
    // ด้วย (เหมือน findAll) — fail-open ถ้า lookup พังหรือไม่มีคู่
    const maExpired =
      issue.appId == null || issue.customer?.companyId == null
        ? false
        : await this.apps
            .isPairExpired(issue.appId, issue.customer.companyId)
            .catch(() => false);
    const key = `${issue.appId}:${issue.customer?.companyId}`;
    const [maDepletedPairs, maDepletedLabel] = await Promise.all([
      this.apps
        .maDepletedPairs([{ appId: issue.appId, companyId: issue.customer?.companyId ?? null }])
        .catch(() => new Set<string>()),
      this.rulesEngine.maDepletedLabel().catch(() => null),
    ]);
    return this.toResponse(
      issue,
      undefined,
      undefined,
      maExpired,
      undefined,
      // วันหมดอายุชนะ — same precedence as the list response and the DB sync.
      // A finished card has no MA labels at all.
      issue.statusId !== DONE_STATUS_ID &&
      issue.taskType !== "bug" &&
      !maExpired &&
      maDepletedPairs.has(key)
        ? maDepletedLabel
        : null,
    );
  }

  /**
   * ประตูอ่านสำหรับเส้นที่อ้างงานด้วย id โดยไม่ผ่าน `findOne` —
   * ตอนนี้ใช้โดย `GET /issues/:id/activity` (timeline ไม่ผูกกับ deleted_at:
   * งานถูกยกเลิกไปแล้วยังดูประวัติได้ เหมือนเดิมทุกประการ)
   */
  async assertVisible(id: number, user: AuthUser): Promise<void> {
    await loadVisibleIssue(this.issues, this.permissions, id, user);
  }

  async create(
    data: {
      title: string;
      description: string;
      statusId: number;
      priorityId?: number;
      categoryId?: number;
      customCategory?: string;
      appId?: number;
      programmerId?: number;
      customerId?: number;
      labelId?: number;
    },
    actor?: ActorInfo | null,
    user?: AuthUser | null,
  ) {
    /**
     * **มอบหมายตอนสร้างต้องมี `issue.assign`** — เส้น `POST /issues` guard ด้วย
     * `issue.create` อย่างเดียว: บทบาท `customer` (มี `issue.create` แต่ไม่มี
     * `issue.assign`) จะส่ง `programmerId` มากำหนดผู้รับตั้งแต่สร้างได้ =
     * ข้ามกฎ "มอบหมายมือ" · `user` ไม่ส่งมา (caller ภายใน/เทสต์) = ไว้ใจ
     * ไม่เช็ค — แบบเดียวกับ `findOne`/`assertVisible`
     */
    if (data.programmerId != null && user) {
      const perms = await this.permissions.getUserPermissions(
        user.roleId,
        user.positionId,
      );
      if (!perms.includes("issue.assign")) {
        throw new ForbiddenException(
          "Assigning a card at creation requires the issue.assign permission",
        );
      }
    }

    const status = await this.issueStatuses.findOne({
      where: { id: data.statusId },
    });
    if (!status) {
      throw new NotFoundException(`Status ${data.statusId} not found`);
    }
    if (status.isActive === false) {
      throw new ConflictException(`Status ${data.statusId} is inactive`);
    }

    if (data.priorityId != null) {
      const priority = await this.issuePriorities.findOne({ where: { id: data.priorityId } });
      if (!priority) throw new NotFoundException(`Priority ${data.priorityId} not found`);
      if (priority.isActive === false) throw new ConflictException(`Priority ${data.priorityId} is inactive`);
    }
    if (data.categoryId != null) {
      const category = await this.categories.findOne({ where: { id: data.categoryId } });
      if (!category) throw new NotFoundException(`Category ${data.categoryId} not found`);
      if (category.isVisible === false) throw new ConflictException(`Category ${data.categoryId} is inactive`);
    }
    if (data.labelId != null) {
      const label = await this.labels.findOne({ where: { id: data.labelId } });
      if (!label) throw new NotFoundException(`Label ${data.labelId} not found`);
      if (label.isActive === false) throw new ConflictException(`Label ${data.labelId} is inactive`);
    }
    if (data.appId != null) await this.apps.assertActiveApp(data.appId);
    for (const userId of [data.programmerId, data.customerId]) {
      if (userId == null) continue;
      const user = await this.users.findOne({ where: { id: userId }, relations: ["company"] });
      if (!user) throw new NotFoundException(`User ${userId} not found`);
      if (!user.isActive) throw new ConflictException(`User ${userId} is inactive`);
      if (user.company?.isVisible === false) {
        throw new ConflictException(`Company ${user.company.id} is inactive`);
      }
    }

    const issueNumber = await this.generateIssueNumber();
    const resolvedCustomerId =
      actor?.actorRole === "customer"
        ? Number(actor.actorId)
        : (data.customerId ?? null);
    // Assignment stays manual for now: the admin picks the assignee on the board.
    // Category auto-assign (`categories.position` → resolveAutoAssign) is parked —
    // see AGENTS.md. The column still holds data, nothing reads it at runtime.
    const resolvedProgrammerId = data.programmerId ?? null;

    const issue = this.issues.create({
      title: data.title,
      description: data.description,
      statusId: status.id,
      // created straight into a status = the "sitting" clock starts now
      statusChangedAt: new Date(),
      // a brand-new sitting has no bell yet
      staleNotifiedAt: null,
      // created straight into the receiving status = already รับเรื่อง
      receivedAt: status.id === RECEIVED_STATUS_ID ? new Date() : null,
      priorityId: data.priorityId ?? null,
      categoryId: data.categoryId ?? null,
      customCategory: data.customCategory?.trim() || null,
      appId: data.appId ?? null,
      programmerId: resolvedProgrammerId,
      customerId: resolvedCustomerId,
      labelId: data.labelId ?? null,
      issueNumber,
      // a fresh card starts with the entry field locked: an
      // `issue.allow_time_entry` rule on `issue.created` may open it right away
      timeEntryUnlocked: false,
      timeEntryEverGranted: false,
    } as DeepPartial<Issue>);
    await this.issues.save(issue);
    // notify the assignee (auto-assign included) + every admin — best-effort,
    // never blocks create; an unassigned card still reaches the admins
    const createdCategory = data.categoryId
      ? await this.categories.findOne({ where: { id: data.categoryId } })
      : null;
    await this.notifications.notifyIssueEvent({
      issue: {
        id: issue.id,
        title: issue.title,
        programmerId: resolvedProgrammerId,
        customerId: resolvedCustomerId,
        category: createdCategory,
        // ความสำคัญของแจ้งเตือนยืมจากบัตร (notify() แปลงจากชื่อ priority เอง)
        priorityId: issue.priorityId ?? null,
      },
      action: "created",
      recipients: [resolvedProgrammerId],
      actor,
      alsoAdmins: true,
    });
    await this.logActivity({
      action: "card.created",
      entityId: issue.id,
      detail: JSON.stringify({ title: issue.title }),
      actor,
    });
    // automation rules run before the reload so their effect shows in the response
    await this.rulesEngine.evaluate("issue.created", {
      issueId: issue.id,
      toStatusId: status.id,
      priorityId: issue.priorityId ?? null,
      categoryId: issue.categoryId ?? null,
      reporterId: issue.customerId ?? null,
      actorId: actor?.actorId ?? null,
      actorRole: actor?.actorRole ?? null,
    });
    // A card born with a category never *changes* one, so rules like
    // "when category is error → assign" would never see it. Emit the
    // category_changed trigger with oldValue = null for that case; rules
    // whose category condition does not match simply do not run (the card
    // stays unassigned), exactly like on a real category change.
    if (issue.categoryId != null) {
      await this.rulesEngine.evaluate("issue.category_changed", {
        issueId: issue.id,
        toStatusId: status.id,
        newValue: issue.categoryId,
        oldValue: null,
        actorId: actor?.actorId ?? null,
        actorRole: actor?.actorRole ?? null,
      });
    }
    const created = await this.issues.findOne({
      where: { id: issue.id },
      relations: ISSUE_DETAIL_RELATIONS,
    });
    return this.toResponse(created!);
  }

  async update(
    id: number,
    data: {
      title?: string;
      description?: string;
      priorityId?: number | null;
      categoryId?: number | null;
      labelId?: number | null;
      labelIds?: number[];
      analysisCause?: string | null;
      resolution?: string | null;
      taskType?: TaskType | null;
    },
    actor?: ActorInfo | null,
  ) {
    const issue = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    // validate before any write — unknown values are a client bug, not data
    if (
      data.taskType !== undefined &&
      data.taskType !== null &&
      !TASK_TYPES.includes(data.taskType)
    ) {
      throw new BadRequestException(
        `taskType must be one of: ${TASK_TYPES.join(", ")} (or null to clear)`,
      );
    }
    const previous = {
      title: issue.title,
      description: issue.description,
      priorityId: issue.priorityId ?? null,
      categoryId: issue.categoryId ?? null,
      statusId: issue.statusId ?? null,
      analysisCause: issue.analysisCause ?? null,
      resolution: issue.resolution ?? null,
    };
    const changes: string[] = [];
    const updates: Partial<Issue> = {};

    // "แก้หัวข้อ/คำอธิบาย" เป็นสิทธิ์ของลูกค้าเจ้าของงานเท่านั้น — และเฉพาะ
    // สถานะที่กฎ `issue.customer_edit_status` อนุญาต (หรือคอลัมน์แรกถ้าไม่มี
    // กฎ) · พนักงานที่เปิดงานของลูกค้าแก้ 2 ฟิลด์นี้ไม่ได้ (ยังแก้其余 field ได้)
    if (
      (data.title !== undefined && data.title !== issue.title) ||
      (data.description !== undefined && data.description !== issue.description)
    ) {
      const isCustomer = actor?.actorRole === "customer";
      if (isCustomer) {
        if (issue.customerId !== actor?.actorId) {
          throw new ForbiddenException("Customer can only edit their own issues");
        }
        const editable = await this.customerEditableStatusIds();
        if (issue.statusId == null || !editable.includes(issue.statusId)) {
          throw new ForbiddenException("Customer can only edit issues in an allowed status");
        }
      } else if (issue.customerId != null) {
        // staff are never allowed to rewrite a customer's own title/description
        // (analysis / resolution / status / assign stay editable as before).
        // Look the reporter up so a staff-reported card is unaffected.
        const reporter = await this.users.findOne({
          where: { id: issue.customerId },
          relations: ["role"],
        });
        if (reporter?.role?.name === "customer") {
          throw new ForbiddenException("A customer's title and description are customer-editable only");
        }
      }
    }
    if (data.title !== undefined && data.title !== issue.title) {
      updates.title = data.title;
      changes.push("title");
    }
    if (data.description !== undefined && data.description !== issue.description) {
      updates.description = data.description;
      changes.push("description");
    }
    if (data.analysisCause !== undefined) {
      // empty string is stored as null so the card shows the blank state again
      const next = data.analysisCause?.trim() || null;
      if (next !== (issue.analysisCause ?? null)) {
        // only a status the active rule opens this field for may change it
        await this.assertFieldEditable(issue, "analysis");
        updates.analysisCause = next;
        changes.push("analysisCause");
      }
    }
    if (data.resolution !== undefined) {
      const next = data.resolution?.trim() || null;
      if (next !== (issue.resolution ?? null)) {
        await this.assertFieldEditable(issue, "resolution");
        updates.resolution = next;
        changes.push("resolution");
      }
    }

    if (data.priorityId !== undefined && data.priorityId !== issue.priorityId) {
      if (data.priorityId != null) {
        const priority = await this.issuePriorities.findOne({ where: { id: data.priorityId } });
        if (!priority) throw new NotFoundException(`Priority ${data.priorityId} not found`);
        if (priority.isActive === false) throw new ConflictException(`Priority ${data.priorityId} is inactive`);
      }
      updates.priorityId = data.priorityId;
      changes.push("priority");
    }
    if (data.categoryId !== undefined && data.categoryId !== issue.categoryId) {
      if (data.categoryId != null) {
        const category = await this.categories.findOne({ where: { id: data.categoryId } });
        if (!category) throw new NotFoundException(`Category ${data.categoryId} not found`);
        if (category.isVisible === false) throw new ConflictException(`Category ${data.categoryId} is inactive`);
      }
      updates.categoryId = data.categoryId;
      changes.push("category");
    }
    if (data.labelId !== undefined && data.labelId !== issue.labelId) {
      if (data.labelId != null) {
        const label = await this.labels.findOne({ where: { id: data.labelId } });
        if (!label) throw new NotFoundException(`Label ${data.labelId} not found`);
        if (label.isActive === false) throw new ConflictException(`Label ${data.labelId} is inactive`);
      }
      updates.labelId = data.labelId;
      changes.push("label");
    }
    if (data.labelIds !== undefined) {
      const currentLabelIds = (issue.labels ?? []).map((label) => label.id).sort((a, b) => a - b);
      const nextLabelIds = [...data.labelIds].sort((a, b) => a - b);
      const labelsUnchanged =
        currentLabelIds.length === nextLabelIds.length &&
        currentLabelIds.every((labelId, index) => labelId === nextLabelIds[index]);
      if (!labelsUnchanged) {
        const labels = data.labelIds.length
          ? await this.labels.find({ where: data.labelIds.map((labelId) => ({ id: labelId })) })
          : [];
        if (labels.length !== new Set(data.labelIds).size || labels.some((label) => label.isActive === false)) {
          throw new ConflictException("All selected labels must be active");
        }
        await this.issues.save({ id, labels } as Issue);
        changes.push("labels");
      }
    }

    if (data.taskType !== undefined) {
      const next = data.taskType ?? null;
      if (next !== (issue.taskType ?? null)) {
        // only while the card sits in a status the active rule names —
        // same answer as canEditTaskType (an empty value is NOT an exception)
        await this.assertTaskTypeEditable(issue);
        // "MA หมดอายุ → ทีมรับเป็น MA/Requirement ไม่ได้" — เช็ค**หลัง**field gate
        // (400 ทั้งคู่แต่คนละข้อความ แยกกันออก) และเช็คเฉพาะตอนค่าจะเปลี่ยน
        // เป็น ma/requirement จริง — บั๊ก / ล้างค่า / ค่าเดิมซ้ำ ผ่านเสมอ
        if (next === "ma" || next === "requirement") {
          await this.assertMaContractAlive(issue);
        }
        updates.taskType = next;
        changes.push("taskType");
      }
    }

    if (changes.length === 0) return this.toResponse(issue);

    if (Object.keys(updates).length > 0) {
      await this.issues.update(id, updates);
    }
    // notify the assignee that their issue was edited
    await this.notifications.notifyIssueEvent({
      issue,
      action: "edited",
      recipients: [issue.programmerId],
      actor,
    });
    await this.logActivity({
      action: "card.edited",
      entityId: issue.id,
      detail: JSON.stringify({ fields: changes }),
      actor,
    });
    // automation rules — one trigger per changed field, before the response reload
    const engineCtx = {
      issueId: id,
      actorId: actor?.actorId ?? null,
      actorRole: actor?.actorRole ?? null,
      toStatusId: issue.statusId ?? null,
    };
    if (changes.includes("priority")) {
      await this.rulesEngine.evaluate("issue.priority_changed", {
        ...engineCtx,
        newValue: updates.priorityId ?? null,
        oldValue: previous.priorityId,
      });
    }
    if (changes.includes("category")) {
      await this.rulesEngine.evaluate("issue.category_changed", {
        ...engineCtx,
        newValue: updates.categoryId ?? null,
        oldValue: previous.categoryId,
      });
    }
    if (changes.includes("taskType")) {
      // "ชั่วโมง MA หมด" ป้ายขึ้น/ลงตามประเภทงาน: เป็นบั๊ก = หาย,
      // ล้างค่า (NULL) = ขึ้นกลับ (ถ้าคู่ยังหมดอยู่)
      // Wait for label cleanup before returning the refreshed issue. The board
      // reloads immediately after this response and must not win a race with
      // the database relation update.
      await this.rulesEngine.syncMaDepletedLabel(id);
    }
    const fresh = await this.issues.findOne({
      where: { id: issue.id },
      relations: ISSUE_DETAIL_RELATIONS,
    });
    return this.toResponse(fresh!);
  }

  /**
   * The analysis/resolution values may only change while the card sits in a
   * status an *active* rule opens that field for — the same answer
   * `toResponse()` hands the board, so the pencil and the server can never
   * disagree. Asked only when a value would actually change (re-saving the
   * same text must never 400). An unreadable rule list fails open, the same
   * stance as the move lock guard: a lookup hiccup must never wedge a field.
   */
  private async assertFieldEditable(
    issue: Issue,
    field: "analysis" | "resolution",
  ): Promise<void> {
    let gates: StatusGates | null = null;
    try {
      gates = await this.rulesEngine.statusGates([issue.statusId]);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`field gate lookup failed for issue ${issue.id}: ${message}`);
    }
    if (!gates) return; // fail open — a broken lookup must not lock the field
    const open = field === "analysis" ? gates.analysis : gates.resolution;
    if (issue.statusId != null && open.has(issue.statusId)) return;
    throw new BadRequestException(`The ${field} field is not editable in this status`);
  }

  /**
   * The ประเภทงาน field may only change while the card sits in a status an
   * *active* `issue.require_task_type` rule names (รอรับเรื่อง in the seeded
   * rule) — the same answer `toResponse()` hands the popup as
   * `canEditTaskType`, so the dropdown and the server can never disagree.
   * NO escape hatch beyond that: an empty value is locked like a set one (a
   * card that drifted out of the gate untyped must be dragged back there),
   * and so is a card with no status. The single pass is having no rule active
   * at all (fail open — deleting/pausing the rule frees the field, the same
   * stance as the move guards). Asked only when a value would actually change
   * (re-saving the same value must never 400); an unreadable rule list fails
   * open too.
   */
  private async assertTaskTypeEditable(issue: Issue): Promise<void> {
    let gates: StatusGates | null = null;
    try {
      gates = await this.rulesEngine.statusGates([issue.statusId]);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`task-type field gate lookup failed for issue ${issue.id}: ${message}`);
    }
    if (!gates) return; // fail open — a broken lookup must not wedge the field
    if (gates.taskType.size === 0 && !gates.taskTypeGlobal) return; // no rule → no lock
    // A global rule (one that names no status) keeps the field editable
    // EVERYWHERE — otherwise an untyped card that cannot be dragged would be
    // impossible to fix: the user must be able to choose a type in place.
    if (gates.taskTypeGlobal) return;
    if (issue.statusId != null && gates.taskType.has(issue.statusId)) return;
    throw new BadRequestException("The task type field is not editable in this status");
  }

  /**
   * **ตาข่าย "MA หมดอายุ → รับงาน MA/Requirement ไม่ได้"** (ข้อสรุปจากพี่:
   * "ถ้า MA หมด ยังแจ้งได้อยู่ แต่ถ้าเป็น MA/Requirement เราจะตีกลับ") — โยน
   * **400 ก่อนเขียน**เมื่อทีมตั้ง `taskType` เป็น `ma` / `requirement` บนงานที่
   * สัญญาของ "แอป × บริษัทผู้แจ้ง" หมดอายุแล้ว · เรียก**เฉพาะตอนค่าจะเปลี่ยน**
   * เป็นสองประเภทนี้ (บั๊ก / ล้างเป็น null / ค่าเดิมซ้ำ → ไม่เช็ค)
   *
   * **Fail-open ทุกชั้น** — สงสัย = ปล่อยผ่าน:
   *
   * - ไม่มีผู้แจ้ง / ผู้แจ้งไม่มีบริษัท → ผ่าน (สตาฟฟ์สร้างงานเองก็เข้าข่ายนี้)
   * - ไม่มีแอป / คู่นี้ไม่มีแถวสัญญา → ผ่าน (ไม่ผูก ≠ หมดอายุ)
   * - ไม่กรอกวันหมดอายุ → ผ่าน · ดูเฉพาะ**ช่วงล่าสุด**ของคู่ (ช่วงเก่าหมดอายุ
   *   แต่เพิ่งต่ออายุ = ยังไม่หมด) — ทุกอย่างถามผ่าน `AppsService.isPairExpired()`
   *   ซึ่งเป็นที่เดียวกับที่คำนวณธง `maExpired` ฝั่งฟอร์ม (สองฝั่งตรงกันเป๊ะ)
   *
   * ⚠️ ไม่ใช่ cross-company guard เดิมที่เคยถอด (คนละเรื่อง — อันนั้นคือ "ห้าม
   * สร้างงานข้ามบริษัท" อันนี้คือ "ประเภทงาน vs อายุสัญญา") · การ์ดจะถูก
   * "ตีกลับ" อย่างเป็นทางการผ่านปุ่มในป๊อปอัพรายละเอียด (resolution + ย้ายไป
   * สถานะ "ยกเลิก" + เม้นต์) — 400 นี้คือไม่ยอมให้**จัดประเภท**ก่อนเท่านั้น
   *
   * หมายเหตุ relation: `update()` อ่านด้วย `ISSUE_DETAIL_RELATIONS` ซึ่งมี
   * `customer` (+ `customer.company`) อยู่แล้ว จึงอ่าน `companyId` จากตรงนั้นได้
   * ไม่ต้อง query ซ้ำ
   */
  private async assertMaContractAlive(issue: Issue): Promise<void> {
    const companyId = issue.customer?.companyId ?? null;
    if (issue.appId == null || companyId == null) return; // fail-open
    let expired = false;
    try {
      expired = await this.apps.isPairExpired(issue.appId, companyId);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`MA contract lookup failed for issue ${issue.id}: ${message}`);
      return; // fail open — a broken lookup must not block classification
    }
    if (expired) {
      throw new BadRequestException("MA หมดอายุ");
    }
  }

  async move(id: number, statusId: number, actor?: ActorInfo | null) {
    const issue = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    const targetStatus = await this.issueStatuses.findOne({ where: { id: statusId } });
    if (!targetStatus) {
      throw new NotFoundException(`Status ${statusId} not found`);
    }
    if (issue.statusId === statusId) return this.toResponse(issue);
    if (targetStatus.isActive === false) {
      throw new ConflictException(`Status ${statusId} is inactive`);
    }
    if (
      (issue.actualFixDuration == null || issue.actualFixDuration <= 0) &&
      (await this.rulesEngine.requiresActualTimeBeforeLeaving(issue.statusId, statusId))
    ) {
      throw new UnprocessableEntityException(
        "Enter actual time before moving this card out of its current status",
      );
    }

    // status locks: an active `issue.lock` rule naming the card's status
    // freezes it — checked before anything is written, like the step-only
    // guard, so a rejected drag leaves no notification or activity behind.
    // The board's unlock button (or an `issue.unlock` rule) releases the
    // card exactly once via `lock_exempted`, consumed by the move below.
    // 409 (not 400) so the board can tell this apart from the step-only guard.
    if (!(await this.isMoveAllowedByLock(issue))) {
      throw new ConflictException(
        "This card is locked in its status — unlock it before moving",
      );
    }

    // the "one column at a time" rule (an active issue.move_step_only rule;
    // pause it in the ระบบอัตโนมัติ tab of /master-data for free dragging) — checked before anything is
    // written, so a rejected drag leaves no notification or activity behind
    if (await this.rulesEngine.isStepOnlyMoveActive()) {
      await this.assertAdjacentMove(issue.statusId, statusId);
    }

    // "ประเภทงานก่อนลาก" — an active `issue.require_task_type` rule naming the
    // card's status freezes it while `task_type` is still NULL (the admin
    // fills the type at the detail popup, then the card can be dragged on).
    // Checked before anything is written, like the other two guards, so a
    // rejected drag leaves no notification or activity behind. 422 — neither
    // 400 (step-only) nor 409 (status lock) — so the board can tell this
    // refusal apart and print its own message. Fail open: no rule / paused /
    // unreadable rules → the set is empty → dragging stays free.
    const [taskTypeGates, taskTypeRequiredAll] = await Promise.all([
      this.rulesEngine.taskTypeGateStatuses(),
      this.rulesEngine.taskTypeRequiredAll(),
    ]);
    const taskTypeGated =
      (taskTypeRequiredAll && issue.statusId != null) ||
      (issue.statusId != null && taskTypeGates.has(issue.statusId));
    if (taskTypeGated && !issue.taskType) {
      throw new UnprocessableEntityException(
        "Choose a task type for this card before moving it out of this status",
      );
    }

    const sourceStatus = issue.statusId
      ? await this.issueStatuses.findOne({ where: { id: issue.statusId } })
      : null;
    // moving re-locks the "actual fix time" field: an
    // `issue.allow_time_entry` rule below may grant it again for the target
    // status, everything else stays read-only (or hidden if never granted).
    // A one-shot unlock is consumed here: re-entering a locked status later
    // locks the card again.
    // วันที่เริ่มรับเรื่อง: first landing in the receiving status stamps it once
    const stampReceivedAt =
      targetStatus.id === RECEIVED_STATUS_ID && !issue.receivedAt ? new Date() : undefined;
    await this.issues.update(id, {
      statusId,
      // entering a status restarts the "sitting" clock (move() returns early
      // above when the status did not actually change, so a no-op drag never
      // touches it)
      statusChangedAt: new Date(),
      // new sitting → the daily sweep may ring the bell for it again
      staleNotifiedAt: null,
      timeEntryUnlocked: false,
      lockExempted: false,
      ...(stampReceivedAt ? { receivedAt: stampReceivedAt } : {}),
    });

    // the recipient policy lives in NotificationsService (milestone columns
    // get their own type; routine drags only reach the two people on the card)
    await this.notifications.notifyStatusChange({
      issue,
      statusId,
      statusName: targetStatus.name,
      actor,
    });

    await this.logActivity({
      action: "card.moved",
      entityId: issue.id,
      detail: JSON.stringify({
        from: sourceStatus?.name ?? null,
        to: targetStatus.name,
        // the stable id rides along so the dashboard's "completed" series can
        // count entries into เสร็จส้ิน by id — names change, ids do not (the
        // name stays too: the activity feed reads it and old rows have no id)
        toStatusId: targetStatus.id,
      }),
      actor,
    });

    await this.rulesEngine.evaluate("issue.moved", {
      issueId: id,
      toStatusId: statusId,
      fromStatusId: issue.statusId ?? null,
      actorId: actor?.actorId ?? null,
      actorRole: actor?.actorRole ?? null,
    });

    // **นับที่เสร็จสิ้น** — ชั่วโมง MA ถูกหักตอนปิดงาน (ดู `MaUsageService.
    // deductionRows()`) ดังนั้นกระดิ่ง "MA หมด" ต้องเช็คตอนนี้ด้วย ไม่งั้นงานที่
    // กรอกเวลาไว้ตั้งแต่ยังอยู่รีวิวจะไม่มีวันทำให้แอดมินรู้ · fire-and-forget
    // เหมือนตอนกรอกเวลา (service ไม่เคย throw) และ DB ถูก update ไปแล้วด้านบน
    if (statusId === DONE_STATUS_ID) {
      void this.maUsage.checkAndNotify(issue);
    }

    // เสร็จสิ้น = ลบป้าย MA ออกจาก DB จริง (ไม่ใช่แค่ซ่อนบนบอร์ด): การลากมือ
    // ต้องตรงกับกฎ `issue.move_status` · ออกจากคอลัมน์นี้ป้ายจะติดกลับตามเงื่อนไข
    void this.rulesEngine.syncMaLabelsOnStatus(id, statusId);

    const updated = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    return this.toResponse(updated ?? issue);
  }

  /** Board drag policy — what the drop preview and the card menu key off. */
  async movePolicy() {
    return {
      stepOnly: await this.rulesEngine.isStepOnlyMoveActive(),
      // the unlock button on a locked card only exists while a rule offers it
      unlockAvailable: await this.rulesEngine.isUnlockRuleActive(),
      // statuses where an active `issue.require_task_type` rule demands a
      // ประเภทงาน before the card may leave — the board refuses the drop
      // preview for an untyped card sitting in one of them ([] = no rule)
      requireTaskTypeStatusIds: [...(await this.rulesEngine.taskTypeGateStatuses())],
      // true when an active rule names no status = every column is gated
      taskTypeRequiredAll: await this.rulesEngine.taskTypeRequiredAll(),
      actualTimeRequiredStatusIds: await this.rulesEngine.actualTimeRequiredStatusIds(),
      actualTimeRequiredAll: await this.rulesEngine.actualTimeRequiredAll(),
      // statuses where a customer may permanently delete their own card (the
      // active delete-switch rule, or the entry column when none is active) —
      // the board hides "ลบ" everywhere else; the server's 403 is the backstop
      customerDeleteStatusIds: await this.customerDeletableStatusIds(),
      // statuses where a customer may edit the title / description of their
      // own card (the active edit-switch rule, or the entry column when none
      // is active) — the board hides those two pencils everywhere else
      customerEditStatusIds: await this.customerEditableStatusIds(),
      // active stale rules ({statusId, days}) — the board/folder draw the red
      // border from these + each card's statusChangedAt; [] = fail open
      staleRules: await this.rulesEngine.staleRules(),
      // the hide policy ({statusId, days}) — the folder filters its cards
      // client-side off these (the board asks the API instead with
      // `hideStaleDone=1`); [] = nothing hides
      hideStaleRules: await this.rulesEngine.hideStaleRules(),
    };
  }

  /**
   * The step-only rule allows a move only to the status directly before or
   * after the card's own, in board order (`position`, the order the columns
   * render in). Cards that cannot be placed on that ladder — no status yet
   * (first placement) or a status that no longer exists — always pass, as does
   * an unreadable status list: the guard must never wedge the board shut.
   */
  private async assertAdjacentMove(fromStatusId: number | null, toStatusId: number) {
    if (fromStatusId == null) return;
    const ordered = await this.issueStatuses.find({
      select: { id: true },
      order: { position: "ASC", id: "ASC" },
    });
    const from = ordered.findIndex((s) => s.id === fromStatusId);
    const to = ordered.findIndex((s) => s.id === toStatusId);
    if (from === -1 || to === -1) return;
    if (Math.abs(from - to) === 1) return;
    throw new BadRequestException(
      "Cards can only move one column at a time while the step-by-step move rule is active",
    );
  }

  /**
   * May this card leave its status? Two lock sources — a per-card flag the
   * engine's `issue.lock` action writes when the rule names no status, and
   * the statuses an *active* `issue.lock` rule covers right now (asked at
   * move time, so cards already sitting in the status lock too, and pausing
   * the rule frees them at once). `lock_exempted` (the board's unlock button
   * or an `issue.unlock` rule) releases the card for exactly one move. An
   * unreadable status list fails open — the lock must never wedge a card
   * in place with no way out.
   */
  private async isMoveAllowedByLock(issue: Issue): Promise<boolean> {
    if (issue.lockExempted) return true;
    if (issue.isLocked) return false;
    if (issue.statusId == null) return true;
    try {
      const gates = await this.rulesEngine.statusGates([issue.statusId]);
      return !gates.locked.has(issue.statusId);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`status lock lookup failed for issue ${issue.id}: ${message}`);
      return true;
    }
  }

  /**
   * Is this card frozen by an active `issue.lock` rule that names its status?
   * Unlike `isMoveAllowedByLock` (which fails open so a hiccup never traps a
   * card mid-drag), this fails **closed**: a broken lookup must never hand out
   * a release from a sealed status.
   */
  private async isStatusLocked(statusId: number | null): Promise<boolean> {
    if (statusId == null) return false;
    try {
      const gates = await this.rulesEngine.statusGates([statusId]);
      return gates.locked.has(statusId);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      this.logger.error(`status lock lookup failed for unlock: ${message}`);
      return true;
    }
  }

  /**
   * One-shot release from a *per-card* lock (`issues.is_locked`, written by a
   * condition-less `issue.lock` rule): clears the flag and grants
   * `lock_exempted`, which the next successful move consumes.
   *
   * A card frozen by a **status** lock has no release — the senior's ruling is
   * that a locked column is sealed, so a programmer cannot drag a finished
   * card back to re-enter MA hours and drift the deducted amount. Pausing the
   * lock rule (ระบบอัตโนมัติ tab) is the only way out. The endpoint used to
   * also bypass status locks; it is now refused even for callers who hold
   * `issue.all.update`, which is exactly why the board hides the button when
   * no unlock rule is active.
   */
  async unlock(id: number, actor?: ActorInfo | null) {
    const issue = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    // a per-card flag must stay releasable — it outlives pausing its rule and
    // would otherwise leave the card stuck forever. A status gate must not.
    if (!issue.isLocked && (await this.isStatusLocked(issue.statusId))) {
      throw new ForbiddenException(
        "This card is locked by a status rule — pause the lock rule to release it",
      );
    }
    await this.issues.update(id, { isLocked: false, lockExempted: true });
    await this.logActivity({
      action: "card.unlocked",
      entityId: issue.id,
      detail: JSON.stringify({ status: issue.status?.name ?? null }),
      actor,
    });
    const fresh = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    return this.toResponse(fresh ?? issue);
  }

  async setActualFixDuration(id: number, duration: number) {
    const issue = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    if (!Number.isFinite(duration) || duration < 0) {
      throw new BadRequestException("actualFixDuration must be a positive number of seconds");
    }
    issue.actualFixDuration = Math.round(duration);
    // **ผู้เดียวที่เขียน `actual_fix_at`** (migration 1822) — เวลาที่ชั่วโมงถูกกรอก
    // ใช้ผูกงานเข้ารอบสัญญาใน `ma-attribution.ts` · ค่า 0 = ไม่มีชั่วโมงให้หัก
    // จึงล้าง stamp เพื่อไม่ให้เป็น "ชั่วโมงของรอบไหนก็ไม่รู้" ที่มีค่า 0
    issue.actualFixAt = issue.actualFixDuration > 0 ? new Date() : null;
    await this.issues.save(issue);
    // **fire-and-forget**: ชั่วโมงที่กรอกอาจทำให้ MA ของคู่หมด — แจ้งลูกค้า +
    // แอดมิน (ครั้งเดียวต่อรอบ, ดู `MaUsageService`) โดยไม่รอให้ request นี้
    // ช้าเพราะ SMTP/การแจ้งเตือน · ตัว service ไม่เคย throw อยู่แล้ว
    // (งานที่ยังไม่เสร็จจะยังไม่ถูกหัก → เช็คอีกทีตอน `move()` เข้าเสร็จสิ้น)
    void this.maUsage.checkAndNotify(issue);
    return this.toResponse(issue);
  }

  private async recalculateTrackedDuration(id: number) {
    const sessions = await this.workSessions.getByIssue(id);
    const total = sessions.reduce((sum, s) => sum + (s.duration ?? 0), 0);
    await this.issues.update(id, { trackedDuration: total });
  }

  async assign(id: number, programmerId: number | null, actor?: ActorInfo | null) {
    // category relation so the notification carries the same context as other events
    const issue = await this.issues.findOne({ where: { id }, relations: ["category"] });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }
    if (programmerId !== null) {
      const user = await this.users.findOne({ where: { id: programmerId } });
      if (!user) {
        throw new NotFoundException(`User ${programmerId} not found`);
      }
    }
    const oldAssignee = issue.programmerId;
    await this.issues.update(id, { programmerId });
    // same shared policy as the engine: "assigned" → new assignee + reporter,
    // clearing the field → "unassigned" → the person who lost it + admins
    await this.notifications.notifyAssignmentChange({
      issue,
      assigneeId: programmerId,
      previousAssigneeId: oldAssignee,
      actor,
    });
    await this.logActivity({
      action: "card.assigned",
      entityId: id,
      detail: JSON.stringify({
        from: oldAssignee,
        to: programmerId,
      }),
      actor,
    });
    // the trigger works on positions, so resolve the assignee's position first
    const assignee = programmerId ? await this.users.findOne({ where: { id: programmerId } }) : null;
    await this.rulesEngine.evaluate("issue.assigned", {
      issueId: id,
      assigneePositionId: assignee?.positionId ?? null,
      newValue: programmerId ?? null,
      oldValue: oldAssignee ?? null,
      actorId: actor?.actorId ?? null,
      actorRole: actor?.actorRole ?? null,
    });
    const updated = await this.issues.findOne({ where: { id }, relations: ISSUE_DETAIL_RELATIONS });
    return this.toResponse(updated!);
  }











  /**
   * The board's entry column: the status with the lowest `position`, i.e. the
   * first column the API serves. The FALLBACK for the customer delete switch
   * (no active `issue.customer_delete_status` rule) — never keyed off a name.
   */
  private async firstColumnStatusId(): Promise<number | null> {
    const [first] = await this.issueStatuses.find({
      order: { position: "ASC", id: "ASC" },
      take: 1,
    });
    return first?.id ?? null;
  }

  /**
   * Where a customer may delete, resolved once per request: the statuses named
   * by active `issue.customer_delete_status` rules, or — when none is active or
   * the lookup breaks — the entry column (the old behaviour, fail-safe). Shared
   * with `movePolicy()` so the board's delete button and this guard agree.
   */
  private async customerDeletableStatusIds(): Promise<number[]> {
    const configured = await this.rulesEngine.customerDeleteStatuses().catch(() => []);
    if (configured.length > 0) return configured;
    const first = await this.firstColumnStatusId();
    return first != null ? [first] : [];
  }

  /**
   * Where a customer may edit, resolved once per request: the statuses named
   * by active `issue.customer_edit_status` rules, or the entry column when
   * none is active or the lookup breaks. Shared with `movePolicy()` so the
   * board's two pencils and this guard agree, independent of the delete gate.
   */
  private async customerEditableStatusIds(): Promise<number[]> {
    const configured = await this.rulesEngine.customerEditStatuses().catch(() => []);
    if (configured.length > 0) return configured;
    const first = await this.firstColumnStatusId();
    return first != null ? [first] : [];
  }

  /**
   * Hard-delete a row. Attachment FILES have to go before the cascade drops
   * their rows; `work_sessions` has no ON DELETE CASCADE in this DB, and
   * `activity_logs` has no FK at all, so both are cleaned explicitly. Shared by
   * the customer's "ลบ" and the recycle bin's "ลบถาวร" — neither writes a bell
   * or activity row, since every one would point at a removed card.
   */
  private async hardDeleteIssue(id: number): Promise<void> {
    await this.attachments.removeAllForIssue(id);
    await this.issues.manager.transaction(async (manager) => {
      await manager.getRepository(WorkSession).delete({ issueId: id });
      await manager.getRepository(ActivityLog).delete({
        entityId: id,
        action: In([
          "card.created",
          "card.edited",
          "card.moved",
          "card.unlocked",
          "card.assigned",
          "card.deleted",
          "card.restored",
          "comment.created",
        ]),
      });
      await manager.getRepository(Issue).delete({ id });
    });
  }

  async remove(id: number, actor?: ActorInfo | null) {
    const issue = await this.issues.findOne({
      where: { id },
      relations: ["status", "category"],
    });
    if (!issue) {
      throw new NotFoundException(`Issue ${id} not found`);
    }

    const isCustomer = actor?.actorRole === "customer";
    if (isCustomer) {
      // A customer's "ลบ" is permanent — own card only, and only in the
      // status the rule (or the entry-column fallback) allows.
      if (issue.customerId !== actor?.actorId) {
        throw new ForbiddenException("Customer can only delete their own issues");
      }
      const deletable = await this.customerDeletableStatusIds();
      if (issue.statusId == null || !deletable.includes(issue.statusId)) {
        throw new ForbiddenException(
          "Customer can only delete issues in an allowed status",
        );
      }
    }

    if (isCustomer) {
      await this.hardDeleteIssue(id);
      return { deleted: true, permanent: true };
    }

    // staff keep the recycle bin — the old soft delete, unchanged
    await this.workSessions.stop(id);
    issue.deletedAt = new Date();
    issue.deletedBy = actor?.actorId ?? null;
    await this.issues.save(issue);
    await this.notifications.notifyIssueEvent({
      issue,
      action: "deleted",
      recipients: [issue.programmerId, issue.customerId],
      actor,
    });
    await this.logActivity({
      action: "card.deleted",
      entityId: issue.id,
      detail: JSON.stringify({ title: issue.title }),
      actor,
    });
    return { deleted: true };
  }

  async restore(id: number, actor?: ActorInfo | null) {
    const issue = await this.issues.findOne({
      where: { id },
      withDeleted: true,
      relations: ISSUE_DETAIL_RELATIONS,
    });
    if (!issue || !issue.deletedAt) {
      throw new NotFoundException(`Issue ${id} not found in trash`);
    }
    issue.deletedAt = null;
    issue.deletedBy = null;
    await this.issues.save(issue);
    // notify assignee + reporter that the issue is back
    await this.notifications.notifyIssueEvent({
      issue,
      action: "restored",
      recipients: [issue.programmerId, issue.customerId],
      actor,
    });
    await this.logActivity({
      action: "card.restored",
      entityId: issue.id,
      detail: JSON.stringify({ title: issue.title }),
      actor,
    });
    return this.toResponse(issue);
  }

  /**
   * Recycle bin "ลบถาวร" — removes a trashed card from the database for good.
   * Only rows actually in the trash may go (a live card must use `remove()`),
   * and the per-row scope is the SAME as `GET /issues/trash` / `assertIssueVisible`
   * so the button cannot be used to guess another user's issue id (404).
   * Cleanup is shared with the customer's permanent delete — no notification
   * or activity row, since every one would point at a removed card.
   */
  async permanentDelete(id: number, user?: AuthUser | null) {
    const issue = await this.issues.findOne({
      where: { id },
      withDeleted: true,
    });
    if (!issue || !issue.deletedAt) {
      throw new NotFoundException(`Issue ${id} not found in trash`);
    }
    await assertIssueVisible(issue, this.permissions, user);
    await this.hardDeleteIssue(id);
    return { deleted: true, permanent: true };
  }

  /**
   * รายการยกเลิก (ถังขยะ) — **กรอบเดียวกับ list**: ไม่มี `issue.all.view`
   * = เห็นเฉพาะงานตัวเอง ไม่งั้น list กับ detail จะขัดกัน (รายการโชว์ทุกใบ
   * แต่เปิดดูไม่ได้) และการมีอยู่/หัวข้องานคนอื่นก็รั่วทางนี้ด้วย
   *
   * ตอนนี้แบ่งหน้า + ค้นหาฝั่งเซิร์ฟเวอร์เหมือน `findAll()` (กล่อง "ยกเลิก"
   * ใช้แถบ `Pagination` ตัวเดียวกับมุมมองตาราง) — shape `{data,total,page,
   * limit,totalPages}` เหมือน `/issues` ทุกประการ, ค้นหาครอบทั้งถังไม่ใช่
   * เฉพาะหน้าที่โหลดอยู่ และ `toResponse()` เรียกแค่แถวในหน้านั้น
   */
  async findAllDeleted(
    user: AuthUser | undefined,
    params: PaginationParams,
    search?: string,
  ) {
    const qb = this.issues
      .createQueryBuilder("issue")
      .where("issue.deleted_at IS NOT NULL")
      // relations + order = byte-for-byte the old `find()` version (see below)
      .leftJoinAndSelect("issue.priority", "priority")
      .leftJoinAndSelect("issue.category", "category")
      .leftJoinAndSelect("issue.label", "label")
      .leftJoinAndSelect("issue.labels", "labels")
      .leftJoinAndSelect("issue.programmer", "programmer")
      .leftJoinAndSelect("issue.customer", "customer")
      .leftJoinAndSelect("customer.company", "customerCompany")
      .leftJoinAndSelect("issue.deletedByUser", "deletedByUser")
      // id = tie-break decides the page boundary when two cards are trashed
      // at the same instant — without it a reload could shuffle them
      .orderBy("issue.deletedAt", "DESC")
      .addOrderBy("issue.id", "DESC");
    const canViewAll = await canViewAllIssues(this.permissions, user);
    if (user && !canViewAll) {
      qb.andWhere(
        "(issue.programmer_id = :uid OR issue.customer_id = :uid)",
        { uid: Number(user.id) },
      );
    }
    // same helper as the board's list — the trash adds only who/when it was
    // cancelled; `labels`/`label` are already selected above (no duplicate alias)
    this.applyIssueSearch(qb, search, { labelAliasesJoined: true, trashFields: true });
    const total = await qb.clone().getCount();
    // same shape/defaults as `finishFindAll` (`totalPages` >= 1 so the
    // Pagination component never divides by zero)
    const totalPages = Math.max(1, Math.ceil(total / params.limit));
    const start = (params.page - 1) * params.limit;
    if (start >= total) {
      return { data: [], total, page: params.page, limit: params.limit, totalPages };
    }
    const issues = await qb.offset(start).limit(params.limit).getMany();
    // one rules query for the whole trash page (see `toResponse`)
    const gates = await this.rulesEngine.statusGates(issues.map((i) => i.statusId ?? null));
    const order = await this.fieldOrder(gates);
    const data = await Promise.all(
      issues.map(async (i) => ({
        ...(await this.toResponse(i, gates, order)),
        deletedAt: i.deletedAt,
        deletedBy: i.deletedBy,
        deletedByName: i.deletedByUser?.name ?? null,
      })),
    );
    return { data, total, page: params.page, limit: params.limit, totalPages };
  }

  private async generateIssueNumber(): Promise<string> {
    const now = new Date();
    const dd = String(now.getDate()).padStart(2, "0");
    const mm = String(now.getMonth() + 1).padStart(2, "0");
    const yy = String(now.getFullYear()).slice(-2);
    const datePrefix = `${dd}${mm}${yy}`;

    const latest = await this.issues
      .createQueryBuilder("issue")
      .where("issue.issue_number LIKE :prefix", { prefix: `${datePrefix}-%` })
      .orderBy("issue.id", "DESC")
      .getOne();

    let seq = 1;
    if (latest?.issueNumber) {
      const parts = latest.issueNumber.split("-");
      const lastSeq = parseInt(parts[1], 10);
      if (!isNaN(lastSeq)) {
        seq = lastSeq + 1;
      }
    }

    return `${datePrefix}-${String(seq).padStart(3, "0")}`;
  }

  private async logActivity(data: {
    action: string;
    entityId: number;
    detail: string;
    actor?: ActorInfo | null;
  }) {
    await this.activityLogs.save(
      this.activityLogs.create({
        action: data.action,
        entityId: data.entityId,
        detail: data.detail,
        // only the id is stored — name/role come off `users` at read time
        actorId: data.actor?.actorId ?? null,
      }),
    );
  }

  /**
   * Board order (column index per status id) behind the analysis/resolution
   * "visible here or in a later column" check. No active rule opening either
   * field means nothing to order — the common case skips the query entirely.
   */
  private async fieldOrder(gates: StatusGates): Promise<Map<number, number>> {
    if (gates.analysis.size === 0 && gates.resolution.size === 0) return new Map();
    const statuses = await this.issueStatuses.find({
      select: { id: true, position: true },
      order: { position: "ASC", id: "ASC" },
    });
    return new Map(statuses.map((s, index) => [s.id, index]));
  }

  /**
   * API shape of one card. `timerRuleApplies`, `isAnalysisOpen` and
   * `isResolutionOpen` ask the engine which statuses an *active* rule covers
   * (`statusGates`), so a rule created after the card already sat in that
   * status still opens its field — no event has to fire for the card.
   *
   * The analysis/resolution pair splits into two answers, both read from the
   * rules + board order (nothing hardcodes which status):
   * - **visible** — the card sits in an opening status *or a later column*,
   *   or a value is already recorded (a filled field never vanishes, even
   *   upstream of the rule or after the rule is paused);
   * - **editable** (`canEditAnalysis` / `canEditResolution`) — the card sits
   *   in exactly an opening status; `update()` enforces the same answer.
   *
   * Bulk paths pass precomputed gates/order so a 100-card page costs one
   * rules query instead of 100.
   */
  private async toResponse(
    issue: Issue,
    precomputed?: StatusGates,
    order?: Map<number, number>,
    /**
     * ธง "สัญญา MA ของคู่ (แอป × บริษัทผู้แจ้ง) หมดอายุแล้วหรือยัง" — คำนวณ
     * ที่ `findAll()` / `findOne()` แล้วส่งเข้ามา (ไม่คำนวณใน `toResponse()`
     * เพราะทุก write ก็เรียกมัน → จะยิง query ซ้ำตอนเซฟ) · ไม่ส่ง = ไม่เปิดเผย
     * ธงนี้ใน payload (fail-open: popup ถือว่าไม่หมดอายุ)
     */
    maExpired?: boolean,
    /**
     * วันเหลือก่อนหมดอายุของคู่แอป × บริษัทผู้แจ้ง — คำนวณที่ `findAll()` แล้วส่งมา
     * (ไม่คำนวณใน `toResponse()` เพราะทุก write ก็เรียกมัน) · ไม่ส่ง = ไม่เปิดเผย
     * ธงนี้ (fail-open: บอร์ดถือว่าไม่ใกล้หมดอายุ = ไม่มีกรอบแดง)
     */
    contractDaysLeft?: number | null,
    /**
     * ป้ายที่กฎ `ma.depleted → issue.add_label` เลือกไว้ใน master-data — ส่ง
     * เฉพาะตอนคู่ของการ์ดกำลังหมด (latch) และกฎ active อยู่ · `undefined` =
     * เส้นที่ไม่คำนวณ (write) → ไม่เปิดเผยฟิลด์; `null` = คำนวณแล้วไม่มีป้าย
     */
    maDepletedLabel?: MaDepletedLabel | null,
    /**
     * ป้ายที่กฎ `ma.expired → issue.add_label` เลือกไว้ — ส่งเฉพาะตอนคู่ของ
     * การ์ดหมดอายุ (`daysLeft <= 0`) และกฎ active อยู่ (แยกจากชั่วโมง MA หมด)
     */
    maExpiredLabel?: MaExpiredLabel | null,
  ) {
    const statusId = issue.statusId ?? null;
    // a card with no status can never be covered (and costs no rules query)
    const gates = precomputed ?? (await this.rulesEngine.statusGates([statusId]));
    const covered = (set: Set<number>): boolean => statusId != null && set.has(statusId);
    const boardOrder =
      order ?? (statusId != null ? await this.fieldOrder(gates) : new Map<number, number>());
    /** Is some status the rule opens the field for at or before this column? */
    const atOrAfter = (set: Set<number>): boolean => {
      if (statusId == null || set.size === 0) return false;
      const current = boardOrder.get(statusId);
      if (current === undefined) return false;
      for (const gateId of set) {
        const gateIndex = boardOrder.get(gateId);
        if (gateIndex !== undefined && gateIndex <= current) return true;
      }
      return false;
    };
    return {
      id: issue.id,
      issueNumber: issue.issueNumber,
      title: issue.title,
      description: issue.description,
      analysisCause: issue.analysisCause ?? null,
      resolution: issue.resolution ?? null,
      // visible from the opening column onward (board order) or wherever a
      // value already sits; editable only inside exactly an opening status.
      // The legacy `is_*_open` per-card flags no longer drive the display.
      isAnalysisOpen: Boolean(issue.analysisCause) || atOrAfter(gates.analysis),
      canEditAnalysis: covered(gates.analysis),
      isResolutionOpen: Boolean(issue.resolution) || atOrAfter(gates.resolution),
      canEditResolution: covered(gates.resolution),
      // the ประเภทงาน lock: editable ONLY inside a status the active rule
      // names (waiting-to-be-triaged), or everywhere while no rule is active
      // (fail open — deleting/pausing the rule frees the field again).
      // No other escape: an empty value outside the gate is locked too (the
      // card has to go back to the gated status to be typed), and so is a
      // card with no status (`covered()` is false for a null statusId, so it
      // can never be typed while the rule stands) — `update()` enforces this
      // same answer before writing.
      // editable in the statuses a status-specific rule names, everywhere
      // while a global rule is on, or when no rule is active at all
      canEditTaskType:
        gates.taskTypeGlobal || gates.taskType.size === 0 || covered(gates.taskType),
      // locked = per-card flag or an active `issue.lock` rule covering the
      // status; a one-shot unlock releases it (the move consumes the flag)
      isLocked:
        ((issue.isLocked ?? false) || covered(gates.locked)) && !(issue.lockExempted ?? false),
      statusId: issue.statusId,
      statusName: issue.status?.name ?? null,
      priorityId: issue.priorityId,
      priorityName: issue.priority?.name ?? null,
      categoryId: issue.categoryId,
      categoryName: issue.category?.name ?? null,
      customCategory: issue.customCategory,
      appId: issue.appId,
      appName: issue.app?.name ?? null,
      // มาจาก AppsService.isPairExpired() ตัวเดียวกับตาข่าย 400 ใน update()
      // — ป๊อปอัพใช้ย่อข้อความ/ขีดปุ่มบันทึกโดยไม่ต้องรอ error ก่อน
      ...(maExpired === undefined ? {} : { maExpired }),
      ...(contractDaysLeft === undefined ? {} : { contractDaysLeft }),
      ...(maDepletedLabel === undefined ? {} : { maDepletedLabel }),
      ...(maExpiredLabel === undefined ? {} : { maExpiredLabel }),
      labelId: issue.labelId,
      labelIds: (issue.labels ?? []).map((l) => l.id).sort((a, b) => a - b),
      labelName: issue.labels?.[0]?.name ?? issue.label?.name ?? null,
      labelColor: issue.labels?.[0]?.color ?? issue.label?.color ?? null,
      labels: (issue.labels ?? []).map((l) => ({ id: l.id, name: l.name, color: l.color })),
      programmerId: issue.programmerId,
      programmerName: issue.programmer?.name ?? null,
      customerId: issue.customerId,
      customerName: issue.customer?.name ?? null,
      // the reporter's company (`users.company_id` → `companies`) — read-only
      // "บริษัท" cell in the detail popup; null = no reporter / no company
      customerCompanyId: issue.customer?.companyId ?? null,
      customerCompanyName: issue.customer?.company?.name ?? null,
      commentCount:
        (issue as Issue & { commentCount?: number }).commentCount ??
        issue.comments?.length ??
        0,
      attachmentCount: issue.attachments?.length ?? 0,
      trackedDuration: issue.trackedDuration,
      actualFixDuration: issue.actualFixDuration,
      taskType: issue.taskType ?? null,
      timeEntryUnlocked: issue.timeEntryUnlocked ?? false,
      timeEntryEverGranted: issue.timeEntryEverGranted ?? false,
      timerRuleApplies: covered(gates.timer),
      receivedAt: issue.receivedAt ?? null,
      // when the card entered its current status — the board/folder compute
      // the red "stale" border from this + move-policy's staleRules
      statusChangedAt: issue.statusChangedAt ?? null,
      createdAt: issue.createdAt,
      updatedAt: issue.updatedAt,
    };
  }
}
