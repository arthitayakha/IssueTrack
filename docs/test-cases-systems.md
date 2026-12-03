# เทสเคส Manual — หน้าข้อมูลระบบ (/systems)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `apps/api/src/modules/apps/apps.controller.ts` · `apps/api/src/modules/apps/apps.service.ts` · `apps/api/src/modules/apps/ma-attribution.ts` · `apps/api/src/modules/apps/ma-usage.service.ts` · `apps/api/src/modules/apps/app-expiry.service.ts` · `apps/web/src/app/[locale]/systems/page.tsx` · `apps/web/src/components/renew-form-dialog.tsx` · `apps/web/src/components/buy-hours-dialog.tsx` · `apps/web/src/components/system-detail-dialog.tsx` · `apps/web/src/components/system-deductions-view.tsx`
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน
> **ขอบเขต:** การจัดการสัญญา (app × company) — **MA depleted rule/notification** อยู่ใน `test-cases-automation-and-board.md` (TS09) และ `test-cases-notifications.md` (NT05) ไม่ทำซ้ำ

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456` ทุกบัญชี)

| บทบาท | อีเมล | สิทธิ์ในหน้านี้ |
| --- | --- | --- |
| admin | `arthitayakha@gmail.com` (id 1) · `admin@gmail.com` (id 24) | `system.*` ครบ — แก้/ต่ออายุ/ซื้อ/ย้อน/ลบ/ยกเลิกสัญญาได้ |
| customer | `arthitaya@gmail.com` (id 2) | **`system.view` อย่างเดียว** — อ่านสัญญาของบริษัทตัวเองเท่านั้น; ปุ่มเขียนทุกตัวไม่โชว์ และ API ตอบ 403 |
| programmer | `programmer@gmail.com` | ไม่มี `system.view` (ตำแหน่ง Frontend) — เข้าหน้าไม่ได้ |

> ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401)

### 0.2 ข้อเท็จจริงที่ต้องรู้

1. **1 แถวในตาราง = 1 คู่ `app × company` (ช่วงล่าสุด)** — ประวัติอยู่ในป๊อปอัพแท็บ "ประวัติการต่ออายุ"; `recordId` เป็นแค่ตัวชี้ (แถวใดของคู่ก็ใช้ได้)
2. **ต่ออายุ (`renew`)** = append แถวใหม่ วันที่ใหม่ `expiryStatus/expiryNotified` รีเซ็ตเป็น `none`; **ซื้อชม. (`buy`)** = append แถววันที่เดิม + `kind='buy'` + expiry status **คัดลอกจากแถวก่อน** (ไม่งั้นแจ้งเตือนวันเดิมซ้ำ)
3. **ทบชั่วโมง**: renew ทบเฉพาะ "รอบที่ 1" (และต้องต่อภายใน 1 ปีหลังวันหมดอายุเดิม — เกิน → 400); buy ทบทุกครั้ง = `MA − ใช้ไป` ของแถวก่อน; `carriedHours` เก็บลง DB เพื่อแสดงผล
4. **"ใช้ไป" เป็นรายรอบ** — `usage-counts` ผูกชั่วโมงด้วย `actual_fix_at` + `pickPeriodId()` (แถวที่มีอยู่ตอนกรอกเวลา); `Σ ทุกรอบ + unattributed = ของคู่`
5. **ยกเลิกรายการ (`removePeriod`)** = ลบ **แถวล่าสุดแถวเดียว** (LIFO) — ต้องมี ≥ 2 แถว, ต้องเป็นแถวใหม่สุด, และยังไม่มีชั่วโมงถูกหัก (ไม่งั้น 400)
6. **ถังขยะ (`removeRecord`)** = ลบ **ทุกแถวของคู่** แต่ไม่ลบตัวแอป (ตัวแอปลบที่ `/master-data` แท็บแอป); `issues` ไม่เกี่ยว (FK ชี้ `apps`)
7. **`cancelContract` / `restoreContract`** = stamp/l้าง `cancelled_at` ทุกแถวของคู่ — ไม่ลบข้อมูล; ทุกแหล่งแจ้งเตือนของคู่ข้ามไปทันที
8. **ขอบเขตลูกค้า** (`viewer-scope.ts`): `GET /systems` เฉพาะคู่ของ `users.company_id`; `GET /apps` ตัด `companies`; `usage-counts` ตัด recordId ต่างบริษัท; `periodUsage` ตอบ 404 สำหรับ record ต่างบริษัท (payload มีชื่องาน)
9. **ปุ่ม "ต่ออายุ"** เฉพาะแถวที่หมดอายุแล้ว (`expiryStatus === "expired"` หรือ daysLeft ≤ 0) — หน้าต่าง ≤30 วันถูกยกเลิกแล้ว
10. **ปุ่ม "ซื้อชั่วโมง"** เฉพาะแถวที่ `ma − used ≤ 0` **และยังไม่หมดอายุ** — แถวหมดอายุมีแค่ "ต่ออายุ"

---

## SY01 — การเข้าถึง / ขอบเขตข้อมูล

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / scope | Access | SY01_TC001 | แอดมินเห็นทุกบริษัท | 1. ล็อกอิน `arthitayakha@gmail.com`<br>2. เปิด `/systems` | มี ≥ 2 บริษัทมีสัญญา | ตารางโชว์ทุกคู่ (app × company) พร้อมวันที่/MA/ชิปสถานะ | No Run |
| systems / scope | Access | SY01_TC002 | ลูกค้าเห็นเฉพาะบริษัทตัวเอง | 1. ล็อกอิน `arthitaya@gmail.com`<br>2. เปิด `/systems`<br>3. ยิง `GET /systems` ตรง ๆ | ลูกค้าผูก `company_id` | เห็นเฉพาะสัญญาของบริษัทตัวเอง; ไม่มีปุ่มเพิ่ม/แก้/ลบ/ต่ออายุ/ซื้อ/ย้อน/ลบรายการ | No Run |
| systems / scope | Access | SY01_TC003 | ลูกค้าไม่มีบริษัท → ตารางว่าง | 1. ใช้บัญชีลูกค้าที่ `company_id = NULL`<br>2. เปิด `/systems` | — | ข้อความ `Settings.noCompany` ("บัญชีของคุณยังไม่ได้ผูกกับบริษัท") + ไม่ยิง reconcile ของบริษัทอื่น | No Run |
| systems / scope | Access | SY01_TC004 | บริษัทไม่มีสัญญา → ข้อความเฉพาะ | 1. ลูกค้าที่ผูกบริษัทแต่ไม่มีแถว `app_companies`<br>2. เปิด `/systems` | — | `Settings.noRowsOwn` ("ยังไม่มีข้อมูลระบบสำหรับบริษัทของคุณ") | No Run |
| systems / scope | Second door | SY01_TC005 | `GET /apps` ตัด companies ของลูกค้า | 1. ลูกค้ายิง `GET /apps` (ไม่ส่ง `mine`)<br>2. ดู `companies` ใน response | — | ได้ชื่อแอปครบ แต่ `companies: []` เสมอ (อ่านวันที่/MA ของบริษัทอื่นไม่ได้); `/systems` เป็นทางเดียวของตัวเอง | No Run |
| systems / scope | Second door | SY01_TC006 | usage-counts ตัด record ต่างบริษัท | 1. ลูกค้ายิง `GET /apps/usage-counts?recordIds=<ของบริษัทอื่น>`<br>2. ยิง `GET /apps/{id}/companies/{recordId}/usage` ของบริษัทอื่น | — | 1. ไม่มีแถวของ record นั้น (ตัด ≠ คืน 0)2. 404 (payload มีชื่อ/เลขงาน) | No Run |
| systems / scope | Permission | SY01_TC007 | ลูกค้าพยายามเขียนตรง ๆ → 403 | 1. ลูกค้ายิง `POST /apps/:id/companies/:recordId/renew`, `/buy-hours`, `DELETE .../period`, `DELETE .../companies/:recordId` | — | ทุก route ตอบ 403 (`system.update` / `system.delete`) | No Run |

---

## SY02 — สร้าง / แก้ / ลบข้อมูลสัญญา

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / CRUD | Add | SY02_TC001 | เพิ่มคู่แอป×บริษัท | 1. แอดมินกด "+ เพิ่มข้อมูล"<br>2. เลือกแอป/บริษัท วันที่เริ่ม–หมด + MA<br>3. บันทึก | มี app + company | แถวใหม่โผล่ในตาราง; วันที่กลับด้าน → 400 (`expiresAt must be later than startedAt`); คู่ซ้ำ → 409 | No Run |
| systems / CRUD | Edit | SY02_TC002 | แก้ MA แล้ว latch รีเซ็ต | 1. ให้ pair แจ้ง `ma_depleted` แล้ว (latch ตั้ง)<br>2. แก้ MA ให้มากขึ้นผ่าน `PATCH /apps/:id/companies/:recordId` | — | `ma_notified_at` ถูกล้าง → รอบถัดไปที่หมดแจ้งใหม่ได้ | No Run |
| systems / CRUD | Delete app | SY02_TC003 | ลบแอปที่มีงานปกติ → บล็อก | 1. แอป A มีการ์ดปกติ ≥<br>2. 1<br>3. กด 🗑 ในแท็บแอป `/master-data` | — | ป๊อปอัพขึ้น `Settings.deleteAppInUse` (ข้อความของแอป) + ปุ่มลบถูกซ่อน — **การ์ดในถังขยะไม่นับ** (`deletedAt: IsNull()`) | No Run |
| systems / CRUD | Delete pair | SY02_TC004 | ถังขยะลบทั้งคู่พร้อมประวัติ | 1. คู่หนึ่งมี 3 แถว (renew + buy + renew)<br>2. กด 🗑 ที่แถวล่าสุด | — | กล่องยืนยัน `Settings.deleteRecordConfirmMessage` ("…พร้อมประวัติทั้งหมด 3 รายการ") → ลบทั้ง 3 แถว; ตัวแอป**ไม่หาย**; คู่อื่น/แอปอื่นไม่กระทบ | No Run |
| systems / CRUD | Delete pair | SY02_TC005 | ลบคู่ที่เป็นแถวเดียว | 1. คู่ที่มีแถวเดียว กด 🗑 | — | ลบได้ (ต่างจาก "ยกเลิกรายการ" ที่ต้องมี ≥ 2) | No Run |
| systems / CRUD | Json | SY02_TC006 | แอปไม่มีงาน → ลบได้แล้ว FK ตั้งค่า | 1. แอป A ไม่มีงานปกติ<br>2. ลบ<br>3. ดูการ์ดในถังขยะที่เคยชี้แอป A | — | ลบแอปสำเร็จ; การ์ดที่เหลือย้ายไป "ไม่มีแอป" (`ON DELETE SET NULL`) | No Run |

---

## SY03 — ต่ออายุ (Renew)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / renew | Button | SY03_TC001 | ปุ่มโชว์เฉพาะแถวหมดอายุ | 1. มีแถว `expiring_soon` (เหลือ 7 วัน), แถว `expired`<br>2. ดูปุ่ม "ต่ออายุ" | — | แถว 7 วัน **ไม่มี**ปุ่ม (หน้าต่าง ≤30 วันถูกยกเลิก); แถวหมดอายุมีปุ่ม | No Run |
| systems / renew | Form | SY03_TC002 | ฟอร์ม prefill เฉพาะวันที่ ไม่ prefill MA | 1. เปิดฟอร์มต่ออายุของแถวรอบที่ 1 ที่เหลือ 20 ชม. | — | ช่องวันที่ได้ค่าแนะนำ; **ช่อง MA ว่างเปล่าเสมอ** (ไม่เอาตัวเลขเก่ามาใส่) | No Run |
| systems / renew | Carry | SY03_TC003 | รอบแรก + ยังไม่หมดอายุ → ทบ | 1. รอบที่ 1 MA 60 ใช้ไป 20<br>2. เหลือ<br>3. 40<br>4. ต่ออายุกรอก MA = 50 | usage ready | ฟอร์มโชว์ `Settings.renewCarryOver` ("คงเหลือจากช่วงแรก 40 … ทบรวมเป็น 90"); บันทึก → แถวใหม่ `maHours = 90`, `carriedHours = 40`; ตาราง "คงเหลือ" ของรอบใหม่ = 90 (ใช้ไป 0) | No Run |
| systems / renew | Carry | SY03_TC004 | รอบที่ 2 เป็นต้นไปไม่ทบ | 1. ต่ออายุรอบที่ 2 จากแถวที่เหลือ 30 ชม. | — | ข้อความ `Settings.renewNoCarryLater` โชว์; `carriedHours = NULL` — ไม่ว่าเหลือเท่าไรก็ไม่ทบ | No Run |
| systems / renew | Carry | SY03_TC005 | รอบแรกแต่ใช้หมด → ไม่ทบ | 1. รอบที่ 1 MA 40 ใช้ไป 40<br>2. เหลือ 0; เปิดฟอร์ม | — | `Settings.renewNoCarry`; บันทึกไม่ทบ | No Run |
| systems / renew | Validation | SY03_TC006 | ต่อช้าเกิน 1 ปี + ทบ → 400 | 1. แถวก่อนหมดอายุ 2024-01-01; ต่ออายุ `startedAt = 2025-01-02` โดยส่ง `carriedHours > 0` | — | 400 "carried hours require a renewal within 1 year…"; วันครบ 1 ปีพอดี (`2025-01-01`) **ยังได้**; ไม่ส่ง carried → ต่อช้าได้ปกติ | No Run |
| systems / renew | Validation | SY03_TC007 | วันที่กลับด้าน / MA ผิด → 400 | 1. `expiresAt <= startedAt`<br>2. `maHours` ติดลบ/ไม่ใช่จำนวนเต็ม<br>3. `carriedHours < 0` หรือ `> maHours` | — | ทุกเคส 400 พร้อมข้อความที่อ่านได้ (`expiresAt must be later than startedAt` / `maHours is required` / `carriedHours…`) | No Run |
| systems / renew | Loading | SY03_TC008 | ขณะโหลด usage → ปุ่มบันทึก disabled | 1. เปิดฟอร์มตอน `usageStatus = loading`<br>2. รอโหลดเสร็จ | — | 1. ปุ่มบันทึก disabled (ไม่งั้น used อ่านเป็น 0 → ทบผิด)2. `error` → บันทึกได้แต่โชว์ `renewUsageUnknown` (ไม่ทบ) | No Run |
| systems / renew | Effect | SY03_TC009 | ต่ออายุแล้วแถวเก่ายังอยู่ในประวัติ | 1. ต่ออายุ<br>2. เปิดแท็บ "ประวัติการต่ออายุ" | — | แถวใหม่เป็น `renew` วันที่ใหม่ + `app_renewed` notification; แถวเก่ายังอยู่ (append ไม่เขียนทับ); วันที่/MA/chip ในป๊อปอัพใช้ **recordId สูงสุด** ไม่ใช่ `.find()` ตัวแรก | No Run |

---

## SY04 — ซื้อชั่วโมง MA (Buy hours)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / buy | Button | SY04_TC001 | ปุ่มโชว์เฉพาะคงเหลือ ≤ 0 และยังไม่หมดอายุ | 1. มีแถวเหลือ 0 (ยังไม่หมดอายุ) + แถวหมดอายุ + แถวเหลือ<br>2. 10<br>3. ดูปุ่ม "ซื้อชั่วโมง" | `usageStatus = ready` | แถวเหลือ 0 มีปุ่ม / แถวหมดอายุมีแค่ "ต่ออายุ" / แถวเหลือ 10 ไม่มีปุ่ม (ซื้อแล้วหายเองเพราะแถวใหม่ใช้ไป 0) | No Run |
| systems / buy | Form | SY04_TC002 | ฟอร์มโชว์ 3 ตัวเลข + preview | 1. เปิดฟอร์มซื้อของแถวที่ MA 40 ใช้ไป 40 (เหลือ 0)<br>2. พิมพ์ 40<br>3. กด +10/+20/+<br>4. 50<br>5. ดู preview | — | กล่องสรุป MA/ใช้ไป/คงเหลือตรงกับตาราง; preview "MA หลังซื้อ = 40 + ทบ(0) = 40" และ "คงเหลือหลังซื้อ = 40"; ปุ่ม +10/+20/+50 เพิ่มจำนวน; **ไม่พิมพ์ข้อความ carry 0** (key `buyNoCarry` เก็บไว้ไม่ใช้) | No Run |
| systems / buy | Carry | SY04_TC003 | ซื้อทบทุกครั้ง | 1. แถว MA 60 ใช้ไป 20<br>2. เหลือ 40; ซื้อ 40<br>3. แถวใหม่ MA =<br>4. 80<br>5. ซื้ออีก 20 จากแถวที่ใช้ไป 5<br>6. เหลือ 75 | — | 1. แถวใหม่ `maHours = 40 + 40 = 80`, `kind='buy'`, วันที่เดิม, `expiryStatus/expiryNotified` **คัดลอกจากแถวก่อน**2. การซื้อที่ 2 ทบอีก (`20 + 75`) — ต่างจาก renew ที่ทบครั้งเดียว | No Run |
| systems / buy | Validation | SY04_TC004 | carried เกิน MA แถวก่อน → 400 | 1. MA แถวก่อน = 40 แต่ส่ง `carriedHours = 41` | — | 400 (`carriedHours cannot exceed…` ตาม `requireCarriedHours`); ไม่ส่ง/ส่ง 0 = ไม่ทบ → `NULL` | No Run |
| systems / buy | Loading | SY04_TC005 | ปุ่มบันทึก disabled ตอนโหลด usage | 1. เปิดฟอร์มขณะ `usageStatus = loading` | — | ปุ่ม disabled; `error` → บันทึกได้โดยไม่ทบ + `buyHoursUsageUnknown` | No Run |
| systems / buy | Effect | SY04_TC006 | ซื้อแล้วกระดิ่ง ma_depleted เงียบ | 1. แถวเดิมแจ้งไปแล้ว (latch)<br>2. ซื้อ 40<br>3. แถวใหม่ใช้ไป<br>4. 0<br>5. กรอกเวลา MA 1 ชม. | — | แถวใหม่ไม่ ring ทันที (ใช้ไป 0); หลังกรอก 1 ชม. ยังไม่เกินโควต้า → ไม่ ring (ใน `test-cases-automation-and-board.md` TS09 ทดสอบตอนหมดจริง) | No Run |

---

## SY05 — ยกเลิกรายการ (Undo) / ยกเลิก–เปิดสัญญา

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / undo | Toast button | SY05_TC001 | Toast หลังบันทึกมีปุ่ม "ยกเลิกรายการ" 8 วิ | 1. ต่ออายุ/ซื้อชม. สำเร็จ<br>2. ดู toast<br>3. กดปุ่มภายใน 8 วิ | — | toast อยู่ 8 วิ (ปกติ 4 วิ); กด 1 ครั้ง **ไม่ยืนยัน** → แถวที่เพิ่ง append หาย; รอบก่อนกลับเป็น latest ทันที (วันที่/MA/chip โดย `loadApps()` เอง) | No Run |
| systems / undo | History button | SY05_TC002 | ปุ่มในแท็บประวัติ + กล่องยืนยัน | 1. เปิดป๊อปอัพ<br>2. แท็บประวัติ<br>3. แถวล่าสุดที่ยังไม่ใช้ MA<br>4. กด "ยกเลิกรายการ" | — | กล่องยืนยัน `undoConfirmTitle` / `undoConfirmMessage`; กดยืนยัน → `undoSuccess`, ลบแถวเดียว | No Run |
| systems / undo | Used guard | SY05_TC003 | ใช้ MA แล้ว → ไม่มีปุ่ม | 1. แถวล่าสุดมีชั่วโมงถูกหัก ><br>2. 0<br>3. ดูคอลัมน์ Actions ในแท็บประวัติ | — | โชว์ข้อความเทา `Settings.undoUsed` ("ใช้ MA แล้ว") แทนปุ่ม; `usageStatus = null` (โหลด/พัง) → **ช่องว่าง fail-closed** ห้ามเดา 0 | No Run |
| systems / undo | API guard | SY05_TC004 | ย้อนแถวเก่า / แถวเดียว / แถวใช้แล้ว → 400 | 1. `DELETE /apps/:id/companies/:recordId/period` ด้วย recordId = แถวที่ไม่ใช่ใหม่สุด<br>2. คู่ที่มีแถวเดียว<br>3. แถวใหม่สุดที่ใช้ MA แล้ว | — | 1. 400 "Only the newest period can be undone"2. 400 "This is the only period left…"3. 400 "This period already has hours deducted"; แถวของแอปอื่น → 404 | No Run |
| systems / cancel | Contract | SY05_TC005 | ยกเลิกสัญญาทั้งคู่ → เงียบทุกช่องทาง | 1. คู่มี 3 แถว + แจ้งเตือนค้าง<br>2. แอดมินกด "ยกเลิกสัญญา" | — | `cancelled_at` stamp ทุกแถว; ไม่ลบข้อมูล; `reconcile()` / `checkAndNotify()` / repeat `isResolved()` ข้ามคู่ทันที → ไม่มีแถว/อีเมลใหม่; แถวเก่าที่ยังไม่อ่านยังอ่านได้ปกติ | No Run |
| systems / cancel | Contract | SY05_TC006 | เปิดสัญญาอีกครั้ง → กลับสภาพเดิม | 1. จาก SY05_TC005 กด "เปิดสัญญาอีกครั้ง" | — | `cancelled_at` ล้างทุกแถว; วันที่/MA/ประวัติ/latch เดิมกลับมา; **ไม่ยิงกระดิ่งซ้ำทันที** รอ threshold ถัดไป | No Run |

---

## SY06 — รายการที่ตัด / ประวัติ / โดย-report

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / deductions | View | SY06_TC001 | กด "N รายการ" → เปลี่ยนคำในป๊อปอัพเดิม | 1. แอดมินเปิดป๊อปอัพ<br>2. แท็บประวัติ<br>3. กดเซลล์ "2 รายการ" (ข้อความสีดำ) | — | **ไม่มีป๊อปอัพซ้อน** — ป๊อปอัพเดิมเปลี่ยน `DialogTitle` เป็น `← ประวัติการต่ออายุ / รายการที่ N` (ส่วนแรก = ปุ่มย้อนกลับ), ซ่อนแถบ Tabs/หัวการ์ด/ปุ่มต่ออายุ, โชว์หัวข้อ `รายการงานที่ถูกตัด (2 รายการ)` + ตาราง; hover เซลล์มีแค่กรอบเส้นบาง | No Run |
| systems / deductions | Link | SY06_TC002 | เลขงานเป็นลิงก์สีดำเปิดแท็บเดียว | 1. ในมุมมองรายการที่ตัด กดเลขงาน | — | ไป `/boards?issue=<id>` **แท็บเดียว** (ไม่ `target="_blank"` — แท็บใหม่ไม่มี token); ลิงก์สีดำ + ขีดเส้น; unassigned แสดงเป็น chip; seq ref กัน response เก่าทับตอน mount | No Run |
| systems / deductions | Empty | SY06_TC003 | 3 กรณีข้อความว่าง | 1. คู่ไม่เคยมีชั่วโมง<br>2. ชั่วโมงอยู่รอบอื่น<br>3. ไม่มีอะไรตรงเลย | — | 1. `deductionsNoHours`2. `deductionsOtherRounds` (ชี้แท็บประวัติ)3. `deductionsEmpty`; มี `deductionsUnattributed` alert เมื่อ `actual_fix_at IS NULL` | No Run |
| systems / deductions | Invariant | SY06_TC004 | Σ ทุกรอบ + unattributed = ใช้ไปของคู่ | 1. กรอกเวลา MA ก่อน/หลัง renew/buy<br>2. ยิง `GET /apps/usage-counts?recordIds=...` | — | ผลรวม `periodUsedHours` ทุกรอบ + `unattributedHours` === `pairUsedHours` (ตัวเลข "ใช้ไป" เดิมไม่เปลี่ยน); `pickPeriodId()` เลือกแถวที่ `created_at <= actual_fix_at` มากสุด (เสมอ → id มากสุด) | No Run |
| systems / history | Detail | SY06_TC005 | ป๊อปอัพใช้แถวล่าสุดเสมอ | 1. คู่มี 3 แถว (รอบ 1 เก่า + renew + buy)<br>2. เปิดป๊อปอัพดูวันที่/MA/chip | — | ใช้ `recordId` สูงสุด (max) — ไม่ใช่ `.find()` ที่เจอรอบที่ 1 ก่อนเพราะ API เรียง `id ASC` | No Run |
| systems / report | Company view | SY06_TC006 | รายงาน "ตามบริษัท" มีคอลัมน์ประเภท + จำนวนตัด | 1. เปิด `/reports?view=company`<br>2. ดูคอลัมน์ "ประเภท" (`renew`/`buy` chip) และ "รายการที่ตัด"<br>3. เปิด CSV/PDF | — | 1. `kind` chip ตาม `Settings.renew`/`Settings.kindBuy`; แอปไม่ผูกบริษัทโชว์ `—`; คอลัมน์นี้ไม่เรียงลำดับ2. คลิกแถวกางดูรายการ (pattern เดียวกับ assignee)3. CSV/PDF ออกคอลัมน์เดียวกับจอ | No Run |

---

## SY07 — MA / Contract Edge Cases

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| systems / create | App-company pair | SY07_TC001 | บริษัทเดิมกับแอปใหม่ | 1. เปิดข้อมูลระบบ<br>2. เลือกบริษัทที่มีข้อมูลแล้ว<br>3. เลือกแอปที่ยังไม่เคยผูกกับบริษัทนี้<br>4. กรอกวันที่และ MA<br>5. บันทึก | บริษัทเดิมมีข้อมูลกับแอปอื่น | ระบบบันทึกคู่แอป×บริษัทใหม่ได้และแสดงเป็นแถวใหม่ | No Run |
| systems / create | App-company pair | SY07_TC002 | บริษัทใหม่กับแอปเดิม | 1. เลือกแอปที่มีข้อมูลกับบริษัทอื่น<br>2. เลือกบริษัทใหม่<br>3. กรอกข้อมูลที่จำเป็น<br>4. บันทึก | แอปเดิมมีอยู่ในระบบ | ระบบบันทึกคู่ใหม่ได้และไม่ถือว่าเป็นข้อมูลซ้ำ | No Run |
| systems / create | Duplicate | SY07_TC003 | คู่แอปและบริษัทซ้ำกัน | 1. เลือกแอปและบริษัทที่มีคู่ข้อมูลอยู่แล้ว<br>2. กรอกข้อมูล<br>3. กดบันทึก | มีคู่แอป×บริษัทเดิม | ระบบปฏิเสธ Duplicate และแนะนำให้ใช้ Renew/Buy hours ตามข้อความปัจจุบัน | No Run |
| systems / validation | MA hours | SY07_TC004 | ไม่ใส่ชั่วโมง MA | 1. เปิดฟอร์มเพิ่มข้อมูลระบบ<br>2. กรอกแอป บริษัท และวันที่<br>3. เว้นจำนวน MA<br>4. กดบันทึก | เปิดฟอร์มเพิ่มข้อมูล | ระบบแสดง/ไม่แสดง validation ตามกติกาปัจจุบัน และไม่บันทึกข้อมูลผิดรูปแบบ | No Run |
| systems / validation | Start date | SY07_TC005 | ไม่ใส่วันที่เริ่มใช้งาน | 1. กรอกแอป บริษัท และ MA<br>2. เว้นวันที่เริ่มใช้งาน<br>3. กดบันทึก | เปิดฟอร์มเพิ่มข้อมูล | ระบบแจ้งวันที่เริ่มใช้งานตาม validation ปัจจุบัน | No Run |
| systems / validation | Expiry date | SY07_TC006 | ไม่ใส่วันหมดอายุ | 1. กรอกแอป บริษัท MA และวันที่เริ่ม<br>2. เว้นวันหมดอายุ<br>3. กดบันทึก | เปิดฟอร์มเพิ่มข้อมูล | ระบบยอมให้เว้นหรือแจ้ง validation ตามกติกาปัจจุบัน และแสดงค่า “ไม่กำหนด” หากยอมบันทึก | No Run |
| systems / renewal | Carry over | SY07_TC007 | MA เหลือ หมดอายุ และต่อสัญญาครั้งแรก | 1. เตรียมสัญญาเดิมให้มี MA เหลือและหมดอายุ<br>2. กดต่ออายุครั้งแรก<br>3. กรอกวันที่เริ่มใหม่ภายใน 1 ปี<br>4. กรอก MA ของสัญญาใหม่<br>5. บันทึก<br>6. ตรวจ `carriedHours` และยอดรวม | เป็นการต่ออายุครั้งแรกและเริ่มภายใน 1 ปี | ระบบทบ MA ที่เหลือตามกติกาและแสดงยอดรวมถูกต้อง | No Run |
| systems / renewal | Carry over | SY07_TC008 | ต่อใหม่หลังหมดอายุเกิน 1 ปี | 1. เตรียมสัญญาเดิมให้หมดอายุ<br>2. กำหนดวันเริ่มสัญญาใหม่เกิน 1 ปีจากวันหมดอายุเดิม<br>3. เปิดต่ออายุ<br>4. บันทึก<br>5. ตรวจยอดชั่วโมง | ตัวอย่างสัญญาเดิมหมด 1 ธ.ค. 2566 และเริ่มใหม่ 1 ม.ค. 2568 | ระบบไม่ทบชั่วโมงคงเหลือและแสดงข้อความเกินช่วงเวลาทบ | No Run |
| systems / renewal | Cancel then renew | SY07_TC009 | ยกเลิกแล้วต่อใหม่ภายใน 1 ปี | 1. ยกเลิกรายการล่าสุดตามกฎ<br>2. เริ่มต่อสัญญาใหม่ภายใน 1 ปี<br>3. บันทึก<br>4. ตรวจประวัติและยอด MA | มีสัญญาเดิมและเข้าเงื่อนไขการ Undo | ระบบคำนวณการทบตามกติกาปัจจุบันของรอบที่เหลือ | No Run |
| systems / renewal | Cancel then renew | SY07_TC010 | ยกเลิกแล้วต่อใหม่เกิน 1 ปี | 1. ยกเลิกรายการล่าสุด<br>2. กำหนดวันเริ่มใหม่เกิน 1 ปี<br>3. บันทึกการต่ออายุ<br>4. ตรวจยอด MA | เริ่มใหม่เกินช่วงทบ | ระบบไม่ทบชั่วโมงและแสดงข้อความ/ยอดตามกติกา | No Run |
| systems / expiry | Expired with MA | SY07_TC011 | MA เหลือแต่วันหมดอายุหมด | 1. เตรียม MA ให้เหลือมากกว่า 0<br>2. ตั้งวันหมดอายุเป็นอดีต<br>3. เปิด Board และ `/issues/new`<br>4. ตรวจ badge และลองแจ้งปัญหาแต่ละประเภท | ยังไม่ต่อสัญญา | UI แสดงหมดอายุ และการแจ้งปัญหา/ประเภทงานทำตาม expiry guard ปัจจุบัน | No Run |
| systems / board | Outstanding work | SY07_TC012 | MA เหลือแต่มีงานค้างแล้วลากการ์ด | 1. เตรียม MA คงเหลือมากกว่า 0<br>2. สร้าง Issue ที่ยังไม่เสร็จ<br>3. เปิด Board<br>4. ลากการ์ดผ่าน Status ที่เกี่ยวข้อง | มีงานค้างในคู่แอป×บริษัท | การ์ดลากได้หรือถูก guard ตามกฎปัจจุบัน และข้อมูลชั่วโมงไม่ถูกหักผิด | No Run |
| systems / undo | Renew undo | SY07_TC013 | ต่ออายุแล้วกดยกเลิกรายการ | 1. ต่ออายุหรือซื้อชั่วโมงให้สำเร็จ<br>2. กดปุ่มยกเลิกรายการจาก Toast/ประวัติ<br>3. ยืนยันผลในตาราง<br>4. ตรวจยอด MA และรอบสัญญา | รายการใหม่ยังไม่ถูกใช้ชั่วโมง | แถวล่าสุดถูกลบ/ย้อนกลับตามกฎ และรอบก่อนกลับมาเป็นรายการล่าสุด | No Run |
| systems / expiry | Completed issue | SY07_TC014 | ไม่ต่ออายุแต่ Issue เดิมทำเสร็จ | 1. เตรียมสัญญาหมดอายุโดยไม่ต่อ<br>2. มี Issue ที่สร้างไว้ก่อนหมดอายุ<br>3. ลาก Issue ไป Status เสร็จสิ้น<br>4. เปิดรายละเอียดและดูข้อมูลระบบ | Issue มีข้อมูลเดิมและสัญญาหมดอายุ | Issue แสดงข้อมูลเดิมครบ และผล MA/expiry ในการ์ด/รายละเอียดตรงกับระบบปัจจุบัน | No Run |

## 7. ชangelog

| วันที่ | ผู้แก้ | รายการ |
| ------ | ------ | ------ |
| 2026-12-03 | — | สร้างไฟล์ใหม่ — รวบรวมเคสสัญญา/ต่ออายุ/ซื้อชม./undo/ยกเลิกสัญญา/รายการที่ตัด; แยก MA rule ออกไป `test-cases-automation-and-board.md` |
