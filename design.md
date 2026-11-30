# Kanban Issue Tracker — เอกสารออกแบบ (Design Document)

> **เวอร์ชันล่าสุด** — อัปเดต 2026-10-07
> เอกสารนี้เป็น **ตัวล่าสุด** ให้อ่านที่ไฟล์นี้ก่อนเสมอ ห้ามอ่าน `AGENT.md` (ล้าสมัย)
> หากจะเพิ่ม/แก้อะไร ให้แก้ไฟล์นี้ด้วย แล้วอัปเดตวันที่ด้านบน
> **สถานะปัจจุบัน:** เอกสารนี้เป็นแผน ยังไม่แก้โค้ด/ฐานข้อมูล (ยกเว้นที่ระบุว่าเสร็จแล้ว)

---

## 1. ภาพรวม

ระบบติดตามงานแบบ Kanban สำหรับทีมพัฒนา ผู้ใช้ 3 บทบาท จัดการงานเป็นการ์ด ตั้งแต่สร้าง มอบหมาย ลากเปลี่ยนสถานะ จับเวลา จนถึงรายงาน

- **Frontend:** Next.js (App Router) + MUI + next-intl (locale เริ่มต้น `th`)
- **Backend:** NestJS + TypeORM + PostgreSQL
- **Monorepo:** npm workspaces + Turborepo (ใช้ **npm เท่านั้น** ห้าม pnpm/yarn)

---

## 2. บทบาท (Roles) — ฟิก 3 บทบาท

ระบบมี **3 บทบาทคงที่** เก็บในตาราง `roles` (ไม่ใช่ enum ในโค้ด):

| ชื่อในโค้ด | ชื่อที่แสดง | คำอธิบาย |
|---|---|---|
| `admin` | แอดมิน | สิทธิ์ทุกอย่าง (`hasPermission` คืน `true` เสมอ) |
| `programmer` | โปรแกรมเมอร์ | ทำงาน สร้าง/แก้ issue จับเวลา จัดการบอร์ด |
| `customer` | ลูกค้า | สร้าง/ดู issue ของตัวเอง คอมเมนต์ ดูรายงาน **ไม่ได้** |

> **การเปลี่ยนชื่อ:** โค้ดเดิมใช้ `user` แต่แสดงเป็น "ลูกค้า" → **เปลี่ยนเป็น `customer` ทั้งระบบ**
> ไฟล์ที่ต้องแก้: `packages/shared/src/permissions.ts`, `apps/api/src/modules/roles/roles.service.ts`, `apps/web/src/lib/permissions.ts`, seed

---

## 3. ตำแหน่ง (Positions) — เชื่อม Role + แก้ Permission ได้

ปัจจุบัน `positions` เป็นแค่ตารางชื่อ (id, name, is_active) ไม่ผูก role และไม่มีสิทธิ์ → **เพิ่ม 2 อย่าง:**

### 3.1 ตำแหน่งเชื่อมกับ Role
เพิ่มคอลัมน์ `positions.role_id` → FK ไป `roles.id`
- ตำแหน่งอ้าง role ฐานได้ (เช่น ตำแหน่ง "หัวหน้าทีม" ผูก role `programmer`)
- ตอนสร้างผู้ใช้ เลือก role + position โดย position กรองตาม role ที่เลือก

### 3.2 ตำแหน่งแก้ Permission ได้
เพิ่มตาราง `position_permissions` (position_id, permission) ให้ตำแหน่งเพิ่มสิทธิ์จาก role ได้
- **สิทธิ์จริง = สิทธิ์จาก `role_permissions` ∪ สิทธิ์จาก `position_permissions`**
- `PermissionsService.hasPermission` ต้องตรวจทั้ง role และ position
- ต้องรู้ `position_id` ของผู้ใช้ → ส่ง `positionId` ใน JWT (ปัจจุบันมีแค่ `roleId`)

### 3.3 ชุดสิทธิ์ดีฟอลต์ (Default Set) ของตำแหน่งใหม่
**ต้องมี default set** — เอาสิทธิ์ของ `customer` เป็นฐาน แล้วเพิ่มตามตำแหน่ง
- เก็บเป็น `POSITION_TEMPLATES` ใน `packages/shared` (คล้าย `ROLE_TEMPLATES`)
- ตอนสร้างตำแหน่งใหม่ เลือก template แล้วปรับเพิ่ม/ลดในหน้า permission matrix ได้

---

## 4. สิทธิ์ (Permissions)

- กลไก permission-driven มีอยู่แล้ว: `@Permissions(...)` + `RolesGuard` (ต้องใส่ `@UseGuards(RolesGuard)` ด้วย ไม่งั้น decorator ไม่มีผล)
- สิทธิ์อยู่ใน `packages/shared/src/permissions.ts` (`Permission`, `ALL_PERMISSIONS`, `ROLE_PERMISSIONS`, `ROLE_TEMPLATES`)
- runtime ตรวจจาก DB ผ่าน `PermissionsService` (`role_permissions`) **ไม่ใช่** `ROLE_PERMISSIONS` (ตัวหลังเป็น seed + frontend mirror)
- `admin` ถูก short-circuit ให้ผ่านเสมอ

### 4.1 ค่า default ของแต่ละ role

**programmer** — สิทธิ์เกือบทั้งหมด (issue/board/status/priority/category/skill/report + `position.view`) แต่ไม่มี `user.*` / `role.*` / `permission.*`

**customer** — **แก้ใหม่:** ตัด `report.view` + `report.export` ออก
```
auth.login, auth.logout, dashboard.own.view,
issue.create, issue.own.view, issue.assigned.view, issue.detail.view, issue.own.update,
comment.view, comment.create, comment.own.update, comment.own.delete,
category.view, board.view
```
> หมายเหตุ: `board.create/update/delete` + `board.column.*` ของลูกค้า — รอสรุปว่าจะตัดออกด้วยไหม (ค่าเริ่มต้นแผนนี้ **คงไว้ก่อน**)

### 4.2 ดีฟอลต์ + รีเซ็ต (กันติ๊กผิด)
- **seed** ใส่ค่า default ลง DB (idempotent รันซ้ำได้)
- **ปุ่ม "รีเซ็ตกลับค่าเริ่มต้น"** ในหน้า permissions → เรียก `POST /permissions/reset` เพื่อตั้ง `role_permissions` กลับเป็นค่า default

---

## 5. ฐานข้อมูล (Schema)

### ตารางหลัก

| ตาราง | คอลัมน์สำคัญ | หมายเหตุ |
|---|---|---|
| `users` | id (int PK), email, password→passwordHash, name, role_id, position_id, is_active, created_at, updated_at | role_id/position_id nullable |
| `roles` | id (int PK), name (unique), is_active | 3 บทบาท |
| `role_permissions` | id (**uuid** PK), role_id, permission | unique(role_id, permission) |
| `positions` | id (int PK), name (unique), is_active, **role_id (ใหม่)** | |
| `position_permissions` | id, position_id, permission | **ตารางใหม่** |
| `permissions` | id, code, action, category | query ด้วย SQL ตรง ไม่ใช่ entity; ต้องมี unique(code) |
| `issues` | id, programmer_id, customer_id, category_id, status_id, priority_id, title, description, tracked_duration, actual_fix_duration, doing_started_at, completed_at | เวลาอยู่ที่นี่; `column_id` **ถูกลบแล้ว** (migration `1826000000000`) |
| `issue_statuses` | id, name, description, is_active, **sort_order, is_timer_running, is_end_status** | DB จริงมี 3 คอลัมน์หลังแล้ว แต่ entity ยังไม่มี |
| `issue_priorities` | id, name, description, sort_order, is_active | |
| `categories` | id, name, is_visible, position | |
| `boards` | id, name, description | ⚠️ ดู DB drift |
| `board_columns` | id, board_id, status, custom_name, is_hidden, position | ❌ **ถูกลบแล้ว** — รวมเข้า `issue_statuses` แล้วด้วย migration TS `1826000000000` (SQL `0025` ที่ควรจะ merge **ไม่เคยถูก apply** และถูกทำเครื่องหมาย SUPERSEDED) |
| `work_sessions` | id, issue_id, programmer_id, started_at, ended_at, duration | module ยังเป็น stub |
| `comments` | id, issue_id, user_id, comment | module stub |
| `attachments` | id, issue_id, uploaded_by, file_name, file_path, file_type, file_size | module stub |
| `notifications` | id, user_id, issue_id, app_id, company_id, actor_id, context, link, title, type, **priority**, is_read, read_at | **อ่าน = UPDATE** (`is_read` / `read_at` — migration `1840` เอากลับมาหลัง `1804` ตัดทิ้ง) แถวยังอยู่ใน DB; `type` คือ action ที่โค้ดเขียนตอนเกิดเหตุ; ไม่มี `message` / `is_archived` / `actor_name`; `priority` = high/medium/low (migration `1829`) |
| `activity_logs` | id, actor_id, action, board_id, entity_id, detail | ชื่อ/บทบาท join จาก `users`+`roles` ตอนอ่าน |

### ความสัมพันธ์
- `users` N:1 `roles`, `users` N:1 `positions`
- `roles` 1:N `role_permissions`; `positions` N:1 `roles`, `positions` 1:N `position_permissions`
- `issues` N:1 `issue_statuses`, `issue_priorities`, `categories`, `users` (programmer/customer)
- `issues` 1:N `work_sessions`, `comments`, `attachments`
- ~~`boards` 1:N `board_columns` 1:N `issues`~~ — **เลิกใช้แล้ว**: ไม่มีตาราง `boards` และ `board_columns` (ลบโดย migration `1791200000000` และ `1826000000000`) คอลัมน์ของการ์ดคือ `issues.status_id` → `issue_statuses`

### 5.1 ความเสี่ยง (Risks)
1. **ตาราง `permissions` ไม่ใช่ entity** — query SQL ตรง ไม่มี type safety เสี่ยง schema drift
2. **PK ปนกัน** — `role_permissions.id` เป็น uuid ที่อื่นเป็น int
3. **DB กับโค้ดไม่ตรงกัน (สำคัญ):** DB จริงมี `sort_order`/`is_timer_running`/`is_end_status` แต่ entity `IssueStatus` ไม่มี และ migration `1791200000000` สั่ง **DROP** 3 คอลัมน์นี้ → ต้องแก้ entity + อย่ารัน migration นั้น
4. **DB drift (boards):** migration `1791200000000` ลบตาราง `boards` + คอลัมน์ `board_id` แต่โค้ด/entity ยังใช้บอร์ด → **ต้องเลือก: เก็บบอร์ด (แก้ migration) หรือเอาออก**
5. **`work_sessions` module เป็น stub** — มีตารางแต่ไม่มี controller/service
6. **Module stubs:** `labels`, `comments`, `notifications`, `attachments` (มี entity ไม่มี controller/service)
7. **Permission cache ใน memory** — `PermissionsService` cache ไว้ ถ้าแก้ผ่านช่องทางอื่น cache จะเก่า (ต้อง refresh)
8. **`tracked_duration` vs `work_sessions.duration`** — ซ้ำซ้อน; ใช้ `work_sessions` เป็นต้นฉบับ แล้ว rollup เป็น cache
9. **Seed ผู้ใช้** — `AuthService.onModuleInit` seed `admin@example.com`/`admin123` และรีเซ็ตรหัสบัญชี gmail บางรายการ

---

## 6. การจัดเวลา (Time Tracking)

**สรุปมติ:**
- จับเวลาด้วย **สถานะ** (ลากการ์ดตามคอลัมน์) ไม่มีปุ่ม start/stop
- จับ **ต่อการ์ด** และทำ **หลายการ์ดพร้อมกันได้** (ขนานกัน ไม่ตัดกัน)
- เก็บเวลาเป็น **วินาที** แล้วแปลงเป็น ชม./นาที ตอนแสดงผล
- `actual_fix_duration` (เวลาจริง) **กรอกมือตอนปิดงาน** (เพราะเวลาจับรวมเวลาหาข้อมูลด้วย)

### 6.1 ค่าเวลา 2 ตัว

| ค่า | ได้มาจาก | ใช้ทำอะไร |
|---|---|---|
| `tracked_duration` | จับอัตโนมัติตามสถานะ (ผลรวม `work_sessions`) | เวลาที่ระบบจับได้ (รวมเวลาหาข้อมูล) |
| `actual_fix_duration` | **กรอกมือตอนปิดงาน** | "เวลาจริง" ให้ลูกค้าดู |

### 6.2 กลไกจับเวลา (ตามสถานะ)

- เข้า status ที่ `is_timer_running = true` → ตั้ง `issues.doing_started_at = now()`
- ออกจาก status นั้น (หรือเข้า status ที่ `is_end_status = true`) →
  1. บันทึก `work_sessions` 1 แถว: `started_at = doing_started_at`, `ended_at = now()`, `duration = (ended_at - started_at)` วินาที
  2. บวก `duration` เข้า `issues.tracked_duration`
  3. ถ้าเป็น `is_end_status` → ตั้ง `issues.completed_at = now()` + ให้กรอก `actual_fix_duration`
- นาฬิกาวิ่ง = `now() - doing_started_at` (ต่อการ์ด แสดงพร้อมกันหลายใบได้)
- **ไม่ต้องมี session เปิดค้าง** → `work_sessions.ended_at` คงเป็น NOT NULL ได้ (บันทึกตอนออก)
- การ์ดที่ยังไม่มอบหมาย programmer จะไม่รู้เจ้าของเวลา → ต้องมอบหมายก่อน (หรือใช้คนที่ลาก)

### 6.3 ตัวอย่าง
```
ลากการ์ด X → "กำลังทำ"  (X.doing_started_at = 10:00)
ลากการ์ด Y → "กำลังทำ"  (Y.doing_started_at = 10:15)   ← X, Y จับพร้อมกัน
ลาก X → "เสร็จ"  → ปิด X: duration = now-10:00, tracked_duration += duration, กรอกเวลาจริง
ลาก Y → "เสร็จ"  → ปิด Y
```

### 6.4 พฤติกรรมจับเวลาเมื่อลากการ์ดกลับมา (Resume / Reset)

สถานะที่เกี่ยวข้อง: **Doing** (`is_timer_running=true`), **Review** (`is_timer_running=false`, `is_end_status=false`), **Done** (`is_end_status=true`)

| ลากจาก → ไป | พฤติกรรม | เหตุผล |
|---|---|---|
| Review → Doing | **จับเวลาต่อ** — เปิด session เก่าต่อ (ไม่สร้างใหม่) | งานยังไม่เสร็จ แค่พักไว้ชั่วคราว |
| Doing → Review | **อัปเดตเวลา** — ปิด session (บันทึก duration) | หยุดจับเวา แต่ยังไม่ปิดงาน |
| Done → Doing | **รีเซ็ตเวลาใหม่** — ล้างทุก session + `tracked_duration=0` แล้วเริ่ม session ใหม่ | งานถูกเปิดกลับมาทำใหม่ เวลาเก่าไม่นับ |

**หมายเหตุ:**
- `work_sessions` เก็บทุก session (หลายแถวต่อ issue) — `tracked_duration` = SUM ของทุก session
- ตอน **resume**: `work_sessions.start()` ต้องหา session ล่าสุดที่ปิดแล้ว เปิดต่อ (set `ended_at = null`) แทนการสร้างใหม่
- ตอน **reset**: ลบทุก session ของ issue + set `tracked_duration = 0` + set `doing_started_at = now()`

---

## 7. ฟีเจอร์ยกเลิกงาน (Cancel Issue)

### 7.1 แนวคิด
- **ยกเลิกไม่ใช่คอลัมน์บนบอร์ด** — ไม่มี column "ยกเลิก" ในการลากการ์ด
- การ์ดที่ยกเลิกแล้ว **ไม่แสดงบนบอร์ด** แต่ยังอยู่ในระบบ (soft-cancel)
- มี **ปุ่ม "ดูงานที่ยกเลิก"** เพื่อดูรายการที่ถูกยกเลิก และ **กู้คืน** กลับไปบอร์ดได้

### 7.2 สิทธิ์การยกเลิก

| สถานะปัจจุบันของงาน | ใครยกเลิกได้ |
|---|---|
| **Backlog** | ทุกคน (admin, programmer, customer) |
| **สถานะอื่น** (Todo, Doing, Review, Done) | เฉพาะ **programmer** และ **admin** เท่านั้น |

### 7.3 การกู้คืน (Restore)
- ผู้ใช้ที่มีสิทธิ์ยกเลิก สามารถกู้คืนงานกลับมาได้
- ตอนกู้คืน งานจะกลับไปสถานะ **Backlog** (หรือสถานะก่อนหน้าที่ถูกยกเลิก — ต้องตัดสิน)
- การกู้คืนต้อง log activity `"card.restored"`

### 7.4 โครงสร้างข้อมูล

เพิ่มคอลัมน์ในตาราง `issues`:
- `cancelled_at` (timestamptz, nullable) — null = ไม่ได้ยกเลิก
- `cancelled_by` (int, nullable, FK → users.id) — ใครยกเลิก

### 7.5 Activity Log
- `"card.cancelled"` — เมื่อยกเลิกงาน
- `"card.restored"` — เมื่อกู้คืนงาน

### 7.6 API Endpoints (วางแผน)
- `PUT /issues/:id/cancel` — ยกเลิกงาน (ต้องมี permission)
- `PUT /issues/:id/restore` — กู้คืนงาน
- `GET /issues/cancelled` — ดูรายการที่ยกเลิก

### 7.7 Permission (วางแผน)
- เพิ่ม `"issue.cancel"` ใน `packages/shared/src/permissions`
- ให้ `admin` + `programmer` ทั้งคู่
- สำหรับ customer ที่ยกเลิกได้เฉพาะ Backlog → ต้องเช็กสถานะใน service logic (ไม่ใช่ permission แยก)

---

## 8. แผนการแก้ไข (Roadmap) — ลำดับการทำงาน

> ทำตามลำดับนี้ เพราะขั้นหลัง ๆ อ้างอิงขั้นก่อนหน้า

### ขั้น 0 — SQL / ฐานข้อมูล (คุณลองแก้เองก่อน) → ดูข้อ 8
เหตุผล: โค้ด backend ต้องมี schema ก่อน (unique, FK, ตารางใหม่)
> ยังไม่ต้องทำถ้ายังไม่ตัดสินเรื่องบอร์ด (ข้อ 5.1 ข้อ 4)

### ขั้น 1 — shared types (ไม่มี dependency DB)
- `packages/shared/src/permissions.ts`
  - rename `user` → `customer` (`RoleName`, `ROLE_PERMISSIONS`, `ROLE_LABELS`, `ROLE_TEMPLATES`)
  - ตัด `report.view` + `report.export` ออกจาก customer
  - เพิ่ม `POSITION_TEMPLATES` (default = customer + เพิ่ม)
เหตุผล: เป็นแหล่งความจริงที่ backend/frontend อ้างอิง

### ขั้น 2 — backend entities
- `positions/position.entity.ts` — เพิ่ม `roleId` (+ relation)
- `positions/entities/position-permission.entity.ts` — ใหม่
- `issue-statuses/entities/issue-status.entity.ts` — เพิ่ม `sortOrder`, `isTimerRunning`, `isEndStatus`
- `auth/entities/user.entity.ts` — (ถ้าจำเป็น) relation position
เหตุผล: ให้ entity ตรงกับ DB ที่แก้ในขั้น 0

### ขั้น 3 — backend permissions / roles
- `permissions/permissions.service.ts` — เพิ่ม `resetToDefaults()`, ตรวจ position perms ใน `hasPermission`
- `permissions/permissions.controller.ts` — `POST /permissions/reset`
- `roles/roles.service.ts` — default template → `customer`
- `auth/roles.guard.ts` — ส่ง/ตรวจ `positionId` รวมกับ role
- `auth/auth.service.ts` — ใส่ `positionId` ใน JWT payload

### ขั้น 4 — backend positions
- `positions/positions.service.ts` + `positions.controller.ts` — เชื่อม role, CRUD `position_permissions`, default set ตอนสร้าง

### ขั้น 5 — seed
- `apps/api/src/seed.ts` (ใหม่) — upsert `permissions` (code/action/category), `roles`, `role_permissions`
- `apps/api/package.json` + root `package.json` — เพิ่มสคริปต์ `seed`
เหตุผล: ต้องมี entity/table ครบก่อน upsert

### ขั้น 6 — time tracking
- `work-sessions/` — เขียน `work-sessions.service.ts` + `work-sessions.controller.ts` + แก้ module
- `issues/issues.service.ts` — logic เปิด/ปิด session ตามสถานะ, rollup `tracked_duration`, endpoint กรอก `actual_fix_duration`, ส่งค่าเวลาใน `toResponse`
- `issues/issues.controller.ts` — endpoint เวลา
- `issue-statuses/issue-statuses.service.ts` + controller — รับ/ส่ง flags

### ขั้น 7 — frontend
- `lib/permissions.ts` — default role `user` → `customer`
- `[locale]/users/page.tsx` — เลือก role ให้ position, ปุ่มรีเซ็ต default, แสดงค่า default
- `[locale]/issues/page.tsx` — timer + ช่องกรอกเวลาจริง (ตอนนี้ coming-soon)
- `messages/{th,en}.json` — ป้ายข้อความใหม่

### ขั้น 8 — เอกสาร + ตรวจ
- `AGENTS.md` — แก้ข้อมูลที่ผิด (`data-source.ts` มีแล้ว, สคริปต์ migration ชี้ `src/`)
- รัน `npm run lint` + `npm run typecheck` + `npm run build`

---

## 10. สถานะการทำงาน (อัปเดต 2026-10-06)

### ✅ เสร็จแล้ว
- **ขั้น 0 (SQL):** คุณรันเองแล้ว — `positions.role_id`, `position_permissions`, `issue_statuses` flags, drop `estimate_duration`
- **ขั้น 1 (shared types):** rename `user`→`customer`, ตัด `report.*`, เพิ่ม `POSITION_TEMPLATES`
- **ขั้น 2 (entities):** `Position.roleId`, `PositionPermission`, `IssueStatus` flags
- **ขั้น 3 (permissions/roles):** `resetToDefaults()`, position perms ใน `hasPermission`, `positionId` ใน JWT
- **ขั้น 4 (positions):** role linking, CRUD `position_permissions`, default set ตอนสร้าง
- **ขั้น 5 (seed):** `src/seed.ts` + สคริปต์ `seed`
- **ขั้น 6 (time tracking):** `work-sessions` service/controller, `issues.move` เปิด/ปิด session, rollup `tracked_duration`, endpoint กรอก `actual_fix_duration`
- **ขั้น 7 (frontend):** position role selector, ปุ่มรีเซ็ต, timer UI ใน issues page
- **ขั้น 8 (verify):** `npm run lint` ✅ + `npm run typecheck` ✅ + `npm run build` ✅

### ⚠️ ที่ต้องทำเพิ่ม (ถ้าต้องการ)
- รัน `npm run seed` เพื่อ seed ข้อมูลเริ่มต้น
- ทดสอบ API ด้วย `npm run dev --workspace=@kanban/api`
- ทดสอบ frontend ด้วย `npm run dev --workspace=@kanban/web`
- หน้า `/roles` ต้องมี `export const dynamic = "force-dynamic"` (แก้แล้ว)

---

## 11. ระบบแจ้งเตือน (Notifications — อัปเดต 2026-10-30)

นโยบาย "ใครได้ยินอะไร" อยู่ที่ `NotificationsService` (`notifyStatusChange()` / `notifyAssignmentChange()`) — จุดเดียวที่ `IssuesService.move/assign` (ลากมือ) กับ rules engine (`issue.move_status`/`issue.assign`/`issue.unassign`) เรียกร่วมกัน การ์ดที่กฎย้ายไป "เสร็จสิ้น" จึงถึงลูกค้าเหมือนการลากมือ

| เหตุการณ์ | ผู้รับ | type |
|---|---|---|
| การ์ดใหม่ | ผู้รับ (ถ้ามี) + แอดมินทุกคน | `created` |
| ย้ายเข้า รอรับเรื่อง (id 1) ยังไม่มีคนรับ | แอดมินทุกคน + ผู้แจ้ง | `needs_assignment` |
| ย้ายเข้า รอดำเนินการ (id 2) | ผู้รับ + ผู้แจ้ง | `status_pending` |
| ย้ายเข้า กำลังดำเนินการ (id 3) | ผู้รับ + ผู้แจ้ง | `in_progress` |
| ย้ายเข้า เสร็จสิ้น (id 4) | ผู้รับ + ผู้แจ้ง + แอดมินทุกคน | `completed` |
| ย้ายคอลัมน์อื่น (Review/กำหนดเอง/การ์ดมีคนรับกลับเข้า รอรับเรื่อง) | ผู้รับ + ผู้แจ้ง **เท่านั้น** | `moved` |
| มอบหมาย | ผู้รับใหม่ + ผู้แจ้ง | `assigned` |
| ยกเลิกมอบหมาย | คนที่ถูกปลด + แอดมินทุกคน | `unassigned` |
| คอมเมนต์ใหม่ (การ์ดยังไม่มีคนรับ) | ผู้รับ + ผู้แจ้ง + แอดมิน | `commented` |
| คอมเมนต์ใหม่ (การ์ดมีคนรับแล้ว) | ผู้รับ + ผู้แจ้ง | `commented` |
| ลบ/แก้/ปิด-เปิด rule | แอดมินทุกคน | `rule_created`/`rule_updated`/`rule_deleted` |

- คอลัมน์สำคัญอ้าง **status id** (1/2/3/4) แบบเดียวกับ `RECEIVED_STATUS_ID` — ชื่อสถานะเปลี่ยนได้ id ไม่ขยับ
- การลากทั่วไปไม่แจ้งแอดมินอีกแล้ว (เดิมทุกการลาก spam กล่องแอดมิน ~58 แถว)
- ทุก type ต้องมี label ใน `src/messages/th.json` + `en.json` (key `Notifications.actions.*`) — ฝั่งเว็บอ่านผ่าน `getActionLabels()` ใน `apps/web/src/lib/notification-format.ts` (ใช้ร่วมกันระหว่าง popover กับ live toast; หน้า `[locale]/notifications/page.tsx` เป็น redirect stub แล้ว) — test key-parity ใน `rules-registry.spec.ts` บังคับว่า key ตรงกันระหว่าง th/en

### action มาจากไหน — โค้ดเขียนลง DB แล้วอ่านกลับมาแสดง (อัปเดต 2026-11-30)

**แหล่งกำเนิดคือโค้ด ไม่ใช่หน้าเว็บและไม่ใช่ผู้ใช้พิมพ์** — `NotificationsService.notify()` เขียน `type: input.action` ลงแถว `notifications` ทุกครั้ง; ค่ามาจาก union `NotificationAction` (ค่าคงที่) ที่ backend เลือก**ตอนเกิดเหตุ** เช่น `IssuesService.move()` → `notifyStatusChange()` → `case 4` → `"completed"` · `toResponse()` แปลงคอลัมน์เดียวกันเป็น `action: n.type` ใน**ทุก** payload (กล่องเข้า / ประวัติ / SSE) จึงเป็นตัวเดียวกันคนละชื่อ: **`type` ใน DB ↔ `action` ใน JSON** · หน้าเว็บมีแค่ `getActionLabels()` (`lib/notification-format.ts`) แปล key `Notifications.actions.*` (th/en) ค่าที่ไม่มี key โชว์ตัวดิบ

**ประโยคจำไปพรีเซ็น:** *โค้ดสร้าง action → เขียนลง `notifications.type` → API อ่านกลับมาเป็น `action` → เว็บแปลเป็นภาษาไทยโชว์* · **แก้สตริงในโค้ดมีผลเฉพาะแถวใหม่** แถวเก่ายังเก็บค่าที่เคยเขียนไว้ (ตัวอย่างที่เห็นใน DB: `created` / `commented` / `moved` / `rule_created` — แถว `rule_created` มี `issue_id = NULL` เพราะเป็นแถวระบบ ไม่ผูกงาน)

| ฟิลด์บนจอ | มาจากไหน |
|---|---|
| `action` | **อยู่ใน DB** (คอลัมน์ `type`) — โค้ดแปะตอนเกิดเหตุ หลังจากนั้นไม่มีใครแก้ |
| `target` | **อยู่ใน DB** (คอลัมน์ `title` — snapshot ชื่อตอนเกิดเหตุ) |
| `context` / `link` / `priority` / `isRead` / `readAt` | **อยู่ใน DB** |
| `actorName` | ❌ ไม่ได้เก็บไว้ — join จาก `users` ตอนอ่าน (อาจเป็น `null` ถ้าบัญชีถูกลบ) |
| คำว่า "เสร็จสิ้น" / "ย้ายสถานะของ" | ❌ ไม่ได้อยู่ใน DB — อยู่ใน `th.json` / `en.json` |

**ของจริง 3 จุดที่โชว์** (ไม่มีหน้า inbox เต็ม — `/notifications` เป็น redirect stub):
1. **ตัวเลขบนกระดิ่ง** — `GET /notifications/count` poll ทุก 10 วิ (single-flight กันยิงซ้ำ)
2. **กล่องเข้าตอนกดกระดิ่ง** — `notification-popover.tsx`: `GET /notifications?page=&limit=` (20/หน้า, กด "ดูเพิ่มเติม") อ่านแล้ว `PATCH /notifications/:id/read` → แถวหายจากกล่องแต่ยังอยู่ใน DB (`GET /notifications/read` ดึงประวัติกลับมาได้)
3. **toast สดมุมขวาบน** — `GET /notifications/stream` (SSE อ่านด้วย `fetch()` + ReadableStream เพราะ EventSource ตั้ง JWT header ไม่ได้) รับแถวใหม่ + event `read`/`read-all` ให้ tab อื่นลบแถวทันที; `incoming-toast.tsx` อยู่ 5 วิ หยุดเมื่อ hover

**ลิงก์ปลายทาง** อยู่ที่ `lib/notification-link.ts`: งาน → `/boards?issue=<id>`, สัญญา → `/systems?app=&company=`, ที่เหลือ `/boards` — **เปิดแท็บเดียวเสมอ** (แท็บใหม่ไม่มี token → เด้ง `/login`)

**นโยบายผู้รับ** อยู่ที่ `NotificationsService` (`notifyIssueEvent()` / `notifyStatusChange()` / `notifyAssignmentChange()` / `contractRecipients()`) ใช้ร่วมกันทั้งการลากมือและ rules engine → ข้อความเหมือนกันเป๊ะ; ข้ามคนกระทำ + dedupe + `notify()` ไม่เคย throw (ความสำคัญเป็น best-effort); **ความสำคัญ**ยังคุมรอบเตือนซ้ำ 09:00 ใน `NotificationRepeatsService` (สูงทุกวันไม่จำกัด / กลางอีก 4 วัน / ต่ำอีก 2 ครั้ง) แต่**ไม่ได้ใช้เรียงลำดับและไม่มี chip สีแล้ว** — กล่องเข้าเรียงใหม่สุดก่อน

### ความสำคัญของแจ้งเตือน (สูง/กลาง/ต่ำ) (อัปเดต 2026-11-18)

- **`notifications.priority`** (`high`/`medium`/`low`, CHECK + default `medium`, migration `1829000000000`) ตอนนี้ขับแค่ **ความถี่เตือนซ้ำ** 09:00 (`NotificationRepeatsService`: สูงทุกวันไม่จำกัดจน Resolve / กลางอีก 4 วัน / ต่ำอีก 2 ครั้งวันเว้นวัน) — **ลำดับกล่องเข้า = ใหม่สุดก่อน** (`created_at DESC, id DESC` ใน `list()`; ประวัติใช้ `read_at DESC`) และ **chip สีความสำคัญถูกถอดออก** จาก popover กับ toast ตามคำสั่งผู้ใช้ (ค่าความสำคัญคงอยู่ฝั่ง server) · `list()` ยังใช้ `.limit/.offset` **ไม่ใช่** `.take/.skip` เพราะ take/skip + join จะเข้าโหมด pagination 2 รอบของ TypeORM และอาจอ่าน expression ใน ORDER BY เป็น alias แล้ว throw · `stale` ไม่เข้าสายซ้ำเพราะ `StaleCardsService` ยิงรายวันอยู่แล้ว
- **ที่มาของค่า** (`NotificationsService.notify()`): การ์ดที่ผูก `issue_id` → ยืม `issues.priority_id` แปลงจาก **ชื่อ** (`issue_priorities.name` — ชุดเดียวกับ `PRIORITY_COLORS` ฝั่งบอร์ด; Critical/High→สูง, Medium→กลาง, Low→ต่ำ, ไม่รู้จัก→กลาง, แปลงครั้งเดียวต่อ event ไม่ใช่ต่อผู้รับ) · ชนิดระบบ → hardcode `FIXED_PRIORITY`: 🔴 `ma_depleted`/`app_expired` · 🟡 `app_expiring` · ⚪ `rule_*` · ไม่มีอะไรเลย → กลาง — **ไม่มีตาราง config ไม่มี UI ตั้งค่า** (ข้อตกลง: แก้ทีหลัง = แก้โค้ด)
- **เตือนรายวันถูกถอดออกทั้งหมด** (ข้อสรุปจากผู้ใช้: *"ไม่ต้องมีก็ได้"* — 2026-11-18): `DailyReminderService` (cron 09:00 ที่โพสต์แถว `"N รายการยังไม่อ่าน"` วันละ 1 แถว/คน), `PATCH /auth/profile/reminder`, แถวสวิตซ์ใน `profile-dialog.tsx`, คอลัมน์ `users.daily_reminder_enabled` และ action `daily_digest` ถูกลบหมด · migration **`1832000000000-DropDailyReminder`** ลบ**แถว `type = 'daily_digest'` ที่ค้างอยู่ทั้งหมด**ด้วย (ข้อความ nag ที่ยังไม่อ่าน + `link: null` — ไม่มีอะไรสร้างมันอีกแล้ว) แล้วค่อย drop คอลัมน์; `down()` คืนได้แค่คอลัมน์ แถวกู้ไม่ได้ · **ไม่กระทบอย่างอื่น**: sweep 09:00 ตัวอื่น (`stale-cards.service` / `app-expiry.service`), แถวแจ้งเตือนปกติ, เมล milestone — ไม่เคยพึ่งสวิตซ์นี้ · key i18n `Settings.dailyReminder`/`dailyReminderHint` + `Notifications.actions.daily_digest` ไม่ใช้แล้วแต่**เก็บไว้** (keep-unused-keys)
- **UI**: ไม่เหลืออะไรใน popup โปรไฟล์ — แถว "แจ้งเตือนรายวัน" ถูกถอดพร้อม `Switch` และ `toggleReminder()`; popover ไม่ต้องรู้จัก `daily_digest` อีกต่อไป (label / `isSystemRow` / no-navigate ถูกลบ)
- เทสต์: `notifications.service.spec.ts` (priority สืบทอด/fix map/fail-open/ เรียงใหม่สุดก่อน — เคส "explicit priority ชนะ map" เปลี่ยนจาก `daily_digest` เป็น `ma_depleted`) · `daily-reminder.service.spec.ts` **ถูกลบไปพร้อม service** · e2e ยัง assert `priority` ใน payload

---

## 12. ตัวกรองบอร์ด — "สถานะงาน" (อัปเดต 2026-11-30)

**หลักการ:** ฟิวเตอร์ต้องตรงกับ**เงื่อนไขที่วาดสัญญาณบนการ์ดเป๊ะ** — ไม่ใช่แค่ใส่ปุ่มกรองแล้วคำอธิบายคลาดเคลื่อน · และต้องอยู่ฝั่ง API เพราะคอลัมน์โหลดหน้าละ 20 ใบ + `GET /issues/counts` ใช้ builder ตัวเดียวกัน ถ้ากรองใน browser จะเพี้ยนตอน "โหลดเพิ่ม" และเลขหัวคอลัมน์จะไม่ตรง

- **section ใหม่** ใน popover ตัวกรองของ `/boards` ถัดจาก "สถานะ" ชื่อ **สถานะงาน** มี 4 checkbox **กดหลายตัว = AND**:
  - **ยังไม่เสร็จ** → `?notDone=1` (`status_id <> เสร็จสิ้น OR IS NULL`) — ใช้ state `query.drill.notDone` ตัวเดียวกับ chip ของ dashboard drill (ไม่มี state ซ้ำ)
  - **งานค้าง** → `?stale=1` = OR จาก `rulesEngine.staleRules()` (`status_id = X AND status_changed_at <= now-N วัน`) ตรงกับป้ายส้ม "ค้าง N วัน" · **ไม่มีกฎ active → `1 = 0`** (ฟิวเตอร์เชิงบวกห้าม fallback เป็น "ทั้งหมด" แบบที่ `hideStaleDone` ทำ)
  - **MA หมดอายุ** → `?maDepleted=1` = latch `AppsService.maDepletedPairs()` **และ** มี `rulesEngine.maDepletedLabel()` active — pause กฎป้าย → ป้ายหายและฟิวเตอร์ว่างด้วย (ตรงกับที่เห็น)
  - **ใกล้หมดอายุ (1–7 วัน)** → `?expiring=1` = `AppsService.daysLeftForPairs()` ในช่วง 1..7 และตัดคอลัมน์เสร็จสิ้นออก (ตรงกับกรอบแดง)
- **กลไก flag คู่**: builder เก็บแถวที่ผ่านฟิวเตอร์อื่นแล้ว (select `id`/`app_id`/`status_id`/`company_id`) → ถาม `AppsService` → ค่อย `issue.id IN (…)` (ไม่มีแถวตรง = `[-1]` เพราะ `IN ()` เขียน SQL ไม่ได้) — **ไม่จำลองสูตรอายุสัญญา/MA ลง SQL** เพื่อไม่ให้เพี้ยนจาก `/systems`
- ทุก flag อยู่ใน `IssueListQuery` + `parseIssueListQuery` + `buildFindAllQuery` → `BoardIssueQuery` → `fetchBoardIssues()` / `fetchIssueGroupCounts()` → **บอร์ด/ตาราง/โฟลเดอร์และเลขนับเหมือนกันทุกที่**
- **ไม่ส่ง count ต่อ option** (component `FilterPanel` โชว์เฉพาะที่มีค่า) · i18n `Boards.filter.sectionWork`/`onlyUndone`/`onlyStale`/`onlyMaDepleted`/`onlyExpiring` ครบทั้ง `th.json`/`en.json`
- เทสต์: `issues.service.spec.ts` → `findAll — the board's "สถานะงาน" filters` (6 กรณี)
- **ลำดับการ์ดไม่เปลี่ยน**: ค่าเริ่มต้น `desc` = งานใหม่ขึ้นบนสุดของ "รอรับเรื่อง" (ตอบรับลูกค้าเร็ว) งานค้างมีป้าย/กรอบอยู่แล้ว และปุ่ม ↑↓ ของ toolbar ยังสลับเป็น "ค้างนานสุดอยู่บนสุด" ได้ · แผนดันการ์ดค้างขึ้นบนสุดถูก**ยกเลิก**

---

## 8. SQL ที่ต้องแก้ (ให้คุณลองแก้เอง)

```sql
-- 1) permissions: ต้องมี UNIQUE(code) เพื่อให้ seed upsert ได้
ALTER TABLE permissions ADD CONSTRAINT permissions_code_key UNIQUE (code);

-- 2) positions: เชื่อม role
ALTER TABLE positions ADD COLUMN role_id INTEGER REFERENCES roles(id);
UPDATE positions SET role_id = (SELECT id FROM roles WHERE name = 'customer')
WHERE role_id IS NULL;

-- 3) ตาราง position_permissions (ตำแหน่งแก้สิทธิ์เพิ่มได้)
CREATE TABLE position_permissions (
  id SERIAL PRIMARY KEY,
  position_id INTEGER NOT NULL REFERENCES positions(id) ON DELETE CASCADE,
  permission VARCHAR(100) NOT NULL,
  UNIQUE (position_id, permission)
);

-- 4) issue_statuses: flag จับเวลา (DB ปัจจุบันมีอยู่แล้วบางส่วน)
ALTER TABLE issue_statuses ADD COLUMN IF NOT EXISTS sort_order INTEGER DEFAULT 0;
ALTER TABLE issue_statuses ADD COLUMN IF NOT EXISTS is_timer_running BOOLEAN DEFAULT FALSE;
ALTER TABLE issue_statuses ADD COLUMN IF NOT EXISTS is_end_status BOOLEAN DEFAULT FALSE;

-- 5) issues: ตัด estimate_duration ออก (ค่าเวลามีแค่ 2 ตัว: tracked + actual)
ALTER TABLE issues DROP COLUMN IF EXISTS estimate_duration;
```

**หมายเหตุ:** migration `1791200000000` มีคำสั่ง `ADD COLUMN estimate_duration` ใน `up()` → ต้องลบบรรทัดนั้นออกด้วย (หรือไม่ต้องทำถ้าไม่รัน migration นี้)

**เรื่องบอร์ด (drift) — ต้องตัดสินก่อน:**
- **ทาง A: เก็บบอร์ด** → ไม่รัน migration `1791200000000` และแก้ไฟล์ migration ให้ไม่ drop `boards`/`board_id`
- **ทาง B: เอาบอร์ดออก** → รัน migration ตามเดิม และลบโค้ด/entity ที่เกี่ยวกับบอร์ด

---

## 9. การเพิ่ม/แก้ไขอย่างปลอดภัย

- **เพิ่ม permission:** แก้ `ALL_PERMISSIONS` + `PERMISSION_LABELS` (shared) + INSERT ในตาราง `permissions` (DB) + seed ใน `ROLE_PERMISSIONS`
- **เพิ่ม role:** INSERT ใน `roles` + กำหนด permission ใน `role_permissions` (หรือใช้ template)
- **เพิ่ม position:** INSERT ใน `positions` + เชื่อม `role_id` + กำหนด permission (เริ่มจาก default set = customer + เพิ่ม)
- **เพิ่มสถานะ:** INSERT ใน `issue_statuses` + ตั้ง `is_timer_running`/`is_end_status`/`sort_order` ตามต้องการ
- **ก่อน commit:** รัน `npm run lint` + `npm run typecheck`
