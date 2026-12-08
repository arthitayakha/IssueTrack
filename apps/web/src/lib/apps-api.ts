"use client";

import { PaginatedResponse, type IssueTaskType } from "@kanban/shared";
import { apiFetch } from "./api";
import { useAuthStore } from "./auth-store";
import type { ExpiryStatus } from "./app-expiry";

/**
 * ข้อมูลแอป/บริษัท + การเรียก API ของแอป — **ที่เดียวที่สองหน้า
 * (`/master-data` กับ `/systems`) ใช้ร่วมกัน** เพื่อไม่ให้รูปแบบ response
 * เพี้ยนจากกันคนละที่
 *
 * อ่านอย่างเดียว: `/master-data` ใช้ `fetchApps()` (GET /apps — เปิดให้ทุกคน
 * ที่ล็อกอิน เพราะฟอร์มแจ้งปัญหาต้องใช้) ส่วน `/systems` ใช้
 * `fetchSystemsApps()` (GET /systems — กันด้้วย `system.view`) สองหน้าจึงให้
 * สิทธิ์แยกกันได้
 *
 * เขียน: `addAppRecord` / `updateAppRecord` / `deleteAppRecord` (รายการข้อมูล)
 * เป็นของ `/systems` · ส่วนชื่อแอป แท็บ `/master-data` เรียก `apiFetch` ตรง ๆ
 * เอง — สองเรื่องจึงไม่เขียนทับกัน
 */

/**
 * 1 แถวของ `app_companies` — **1 ช่วงเวลาของคู่ แอป×บริษัท** (migration 1810
 * ย้ายวันที่ออกจาก `apps` ลงมาที่ตารางเชื่อม · migration 1812 ทำให้คู่เดิม
 * มีได้หลายแถว → หน้า `/systems` จึงโชว์ **1 แถวต่อ 1 รายการ**)
 */
export interface AppCompanyLink {
  /** PK ของแถว — API ฝั่ง record (`/apps/:id/companies/:recordId`) ใช้ตัวนี้ */
  recordId: number;
  /** `company_id` — ฝั่ง `boards` / `reports` กรองบริษัทด้วยค่านี้ */
  id: number;
  name: string;
  /** `YYYY-MM-DD` from `app_companies.started_at`, null = ยังไม่กรอก */
  startedAt: string | null;
  /** `YYYY-MM-DD` from `app_companies.expires_at`, null = ไม่กำหนด */
  expiresAt: string | null;
  /** ชั่วโมง MA ของช่วงนี้จาก `app_companies.ma_hours`, null = ยังไม่กำหนด */
  maHours: number | null;
  /**
   * ชั่วโมงที่ **ทบมาจากช่วงแรก** ตอนต่ออายุ (`app_companies.carried_hours`,
   * migration 1824) — `null` = แถวนี้ไม่ได้ทบ (แถวเก่าที่มีก่อน migration /
   * รอบ 2 เป็นต้นไป / แถว `buy`) → ป๊อปอัพซ่อน chip "ทบมา" เอง
   */
  carriedHours: number | null;
  /**
   * แถวนี้มาจากอะไร (migration 1820) — `renew` = ต่ออายุ/เพิ่มรายการปกติ,
   * `buy` = ซื้อชั่วโมง MA เพิ่ม (วันที่เท่าเดิมแต่ `maHours` มากขึ้น) —
   * ใช้แยกแถบที่ซื้อในแท็บ "ประวัติการต่ออายุ"
   */
  kind: "renew" | "buy";
  /** stored state **ของแถวนี้** — ไม่กำหนด / ปกติ / ใกล้หมดอายุ (≤30 วัน) / หมดอายุ — UI โชว์เป็นจำนวนวันดูที่ `expiryChipLabel()` */
  expiryStatus: ExpiryStatus;
  /**
   * ISO datetime ตอนแอดมินกด "ยกเลิกสัญญา" (migration 1848) — `null` = ยังใช้งาน
   * อยู่ · stamp ทุกแถวของคู่ → แถวในตาราง/ป๊อปอัพโชว์ chip "ยกเลิกแล้ว" แทน
   * chip วันหมดอายุ และทุกแหล่งแจ้งเตือนของคู่ถูกข้าม
   */
  cancelledAt: string | null;
  /**
   * ISO datetime จาก `app_companies.created_at` — **วันที่บันทึกช่วงนั้น**
   * ใช้เป็นคอลัมน์ "วันที่" ของตารางประวัติการต่ออายุ (ต่างจาก `startedAt`
   * ที่เป็นวันที่ของสัญญา) · แถวที่สร้างก่อน migration 1819 ได้ค่าตอน migrate
   */
  createdAt: string | null;
}

export interface App {
  id: number;
  name: string;
  isVisible: boolean;
  /**
   * **คู่ "แอป × บริษัทของผู้เรียก" หมดอายุแล้วหรือยัง** — เซิร์ฟเวอร์คำนวณ
   * (จาก `expiresAt` ของ**ช่วงล่าสุด**ของคู่) แล้วคืนเป็น boolean เดียว เพราะ
   * แถว `companies` ถูกตัดออกจากลูกค้า (`viewer-scope.ts` → `mode: "none"`)
   * จึงอ่านวันที่จาก payload นี้ไม่ได้อีก — ฟอร์มแจ้งปัญหาใช้บล็อกผ่าน
   * `isMaExpired()` ใน `lib/app-expiry.ts`
   *
   * `undefined` = payload ถูก strip → fail-open ฝั่ง web = ไม่บล็อก ·
   * สตาฟฟ์ / ไม่มีบริษัท / ไม่มีแถวคู่ / ไม่กรอกวัน → เซิร์ฟเวอร์ส่ง `false`
   */
  maExpired?: boolean;
  /** บริษัทที่ผูกอยู่ พร้อมวันที่ของแต่ละคู่ — many-to-many (`app_companies`) */
  companies: AppCompanyLink[];
  /** ISO datetime from `created_at` */
  createdAt: string;
  issueCount: number;
}

/** 1 แถวในหน้า `/systems` = คู่ แอป×บริษัท (ช่วงล่าสุด) */
export interface SystemRow {
  app: App;
  link: AppCompanyLink;
}

export interface SystemsSupport {
  apps: App[];
  companies: Company[];
  usageCounts: UsageCount[];
}

export type SystemsResponse = PaginatedResponse<SystemRow> & {
  support: SystemsSupport;
};

export type SystemHistoryResponse = PaginatedResponse<AppCompanyLink> & {
  usageCounts: UsageCount[];
};

export interface Company {
  id: number;
  name: string;
  isVisible: boolean;
  /** จำนวนแอปที่ผูกกับบริษัทนี้ (นับจาก `app_companies`) */
  appCount: number;
}

/** payload ของ `POST` / `PATCH /apps/:id/companies` — 1 รายการข้อมูลระบบ */
export interface AppRecordInput {
  /** บริษัทของรายการ — ตอนเพิ่มต้องระบุ · ตอนแก้ไขส่งมา = เปลี่ยนบริษัท */
  companyId?: number;
  /** `YYYY-MM-DD`, `null` = ยังไม่กรอก / ไม่กำหนด · ไม่ส่ง = คงเดิมไว้ */
  startedAt?: string | null;
  expiresAt?: string | null;
  /** ชั่วโมง MA ของช่วงนี้, `null` = ยังไม่กำหนด */
  maHours?: number | null;
}

function getToken(): string | null {
  return useAuthStore.getState().token;
}

export async function fetchApps(page = 1, limit = 100): Promise<PaginatedResponse<App>> {
  return apiFetch<PaginatedResponse<App>>(`/apps?page=${page}&limit=${limit}`, {}, getToken());
}

export interface SystemsQuery {
  search?: string;
  appIds?: number[];
  companyIds?: number[];
  expiry?: string[];
  /** Deep-link: return the page containing this app×company pair. */
  focusAppId?: number;
  focusCompanyId?: number;
}

/**
 * `/systems` (ข้อมูลระบบ) — server-side row pagination (10 rows/page like board table).
 * One row = latest period of one app×company pair.
 */
export async function fetchSystemsApps(
  page = 1,
  limit = 10,
  query: SystemsQuery = {},
): Promise<SystemsResponse> {
  const params = new URLSearchParams({ page: String(page), limit: String(limit) });
  const search = query.search?.trim();
  if (search) params.set("search", search);
  if (query.appIds && query.appIds.length > 0) params.set("appIds", query.appIds.join(","));
  if (query.companyIds && query.companyIds.length > 0) params.set("companyIds", query.companyIds.join(","));
  if (query.expiry && query.expiry.length > 0) params.set("expiry", query.expiry.join(","));
  if (query.focusAppId) params.set("focusAppId", String(query.focusAppId));
  if (query.focusCompanyId) params.set("focusCompanyId", String(query.focusCompanyId));
  return apiFetch<SystemsResponse>(`/systems?${params.toString()}`, {}, getToken());
}

export async function fetchSystemHistory(
  appId: number,
  companyId: number,
  page = 1,
  limit = 5,
): Promise<SystemHistoryResponse> {
  return apiFetch<SystemHistoryResponse>(
    `/apps/${appId}/companies/${companyId}/periods?page=${page}&limit=${limit}`,
    {},
    getToken(),
  );
}

/** `GET /companies` เปิดให้ทุกคนที่ล็อกอิน — ฟอร์มแอปต้องใช้รายการนี้ แม้ไม่มีสิทธิ์ดูแท็บบริษัท */
export async function fetchCompanies(page = 1, limit = 100): Promise<PaginatedResponse<Company>> {
  return apiFetch<PaginatedResponse<Company>>(
    `/companies?page=${page}&limit=${limit}`,
    {},
    getToken(),
  );
}

/**
 * **รายการข้อมูลระบบ** — 3 endpoint ใต้ `/apps/:id/companies`:
 * append / patch แถวเดียว / ลบแถวเดียว
 *
 * ตั้งใจ**ไม่มี** "ส่ง list ทั้งชุดมาแทนที่" อีกต่อไป เพราะคู่เดิมมีได้หลาย
 * ช่วงเวลา (migration 1812) — การส่ง list จะไปลบช่วงเก่าทิ้งเอง
 */
export async function addAppRecord(appId: number, data: AppRecordInput): Promise<App> {
  return apiFetch<App>(`/apps/${appId}/companies`, {
    method: "POST",
    body: JSON.stringify(data),
  }, getToken());
}

/** แก้ **แถวนั้นแถบเดียว** — ฟิลด์ที่ไม่ส่ง = คงเดิม, ส่ง `null` = ล้างค่า */
export async function updateAppRecord(
  appId: number,
  recordId: number,
  data: AppRecordInput,
): Promise<App> {
  return apiFetch<App>(`/apps/${appId}/companies/${recordId}`, {
    method: "PATCH",
    body: JSON.stringify(data),
  }, getToken());
}

/**
 * ลบ **ทุกแถวของคู่** แอป×บริษัท — แถวในตาราง `/systems` = 1 คู่ (โชว์แค่
 * ช่วงล่าสุด) ปุ่มถังขยะจึงต้องหายทั้งประวัติ ไม่ใช่ทีละช่วง (ข้อสรุปจาก
 * ผู้ใช้: "ลบทีละรอบ มันต้องลบทั้งหมด") · **แอปไม่หาย** (การลบแอปอยู่ที่
 * แท็บแอปใน `/master-data`)
 *
 * `deletedRows` = จำนวนแถวที่ถูกลบจริง (ข้อความยืนยันใช้โชว์ "{n} รายการ")
 */
export async function deleteAppRecord(
  appId: number,
  recordId: number,
): Promise<{ deleted: boolean; deletedRows?: number }> {
  return apiFetch<{ deleted: boolean; deletedRows?: number }>(
    `/apps/${appId}/companies/${recordId}`,
    { method: "DELETE" },
    getToken(),
  );
}

/**
 * **ย้อนกลับการต่ออายุ/ซื้อชั่วโมง** — ลบ **ช่วงเดียว** (แถวล่าสุดของคู่)
 * ต่างจาก `deleteAppRecord()` ที่ลบทั้งคู่ · `recordId` = แถวนั้นจริง ๆ (ปุ่ม
 * "ยกเลิกรายการ" ส่งมา) ไม่ใช่ตัวชี้ของคู่
 *
 * เซิร์ฟเวอร์บังคับ 3 อย่าง (ไม่ผ่าน = 400/404): แถวอยู่ใต้แอปนั้น / คู่เหลือ
 * ≥ 2 แถว / แถวเป็น **ช่วงใหม่สุด** — จึงย้อนได้เฉพาะสิ่งที่เพิ่งทำ
 *
 * คืน payload ของแอป (เหมือน renew/buy) — ผู้เรียกดึงซ้ำผ่าน `loadApps()` อยู่แล้ว
 */
export async function deleteAppPeriod(appId: number, recordId: number): Promise<App> {
  return apiFetch<App>(`/apps/${appId}/companies/${recordId}/period`, {
    method: "DELETE",
  }, getToken());
}

/**
 * `recordId` ของ**ช่วงที่เพิ่งถูก append** ให้คู่ แอป×บริษัทนั้น — อ่านจาก
 * payload ที่ `renewAppRecord()` / `buyAppHours()` คืนมา (`app_companies` ทั้ง
 * ของแอป จึงต้องกรองด้วย `companyId` ก่อน แล้วเอา `recordId` มากสุด)
 *
 * ใช้ให้ปุ่ม "ยกเลิกรายการ" ใน toast รู้ว่าต้องลบแถไหน — คู่ว่าง/ไม่เจอ = `null`
 * (ผู้เรียกจะไม่แนบปุ่ม แทนที่จะยิงลบผิดแถว)
 */
export function latestPeriodId(app: App, companyId: number): number | null {
  const rows = app.companies.filter((c) => c.id === companyId);
  if (rows.length === 0) return null;
  return rows.reduce((max, c) => Math.max(max, c.recordId), 0);
}

/**
 * **ต่ออายุ** — ปิดช่วงเก่าแล้ว append ช่วงใหม่ให้คู่เดิม (`company_id` ยืม
 * จากแถวตั้งต้นที่เซิร์ฟเวอร์อ่านเอง ฟอร์มส่งมาแค่ 3 ช่องนี้)
 *
 * ต่างจาก `addAppRecord()`: ทั้ง 3 ฟิลด์**บังคับ**และ endpoint รับ
 * `system.update` (ไม่ใช่ `system.create`) — ปุ่มต่ออายุจึงเปิดได้เฉพาะ
 * คนที่แก้ข้อมูลระบบได้
 */
export interface AppRenewInput {
  /** `YYYY-MM-DD` — วันที่เริ่มใช้งานของช่วงใหม่ */
  startedAt: string;
  /** `YYYY-MM-DD` — วันหมดอายุของช่วงใหม่ (ต้องมากกว่า `startedAt`) */
  expiresAt: string;
  /** ชั่วโมง MA ของช่วงใหม่ */
  maHours: number;
  /**
   * ชั่วโมงที่ **ทบมาจากช่วงแรก** ตอนต่ออายุ (แสดงผลเท่านั้น) — ส่ง `0` เมื่อ
   * รอบนี้ไม่ทบ (เซิร์ฟเวอร์เก็บเป็น `NULL`) เพื่อให้ป๊อปอัพโชว์/ซ่อน chip
   * "ทบมา" ได้ถูกต้องย้อนหลัง · ต้องเป็นจำนวนเต็ม ≥ 0 และไม่เกิน `maHours`
   */
  carriedHours: number;
}

export async function renewAppRecord(
  appId: number,
  recordId: number,
  data: AppRenewInput,
): Promise<App> {
  return apiFetch<App>(`/apps/${appId}/companies/${recordId}/renew`, {
    method: "POST",
    body: JSON.stringify(data),
  }, getToken());
}

/**
 * payload ของ `POST /apps/:id/companies/:recordId/buy-hours` — **ซื้อชั่วโมง MA เพิ่ม**
 *
 * ต่างจาก `AppRenewInput`: ส่งมา**แค่จำนวนชั่วโมง** (จำนวนเต็ม > 0) — วันที่สัญญา
 * คงเดิมทุกประการ ฝั่งเซิร์ฟเวอร์ append แถบใหม่ให้คู่เดิมด้วย
 * `maHours = ที่ซื้อ + ทบ` และ `kind = 'buy'`
 *
 * **`carriedHours` = สิทธิ์คงเหลือของแถวก่อน** (`MA แถวนั้น − ใช้ไปของแถวนั้น`) ที่
 * ฟอร์มคำนวณไว้แล้ว — ส่ง `0` เมื่อไม่ทบ (เซิร์ฟเวอร์เก็บเป็น `NULL`) · ต้องเป็น
 * จำนวนเต็ม ≥ 0 และไม่เกิน MA ของแถวนั้น (เกิน = 400)
 */
export interface AppBuyInput {
  hours: number;
  carriedHours: number;
}

/**
 * **ซื้อชั่วโมง MA เพิ่ม** — ปุ่ม "ซื้อชั่วโมง" ในตาราง `/systems` ขึ้นเฉพาะ
 * แถวที่คงเหลือ ≤ 0 (ดู `canBuyHours()` ในหน้านั้น) และต้องมี `system.update`
 * เหมือนปุ่มต่ออายุ
 */
export async function buyAppHours(
  appId: number,
  recordId: number,
  data: AppBuyInput,
): Promise<App> {
  return apiFetch<App>(`/apps/${appId}/companies/${recordId}/buy-hours`, {
    method: "POST",
    body: JSON.stringify(data),
  }, getToken());
}

/**
 * **ยกเลิกสัญญา / เปิดสัญญาอีกครั้ง** — ทั้งคู่ แอป×บริษัท (`recordId` เป็นแค่
 * ตัวชี้) · เฉพาะแอดมิน (`system.update`) · ไม่ลบข้อมูล ไม่ล้างแถวแจ้งเตือนเดิม
 * — หลังยกเลิก cron ทั้ง 3 ตัวจะข้ามคู่นี้จนกว่าจะกดเปิดกลับ
 */
export async function cancelAppContract(appId: number, recordId: number): Promise<App> {
  return apiFetch<App>(
    `/apps/${appId}/companies/${recordId}/cancel`,
    { method: "POST" },
    getToken(),
  );
}

export async function restoreAppContract(appId: number, recordId: number): Promise<App> {
  return apiFetch<App>(
    `/apps/${appId}/companies/${recordId}/restore`,
    { method: "POST" },
    getToken(),
  );
}

export async function toggleAppActive(id: number, isActive: boolean): Promise<App> {
  return apiFetch<App>(`/apps/${id}/active`, {
    method: "PATCH",
    body: JSON.stringify({ isActive }),
  }, getToken());
}

/* ------------------------------------------------------------------ */
/*  รายการที่ถูกตัดจากช่วง MA — รอบต่อรอบ                              */
/* ------------------------------------------------------------------ */

/**
 * แถวเดียวของ "งานที่ถูกตัดจากช่วง MA นี้" — ดูได้จากป๊อปอัพ `/systems`
 * และ drill-down ของรายงาน view "ตามบริษัท"
 */
export interface PeriodIssue {
  id: number;
  issueNumber: string | null;
  title: string;
  taskType: "bug" | "ma" | "requirement" | null;
  /** ชั่วโมงของงานนี้ (ปัด 1 ตำแหน่ง) */
  hours: number;
  /** ISO datetime ที่กรอกชั่วโมง — `null` = ข้อมูลก่อนระบบ (ไม่ระบุรอบ) */
  deductedAt: string | null;
  statusName: string | null;
  assigneeName: string | null;
  /** งานหลังวันหมดอายุของสัญญา — ไม่ตัด MA (จอโชว์ "—" แทนชั่วโมง) */
  afterExpiry?: boolean;
}

/**
 * `GET /apps/:id/companies/:recordId/usage` — สรุปของ **1 รอบ**
 *
 * `pairUsedHours` = "ใช้ไป" ระดับคู่ (ตลอดเวลา) — **ตัวเดียวกับที่ตารางโชว์อยู่**
 * ส่วน `periodUsedHours` เป็นส่วนของรอบนี้ ซึ่งบวกทุกรอบ + `unattributedHours`
 * ต้องได้เท่ากับ `pairUsedHours` เสมอ (เซิร์ฟเวอร์คุมด้วยเทสต์ invariant)
 */
export interface PeriodUsage {
  recordId: number;
  appId: number;
  companyId: number;
  /** ลำดับรอบในคู่นี้ (ตรงกับ "รอบที่ N" ในแท็บประวัติ) */
  round: number;
  kind: "renew" | "buy";
  startedAt: string | null;
  expiresAt: string | null;
  maHours: number | null;
  pairUsedHours: number;
  periodUsedHours: number;
  /** ชั่วโมงที่ไม่รู้ว่ากรอกตอนไหน (ข้อมูลก่อนระบบ) — pair-level */
  unattributedHours: number;
  /** สูตร MA ล้วน (ใช้กับ "ใช้ไป/คงเหลือ" เหมือนเดิม) */
  count: number;
  issues: PeriodIssue[];
  /** จำนวนงานที่จะโชว์ในป๊อปอัพ (ทุกประเภทที่เสร็จแล้ว + กรอกเวลาแล้ว) */
  listedCount?: number;
  /** รายการงานที่จะโชว์ในป๊อปอัพ (ทุกประเภท) — คนละชุดกับ `issues` */
  listedIssues?: PeriodIssue[];
  /** จำนวนงานหลังหมดอายุ — โชว์เป็น "รายการช่วงหมดอายุ" */
  afterExpiryCount?: number;
  /** รายการหลังหมดอายุ (ไม่ตัด MA) */
  afterExpiryIssues?: PeriodIssue[];
  listedPage?: number;
  listedLimit?: number;
  listedTotalPages?: number;
  afterExpiryPage?: number;
  afterExpiryLimit?: number;
  afterExpiryTotalPages?: number;
}

/**
 * จำนวนงานแยกตาม type ของ **คู่ แอป×บริษัท** — 4 ช่องคงที่
 * (`none` = ยังไม่ระบุ / `task_type IS NULL`) · **ไม่กรอง type ตอนนับ** และ
 * **ไม่ต้องเคยกรอกเวลา** จึงต่างจาก `count` ซึ่งเป็นสูตร MA ล้วน
 */
export interface TaskTypeCounts {
  bug: number;
  ma: number;
  requirement: number;
  none: number;
}

/** คีย์ของ `TaskTypeCounts` — `none` = "ไม่ระบุประเภทงาน" */
export type TaskTypeKey = IssueTaskType | "none";

/** `GET /apps/usage-counts?recordIds=` — นับอย่างเดียว ไม่โหลดรายการ (ยิงครั้งเดียวต่อหน้า) */
export interface UsageCount {
  recordId: number;
  count: number;
  periodUsedHours: number;
  /**
   * **ระดับคู่** (ไม่ผูกกับรอบ) → ค่าเดียวกันทุกรอบของคู่เดียวกัน ·
   * รายงานโชว์เฉพาะ**แถวล่าสุดของคู่** (`isLatestOfPair`) เพื่อไม่ให้ตัวเลข
   * ซ้ำทุกรอบ · `optional` — deploy ที่ web เร็วกว่า api จะยังไม่มี field นี้
   * → ฝั่งจอต้องโชว์ `—` ห้ามเดาเป็น 0
   */
  byType?: TaskTypeCounts;
  /**
   * จำนวนงานที่จะโชว์ในป๊อปอัพ (ทุกประเภทที่เสร็จแล้ว + กรอกเวลาแล้ว) ·
   * `optional` เผื่อ web deploy เร็วกว่า api → โชว์ `—` ห้ามเดาเป็น 0
   */
  listedCount?: number;
  /** จำนวนงานหลังหมดอายุของรอบล่าสุด — ใช้สร้าง "รายการช่วงหมดอายุ" ในรายงาน */
  afterExpiryCount?: number;
}

/**
 * ทำป้ายตัวนับ "ประเภทงาน" (บั๊ก → MA → Requirement → ไม่ระบุ) — โชว์เฉพาะช่อง
 * ที่ > 0 · รู้ค่าแต่ทุกช่องเป็น 0 → `["0"]` (รู้จริงว่าเป็น 0 ต่างจาก "ดึงไม่
 * ได้") · `counts` หาย/ยังไม่มา → `[]` ให้ caller โชว์ `—` / `…` เอง
 *
 * ⚠️ **ตอนนี้ยังไม่มีใครเรียก** — คอลัมน์ "ประเภทงาน" ของรายงานถูกถอดออก
 * (ผู้ใช้สั่งไม่ให้แสดง) และบรรทัดสรุปที่เคยย้ายไปในแถวที่กางก็ถูกถอดออก
 * ด้วย → ตัวนับนี้ไม่ถูกแสดงที่ไหนใน `/reports` แล้ว · **เก็บไว้**เผื่อนำ
 * ตัวนับกลับมา (ข้อมูล `byType` ยังมาครบจาก `usage-counts` — ถึงตอนนั้นแค่เรียก
 * ฟังก์ชันคู่นี้คืน 1 บรรทัด) · คู่กับ `taskTypeLabels()` ด้านล่าง (จอ/ไฟล์
 * ห้ามต่างกัน)
 */
export function taskBreakdownParts(
  counts: TaskTypeCounts | undefined,
  labels: Record<TaskTypeKey, string>,
): string[] {
  if (!counts) return [];
  const order: TaskTypeKey[] = ["bug", "ma", "requirement", "none"];
  const parts = order
    .filter((key) => (counts[key] ?? 0) > 0)
    .map((key) => `${labels[key]} ${counts[key]}`);
  return parts.length > 0 ? parts : ["0"];
}

/**
 * ป้าย 4 ช่องของ `TaskTypeCounts` — **ที่เดียวที่สร้างป้ายชุดนี้** (ป้ายมาจาก
 * `Boards.taskType.*` และ `Boards.detail.taskTypeUnset` ที่มีครบทั้ง th/en อยู่แล้ว)
 *
 * ⚠️ **ตอนนี้ยังไม่มีใครเรียก** — ดูเหตุผลที่ `taskBreakdownParts()` ข้างบน
 * (คอลัมน์ + บรรทัดสรุป "ประเภทงาน" ถูกถอดจาก `/reports` แล้ว) · **เก็บไว้**
 * ให้จอ กับ CSV/PDF สร้างป้ายชุดเดียวกันได้ทันทีที่นำตัวนับกลับมา
 */
export function taskTypeLabels(t: (key: string) => string): Record<TaskTypeKey, string> {
  return {
    bug: t("taskType.bug"),
    ma: t("taskType.ma"),
    requirement: t("taskType.requirement"),
    none: t("detail.taskTypeUnset"),
  };
}

/** รายการจริงของรอบ — เรียกตอนผู้ใช้กดเปิดดู (ไม่โหลดตอนเปิดหน้า) */
/** `GET /apps/:id/companies/:recordId/usage` — สถานะฝั่ง UI ของรายการที่กางอยู่ */
export type DeductionState =
  | { status: "loading" }
  | { status: "error" }
  | { status: "ready"; data: PeriodUsage };

export async function fetchPeriodUsage(
  appId: number,
  recordId: number,
  page = 1,
  limit = 20,
): Promise<PeriodUsage> {
  return apiFetch<PeriodUsage>(
    `/apps/${appId}/companies/${recordId}/usage?page=${page}&limit=${limit}`,
    {},
    getToken(),
  );
}

/**
 * จำนวนรายการที่ถูกตัดของหลายๆ รอบในคำสั่งเดียว — คอลัมน์ "รายการที่ตัด"
 * ของรายงาน (นับทั้งหน้าพร้อมกัน ไม่ใช่ยิงต่อแถว)
 */
export async function fetchUsageCounts(recordIds: number[]): Promise<UsageCount[]> {
  if (recordIds.length === 0) return [];
  const qs = recordIds.join(",");
  return apiFetch<UsageCount[]>(`/apps/usage-counts?recordIds=${qs}`, {}, getToken());
}

export async function checkApp(id: number): Promise<{ canDelete: boolean; issueCount: number }> {
  return apiFetch<{ canDelete: boolean; issueCount: number }>(`/apps/${id}/check`, {}, getToken());
}

export async function deleteApp(id: number): Promise<{ deleted: boolean }> {
  return apiFetch<{ deleted: boolean }>(`/apps/${id}`, { method: "DELETE" }, getToken());
}
