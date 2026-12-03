# เทสเคส Manual — แจ้งปัญหา (/issues/new) / รายงาน (/reports) / ถังขยะ

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `apps/api/src/modules/issues/issues.controller.ts` · `apps/api/src/modules/issues/issues.service.ts` · `apps/api/src/modules/reports/reports.controller.ts` · `apps/api/src/modules/reports/reports.service.ts` · `apps/api/src/modules/apps/apps.service.ts` · `apps/web/src/app/[locale]/issues/new/page.tsx` · `apps/web/src/app/[locale]/reports/page.tsx` · `apps/web/src/components/report-table.tsx`
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน (ตรวจ query parser/guard กับ controller แล้ว)
> **ขอบเขต:** ฟอร์มแจ้งปัญหา, รายการ/ถังขยะ, รายงาน 4 มุมมอง + export — **บอร์ด/ตาข่าย/นโยบาย** อยู่ใน `test-cases-rules-and-board.md`; สัญญา/MA อยู่ใน `test-cases-systems.md`

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456`)

| บทบาท | อีเมล | ใช้ทดสอบ |
| --- | --- | --- |
| admin | `arthitayakha@gmail.com` (id 1) · `admin@gmail.com` (id 24) | `issue.*`, `report.view`, `issue.trash.view` ครบ |
| programmer | `programmer@gmail.com` (Frontend) · `b@gmail.com` (Backend) | `issue.own.view`, `issue.status.update`, `time.actual.edit`; สิทธิ์อื่นตามตำแหน่ง |
| customer | `arthitaya@gmail.com` (id 2) | `issue.create`, `issue.own.view`, `system.view`; **ไม่มี** `report.view` / `issue.delete` / `issue.all.update` |

> ⚠️ `aom@gmail.com` หายไปแล้ว (login 401) · ⚠️ `GET /issues` กันด้วย **`issue.own.view`**; `GET /issues/:id` กันด้วย `issue.detail.view` (และ scope กัน customer เดา id)

### 0.2 ข้อเท็จจริงที่ต้องรู้

1. **ไม่มีหน้า list การ์ดแบบเก่า** — รายการมาจาก `GET /issues` (ใช้ทั้งบอร์ด/ตาราง/โฟลเดอร์); เหลือแค่ `/issues/new`
2. **ลำดับการ์ด = "เข้าคอลัมน์เมื่อไร"** — `?sortBy=statusChangedAt&sortOrder=desc|asc` (desc = ใหม่บนสุด); tie-break `createdAt DESC, id DESC` + `NULLS LAST` คง DESC ทั้ง 2 ทิศ
3. **ฟิลเตอร์บริษัท = บริษัทของผู้แจ้ง (reporter)** — `EXISTS (SELECT 1 FROM users u WHERE u.id = issue.customer_id AND u.company_id IN (:...companyIds))` ใช้ทั้งบอร์ด/รายงาน/แดชบอร์ด — ไม่ใช่เส้น แอป→`app_companies`
4. **`GET /apps?visible=1&mine=1`** กรองแอปตามบริษัทผู้แจ้งใน JS (fail-open ถ้าไม่มีบริษัท/ไม่มีแถวผูก/สตาฟฟ์/แอปที่ผูกปิดหมด → คืนรายการเต็ม) — **แค่แสดงผล** guard ตอน create ถูกถอดออก
5. **ประเภทงาน** `taskTypes` + `noTaskType` เป็น OR-part ของ dimension เดียวกัน (เหมือน `noApp`/`noCategory`) — `GET /issues` กับ `GET /reports/summary` ใช้ parser กลาง `common/task-types.ts` ตัวเดียวกัน; `GET /reports/usage` **ไม่ส่ง** `noTaskType`
6. **CSV/PDF export ทำฝั่ง client** ไม่มี endpoint เฉพาะ — export เดิน builder ตัวเดียวกับที่โชว์บนจอ (กรอง/ลำดับเหมือนกัน)
7. **ถังขยะ**: `DELETE /issues/:id` = soft delete (`deletedAt`) เรียกว่า "ยกเลิก"; `PUT /issues/:id/restore` = กู้คืน; `DELETE /issues/:id/permanent` = ลบถาวร (มีจริงใน controller — กันด้วย `issue.delete`)

---

## IR01 — ฟอร์มแจ้งปัญหา (/issues/new)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| /issues/new | Access | IR01_TC001 | ทุกคนที่ล็อกอินแจ้งปัญหาได้ | 1. ล็อกอิน customer / programmer / admin2. เปิด `/issues/new` | — | หน้าโหลด (guard ฝั่ง client); `POST /issues` กันด้วย `issue.create` (customer มี) | No Run |
| /issues/new | App picker | IR01_TC002 | แอปที่ผูกกับบริษัทผู้แจ้งเท่านั้น | 1. ล็อกอิน `arthitaya@gmail.com` (บริษัทมี POS + แอปอื่นผูกไว้)2. ดู dropdown แอป | `?visible=1&mine=1` | เห็นเฉพาะแอปเปิดใช้งานที่ผูกกับ `users.company_id` ของตัวเอง; แอปที่ปิดไม่โผล่ | No Run |
| /issues/new | App picker | IR01_TC003 | Fail-open เมื่อไม่มีอะไรให้กรอง | 1. ลูกค้า `company_id = NULL` → เปิดฟอร์ม2. บริษัทที่ไม่มี `app_companies`3. สตาฟฟ์เปิดฟอร์ม4. แอปที่ผูกถูกปิดหมด | — | ทุก case ได้**รายการแอปที่เปิดใช้งานครบ** (กฎเดียว `scope.mine && linked.length > 0`); ช่องแอปบังคับจึงไม่มีทางว่างเพราะการกรอง | No Run |
| /issues/new | App picker | IR01_TC004 | ไม่มีแอปเปิดใช้งานเลย → alert + disable | 1. ปิดแอปทุกตัวใน `/master-data`2. เปิด `/issues/new` | — | โชว์ `Boards.noCompanyApps`; ปุ่มส่งรายงาน disabled (app เป็น required) | No Run |
| /issues/new | Create | IR01_TC005 | ส่งรายงานสำเร็จ | 1. กรอกชื่อ/รายละเอียด/แอป/ความสำคัญ/หมวดหมู่2. ส่ง | — | 201; การ์ดใหม่ขึ้นบนสุดของ รอรับเรื่อง (`status_changed_at = now`); `programmerId = null` (ไม่ auto-assign ตามหมวดหมู่แล้ว); แอดมินทุกคนได้แจ้ง `created`; ไม่มี cross-company guard (ส่งแอปของบริษัทอื่นผ่าน API ตรงยังได้ — ถอดไว้) | No Run |
| /issues/new | Validation | IR01_TC006 | ช่องบังคับขาด → ไม่ส่ง | 1. เว้นชื่อ / แอป2. กดส่ง | — | 400 พร้อม field error; UI ไฮไลต์ช่อง | No Run |
| /issues/new | Assignment | IR01_TC007 | ส่งตอนระบุ `programmerId` ต้องมี `issue.assign` | 1. Customer ยิง `POST /issues` พร้อม `programmerId` | — | 403 (controller ส่ง `user` ให้ service เช็ค `issue.assign` — guard โroute แค่ `issue.create`) | No Run |

---

## IR02 — รายการ / รายละเอียด / ถังขยะ

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| issues / list | Access | IR02_TC001 | `GET /issues` ต้อง `issue.own.view` | 1. บัญชีที่ไม่มี `issue.own.view` ยิง endpoint | — | 403; คนที่มีได้รายการตาม scope | No Run |
| issues / list | Sort | IR02_TC002 | เปลี่ยนทิศลำดับ | 1. `GET /issues?sortBy=statusChangedAt&sortOrder=asc`2. เปรียบกับ `desc` | — | `asc` = ค้างนานสุดบนสุด; `desc` = เข้าคอลัมน์ล่าสุดบนสุด; tie-break `created_at DESC, id DESC` คงเดิมทั้ง 2 ทิศ; `NULLS LAST` | No Run |
| issues / list | Filters | IR02_TC003 | ฟิลเตอร์ "สถานะงาน" 4 ตัว | 1. ยิง `?notDone=1`, `?stale=1`, `?maDepleted=1`, `?expiring=1` แบบเดี่ยว/รวม2. ยิง `?maExpired=1` | — | 1. AND กัน; `stale` ใช้ OR ของกฎ active (ไม่มีกฎ → `1=0` ไม่ใช่ "ทั้งหมด"); `maDepleted` ต้องมี latch หรือกฎป้าย active; 2. `maExpired` เป็น flag ของฟอร์มแจ้งปัญหา (fail-open = false สำหรับสตาฟฟ์/ไม่มีคู่) | No Run |
| issues / list | Filters | IR02_TC004 | ฟิลเตอร์ประเภทงาน + "ไม่ระบุ" | 1. `?taskTypes=ma,bug&noTaskType=1`2. `?taskTypes=ma` อย่างเดียว | — | 1. `IN (ma,bug) OR task_type IS NULL` (OR-part); 2. `IN (ma)` เฉพาะที่ระบุ (ใช้กับ `/reports/usage` → "ยังไม่ระบุ = ยังไม่หัก") | No Run |
| issues / list | Filters | IR02_TC005 | ฟิลเตอร์บริษัทตามผู้แจ้ง | 1. `?companyIds=1`2. `?companyIds=2`3. เปรียบกับ count/breadcrumb ของโฟลเดอร์ | — | ได้เฉพาะการ์ดที่ reporter (`users.company_id`) อยู่ในบริษัทนั้น; การ์ดไม่มี reporter/ reporter ไม่มีบริษัท → ถูกซ่อน; ตัวเลขหัวคอลัมน์ตรงกับรายการ | No Run |
| issues / list | Hide policy | IR02_TC006 | `hideStaleDone=1` ซ่อนการ์ดค้าง | 1. คอลัมน์บอร์ดยิง `?hideStaleDone=1` (มีกฎ hide active)2. ตารางยิง `GET /issues` แบบไม่ส่ง flag | — | 1. ข้อมูล + count + ค้นหาหายพร้อมกัน; 2. ตารางยังเห็นครบ (ตารางไม่ส่ง flag — fail-open เมื่อไม่มีกฎ/`status_changed_at IS NULL`) | No Run |
| issues / detail | Scope | IR02_TC007 | Customer เดา id งานคนอื่นไม่ได้ | 1. `arthitaya@gmail.com` ยิง `GET /issues/{id ของคนอื่น}`2. ยิง `GET /issues/{id}/activity` | — | 404/403 ทั้งคู่ (scope เดียวกับ `findAll` — ไม่ใช่แค่ guard) | No Run |
| issues / detail | Task type | IR02_TC008 | ช่องประเภทงานถูก gate ตามกฎ | 1. อยู่ในสถานะที่ `require_task_type` ชี้ → เปิด detail2. ย้ายไปสถานะอื่นที่ไม่มี gate3. เปลี่ยนประเภทผ่าน `PUT /issues/:id` | — | 1. โชว์ข้อความธรรมดา (ไม่ใช่ dropdown); ค่าว่างโชว์ ยังไม่ระบุ; **ไม่มีบรรทัดคำใบ้** (`taskTypeLockedHint` เก็บไว้ไม่ใช้); 2–3. `canEditTaskType` ตาม gate, นอก gate ล็อก (400 ถ้าพยายามเปลี่ยน) — ดู `test-cases-rules-and-board.md` TS04 ด้วย | No Run |
| issues / trash | Soft delete | IR02_TC009 | ลบการ์ด → ถังขยะ "ยกเลิก" | 1. แอดมิน/คนมี `issue.delete` กด "ลบ"2. เปิดปุ่ม "ยกเลิก" (ถังขยะ)3. กู้คืน | customer มี `issue.trash.view` | 1. การ์ดหายจากบอร์ด (deletedAt ตั้ง) ไม่มีคอลัมน์ status "ยกเลิก"; 2. เห็นในถังขยะ (`GET /issues/trash` กันด้วย `issue.trash.view`); 3. `PUT /:id/restore` กลับมา (กันด้วย `issue.restore`) | No Run |
| issues / trash | Delete guard | IR02_TC010 | กฎ customer/คอลัมน์แรกกันลบ | 1. Customer (`arthitaya`) พยายามลบ2. ลบการ์ดในคอลัมน์แรก3. `b@gmail.com` (Backend มี `issue.delete`) ลบ | — | 1. ไม่มีปุ่มลบ (ไม่มี `issue.delete`) + API 403; 2. ถูกกันตามกฎ/ตำแหน่ง (ถ้าไม่มีข้อยกเว้น); 3. Backend ลบได้แม้มีตำแหน่ง — เพราะ whitelist ให้ `issue.delete` | No Run |
| issues / trash | Permanent | IR02_TC011 | ลบถาวรจากถังขยะ | 1. เรียก `DELETE /issues/:id/permanent` สำหรับการ์ดในถังขยะ | `issue.delete` | ลบออกจาก DB จริง; ถ้าเรียกกับการ์ดที่ไม่ได้อยู่ในถังขยะ → 404/400 (service re-check) | No Run |

---

## IR03 — รายงาน (/reports)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| reports / access | Gate | IR03_TC001 | ทุก endpoint กัน `report.view` | 1. ลูกค้า (`arthitaya`) เปิด `/reports`2. ยิง `GET /reports/summary`, `/filter-counts`, `/people`, `/usage`, `/activity` | — | 1. หน้าถูกกัน2. ทุก endpoint 403 | No Run |
| reports / views | Summary | IR03_TC002 | 4 มุมมอง | 1. เปิด `/reports` → เปลี่ยน view: รายการปัญหา / ตามผู้รับ / ตามแอป / ตามบริษัท2. `GET /reports/summary?groupBy=person|category|app` | — | แต่ละ view ใช้คู่ filter ชุดเดียวกับ `GET /issues`; ค่า `groupBy` อื่น fallback เป็น `person`; ตามบริษัทสร้างแถวจากคู่ `app_companies` (แถวสัญญา) | No Run |
| reports / views | App view | IR03_TC003 | แอปไม่มีงานก็โชว์ 0 | 1. สร้างแอปใหม่ไม่มีงาน2. เปิด `/reports?view=app` | — | แอปนั้นโชว์ `0 งาน / 0 ปิดแล้ว / — / 0.0` แทนที่จะหาย (seed แถวจากตาราง `apps`); แถว "ไม่มีแอป" กับยอดรวมยัง data-driven | No Run |
| reports / views | Company view | IR03_TC004 | คอลัมน์บริษัท/ประเภท/รายการที่ตัด | 1. เปิด `/reports?view=company`2. ดูคอลัมน์บริษัท (จาก reporter), ประเภท (`renew`/`buy`), รายการที่ตัด3. คลิกแถวกางดูรายการ | — | 1. บริษัท = `customerCompanyName` (1 reporter = 1 บริษัท, ไม่มี → `—`); 2. `kind` chip ตาม `Settings.renew`/`kindBuy`, ไม่ให้ sort; 3. กางแถวได้ (pattern เดียวกับ assignee) | No Run |
| reports / filters | Kind / taskType | IR03_TC005 | ฟิลเตอร์ประเภทสัญญา + ประเภทงาน | 1. `?kind=renew,buy`2. `?taskTypes=bug&noTaskType=1` | — | 1. กรอง client-side ใน `buildCompanyRows()` — แถว `kind=null` (แอปไม่ผูกบริษัท) ตัดเหมือน company filter; 2. OR-in-dimension; ไม่มี section taskType ใน view ตามบริษัท (แถวสัญญาไม่มีประเภทงาน) | No Run |
| reports / filters | Counts | IR03_TC006 | จำนวนข้าง checkbox | 1. เปิด popover filter หลังเลือก filter บางตัว2. เปลี่ยน filter | — | `GET /reports/filter-counts` คืนนับภายใต้ filter ปัจจุบัน; `total` ใช้ preview; ตาราง/จำนวนสอดคล้องกัน | No Run |
| reports / usage | MA formula | IR03_TC007 | `/reports/usage` ไม่นับ "ยังไม่ระบุ" | 1. มีงาน MA 3 ชม. + งานไม่ระบุประเภท 2 ชม. + บั๊ก 1 ชม.2. `GET /reports/usage?taskTypes=ma` | — | คืนเฉพาะ 3 ชม. MA (ไม่ส่ง `noTaskType` → `IN (ma)`ตรง ๆ); "ยังไม่ระบุ" = ยังไม่หัก | No Run |
| reports / export | CSV/PDF | IR03_TC008 | Export ตรงกับจอ | 1. เลือก filter + ซ่อน/จัดลำดับคอลัมน์บางตัว2. กด CSV / PDF | — | ไฟล์มีเฉพาะคอลัมน์ที่โชว์ เรียงตาม registry เดียวกัน (รวมคอลัมน์ `kind`/`deductedCount` ใน view ตามบริษัท); ไม่มี endpoint export แยก | No Run |
| reports / activity | Activity | IR03_TC009 | `/reports/activity` รวม comment + attachment | 1. `GET /reports/activity?sortBy=actorName&sortOrder=asc`2. เปลี่ยน sortBy | — | คืนทั้ง comment/attachment ตาม filter; `sortBy` อื่น fallback `createdAt`, `sortOrder` อื่น fallback `desc`; ชื่อ actor join จาก users/roles | No Run |
| reports / dashboard | Company scope | IR03_TC010 | แดชบอร์ด filter บริษัท = reporter | 1. เปิด `/` → เลือกบริษัทใน dropdown2. เปรียบ `GET /dashboard/summary?companyIds=...` กับ `GET /issues?companyIds=...`3. ทำ drill-down / ลิงก์ `/reports?company=` | มี `dashboard.overview.view` | 1. `total` เท่ากันทุกบริษัท (same EXISTS); 2. dropdown echo `summary.companyIds` ถูกส่งต่อให้ StatusDonut/UsageCard/TrendChart (ไม่ใช้ state ตัวเอง); 3. drill list/รายงานตรงกับตัวเลข | No Run |

---

## 11. ชangelog

| วันที่ | ผู้แก้ | รายการ |
| ------ | ------ | ------ |
| 2026-12-03 | — | สร้างไฟล์ใหม่ — รวมฟอร์มแจ้งปัญหา/รายการ/ถังขยะ (รวม permanent delete ที่มีจริงใน controller)/รายงาน 4 view + export + dashboard scope |
