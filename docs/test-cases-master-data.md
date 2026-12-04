# เทสเคส Manual — จัดการข้อมูลหลัก (/master-data)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `apps/api/src/modules/issue-statuses/` · `apps/api/src/modules/issue-priorities/` · `apps/api/src/modules/categories/` · `apps/api/src/modules/labels/` · `apps/api/src/modules/positions/` · `apps/api/src/modules/roles/` · `apps/api/src/modules/users/` · `apps/web/src/app/[locale]/master-data/page.tsx`
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน (ตรวจ guard/status code กับ controller แล้ว)
> **ขอบเขต:** ตารางข้อมูลหลัก 7 แท็บ (สถานะ / ความสำคัญ / หมวดหมู่ / ป้าย / ตำแหน่ง / บทบาท / ผู้ใช้) + แอป — แท็บ **ระบบอัตโนมัติ** อยู่ใน `test-cases-automation-and-board.md`; การแก้สัญญาอยู่ใน `test-cases-systems.md`

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456`)

| บทบาท | อีเมล                                                       | หมายเหตุ                                                                                                                                                                                                    |
| ---------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| admin      | `arthitayakha@gmail.com` (id 1) · `admin@gmail.com` (id 24) | `*.view/create/update/delete` ครบ (hasPermission short-circuit true เสมอ **เฉพาะตอนไม่มีตำแหน่ง**)                                                                               |
| programmer | `programmer@gmail.com` (Frontend) · `b@gmail.com` (Backend) | สิทธิ์ตามตำแหน่ง (whitelist) — ไม่มี `status.view`/`priority.view`/`label.view`                                                                                                         |
| customer   | `arthitaya@gmail.com` (id 2)                                   | ไม่มีตำแหน่ง → role default: ไม่มี 3 view codes, ไม่มี `automation.*`; **มี `system.view`** → ยังเข้า master-data แบบอ่านอย่างเดียวได้ (ANY-of gate) |

> ⚠️ `aom@gmail.com` หายไปแล้ว (login 401) · ⚠️ ทุกครั้งที่แก้ตารางสิทธิ์ ให้ record ค่าเดิมไว้ก่อนแล้วคืนหลังเทสต์

### 0.2 กติกาที่ใช้ร่วมกัน

1. **รูปแบบ endpoint เดียวกัน** ทุกตาราง: `GET /` (list) · `GET /:id/check` → `{canDelete, issueCount}` · `DELETE /:id` → **409** ถ้ายังถูกใช้ / **404** ถ้าไม่มี · create/update duplicate → **409** · แท็บแอป: `GET /:id/check` กันด้วย `app.delete|system.delete`
2. **สิทธิ์ effective = ตำแหน่งถ้ามี** (whitelist) มิฉะนั้น = role — อย่าสมมติว่า "programmer ไม่มี X" เสมอไป
3. **ไม่มีคอลัมน์ "ยกเลิก"** — soft delete (`deleted_at`) เรียก "ยกเลิก" ใน UI; การกู้คืนอยู่ที่ `/boards` (ดู `test-cases-automation-and-board.md`)
4. **สถานะ 5 แถว (ids 1–4 ใช้ในโค้ด)** — ทุกแถวลากได้อิสระ (ไม่ pin "ยกเลิก" ไว้ท้ายแล้ว); `is_active` มีแค่ UI แต่ยังไม่มีใครกรอง (ปิดแล้วคอลัมน์ยังขึ้นบอร์ด)
5. **หมวดหมู่ไม่มีคอลัมน์ "ตำแหน่ง"/"สี" แล้ว** — payload ส่งแค่ `{name}`; การมอบหมายทำมือบนบอร์ด
6. **แท็บ@app ไม่มี `/systems` data** — create/update แอปเป็นชื่ออย่างเดียว; วันที่/MA อยู่ที่ `/systems`

---

## MD01 — สถานะ (Issue statuses)

| Module                 | Test Scenario Name | Test Case ID | Test Case Name                                               | Test Step                                                                                                                                           | Prerequisite | Expected result                                                                                                                                                                                                                               | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / statuses | Access             | MD01_TC001   | ลิสต์สถานะไม่กัน permission                  | 1. ลูกค้า `arthitaya@gmail.com` ยิง `GET /issue-statuses`                                                                              | —           | 200 (endpoint ไม่มี `@Permissions`) — ป้าย/คอลัมน์บอร์ดต้องโหลดได้ทุกคน                                                                                                                               | No Run      |          |          |
| master-data / statuses | Create             | MD01_TC002   | เพิ่มสถานะ (คอลัมน์บอร์ด)              | 1. แอดมินไปแท็บสถานะ2. "+ เพิ่มสถานะ"3. ใส่ชื่อ + คำอธิบาย4. บันทึก5. ไป `/boards`              | —           | สถานะใหม่โผล่ท้ายลำดับ (`position` ใหม่) + เป็นคอลัมน์ใหม่บนบอร์ดทันที; duplicate name → 409                                                                                          | No Run      |          |          |
| master-data / statuses | Reorder            | MD01_TC003   | ลากเปลี่ยนลำดับคอลัมน์                 | 1. ลากสถานะไปไว้กลาง2. รีโหลด `/boards`3. ยิง `GET /issue-statuses`                                                   | —           | `PATCH /issue-statuses/reorder` `{items:[{id,sortOrder}]}` เขียน `position` จริง; ลำดับ `position ASC, id ASC` ตรงกันทั้ง master-data/บอร์ด/API; **ไม่มีสถานะไหนถูก pin ท้าย** | No Run      |          |          |
| master-data / statuses | Rename             | MD01_TC004   | เปลี่ยนชื่อสถานะ → ชื่อกฎอัปเดต | 1. มีกฎอ้าง "รอรับเรื่อง"2. เปลี่ยนชื่อเป็น "รับเรื่องใหม่"3. ไปแท็บระบบอัตโนมัติ | มีกฎ     | ชื่อกฎที่แสดงอัปเดตทันที (RuleNameResolver + RuleNameRefreshService); conditions/action/`isActive` ไม่เปลี่ยน; ไม่มี activity log/แจ้งเตือนจากการ refresh                             | No Run      |          |          |
| master-data / statuses | Active             | MD01_TC005   | สวิตซ์ `is_active`                                   | 1. ปิดสถานะหนึ่ง2. ไป `/boards`                                                                                                    | —           | ชิป/สวิตซ์ใน master-data เปลี่ยน แต่ **คอลัมน์ยังโชว์บนบอร์ด** (ไม่มีใครกรองตาม `is_active` — กำหนดไว้แบบนี้)                                                 | No Run      |          |          |
| master-data / statuses | Delete             | MD01_TC006   | ลบสถานะที่มีการ์ด → 409                    | 1. สถานะ A มีการ์ด ≥2. 13. กด 🗑                                                                                                     | —           | `GET /:id/check` → `canDelete:false, issueCount ≥ 1`; `DELETE` ตอบ **409**; UI โชว์ข้อความ `Settings.deleteStatusInUse` + ปุ่มลบซ่อน                                                                  | No Run      |          |          |
| master-data / statuses | Delete             | MD01_TC007   | ลบสถานะที่ไม่มีงาน + ล้างชื่อกฎ  | 1. สถานะ B ไม่มีงานแต่มีกฎอ้าง2. ลบ                                                                                       | —           | ลบสำเร็จ; ชื่อกฎที่อ้าง id หาย → โชว์ id ดิบ (fail-open)                                                                                                                                                      | No Run      |          |          |

---

## MD02 — ความสำคัญ / หมวดหมู่ / ป้าย

| Module                   | Test Scenario Name | Test Case ID | Test Case Name                                                          | Test Step                                                                                                                        | Prerequisite | Expected result                                                                                                                                                                                                                         | Test status | Severity | Priority |  |  |  |  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / priorities | Access | MD02_TC001 | ลิสต์ความสำคัญไม่กัน permission | 1. ลูกค้ายิง `GET /issue-priorities` | — | 200 (endpoint ไม่มี `@Permissions`) | No Run |  |  |
| master-data / priorities | CRUD | MD02_TC002 | เพิ่ม/แก้/ลบความสำคัญ | 1. เพิ่ม "ฉุกเฉิน"2. เปลี่ยนชื่อ3. ใช้กับการ์ด4. ลบ5. ลบอีกตัวที่ไม่มีงาน | — | 1–2 สำเร็จ, duplicate → 409; 3. `DELETE` **409** ถ้ามีงานใช้; 4. ลบสำเร็จ | No Run |  |  |
| master-data / categories | Access | MD02_TC003 | แท็บหมวดหมู่แสดงแค่ ชื่อ/สถานะ/จัดการ | 1. เปิดแท็บหมวดหมู่2. ดูคอลัมน์และฟอร์มเพิ่ม/แก้ | — | **ไม่มีคอลัมน์ "ตำแหน่ง"** และไม่มี dropdown ตำแหน่ง (ถูกถอดแล้ว — assignment เป็นแบบ manual); key `Settings.columnPosition` ยังอยู่ใน message แต่ไม่ render | No Run |  |  |
| master-data / categories | CRUD | MD02_TC004 | เพิ่ม/แก้/ลบหมวดหมู่ | 1. เพิ่ม "หมวดทดสอบ"2. เปลี่ยนชื่อ3. ใช้กับการ์ด4. ลบ | — | payload `{name}` เท่านั้น (ส่ง `position` ไปก็ถูก ValidationPipe ทิ้ง); duplicate 409; in-use delete 409 | No Run |  |  |
| master-data / labels | Public GET | MD02_TC005 | `GET /labels` ไม่ต้องใช้ token | 1. logout2. ยิง `GET /labels` | — | 200 (`@Public()`) — ชิปป้ายบนการ์ดมาจาก `issue.labels` ใน payload อยู่แล้ว | No Run |  |  |
| master-data / labels | Page gate | MD02_TC006 | หน้า `/labels` กันด้วย `label.view` | 1. ลูกค้า/โปรแกรมเมอร์เปิด `/th/labels`2. ยิง `POST /labels` | — | 1. หน้าถูกกัน (ทั้งคู่ไม่มี `label.view`)2. 403 | No Run |  |  |
| master-data / labels | CRUD | MD02_TC007 | เพิ่ม/แก้/ลบป้าย | 1. แอดมินเพิ่มป้าย `{name, color}`2. แก้สี/ชื่อ3. ติดป้ายกับการ์ด4. ลบ | — | 1–2 สำเร็จ, duplicate 409; 3. in-use delete 409; ปุ่มทั้ง 3 กันด้วย `label.create/update/delete` | No Run |  |  |

---

## MD03 — ตำแหน่ง (Positions)

| Module                  | Test Scenario Name | Test Case ID | Test Case Name                                                                             | Test Step                                                                                                                           | Prerequisite        | Expected result                                                                                                                                                                                                    | Test status | Severity | Priority |  |  |  |  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / positions | Access | MD03_TC001 | ดูตำแหน่ง + matrix | 1. แอดมินเปิดแท็บตำแหน่ง2. กดดูผู้ใช้/สิทธิ์ของ Frontend | — | `GET /` ต้อง `position.view`; `GET /:id/users`, `GET /:id/permissions` ต้อง `position.view` — โชว์สมาชิก+ชุดสิทธิ์ของตำแหน่ง | No Run |  |  |
| master-data / positions | Create | MD03_TC002 | สร้างตำแหน่งใหม่ + role | 1. "+ เพิ่มตำแหน่ง"2. ใส่ชื่อ + เลือก role3. ดู tick default | — | `POST /positions` `{name, roleId?}`; tick เริ่มจาก `permissionsForRole(role)` — ถ้าเป็น customer จะมี `system.view` ติดมา (ผลข้างเคียงที่จดไว้); duplicate 409 | No Run |  |  |
| master-data / positions | Whitelist | MD03_TC003 | ปลดสิทธิ์ออกจากตำแหน่ง → ผู้ใช้เสียสิทธิ์ทันที | 1. `PUT /positions/:id/permissions` ปลด `system.view` จาก Backend2. ให้ `b@gmail.com` reload3. เปิด `/systems` | `position.update` | `b` เข้าไม่ได้ (role ไม่ union); กลับติ๊คคืนหลังเทสต์ | No Run |  |  |
| master-data / positions | Active | MD03_TC004 | ปิด/เปิดตำแหน่ง | 1. กดสวิตซ์ is_active ของตำแหน่ง2. ลองมอบหมายการ์ดให้ตำแหน่งนั้น | `position.update` | `PATCH /:id/active`; ตำแหน่งที่ปิดไม่โผล่ในตัวเลือกมอบหมายของกฎ/การ์ด | No Run |  |  |
| master-data / positions | Delete | MD03_TC005 | ลบตำแหน่งที่มีผู้ใช้ → 409 | 1. ตำแหน่ง Frontend มี `programmer@gmail.com`2. กด 🗑 | — | `GET /:id/check` → `canDelete:false`; `DELETE` 409; ตำแหน่งว่างลบได้ | No Run |  |  |

---

## MD04 — บทบาท (Roles) & ผู้ใช้ (Users)

| Module              | Test Scenario Name | Test Case ID | Test Case Name                                                                | Test Step                                                                                                                                 | Prerequisite                                                        | Expected result                                                                                                                                                        | Test status | Severity | Priority |  |  |  |  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / roles | Roles | MD04_TC001 | มี 3 บทบาท | 1. เปิดแท็บบทบาท | — | `admin` / `programmer` / `customer` (ตาราง `roles` ไม่ใช่ enum; ไม่มี `user` อีกแล้ว) | No Run |  |  |
| master-data / roles | Permissions | MD04_TC002 | แก้สิทธิ์ของ role | 1. เลือก role2. แก้ tick3. บันทึก4. ให้ user **ที่ไม่มีตำแหน่ง** ของ roleนั้น login ใหม่ | `role.permission.update` (**ไม่ใช่** `role.update`) | `PUT /roles/:id/permissions` 200; user ไม่มีตำแหน่งได้สิทธิ์ตาม role (คนมีตำแหน่งไม่เปลี่ยน) | No Run |  |  |
| master-data / roles | Guard | MD04_TC003 | ปิด role admin / ลบ role ที่มีคนใช้ | 1. พยายาม deactivate `admin`2. ลบ role ที่มี user | — | 1. 400 (ห้ามปิด admin)2. 400 (มี user ใช้); duplicate name 409 | No Run |  |  |
| master-data / users | List | MD04_TC004 | กรองผู้ใช้ | 1. `GET /users?companyIds=1,2&roleIds=...&positionIds=...&withCounts=1`2. ใส่ค่าแปลก ๆ | `user.view` | comma-list ถูก parse; ค่าไม่ถูกต้องถูกรวมเข้า "ไม่ filter" (fail-open); `withCounts` เพิ่มจำนวนงาน | No Run |  |  |
| master-data / users | Members | MD04_TC005 | `GET /users/members` ใช้ `board.view` | 1. โปรแกรมเมอร์ (มี `board.view`) ยิง endpoint2. ยิง `GET /users` | — | 1. 200 ได้รายชื่อ + `companyId` (ใช้กรองบริษัทบนบอร์ด)2. 403 (ต้อง `user.view`) — สอง endpoint คนละ gate | No Run |  |  |
| master-data / users | Create | MD04_TC006 | เพิ่มผู้ใช้ customer ต้องผูกบริษัท | 1. `POST /users` role=customer แต่ไม่เลือกบริษัท2. เลือกบริษัทที่ไม่มีจริง3. ใส่ปกติ | `user.create` | 1. 400 ("Customer must have a company")2. 400 ("Company does not exist")3. สร้างสำเร็จ; `id` ที่ส่งมาใน body ถูก DTO ตัดทิ้ง | No Run |  |  |
| master-data / users | Update | MD04_TC007 | แก้ผู้ใช้ / ปิด-เปิด / ลบ | 1. แก้ชื่อ/บริษัท/title2. กดสวิตซ์ active3. ลบผู้ใช้ | `user.update` / `user.delete` | ทั้ง 3 สำเร็จ (soft/hard ตามที่ service ทำ); การแก้บริษัทลูกค้ามีผลต่อฟิลเตอร์บอร์ด/แดชบอร์ดทันที | No Run |  |  |
| master-data / users | Scope | MD04_TC008 | ลูกค้าไม่เห็นผู้ใช้ของบริษัทอื่นใน dropdown | 1. ลูกค้าเปิด `/boards`2. ดูตัวเลือกผู้แจ้ง/ผู้รับ3. ยิง `GET /users/members` | — | ได้เฉพาะสมาชิกในขอบเขตที่อนุญาต (board.view) — ไม่รั่วชื่อ/อีเมลของคนอื่น | No Run |  |  |

---

## MD05 — แอป (Apps tab) & ความสัมพันธ์กับ /systems

| Module             | Test Scenario Name | Test Case ID | Test Case Name                                   | Test Step                                                                                                                               | Prerequisite                       | Expected result                                                                                                                                                                                                                            | Test status | Severity | Priority |  |  |  |  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / apps | CRUD | MD05_TC001 | เพิ่ม/แก้/ปิดแอป | 1. `POST /apps` ชื่อแอป2. `PATCH /apps/:id` เปลี่ยนชื่อ3. `PATCH /:id/active` ปิด4. เปิด `/issues/new` | `app.create/update` | 1–3 สำเร็จ (OR กับ `system.create/update`); duplicate 409; 4. แอปที่ปิด**ไม่โผล่**ใน dropdown ฟอร์มแจ้งปัญหา (`?visible=1`) แต่โผล่ในแท็บแอปเพื่อเปิดกลับ | No Run |  |  |
| master-data / apps | Delete | MD05_TC002 | ลบแอปที่มีงานปกติ → บล็อก | 1. แอปที่มีการ์ด2. กด 🗑3. แอปที่ไม่มีงาน4. ลบ | `app.delete` / `system.delete` | 1. `Settings.deleteAppInUse` + ปุ่มซ่อน (การ์ดในถังขยะไม่นับ)2. ลบได้; FK `issues.app_id → SET NULL` | No Run |  |  |
| master-data / apps | Gate | MD05_TC003 | ลูกค้ายิง CRUD แอป → 403 | 1. ลูกค้า (มี `system.view`) ยิง `POST /apps`, `PATCH /apps/:id`, `DELETE /apps/:id` | — | 403 ทุกอัน (`app.*` / `system.create/update/delete` ไม่มี) | No Run |  |  |

---

## MD06 — Role / Position กับเมนูของผู้ใช้

| Module              | Test Scenario Name | Test Case ID | Test Case Name                                | Test Step                                                                                                                                                                                                                                             | Prerequisite                                    | Expected result                                                                                                 | Test status | Severity | Priority |  |  |  |  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| master-data / users | Role | MD06_TC001 | เพิ่ม Role แล้วเชื่อม User | 1. เปิดแท็บ Roles2. สร้างหรือแก้ไข Role และกำหนด Permission3. เปิดแท็บ Users4. เชื่อม Role กับ User5. Logout และ Login ด้วย User นั้น6. ตรวจ Sidebar และหน้าที่เปิดได้ | มีสิทธิ์จัดการ User/Role | เมนูและหน้าที่เห็นตรงกับ Permission ของ Role หลัง Login ใหม่ | No Run |  |  |
| master-data / users | Position | MD06_TC002 | เพิ่ม Position แล้วเชื่อม User | 1. เปิดแท็บ Positions2. สร้าง Position และกำหนด Permission3. เชื่อม Position กับ User4. Logout และ Login ใหม่5. ตรวจเมนูและลองเปิดหน้าที่เกี่ยวข้อง | มีสิทธิ์จัดการ Position/User | สิทธิ์ที่มีผลกับ User เป็นไปตาม Position และ whitelist ปัจจุบัน | No Run |  |  |
| master-data / users | Role + Position | MD06_TC003 | User มีทั้ง Role และ Position | 1. กำหนด Role ให้ User2. กำหนด Position ให้ User3. Logout และ Login ใหม่4. ตรวจเมนูที่แสดง5. ทดสอบหน้าที่มีเฉพาะ Role และเฉพาะ Position | User มี Role และ Position พร้อมกัน | ระบบใช้ effective permission ตามกติกาปัจจุบัน ไม่แสดงเมนูเกินสิทธิ์ | No Run |  |  |

## 6. ชangelog

| วันที่ | ผู้แก้ | รายการ                                                                                                                                                                                    |
| ------------ | ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-12-03   | —           | สร้างไฟล์ใหม่ — รวมเคส 7 แท็บ + แอป; ย้ายแท็บระบบอัตโนมัติไป `test-cases-automation-and-board.md`, สัญญาไป `test-cases-systems.md` |
