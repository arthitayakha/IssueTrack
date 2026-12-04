/**
 * กฎอายุแอป **ฝั่ง client** — ทุกอย่างในไฟล์นี้เป็น pure function ไม่แตะ API
 * ใช้ร่วมกันโดยฟอร์มรายละเอียดแอป (`AppFormDialog` — หน้า `/systems`) และตาราง
 * ละเอียดหน้า `/systems` — เก็บไว้ที่เดียวเพื่อไม่ให้ฟอร์มกับตารางคำนวณต่างกัน
 */

/** สถานะอายุทั้ง 5 — ต้องตรงกับ `AppExpiryStatus` ฝั่งเซิร์ฟเวอร์ */
export type ExpiryStatus = "none" | "normal" | "expiring_soon" | "critical" | "expired";

/** key ใน namespace `Settings` สำหรับ label ของแต่ละสถานะ */
export type ExpiryLabelKey =
  | "expiryNone"
  | "expiryNormal"
  | "expiryExpiringSoon"
  | "expiryCritical"
  | "expiryExpired";

/** key ที่ `expiryChipLabel()` คืนได้ — 5 สถานะ + 2 key ที่มี `{n}` ต่อท้าย */
export type ExpiryChipLabelKey = ExpiryLabelKey | "expiryExpiringSoonDays" | "daysExpired";

/**
 * label ของชิป — เรียกด้วย `t(key, { n: n ?? 0 })` ก็ได้ (next-intl โยนค่า
 * ที่ message ไม่ได้ใช้ทิ้งเอง จึงไม่ต้องแตก branch ที่หน้าจอ)
 */
export interface ExpiryChipLabel {
  key: ExpiryChipLabelKey;
  /** จำนวนวันของ key ที่มี `{n}` — `undefined` = key นั้นไม่ใช้ตัวเลข */
  n?: number;
}

/**
 * ต้องตรงกับ `EXPIRY_WARNING_DAYS` / `EXPIRY_CRITICAL_DAYS` ใน
 * `AppExpiryService` — ค่าสองตัวนี้ถูกจำลองฝั่ง client เพื่อให้ chip ใน
 * ฟอร์มอัปเดตทันทีที่ผู้ใช้เลือกวันที่ (ฝั่งเซิร์ฟเวอร์ยังเป็นคนตัวจริง)
 */
export const EXPIRY_WARNING_DAYS = 30;
export const EXPIRY_CRITICAL_DAYS = 7;

/** วันนี้แบบ local (Y/M/D) — กันไม่ให้เลื่อนวันผิดฝั่งเหมือนฝั่งเซิร์ฟเวอร์ */
export function todayLocalIso(): string {
  const now = new Date();
  const month = String(now.getMonth() + 1).padStart(2, "0");
  const day = String(now.getDate()).padStart(2, "0");
  return `${now.getFullYear()}-${month}-${day}`;
}

/**
 * วันที่เหลือจากวันนี้ (local) ถึง `value` — `null` = ไม่ได้กรอกวันที่
 * ตัวเลขเดียวกับที่เซิร์ฟเวอร์ใช้ตัดสินสถานะและเขียนในข้อความแจ้งเตือน
 */
export function daysLeftIso(value: string): number | null {
  if (!value) return null;
  return Math.round(
    (Date.parse(`${value}T00:00:00Z`) - Date.parse(`${todayLocalIso()}T00:00:00Z`)) /
      86_400_000,
  );
}

/**
 * สถานะอายุจากวันที่ในฟอร์ม — กฎเดียวกับเซิร์ฟเวอร์ (นับวันตามปฏิทิน):
 * ไม่มีวันที่ → ไม่กำหนด · ติดลบ → หมดอายุ · ≤7 → `critical` · ≤30 → `expiring_soon`
 */
export function previewExpiryStatus(expiresAt: string): ExpiryStatus {
  const left = daysLeftIso(expiresAt);
  if (left === null) return "none";
  if (left < 0) return "expired";
  if (left <= EXPIRY_CRITICAL_DAYS) return "critical";
  if (left <= EXPIRY_WARNING_DAYS) return "expiring_soon";
  return "normal";
}

/** key ของ label — เรียกเป็น `t(expiryLabelKey(status))` เพื่อไม่ผูกกับ namespace */
export function expiryLabelKey(status: ExpiryStatus): ExpiryLabelKey {
  switch (status) {
    case "expiring_soon":
      return "expiryExpiringSoon";
    case "critical":
      return "expiryCritical";
    case "expired":
      return "expiryExpired";
    case "normal":
      return "expiryNormal";
    default:
      return "expiryNone";
  }
}

/**
 * label ของชิป "สถานะอายุ" — **ตัดสินจาก "วันเหลือ" ล้วน** (ใช้ `status` เฉพาะ
 * ตอนไม่มีวันที่) เพราะผู้ใช้อ่านจำนวนวันมากกว่าคำว่าสถานะ:
 *
 * - ไม่มีวันที่ → label ของ `status` (ไม่กำหนด / ปกติ)
 * - เกินวันมาแล้ว → `หมดอายุแล้ว {n} วัน`
 * - หมดอายุวันนี้พอดี (0 วัน) → `หมดอายุแล้ว`
 * - 1–30 วัน → `เหลือ {n} วัน ใกล้หมดอายุ` (รวมช่วง ≤7 วันที่เคยโชว์ "วิกฤต")
 * - มากกว่า 30 วัน → `ปกติ`
 *
 * ฟอร์มกับตาราง (`AppFormDialog` กับตาราง `/systems`) เรียกตัวนี้ร่วมกัน — กัน
 * คำนวณต่างกันคนละที่ ซึ่งเป็นที่มาของชิป "วิกฤต" ในฟอร์มที่ไม่ตรงกับตาราง
 */
export function expiryChipLabel(
  status: ExpiryStatus,
  daysLeft: number | null,
): ExpiryChipLabel {
  if (daysLeft === null) return { key: expiryLabelKey(status) };
  if (daysLeft < 0) return { key: "daysExpired", n: -daysLeft };
  if (daysLeft === 0) return { key: "expiryExpired" };
  if (daysLeft <= EXPIRY_WARNING_DAYS) return { key: "expiryExpiringSoonDays", n: daysLeft };
  return { key: "expiryNormal" };
}

/** สีของ chip สถานะอายุ — เขียว→น้ำเงิน→ส้ม→แดง (ไล่ตามความรุนแรง) */
export function expiryColor(
  status: ExpiryStatus,
): "default" | "info" | "success" | "warning" | "error" {
  switch (status) {
    case "expiring_soon":
      return "info";
    case "critical":
      return "warning";
    case "expired":
      return "error";
    case "normal":
      return "success";
    default:
      return "default";
  }
}

/** A date-aware color for table displays where today is already expired. */
export function expiryColorForDays(
  status: ExpiryStatus,
  daysLeft: number | null,
): "default" | "info" | "success" | "warning" | "error" {
  if (daysLeft !== null && daysLeft <= 0) return "error";
  return expiryColor(status);
}

/**
 * โครงของแถวแอปที่ `isMaExpired()` ต้องอ่าน — **เฉพาะธง**ที่เซิร์ฟเวอร์คำนวณ
 * ให้ (ไม่อ่าน `companies` อีกแล้ว: `viewer-scope.ts` สั่งไม่ให้คืนแถวสัญญา
 * ของลูกค้าจาก `GET /apps` จึงไม่มีวันอ่านวันที่จากฝั่ง web ได้อีก)
 */
interface ExpirableApp {
  /**
   * คู่ "แอป × บริษัทของผู้เรียก" หมดอายุแล้วหรือยัง — `AppsService.findAll`
   * คำนวณจาก `expiresAt` ของ**ช่วงล่าสุด**ของคู่ แล้วคืนเป็น boolean เดียว
   */
  maExpired?: boolean;
}

/**
 * **บล็อกแจ้งปัญหาเมื่อสัญญา MA หมดอายุ** (`/issues/new`) — ชั่วคราวตาม
 * คำสั่ง "บล็อกไว้ก่อน แล้วค่อยไปถามพี่" สวิตช์เปิด/ปิดอยู่ที่
 * `MA_EXPIRED_BLOCKS_REPORT` ในหน้าฟอร์ม
 *
 * **Fail-open เสมอ** — สงสัย = ไม่บล็อก:
 *
 * - `undefined` (payload ถูก strip / endpoint อื่น) → `false`
 * - สตาฟฟ์ (ไม่ใช่ลูกค้า) / ไม่มีบริษัท / ไม่มีแถวคู่ / ไม่กรอกวันหมดอายุ →
 *   เซิร์ฟเวอร์ส่ง `false` มาเอง
 * - ช่วงเก่าหมดอายุแต่เพิ่งต่ออายุ → เซิร์ฟเวอร์ดู**ช่วงล่าสุดเท่านั้น**
 *
 * เหตุผลที่ต้องเป็นธงจากเซิร์ฟเวอร์ (ไม่ใช่การกรอง `companies` ฝั่ง web แบบ
 * เดิม): `GET /apps` ของลูกค้าถูกตัด `companies` ทิ้งหมดเพื่อไม่ให้ขุดอ่าน
 * สัญญาบริษัทอื่นได้ — การบล็อกนี้จึงเป็น "ข้อยกเว้นเดียว" ที่ส่งกลับมา
 * (แค่ true/false ไม่มีวันที่/ชั่วโมง) · วันหมดอายุ**วันนี้พอดี = บล็อก**
 * (`<= 0`) ตรงชิป "หมดอายุแล้ว" กับปุ่ม "ต่ออายุ" ฝั่ง `/systems`
 */
export function isMaExpired(app: ExpirableApp | null | undefined): boolean {
  return app?.maExpired === true;
}

/**
 * `2026-12-04` (a DATE column) or an ISO datetime → `4 ธ.ค. 2026`. A bare date
 * is parsed as *local* midnight so it never slides back a day in UTC+7, the
 * same rule the API uses when it formats `app_companies.expires_at`.
 */
export function formatDay(value: string, locale: string): string {
  const date = new Date(value.length === 10 ? `${value}T00:00:00` : value);
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleDateString(locale, {
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
}
