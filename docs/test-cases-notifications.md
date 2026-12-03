# เทสเคส Manual — ระบบแจ้งเตือน (กล่องเข้า / กระดิ่ง / SSE / cron)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/notifications`
> **อ้างอิงโค้ด:** `apps/api/src/modules/notifications/` · `apps/api/src/modules/apps/app-expiry.service.ts` · `apps/api/src/modules/issues/stale-cards.service.ts` · `apps/web/src/components/notifications/notification-popover.tsx` · `apps/web/src/components/notifications/incoming-toast.tsx` · `apps/web/src/app/[locale]/components/navbar.tsx` · `apps/web/src/lib/notification-format.ts` · `apps/web/src/lib/notification-link.ts`
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน
> **ขอบเขต:** ระบบแจ้งเตือนตัวเอง (UI, API, cron) — **แจ้งเตือนที่เกิดจากกฎ** อยู่ใน `test-cases-automation-and-board.md` (TS01/TS02/TS06–TS10) ไม่ทำซ้ำที่นี่; MA depleted อยู่ใน `test-cases-systems.md` + `test-cases-automation-and-board.md`

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456` ทุกบัญชี)

| บทบาท | อีเมล | ใช้ทดสอบ |
| --- | --- | --- |
| admin | `arthitayakha@gmail.com` (id 1) · `admin@gmail.com` (id 24) | fan-out ข้ามแอดมิน, `created`, milestone, `rule_*` |
| programmer | `programmer@gmail.com` · `b@gmail.com` | ผู้รับมอบหมาย, ผู้กระทำที่ถูกskip |
| customer | `arthitaya@gmail.com` (id 2) | ผู้แจ้ง (reporter), ได้ milestone email |

> ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401)

### 0.2 ข้อเท็จจริงที่ต้องรู้

1. **กล่องเข้า = แถวยังไม่อ่าน (`is_read = false`) เท่านั้น** — `GET /notifications` ไม่มีพารามิเตอร์ `tab`; เรียง `created_at DESC, id DESC`; `limit` default 5, clamp 1–200
2. **การอ่าน = UPDATE** `is_read = true` + `read_at` — แถวยังอยู่ใน DB (ดึงกลับได้ผ่าน `GET /notifications/read`) แต่หายจากกระดิ่ง
3. **ไม่มี archive endpoint, ไม่มี daily digest/reminder อีกแล้ว** — หน้า `/notifications` เป็น redirect stub ไป `/`
4. **Priority (`high`/`medium`/`low`) ขับแค่ความถี่เตือนซ้ำ** — ไม่ใช้เรียงลำดับและไม่มี chip สีบน UI
5. **SSE** `GET /notifications/stream` อ่านด้วย `fetch()` + ReadableStream (EventSource ตั้ง JWT header ไม่ได้) — heartbeat `ping` ทุก 25 วิ, reconnect 1→30 วิ
6. **Navbar poll ทุก 10 วิ** พร้อมกันทั้ง badge (`GET /notifications/count`) และแถวใน popover; มี single-flight กัน StrictMode/remount ยิงซ้ำ
7. **action = คอลัมน์ `type` ใน DB** — มาจากโค้ดตอนเกิดเหตุ ไม่ได้เดาจากข้อความ; `toResponse()` เปลี่ยนชื่อเป็น `action` ทุก payload; key ที่ไม่รู้จักโชว์ตัวดิบ

---

## NT01 — กล่องเข้า / Badge

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| notifications / bell | Inbox | NT01_TC001 | เปิดกระดิ่งเห็นแถวยังไม่อ่าน | 1. ล็อกอิน `arthitayakha@gmail.com`<br>2. สร้างการ์ดใหม่ (ไม่ใช่ตัวเองเป็นผู้แจ้ง)<br>3. กดไอคอนระฆัง | มีแอดมินอีกคนเป็นผู้แจ้ง | 1. badge = ตัวเลขล้วน (ไม่มีข้อความอื่น)2. popover โชว์แถว `created` พร้อมชื่อผู้กระทำ (join จาก `users` ตอนอ่าน) | No Run |
| notifications / bell | Inbox | NT01_TC002 | แถวเรียงใหม่สุดก่อน | 1. สร้างเหตุการณ์หลายอันติดกัน<br>2. เปิดกระดิ่ง | — | ลำดับ = `created_at DESC, id DESC` (priority ไม่มีผลต่อลำดับ) | No Run |
| notifications / bell | Inbox | NT01_TC003 | Pagination ใน popover | 1. สร้าง ≥ 6 แถว (limit default 5)<br>2. เปิดกระดิ่ง<br>3. กดหน้าถัดไป | — | เห็นแถวหน้า 1 แถว (5) → หน้า 2 ได้; ตัวเลข "แสดง x–y" ตรงกับจำนวนจริง | No Run |
| notifications / bell | Loading/Error | NT01_TC004 | Spinner ครั้งแรก + retry ตอนพัง | 1. เปิด browser devtools<br>2. throttle Offline<br>3. โหลดหน้า + เปิดกระดิ่ง<br>4. กลับ Online แล้วกด retry | — | 1. ครั้งแรกเห็น spinner2. Offline → ข้อความ `Notifications.retry`3. กด retry → แถวโหลดมา | No Run |
| notifications / bell | Sequence guard | NT01_TC005 | Response เก่าไม่ทับของใหม่ | 1. เปิดกระดิ่ง<br>2. พิมพ์/เปลี่ยน filter เร็ว ๆ หรือยิง multi-page ติดกัน<br>3. สังเกตแถว | — | แถวที่โชว์ตรงกับ request ล่าสุดเสมอ (sequence ref drop late response) | No Run |
| notifications / badge | Poll | NT01_TC006 | Badge อัปเดตเองทุก 10 วิ | 1. เปิดหน้าใดก็ได้ทิ้งไว้<br>2. จาก browser/API อีกตัว สร้างแถวใหม่<br>3. รอ ≤ 12 วิ | มี token คนละแท็บ | badge เพิ่มเองโดยไม่รีเฟรชหน้า (poll `/notifications/count` ทุก 10 วิ) | No Run |
| notifications / count | Scope | NT01_TC007 | Count นับเฉพาะของตัวเอง | 1. ล็อกอิน A<br>2. จด badge<br>3. สร้างแถวให้ B<br>4. ดู badge A | — | badge A ไม่เปลี่ยน (`count({ where: { userId, isRead: false } })`) | No Run |

---

## NT02 — อ่าน / ประวัติ / ลบ

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| notifications / read | Mark read | NT02_TC001 | กดแถว → หายจากกล่องแต่ยังอยู่ใน DB | 1. เปิดกระดิ่ง<br>2. กดแถวหนึ่ง<br>3. ยิง `GET /notifications/read` ตรง ๆ | — | 1. แถวหายจาก popover + badge ลด 12. `GET /notifications/read` เห็นแถวเดิม (`is_read=true`, `read_at` มีค่า) เรียง `read_at DESC` | No Run |
| notifications / read | Mark read | NT02_TC002 | แถวของคนอื่น mark ไม่ได้ | 1. แอดมิน A จด id แถวของ B<br>2. ยิง `PATCH /notifications/{id}/read` จาก A | — | คืน `null` / ไม่เปลี่ยนแถวของ B (scene: scoped to owner) | No Run |
| notifications / read-all | Mark all | NT02_TC003 | อ่านทั้งหมด + sync ข้ามแท็บ | 1. เปิด 2 แท็บ A<br>2. ในแท็บที่ 1 กด "อ่านทั้งหมด"<br>3. ดูแท็บที่ 2 | — | 1. API คืน `{ read: n }`2. แถวหายใน **ทั้ง 2 แท็บทันที** ผ่าน event `read-all` ของ SSE | No Run |
| notifications / stream | SSE | NT02_TC004 | แถวใหม่ยิงเข้า popover + toast สด | 1. เปิดแท็บ A (l็อกอิน admin)<br>2. จากแท็บ B ทำเหตุการณ์ที่แจ้ง A<br>3. ดูแท็บ A | SSE connected | 1. แถวใหม่โผล่ใน popover โดยไม่รีเฟรช2. toast มุมขวาบนโผล่ (หยุดเมื่อ hover, หายใน 5 วิ, สูงสุด 3 อัน) | No Run |
| notifications / stream | SSE | NT02_TC005 | Reconnect หลังขาดการเชื่อมต่อ | 1. ปิด API ชั่วคราว / ตัด network<br>2. รอ 30 วิ<br>3. เปิด API กลับ | — | reconnect ด้วย backoff 1→30 วิ; heartbeat `ping` ทุก 25 วิ; แถวที่ค้าง送来หลัง reconnect | No Run |
| notifications / delete | Cleanup | NT02_TC006 | ลบแถว / ลบทั้งหมดจำกัดเจ้าของ | 1. A ยิง `DELETE /notifications/{id}` ของ B<br>2. A ยิง `DELETE /notifications` ของตัวเอง | — | 1. แถวของ B ไม่หาย2. แถว A หายเฉพาะของ A (endpoint เหลือไว้ทำความสะอาด ไม่มีปุ่มใน UI) | No Run |

---

## NT03 — ประเภท / ความสำคัญ / ลิงก์

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| notifications / format | Action | NT03_TC001 | action โชว์เป็นป้ายภาษาไทย | 1. สร้างแถว `created`, `moved`, `completed`, `rule_created`<br>2. เปิดกระดิ่ง | — | แต่ละแถวโชว์ label จาก `Notifications.actions.*` ผ่าน `getActionLabels()`; ค่าที่ไม่รู้จักโชว์ตัวดิบ (ไม่แปล) | No Run |
| notifications / priority | Priority | NT03_TC002 | ไม่มี chip สีความสำคัญบน UI | 1. สร้างแถว `ma_depleted` (high) กับ `rule_created` (medium)<br>2. เปิดกระดิ่ง + ดู toast | — | ทั้งคู่ไม่มี chip สี; ลำดับยังเป็นใหม่สุดก่อนเหมือนเดิม (priority เก็บฝั่ง server เท่านั้น) | No Run |
| notifications / priority | Priority | NT03_TC003 | Priority ของแถวผูกการ์ดยืมจาก issue | 1. ตั้ง priority การ์ด = Critical<br>2. ลากการ์ด 1→2→<br>3. 4<br>4. ตรวจ `priority` ของแถวใน DB | — | ทุกแถวที่ผูกการ์ดมี `priority = high` (Critical/High→high, Medium→medium, Low→low, ไม่รู้จัก→medium); ระบบใช้ `FIXED_PRIORITY` สำหรับ `ma_depleted`/`app_expired` (high), `app_expiring` (medium), `rule_*` (low/กลางตามโค้ด) | No Run |
| notifications / link | Deep link | NT03_TC004 | ลิงก์เปิดแท็บเดียวเสมอ | 1. กดแถวที่ผูกการ์ด<br>2. กดแถวสัญญา<br>3. กดแถว `rule_created` | — | 1. `/boards?issue=<id>`2. `/systems?app=&company=`3. `/automation/{id}` → 307 ไป `/master-data?tab=automation`; **ไม่มี** `target="_blank"` (แท็บใหม่ไม่มี token) | No Run |
| notifications / context | Actor | NT03_TC005 | ชื่อผู้กระทำ join ตอนอ่าน | 1. ให้ admin A สร้างการ์ด<br>2. แจ้ง admin B<br>3. B เปิดกระดิ่ง<br>4. เปลี่ยนชื่อ A ใน `/users`<br>5. B โหลดแถวใหม่ | — | ชื่อที่โชว์เป็นชื่อ **ปัจจุบัน** ของ A (join `users` ตอนอ่าน ไม่ได้ snapshot ไว้ในแถว) | No Run |

---

## NT04 — กฎการรับข้อความ (Recipient policy)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| notifications / policy | Milestone | NT04_TC001 | เข้า "รอดำเนินการ" → แจ้ง + อีเมลผู้แจ้ง | 1. ลากการ์ด 1→<br>2. 2<br>3. ดูกล่องเข้า + เมล reporter | มี reporter เป็น `arthitaya@gmail.com` | 1. แถว `status_pending` ถึง assignee + reporter2. **อีเมล milestone ส่งให้ reporter เท่านั้น** (skip ถ้า reporter = actor หรือไม่มีอีเมล) | No Run |
| notifications / policy | Milestone | NT04_TC002 | เข้า "เสร็จสิ้น" → แจ้งแอดมินทุกคน + อีเมล | 1. ลากการ์ดเข้า status id 4 จาก `programmer@gmail.com`<br>2. เช็คกล่องเข้า A/B + เมล reporter | มีแอดมิน 2 คน | 1. แถว `completed` ถึง assignee + reporter + **แอดมินทุกคน**2. อีเมล statusName ถูกต้องแม้ rename คอลัมน์แล้ว3. ทุกครั้งที่เข้าคอลัมน์ sending ใหม่ (ไม่มี latch) | No Run |
| notifications / policy | Needs assignment | NT04_TC003 | คอลัมน์ 1 ไม่มีassignee → แจ้งadmins | 1. สร้างการ์ดใหม่ใน รอรับเรื่อง (ไม่มอบหมาย)<br>2. ดูกล่อง admin | — | แถว `needs_assignment` ถึงแอดมินทุกคน + reporter | No Run |
| notifications / policy | Routine drag | NT04_TC004 | คอลัมนอื่น → เฉพาะ assignee + reporter | 1. ลากการ์ดไปคอลัมน์ที่ไม่ใช่ 1–<br>2. 4<br>3. ดูกล่อง admin ที่ไม่เกี่ยวข้อง | — | แถว `moved` ธรรมดา ถึงเฉพาะ assignee + reporter — **แอดมินไม่ได้แจ้ง** | No Run |
| notifications / policy | Assignment | NT04_TC005 | มอบหมาย/ปลด → แจ้งตามคน | 1. มอบหมายให้ `programmer@gmail.com`<br>2. ปลดออก<br>3. ดูกล่องของ programmer + admins | — | 1. `assigned` → ผู้รับใหม่ + reporter2. `unassigned` → คนที่ถูกปลด + **แอดมินทุกคน** (ข้าม actor เสมอ) | No Run |
| notifications / policy | Comment | NT04_TC006 | คอมเมนต์แจ้งเฉพาะตอนยังไม่มีassignee | 1. การ์ดไม่มี assignee<br>2. คอมเมนต์<br>3. มอบหมาย<br>4. คอมเมนต์อีกครั้ง | — | 1. แถว `commented` ถึงแอดมิน (ไม่ถึง actor)2. หลังมี assignee → **ไม่แจ้งแอดมินเพิ่ม** | No Run |
| notifications / policy | Actor skip | NT04_TC007 | คนกระทำไม่ได้รับแจ้งของตัวเอง | 1. A ลากการ์ด<br>2. ดูกล่อง A<br>3. A สร้างกฎ<br>4. ดูกล่อง A | — | ทุก fan-out ข้าม actor — A ไม่มีแถวของเหตุการณ์ที่ A ทำเอง (gฎ/การดัก) | No Run |

---

## NT05 — เตือนซ้ำ / cron 09:00

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| notifications / repeats | Cadence | NT05_TC001 | เปิดสายซ้ำเฉพาะ 4 ชนิด | 1. สร้างแถว `ma_depleted`, `app_expired`, `app_expiring`, `needs_assignment`, `stale`<br>2. รัน cron 09:00 (หรือรัน service) | — | 4 ชนิดแรกเปิดสายซ้ำ / `stale` **ถูกกันออกโดยเจตตา** (StaleCardsService ยิงรายวันอยู่แล้ว) | No Run |
| notifications / repeats | Cadence | NT05_TC002 | ความถี่ตาม priority | 1. เปิดสาย high/medium/low<br>2. รัน cron หลายวัน | — | high = ทุกวันไม่จำกัดจน resolve; medium = อีก 4 วัน; low = อีก 2 ครั้งวันเว้นวัน (`REPEAT_CADENCE`) | No Run |
| notifications / repeats | Content | NT05_TC003 | แถวซ้ำเหมือนแถวแรก + ไม่ส่งอีเมลซ้ำ | 1. รัน repeat<br>2. เปรียบเทียบ type/title/link/toast กับแถวแรก | — | `notify()` เรียกด้วย `type` เดิม → คำ/ลิงก์/toast เหมือนต้นฉบับ, **ไม่มีการส่งอีเมลซ้ำ** | No Run |
| notifications / stale | Sweep | NT05_TC004 | การ์ดค้าง ≥ N วันแจ้งรายวัน | 1. ตั้ง `status_changed_at` ของการ์ดย้อนหลังเกิน N วัน<br>2. รัน `StaleCardsService` 09:00 | มีกฎ `issue.notify_stale` active | แถว `stale` โผล่ + กรอบแดงบนการ์ด; หยุดเมื่อการ์ดเข้า เสร็จสิ้น (ดูรายละเอียดใน `test-cases-automation-and-board.md` TS05) | No Run |
| notifications / expiry | Sweep | NT05_TC005 | ใกล้หมดอายุ / หมดอายุตาม cron | 1. ตั้งวันหมดอายุ pair เป็น +7 วัน / วันนี้<br>2. โหลด `/systems` (reconcile) หรือรัน cron 09:00 | — | แถว `app_expiring` (7 วัน, medium) / `app_expired` (high) โผล่; วันที่คัดลอกมาจากแถว renew ไม่ reset ซ้ำจาก buy | No Run |
| notifications / removed | Daily reminder | NT05_TC006 | ไม่มี daily digest อีกแล้ว | 1. หา key `Settings.dailyReminder` ใน UI<br>2. ยิง `PATCH /auth/profile/reminder`<br>3. เช็ค DB `users.daily_reminder_enabled` | — | 1. ไม่มี switch ใน profile dialog (key เก็บไว้แต่ไม่ render)2. endpoint 404/ไม่มี3. คอลัมน์ถูก drop แล้ว (migration 1832) — ไม่มีแถว `daily_digest` ใหม่ | No Run |

---

## 6. ชangelog

| วันที่ | ผู้แก้ | รายการ |
| ------ | ------ | ------ |
| 2026-12-03 | — | สร้างไฟล์ใหม่ — รวบรวมเคสกล่องเข้า/อ่าน/SSE/recipient/cron แยกจาก `test-cases-automation-and-board.md` (เฉพาะแจ้งเตือนจากกฎยังอยู่ที่นั่น) |
