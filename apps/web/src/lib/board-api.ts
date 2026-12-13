"use client";

import { PaginatedResponse, type IssueTaskType } from "@kanban/shared";
import { apiFetch, apiFetchResponse } from "./api";
import { useAuthStore } from "./auth-store";
import type { AppCompanyLink } from "./apps-api";

/**
 * The board's ONE set of user-driven issue conditions. All three views
 * (table / Kanban / folder) send this same object to `GET /issues`, so a
 * filter, a search term or a sort direction can never mean something
 * different depending on which view happens to be on screen.
 *
 * View-specific clauses (the Kanban column's `statuses`, the folder path,
 * the hide-stale policy) are layered on top by the caller — they are not
 * user filters and are deliberately kept out of this object.
 */
export interface BoardDrillFilters {
  noApp: boolean;
  noCategory: boolean;
  noPriority: boolean;
  notDone: boolean;
  createdFrom: string;
  createdTo: string;
  completedFrom: string;
  completedTo: string;
}

export const EMPTY_BOARD_DRILL_FILTERS: BoardDrillFilters = {
  noApp: false,
  noCategory: false,
  noPriority: false,
  notDone: false,
  createdFrom: "",
  createdTo: "",
  completedFrom: "",
  completedTo: "",
};

export interface BoardIssueQuery {
  /** Already debounced by the page — every view sees the same value. */
  search: string;
  priorityIds: number[];
  categoryIds: number[];
  /** "อื่น ๆ" ticked → include every free-text category in the category slice. */
  allCustomCategories: boolean;
  appIds: number[];
  companyIds: number[];
  assigneeIds: string[];
  reporterIds: string[];
  drill: BoardDrillFilters;
  /** An explicit toolbar range wins over a dashboard drill's window. */
  dateRange: { from: string; to: string };
  cardOrder: "asc" | "desc";
  /** "สถานะงาน" panel flags — OR-combined (union), applied server-side. */
  stale?: boolean;
  maDepleted?: boolean;
  maExpired?: boolean;
  expiring?: boolean;
}

export interface IssueStatus {
  id: number;
  name: string;
  description: string | null;
  /** Column color from `issue_statuses.color` ("#rrggbb" or a palette name). */
  color?: string | null;
  isActive: boolean;
  /**
   * Legacy — the API no longer returns a status order field. The board's real
   * order is `position` (written by `POST /issue-statuses/reorder`, whose
   * request payload still names the field `sortOrder` — see `reorderStatuses`).
   */
  customName?: string | null;
  issueCount: number;
  createdAt: string;
  updatedAt: string;
}

export interface IssuePriority {
  id: number;
  name: string;
  description: string | null;
  sortOrder: number;
  isActive: boolean;
  issueCount: number;
}

export interface UserSummary {
  id: string;
  name: string;
  roleId: number | null;
  roleName: string | null;
  positionId: number | null;
  positionName: string | null;
  isActive: boolean;
}

/** Minimal member info used by board pickers (assignee / reporter). */
export interface BoardMember {
  id: string;
  name: string;
  roleId: number | null;
  roleName: string | null;
  /**
   * The member's company (`users.company_id`, only ever set for `customer`
   * seats). The board's company filter turns this into "the reporters of the
   * selected company" — see `companyReporterIds` in `boards/page.tsx`.
   */
  companyId: number | null;
  isActive: boolean;
}

export interface BoardIssue {
  id: number;
  issueNumber: string | null;
  title: string;
  description: string;
  analysisCause: string | null;
  resolution: string | null;
  /** Visible: a rule opens the field in this column or an earlier one, or a value sits here. */
  isAnalysisOpen?: boolean;
  isResolutionOpen?: boolean;
  /** Editable: this column is exactly one the rule opens the field for. */
  canEditAnalysis?: boolean;
  canEditResolution?: boolean;
  statusId: number | null;
  statusName: string | null;
  priorityId: number | null;
  priorityName: string | null;
  categoryId: number | null;
  categoryName: string | null;
  customCategory: string | null;
  appId: number | null;
  appName: string | null;
  labelId: number | null;
  labelIds: number[];
  labelName: string | null;
  labelColor: string | null;
  labels: { id: number; name: string; color: string }[];
  programmerId: number | null;
  programmerName: string | null;
  customerId: number | null;
  customerName: string | null;
  /**
   * The reporter's company (`users.company_id` → `companies`) — the read-only
   * "บริษัท" cell in the detail popup. Null = no reporter / no company.
   */
  customerCompanyId?: number | null;
  customerCompanyName?: string | null;
  commentCount: number;
  attachmentCount: number;
  trackedDuration?: number;
  actualFixDuration?: number | null;
  /**
   * ประเภทงาน (`bug` | `ma` | `requirement` | null = ยังไม่ระบุ) —
   * แอดมิน/โปรแกรมเมอร์ตั้งที่แผงรายละเอียดการ์ด ขับกฎหักชั่วโมง MA
   */
  taskType?: IssueTaskType | null;
  /**
   * Editable now: the value is still empty, no `issue.require_task_type`
   * rule is active, or the card sits in a status one of those rules names —
   * the server enforces the same answer in `update()`. Absent = editable
   * (fail open on a payload from an older API).
   */
  canEditTaskType?: boolean;
  /**
   * สัญญาของคู่ "แอป × บริษัทผู้แจ้ง" หมดอายุแล้วหรือยัง — คำนวณฝั่งเซิร์ฟเวอร์
   * ด้วย `AppsService.isPairExpired()` ตัวเดียวกับตาข่าย 400 ตอนตั้งประเภทงาน
   * · ป๊อปอัพใช้แสดง inline alert + ขีดปุ่มบันทึกทันทีที่**เปลี่ยน**ประเภทงาน
   * เป็น MA/Requirement (การ์ดที่เป็น MA อยู่แล้วแก้ฟิลด์อื่น/ชั่วโมงได้ตามปกติ)
   * (ไม่ส่ง/older API = ถือว่าไม่หมดอายุ = fail open)
   */
  maExpired?: boolean;
  /**
   * วันเหลือก่อนหมดอายุของสัญญาคู่ "แอป × บริษัทผู้แจ้ง" — เซิร์ฟเวอร์คำนวณจาก
   * ช่วงล่าสุด (batched ใน `GET /issues`) · ใช้เฉพาะวาดกรอบแดง 7 วันสุดท้าย
   * (ไม่ส่ง/older API = ไม่ใกล้หมดอายุ = fail open)
   */
  contractDaysLeft?: number | null;
  /**
   * ป้ายกำกับ (master-data) ที่กฎ `ma.depleted → issue.add_label` เลือกไว้ —
   * เซิร์ฟเวอร์ส่งเฉพาะตอนคู่แอป×ผู้แจ้งกำลัง "MA หมด" และกฎยัง active ·
   * ข้อความ/สีมาจาก label จริง ไม่มีข้อความหรือสีฮาร์ดโค้ดฝั่งเว็บ
   * (`null`/ไม่ส่ง = ไม่โชว์ป้าย = fail open)
   */
  maDepletedLabel?: { id: number; name: string; color: string } | null;
  /**
   * ป้ายจากกฎ `ma.expired → issue.add_label` — เซิร์ฟเวอร์ส่งเฉพาะตอนคู่แอป×
   * บริษัทผู้แจ้งหมดอายุ (`daysLeft <= 0`, วันครบกำหนดเป็นต้นไป) · แยกจาก
   * `maDepletedLabel` (เรื่องชั่วโมง) — ซื้อชม. ไม่ปลดป้ายนี้ มีแต่ต่ออายุ
   */
  maExpiredLabel?: { id: number; name: string; color: string } | null;
  /** An active start-timer rule covers this card's status (computed). */
  timerRuleApplies?: boolean;
  /** "Actual fix time" field states: editable now / shown at least once. */
  timeEntryUnlocked?: boolean;
  timeEntryEverGranted?: boolean;
  createdAt: string;
  updatedAt: string;
  /**
   * Locked by a per-card `issue.lock` rule or by an active status lock rule
   * covering its status — the board refuses to start a drag; a one-shot
   * unlock (`lock_exempted`) already released it for the next move.
   */
  isLocked?: boolean;
  /**
   * When the card entered its current status — with move-policy's
   * `staleRules` the board/folder draw the red "sitting too long" border
   * from it. Null = unknown age → never flagged (fail open).
   */
  statusChangedAt?: string | null;
}

/** One active stale rule as the sentence carries it: this status, this many days. */
export interface StaleRule {
  statusId: number;
  days: number;
}

export interface WorkSession {
  id: number;
  issueId: number;
  programmerId: number;
  startedAt: string;
  endedAt: string | null;
  duration: number;
  createdAt: string;
}

export interface ActivityLog {
  id: number;
  action: string;
  actorId: number | null;
  actorName: string | null;
  actorRole: string | null;
  entityId: number | null;
  detail: string | null;
  createdAt: string;
}

export interface Comment {
  id: number;
  content: string;
  issueId: number;
  authorId: number;
  authorName: string;
  authorRole: string | null;
  createdAt: string;
}

export interface TrashedIssue extends BoardIssue {
  deletedAt: string;
  deletedBy: number | null;
  deletedByName: string | null;
}

export function getToken(): string | null {
  return useAuthStore.getState().token;
}

export async function createStatus(name: string, description?: string): Promise<IssueStatus> {
  return apiFetch<IssueStatus>("/issue-statuses", {
    method: "POST",
    body: JSON.stringify({ name, description }),
  }, getToken());
}

export async function updateStatus(
  id: number,
  data: { name?: string; description?: string; customName?: string },
): Promise<IssueStatus> {
  return apiFetch<IssueStatus>(`/issue-statuses/${id}`, {
    method: "PATCH",
    body: JSON.stringify(data),
  }, getToken());
}

export async function deleteStatus(id: number): Promise<{ deleted: boolean }> {
  return apiFetch<{ deleted: boolean }>(`/issue-statuses/${id}`, {
    method: "DELETE",
  }, getToken());
}

export async function reorderStatuses(
  items: Array<{ id: number; sortOrder: number }>,
): Promise<{ reordered: number }> {
  return apiFetch<{ reordered: number }>("/issue-statuses/reorder", {
    method: "PATCH",
    body: JSON.stringify({ items }),
  }, getToken());
}

export interface IssueFetchFilters {
  priorityIds?: number[];
  categoryIds?: number[];
  appIds?: number[];
  companyIds?: number[];
  assigneeIds?: string[];
  reporterIds?: string[];
  /** Dashboard drill-down NULL slices (the board seeds them from the URL). */
  noApp?: boolean;
  noCategory?: boolean;
  noPriority?: boolean;
  /** `status_id IS NULL` — the folder's "ไม่มีสถานะ" bucket. */
  noStatus?: boolean;
  /** Free-text categories with no category row — the folder's `x:<name>` bucket. */
  customCategories?: string[];
  /** "อื่น ๆ" — union with categoryIds instead of a separate AND condition. */
  allCustomCategories?: boolean;
  createdFrom?: string;
  createdTo?: string;
  completedFrom?: string;
  completedTo?: string;
  notDone?: boolean;
  /** Board filter panel — "สถานะงาน" (OR-combined with each other). */
  stale?: boolean;
  maDepleted?: boolean;
  maExpired?: boolean;
  expiring?: boolean;
  /** Board/folder hide policy; the table deliberately never sends it. */
  hideStaleDone?: boolean;
  /** Whitelisted server-side sort. */
  sort?: { field: string; dir: "asc" | "desc" };
}

/**
 * The single query-string builder behind every `/issues` reader. Keeping it
 * in one place is what makes the three board views agree on what a filter
 * means — the old code had the board filtering in memory and the table
 * filtering in a separate memo, so the same chip could produce two answers.
 */
export function buildIssueParams(
  page: number,
  limit: number,
  statuses?: number[],
  search?: string,
  mine?: boolean,
  filters?: IssueFetchFilters,
): URLSearchParams {
  const params = new URLSearchParams({ page: String(page), limit: String(limit) });
  if (statuses && statuses.length > 0) params.set("statuses", statuses.join(","));
  if (search) params.set("search", search);
  if (mine) params.set("mine", "true");
  if (filters?.priorityIds && filters.priorityIds.length > 0) {
    params.set("priorityIds", filters.priorityIds.join(","));
  }
  if (filters?.categoryIds && filters.categoryIds.length > 0) {
    params.set("categoryIds", filters.categoryIds.join(","));
  }
  if (filters?.appIds && filters.appIds.length > 0) {
    params.set("appIds", filters.appIds.join(","));
  }
  if (filters?.companyIds && filters.companyIds.length > 0) {
    params.set("companyIds", filters.companyIds.join(","));
  }
  if (filters?.assigneeIds && filters.assigneeIds.length > 0) {
    params.set("assigneeIds", filters.assigneeIds.join(","));
  }
  if (filters?.reporterIds && filters.reporterIds.length > 0) {
    params.set("reporterIds", filters.reporterIds.join(","));
  }
  if (filters?.customCategories && filters.customCategories.length > 0) {
    params.set("customCategories", filters.customCategories.join(","));
  }
  if (filters?.allCustomCategories) params.set("allCustomCategories", "1");
  if (filters?.noApp) params.set("noApp", "1");
  if (filters?.noCategory) params.set("noCategory", "1");
  if (filters?.noPriority) params.set("noPriority", "1");
  if (filters?.noStatus) params.set("noStatus", "1");
  if (filters?.notDone) params.set("notDone", "1");
  if (filters?.stale) params.set("stale", "1");
  if (filters?.maDepleted) params.set("maDepleted", "1");
  if (filters?.maExpired) params.set("maExpired", "1");
  if (filters?.expiring) params.set("expiring", "1");
  if (filters?.createdFrom) params.set("createdFrom", filters.createdFrom);
  if (filters?.createdTo) params.set("createdTo", filters.createdTo);
  if (filters?.completedFrom) params.set("completedFrom", filters.completedFrom);
  if (filters?.completedTo) params.set("completedTo", filters.completedTo);
  if (filters?.hideStaleDone) params.set("hideStaleDone", "1");
  if (filters?.sort) {
    params.set("sortBy", filters.sort.field);
    params.set("sortOrder", filters.sort.dir);
  }
  return params;
}

/** Generic paged reader — still used by the comments page with all defaults. */
export async function fetchIssues(
  page = 1,
  limit = 100,
  statuses?: number[],
  search?: string,
  mine?: boolean,
  filters?: IssueFetchFilters,
): Promise<PaginatedResponse<BoardIssue>> {
  return apiFetch<PaginatedResponse<BoardIssue>>(
    `/issues?${buildIssueParams(page, limit, statuses, search, mine, filters).toString()}`,
    {},
    getToken(),
  );
}

/**
 * The folder drill path (app → category → priority) arrives in `options`.
 * For dimensions the path actually names it must WIN over the toolbar query —
 * otherwise drilling into POS still shows cards from every app (including the
 * ones with no app). Dimensions the path does not name keep the user's filters.
 * A `no*` bucket also clears the matching ids so the API's OR semantics cannot
 * resurrect a toolbar selection.
 */
type DrillFilterOptions = {
  appIds?: number[];
  noApp?: boolean;
  categoryIds?: number[];
  noCategory?: boolean;
  priorityIds?: number[];
  noPriority?: boolean;
};

function effectiveDrillFilters(query: BoardIssueQuery, options: DrillFilterOptions) {
  return {
    appIds: options.noApp ? undefined : (options.appIds ?? query.appIds),
    noApp: options.noApp ?? query.drill.noApp,
    categoryIds: options.noCategory ? undefined : (options.categoryIds ?? query.categoryIds),
    noCategory: options.noCategory ?? query.drill.noCategory,
    priorityIds: options.noPriority ? undefined : (options.priorityIds ?? query.priorityIds),
    noPriority: options.noPriority ?? query.drill.noPriority,
  };
}

/** The board's paged reader: one query object, three views, no full-table load. */
export async function fetchBoardIssues(
  query: BoardIssueQuery,
  page: number,
  limit: number,
  options: {
    statuses?: number[];
    hideStaleDone?: boolean;
    noStatus?: boolean;
    customCategories?: string[];
    allCustomCategories?: boolean;
    sort?: { field: string; dir: "asc" | "desc" };
  } & DrillFilterOptions = {},
): Promise<PaginatedResponse<BoardIssue>> {
  return fetchIssues(page, limit, options.statuses, query.search, false, {
    ...effectiveDrillFilters(query, options),
    companyIds: query.companyIds,
    assigneeIds: query.assigneeIds,
    reporterIds: query.reporterIds,
    notDone: query.drill.notDone,
    stale: query.stale,
    maDepleted: query.maDepleted,
    maExpired: query.maExpired,
    expiring: query.expiring,
    createdFrom: query.dateRange.from || query.drill.createdFrom || undefined,
    createdTo: query.dateRange.to || query.drill.createdTo || undefined,
    completedFrom: query.drill.completedFrom || undefined,
    completedTo: query.drill.completedTo || undefined,
    hideStaleDone: options.hideStaleDone,
    noStatus: options.noStatus,
    customCategories: options.customCategories,
    allCustomCategories: options.allCustomCategories ?? query.allCustomCategories,
    sort: options.sort ?? { field: "statusChangedAt", dir: query.cardOrder },
  });
}

/**
 * One request for every folder count at the current drill level (the backend
 * groups with `GROUP BY` and counts distinct issue ids, so the labels join
 * from `search` can never inflate a bucket).
 */
export type IssueCountGroup =
  | "app"
  | "category"
  | "priority"
  | "status"
  | "assignee"
  | "reporter"
  | "company";

export async function fetchIssueGroupCounts(
  query: BoardIssueQuery,
  groupBy: IssueCountGroup,
  options: {
    statuses?: number[];
    hideStaleDone?: boolean;
    noStatus?: boolean;
    customCategories?: string[];
    allCustomCategories?: boolean;
    sort?: { field: string; dir: "asc" | "desc" };
  } & DrillFilterOptions = {},
): Promise<{ total: number; counts: Record<string, number> }> {
  const params = buildIssueParams(1, 1, options.statuses, query.search, false, {
    ...effectiveDrillFilters(query, options),
    companyIds: query.companyIds,
    assigneeIds: query.assigneeIds,
    reporterIds: query.reporterIds,
    notDone: query.drill.notDone,
    stale: query.stale,
    maDepleted: query.maDepleted,
    maExpired: query.maExpired,
    expiring: query.expiring,
    createdFrom: query.dateRange.from || query.drill.createdFrom || undefined,
    createdTo: query.dateRange.to || query.drill.createdTo || undefined,
    completedFrom: query.drill.completedFrom || undefined,
    completedTo: query.drill.completedTo || undefined,
    hideStaleDone: options.hideStaleDone,
    noStatus: options.noStatus,
    customCategories: options.customCategories,
    allCustomCategories: options.allCustomCategories ?? query.allCustomCategories,
    sort: options.sort ?? { field: "statusChangedAt", dir: query.cardOrder },
  });
  params.set("groupBy", groupBy);
  return apiFetch<{ total: number; counts: Record<string, number> }>(
    `/issues/counts?${params.toString()}`,
    {},
    getToken(),
  );
}

export async function createIssue(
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
  },
): Promise<BoardIssue> {
  return apiFetch<BoardIssue>("/issues", {
    method: "POST",
    body: JSON.stringify(data),
  }, getToken());
}

export async function updateIssue(
  id: number,
  data: {
    title?: string;
    description?: string;
    priorityId?: number | null;
    categoryId?: number;
    labelId?: number;
    labelIds?: number[];
    analysisCause?: string | null;
    resolution?: string | null;
    /** ประเภทงาน — null = ล้างกลับเป็น "ยังไม่ระบุ" (ไม่หัก MA) */
    taskType?: IssueTaskType | null;
  },
): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}`, {
    method: "PUT",
    body: JSON.stringify(data),
  }, getToken());
}

/** One card, fetched straight by id — used when a notification deep-links in. */
export async function fetchIssue(id: number): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}`, {}, getToken());
}

export async function moveIssue(id: number, statusId: number): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}/move`, {
    method: "PUT",
    body: JSON.stringify({ statusId }),
  }, getToken());
}

export async function assignIssue(
  id: number,
  programmerId: number | null,
): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}/assign`, {
    method: "PUT",
    body: JSON.stringify({ programmerId }),
  }, getToken());
}

export async function unlockIssue(id: number): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}/unlock`, {
    method: "PUT",
  }, getToken());
}

export async function deleteIssue(id: number): Promise<{ deleted: boolean }> {
  return apiFetch<{ deleted: boolean }>(`/issues/${id}`, {
    method: "DELETE",
  }, getToken());
}

export async function fetchIssueActivity(issueId: number): Promise<ActivityLog[]> {
  return apiFetch<ActivityLog[]>(`/issues/${issueId}/activity`, {}, getToken());
}

export async function fetchIssueComments(
  issueId: number,
  page = 1,
  limit = 10,
): Promise<PaginatedResponse<Comment>> {
  return apiFetch<PaginatedResponse<Comment>>(
    `/issues/${issueId}/comments?page=${page}&limit=${limit}`,
    {},
    getToken(),
  );
}

export async function createComment(issueId: number, content: string): Promise<Comment> {
  return apiFetch<Comment>(`/issues/${issueId}/comments`, {
    method: "POST",
    body: JSON.stringify({ content }),
  }, getToken());
}

export async function updateComment(id: number, content: string): Promise<Comment> {
  return apiFetch<Comment>(`/comments/${id}`, {
    method: "PUT",
    body: JSON.stringify({ content }),
  }, getToken());
}

export async function deleteComment(id: number): Promise<{ deleted: boolean }> {
  return apiFetch<{ deleted: boolean }>(`/comments/${id}`, {
    method: "DELETE",
  }, getToken());
}

export interface Attachment {
  id: number;
  issueId: number;
  uploadedBy: number | null;
  fileName: string;
  filePath: string;
  fileType: string | null;
  fileSize: number | null;
  createdAt: string;
}

export async function uploadAttachment(
  issueId: number,
  file: File,
): Promise<Attachment> {
  const formData = new FormData();
  formData.append("file", file);
  // `apiFetch` รู้จัก FormData (ไม่ตั้ง Content-Type เอง) → ได้ 401 = logout
  // + ข้อความจาก API เหมือนเส้นอื่น (เดิม raw fetch = 401 เงียบ ๆ)
  return apiFetch<Attachment>(
    `/issues/${issueId}/attachments`,
    { method: "POST", body: formData },
    getToken(),
  );
}

export async function fetchAttachments(issueId: number): Promise<Attachment[]> {
  return apiFetch<Attachment[]>(`/issues/${issueId}/attachments`, {}, getToken());
}

export async function deleteAttachment(id: number): Promise<void> {
  await apiFetch<void>(`/attachments/${id}`, { method: "DELETE" }, getToken());
}

export async function openAttachment(id: number): Promise<void> {
  // raw Response เพราะต้องการ blob — แต่ผ่าน `apiFetchResponse` จึงได้
  // 401 = logout + ApiError เหมือนเส้นอื่น (เดิม raw fetch เงียบ ๆ)
  const res = await apiFetchResponse(`/attachments/${id}/download`, {}, getToken());
  const blob = await res.blob();
  const url = URL.createObjectURL(blob);
  window.open(url, "_blank");
  setTimeout(() => URL.revokeObjectURL(url), 60000);
}
export async function fetchStatuses(
  page = 1,
  limit = 100,
): Promise<PaginatedResponse<IssueStatus>> {
  return apiFetch<PaginatedResponse<IssueStatus>>(
    `/issue-statuses?page=${page}&limit=${limit}`,
    {},
    getToken(),
  );
}

/**
 * Board drag policy: the "one column at a time" guard (drives the drop
 * preview), the statuses demanding a ประเภทงาน before a card may leave them
 * (the same preview refuses an untyped card there), whether any
 * `issue.unlock` rule is on (a locked card only offers its unlock button
 * while the rules allow a release), the active stale rules the board/folder
 * turn into a red border, and the active hide rules the folder filters its
 * cards with client-side (the board asks the API instead via
 * `hideStaleDone=1`). `customerDeleteStatusIds` is the resolved set (rule or
 * entry-column fallback) where a customer's permanent delete is allowed;
 * `customerEditStatusIds` is the separate set for editing title/description.
 * Every field fails open.
 */
export async function fetchMovePolicy(): Promise<{
  stepOnly: boolean;
  requireTaskTypeStatusIds: number[];
  /** an active require_task_type rule with no status = all columns are gated */
  taskTypeRequiredAll: boolean;
  /** statuses where an active actual-time rule requires a value before leaving */
  actualTimeRequiredStatusIds: number[];
  actualTimeRequiredAll: boolean;
  customerDeleteStatusIds: number[];
  customerEditStatusIds: number[];
  unlockAvailable: boolean;
  staleRules: StaleRule[];
  hideStaleRules: StaleRule[];
}> {
  return apiFetch<{
    stepOnly: boolean;
    requireTaskTypeStatusIds: number[];
    taskTypeRequiredAll: boolean;
    actualTimeRequiredStatusIds: number[];
    actualTimeRequiredAll: boolean;
    customerDeleteStatusIds: number[];
    customerEditStatusIds: number[];
    unlockAvailable: boolean;
    staleRules: StaleRule[];
    hideStaleRules: StaleRule[];
  }>(
    "/issues/move-policy",
    {},
    getToken(),
  );
}

export async function fetchPriorities(): Promise<PaginatedResponse<IssuePriority>> {
  return apiFetch<PaginatedResponse<IssuePriority>>("/issue-priorities?page=1&limit=100", {}, getToken());
}

export async function fetchUsers(): Promise<PaginatedResponse<UserSummary>> {
  return apiFetch<PaginatedResponse<UserSummary>>("/users", {}, getToken());
}

export interface PositionSummary {
  id: number;
  name: string;
}

/**
 * Positions for the rule wizard pickers. Requires `position.view`
 * (callers use allSettled, so a missing permission just yields an empty list).
 */
export async function fetchPositions(): Promise<PaginatedResponse<PositionSummary>> {
  return apiFetch<PaginatedResponse<PositionSummary>>(
    "/positions?page=1&limit=100",
    {},
    getToken(),
  );
}

/**
 * Members for the board pickers. Requires `board.view` only (not `user.view`),
 * so every role that can open the board also gets the assignee/reporter lists.
 */
export async function fetchMembers(): Promise<BoardMember[]> {
  return apiFetch<BoardMember[]>("/users/members", {}, getToken());
}

export interface Category {
  id: number;
  name: string;
  /** API uses `isVisible` (categories.service.ts), not `isActive`. */
  isVisible: boolean;
  issueCount: number;
}

export async function fetchCategories(): Promise<PaginatedResponse<Category>> {
  return apiFetch<PaginatedResponse<Category>>(
    "/categories?page=1&limit=100",
    {},
    getToken(),
  );
}

export interface App {
  id: number;
  name: string;
  isVisible: boolean;
  issueCount: number;
  /**
   * **คู่ "แอป × บริษัทของผู้เรียก" หมดอายุแล้วหรือยัง** — เซิร์ฟเวอร์คำนวณ
   * (จาก `expiresAt` ของ**ช่วงล่าสุด**ของคู่) แล้วคืนเป็น boolean เดียว เพราะ
   * แถว `companies` ถูกตัดออกจากลูกค้า (`viewer-scope.ts` → `mode: "none"`)
   * ฟอร์มแจ้งปัญหาจึงอ่านวันที่จาก payload ไม่ได้อีก — ใช้บล็อกผ่าน
   * `isMaExpired()` ใน `lib/app-expiry.ts` · `undefined` = payload ถูก strip
   * → fail-open ฝั่ง web = ไม่บล็อก
   */
  maExpired?: boolean;
  /**
   * บริษัทที่ผูกอยู่ผ่าน `app_companies` — `GET /apps` sends it with every row
   * (**ทุกช่วงเวลา** ของแต่ละคู่ เรียง `recordId ASC` แถวใหม่อยู่ท้ายสุด)
   * optional here only so a stripped-down payload cannot crash the board.
   * The company filter resolves itself through this list.
   * ⚠️ ลูกค้าได้ `[]` จาก `viewer-scope.ts` — อย่าใช้แถวนี้เช็กอายุสัญญา
   * ของลูกค้า (ใช้ `maExpired` แทน)
   */
  companies?: AppCompanyLink[];
}

export async function fetchApps(): Promise<PaginatedResponse<App>> {
  return apiFetch<PaginatedResponse<App>>(
    "/apps?page=1&limit=100",
    {},
    getToken(),
  );
}

/**
 * **รายการแอปสำหรับฟอร์มรายงานปัญหา** (`/issues/new`) — `?visible=1` ให้
 * เซิร์ฟเวอร์คืนเฉพาะแอปที่เปิดใช้งาน (`is_visible = true`) และ **`?mine=1`
 * กรองเหลือเฉพาะแอปที่ผูกกับบริษัทของผู้เรียก** (`app_companies` ×
 * `users.company_id`)
 *
 * **Fail-open ทุกทาง** (เซิร์ฟเวอร์คืนรายการเต็ม = เหมือนไม่ได้กรอง): ไม่มี
 * บริษัท / บริษัทยังไม่ผูกแอป / สตาฟฟ์ / แอปที่ผูกถูกปิดสถานะหมด — กติกา
 * เดียวคือ `scope.mine && linked.length > 0` ใน `AppsService.findAll` จึงเป็น
 * ไปไม่ได้ที่ dropdown จะว่างเพราะการกรอง (ช่องแอปบังคับ)
 *
 * แอปที่ปิดสถานะใน /master-data ถูกฝั่งเซิร์ฟเวอร์กรองตอน query แล้ว (หน้านี้
 * ยังกรอง `a.isVisible` ซ้ำก็ได้ ไร้พิษภัย) ส่วนการไม่ส่ง flag เลย = ทุกแอป
 * รวมที่ปิดสถานะ (เส้นทาง /master-data, /reports, ชิปบนบอร์ด ใช้ `fetchApps()`)
 */
export async function fetchVisibleApps(): Promise<PaginatedResponse<App>> {
  return apiFetch<PaginatedResponse<App>>(
    "/apps?page=1&limit=100&visible=1&mine=1",
    {},
    getToken(),
  );
}

/**
 * **ถังขยะแบบแบ่งหน้า** — shape เดียวกับ `fetchIssues()` (`/issues`) เพราะ
 * กล่อง "ยกเลิก" ใช้ `Pagination` ตัวเดียวกับมุมมองตาราง; `search` ถูกส่งไป
 * เซิร์ฟเวอร์ (ค้นทั้งถัง) ไม่ใช่กรองเฉพาะหน้าที่โหลดมาอยู่
 */
export async function fetchTrashedIssues(
  page = 1,
  limit = 10,
  search = "",
): Promise<PaginatedResponse<TrashedIssue>> {
  const params = new URLSearchParams({ page: String(page), limit: String(limit) });
  if (search.trim()) params.set("search", search.trim());
  return apiFetch<PaginatedResponse<TrashedIssue>>(
    `/issues/trash?${params.toString()}`,
    {},
    getToken(),
  );
}

export async function restoreIssue(id: number): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${id}/restore`, {
    method: "PUT",
  }, getToken());
}

/**
 * **ลบถาวรจากถังขยะ** — different from `deleteIssue()` (soft delete into the
 * trash): this removes the trashed card and its files/history from the DB;
 * it cannot be restored. The server re-checks "in trash" + the trash list's
 * per-row scope, so the button is safe to show next to `กู้คืน`.
 */
export async function permanentlyDeleteIssue(id: number): Promise<{ deleted: boolean; permanent: boolean }> {
  return apiFetch<{ deleted: boolean; permanent: boolean }>(`/issues/${id}/permanent`, {
    method: "DELETE",
  }, getToken());
}

export async function startTimer(issueId: number): Promise<WorkSession> {
  return apiFetch<WorkSession>(`/work-sessions/issue/${issueId}/start`, {
    method: "POST",
  }, getToken());
}

export async function stopTimer(issueId: number): Promise<WorkSession> {
  return apiFetch<WorkSession>(`/work-sessions/issue/${issueId}/stop`, {
    method: "POST",
  }, getToken());
}

export async function getOpenTimer(issueId: number): Promise<WorkSession | null> {
  return apiFetch<WorkSession | null>(`/work-sessions/issue/${issueId}/open`, {}, getToken());
}

/** Every card with a running timer — one request feeds all board chips. */
export async function fetchOpenTimers(): Promise<WorkSession[]> {
  return apiFetch<WorkSession[]>(`/work-sessions/open`, {}, getToken());
}

export async function getWorkSessions(issueId: number): Promise<WorkSession[]> {
  return apiFetch<WorkSession[]>(`/work-sessions/issue/${issueId}`, {}, getToken());
}

export async function setActualFixDuration(issueId: number, duration: number): Promise<BoardIssue> {
  return apiFetch<BoardIssue>(`/issues/${issueId}/time`, {
    method: "PUT",
    body: JSON.stringify({ actualFixDuration: duration }),
  }, getToken());
}
