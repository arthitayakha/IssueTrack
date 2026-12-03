# เทสเคส Manual — ล็อกอิน / บัญชีตัวเอง / สิทธิ์ (Auth & Permissions)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `apps/api/src/modules/auth/auth.controller.ts` · `apps/api/src/modules/auth/auth.service.ts` · `apps/api/src/modules/auth/jwt.strategy.ts` · `apps/api/src/modules/auth/roles.guard.ts` · `apps/api/src/modules/permissions/permissions.controller.ts` · `apps/api/src/modules/permissions/permissions.service.ts` · `apps/web/src/app/[locale]/login/page.tsx` · `apps/web/src/components/profile-dialog.tsx` · `apps/web/src/lib/api.ts`
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน (ตรวจ status code กับ controller/service แล้ว)
> **ขอบเขต:** ล็อกอิน/รหัสผ่าน/โปรไฟล์/โทเค็น/ตารางสิทธิ์ — การใช้งานสิทธิ์แต่ละหน้าอยู่ใน doc ของหน้านั้น; ![known] คือข้อเท็จจริงที่ควรระวัง

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456` ทุกบัญชี)

| บทบาท | อีเมล | id | ตำแหน่ง | หมายเหตุ |
| --- | --- | --- | --- | --- |
| admin | `arthitayakha@gmail.com` | 1 | — | บัญชีหลัก |
| admin | `admin@gmail.com` | 24 | — | ใช้ทดสอบ fan-out ข้ามแอดมิน |
| programmer | `programmer@gmail.com` | 13 | Frontend | whitelist สิทธิ์ตามตำแหน่ง |
| programmer | `b@gmail.com` | 23 | Backend | whitelist สิทธิ์ตามตำแหน่ง |
| customer | `arthitaya@gmail.com` | 2 | — | ไม่มีตำแหน่ง → ใช้ role default |

> ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401) · `admin@example.com` จาก `seed.ts` **ไม่มีอยู่จริง** · ไม่มี auto-seed ตอน boot

### 0.2 กติกาสำคัญ

1. **JwtAuthGuard เป็น global** ผ่าน `APP_GUARD` — ออกจากระบบด้วย `@Public()` เท่านั้น; `@Permissions()` อย่างเดียวไม่มีผล ต้องมี `@UseGuards(RolesGuard)` ด้วย
2. **JWT หมดอายุ 7 วัน** (`JWT_SECRET ?? "secret"`) ไม่มี refresh-token flow; ตรวจ user/role active ทุก request
3. **สิทธิ์ effective = ตำแหน่งถ้ามี (whitelist) มิฉะนั้น = role** — `admin` short-circuit เฉพาะตอนไม่มีตำแหน่ง; `PermissionsService` อ่าน DB (`role_permissions`/`position_permissions`) ไม่ใช่ constant `ROLE_PERMISSIONS` (constant เป็น seed + frontend mirror)
4. **`lib/api.ts` เด้ง logout ทันทีที่เจอ 401** — เคสที่ "รหัสผ่านปัจจุบันผิด" ต้องเป็น **403** ไม่ใช่ 401
5. **Rate limit:** `/auth/login` 20/นาที/IP, `/auth/forgot-password` 5/นาที/IP, `/auth/reset-password` 10/นาที/IP

---

## AU01 — ล็อกอิน / โทเค็น

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| auth / login | Login | AU01_TC001 | ล็อกอินสำเร็จ | 1. เปิด `/th/login`<br>2. ใส่ `arthitayakha@gmail.com` / `123456`<br>3. กดเข้าสู่ระบบ | — | ไป `/`; response มี `{ accessToken, user }`, `user.id` เป็น string, มี `positionPermissions`/`companyId`/`companyName` | No Run |
| auth / login | Login | AU01_TC002 | รหัสผ่านผิด → 401 | 1. ใส่รหัสผิด<br>2. กดเข้า | — | 401 `"Invalid email or password"`; UI โชว์ข้อความ error ไม่เด้ง logout ซ้ำ (ยังอยู่หน้า login) | No Run |
| auth / login | Login | AU01_TC003 | อีเมลไม่มี / user ไม่ active → 401 | 1. ใส่ `aom@gmail.com`<br>2. ใส่ `admin@example.com` | — | ทั้งคู่ 401 ข้อความเดียวกับ TC002 (anti-enumeration) | No Run |
| auth / login | Validation | AU01_TC004 | ฟอร์มกรองข้อมูลผิดรูป | 1. ใส่ email ไม่มี `@`<br>2. ใส่รหัส < 6 ตัว | — | ValidationPipe/React hook ตอบ 400 พร้อม field error (email = IsEmail, password = MinLength 6) | No Run |
| auth / JWT | Expiry | AU01_TC005 | โทเค็น expire 7 วัน | 1. แก้ system clock เป็น +8 วัน<br>2. รีเฟรชหน้าที่ต้องการ token | — | 401 → `lib/api.ts` เรียก logout → เด้ง `/login` (ไม่มี refresh flow) | No Run |
| auth / JWT | Guard | AU01_TC006 | ยิง API ไม่แนบ token → 401 | 1. ไม่ล็อกอิน<br>2. ยิง `GET /auth/me`, `GET /rules` ตรง ๆ | — | 401 (global JwtAuthGuard); `GET /auth/forgot-password` / `/auth/login` เป็น `@Public()` → ผ่าน | No Run |
| auth / roles | Guard | AU01_TC007 | `@Permissions` ไม่มี RolesGuard → ไม่กัน | 1. ตรวจโค้ด/ยิง route ที่มีแค่ `@Permissions` ลอย ๆ | — | **ไม่มี route แบบนั้นในโปรเจกต์** — ทุก route ที่ใช้ `@Permissions` ต้องมี `@UseGuards(JwtAuthGuard, RolesGuard)` คู่กัน (ANY-of semantics, 403 `"Insufficient permissions"`) | No Run |

---

## AU02 — จัดการบัญชีตัวเอง (Profile)

> UI: เมนูรูปโปรไฟล์หรือเฟืองในกระดิ่ง → `profile-dialog.tsx` — ค่าแสดงเป็นข้อความก่อน กด ✎ ถึงแปลงช่องนั้นเป็น input inline (Esc ยกเลิก, Enter/ออกจากช่องเก็บค่า; ไม่มี dialog ย่อย) → ปุ่ม **บันทึก** อันเดียวล่างสุด

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| auth / profile | Name | AU02_TC001 | เปลี่ยนชื่อ (ไม่ต้องการรหัสผ่าน) | 1. เปิด profile<br>2. กด ✎ ชื่อช่อง<br>3. พิมพ์ชื่อใหม่<br>4. Enter<br>5. กด "บันทึก" | ล็อกอินแล้ว | `PATCH /auth/profile` `{name}` → 200; ไม่มีการถามรหัสผ่าน; ชื่อใหม่โชว์ใน navbar/activity ทันที | No Run |
| auth / profile | Name | AU02_TC002 | ชื่อว่าง → 400 | 1. ลบชื่อจนว่าง<br>2. กดบันทึก | — | 400 (`name` ห้ามว่าง); UI โชว์ error ที่ช่อง | No Run |
| auth / profile | Phone | AU02_TC003 | แก้เบอร์โทร | 1. กด ✎ ช่องโทรศัพท์<br>2. กรอก<br>3. บันทึก | — | `PATCH /auth/profile` รับ `{name, phone?}`; เบอร์โชว์ใน profile; ไม่มีผลต่อการล็อกอิน | No Run |
| auth / profile | Email | AU02_TC004 | เปลี่ยนอีเมล → ถามรหัสผ่านปัจจุบัน | 1. กด ✎ อีเมล<br>2. เปลี่ยน<br>3. กดบันทึก<br>4. ใส่รหัสผ่านปัจจุบันในกล่องยืนยัน | อีเมลใหม่ยังไม่มีคนใช้ | 1. มีกล่องยืนยัน**เฉพาะตอนอีเมลเปลี่ยนจริง** (แก้อย่างเดียวไม่ถาม)2. `PATCH /auth/profile/email` → 200; อีเมลโชว์เต็มไม่ mask | No Run |
| auth / profile | Email | AU02_TC005 | รหัสผ่านปัจจุบันผิด → 403 (ไม่ใช่ 401) | 1. เปลี่ยนอีเมล<br>2. ใส่รหัสผิด<br>3. ยืนยัน | — | 403 `"Current password is incorrect"` — **ต้องไม่เป็น 401** (ไม่งั้น `lib/api.ts` เด้ง logout กลางทาง) | No Run |
| auth / profile | Email | AU02_TC006 | อีเมลซ้ำ / อีเมลเดิม → 409 / 400 | 1. เปลี่ยนเป็น `admin@gmail.com` (ของคนอื่น)<br>2. เปลี่ยนเป็นอีเมลเดิมตัวเอง | — | 1. 409 `"Email is already in use"`2. 400 (same email) | No Run |
| auth / profile | Password | AU02_TC007 | เปลี่ยนรหัสผ่าน → อีเมลแจ้ง? | 1. กด ✎ ของแถวรหัสผ่าน (`••••••••`)<br>2. กรอก current + new<br>3. บันทึก<br>4. logout<br>5. login ด้วยรหัสใหม่ | — | 1. เปิด**ฟอร์มเปลี่ยนรหัส** (ไม่ใช่ inline editor)2. `PATCH /auth/profile/password` → `{changed:true}`; bcrypt rounds 123. รหัสเก่า 401 ใหม่ผ่าน | No Run |
| auth / profile | Password | AU02_TC008 | current ผิด → 403; new เดิม → 400 | 1. ใส่ current ผิด<br>2. ใส่ new = current | — | 1. 403 (ไม่ logout)2. 400; ทั้งคู่ UI โชว์ error ที่ฟอร์ม | No Run |
| auth / profile | Avatar | AU02_TC009 | อัปโหลด/ลบรูปโปรไฟล์ | 1. กดดินสอบนรูป<br>2. เลือกไฟล์ image<br>3. เลือกไฟล์ SVG / ไฟล์ > 2MB<br>4. กด "ลบรูป" | — | 1. รูปอัปเดต2. SVG/เกิน 2MB → 400 (`image/*` only)3. `DELETE /auth/profile/avatar` → 200; ถ้าไม่มีรูป `GET` คืน **204** | No Run |
| auth / profile | Reset while signed-in | AU02_TC010 | รีเซ็ตโดยไม่ต้องใส่ current | 1. ล็อกอิน<br>2. ยิง `POST /auth/profile/reset-password` `{newPassword}` | — | `{reset:true}`; new == current → 400 (route นี้มีจริง นอกเหนือจาก forgot-password) | No Run |

---

## AU03 — ลืมรหัสผ่าน (Forgot / Reset)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| auth / forgot | Anti-enumeration | AU03_TC001 | ทุกอีเมลตอบเหมือนกัน | 1. `POST /auth/forgot-password` ด้วยอีเมลที่มี / ไม่มี / inactive<br>2. เปรียบเทียบ response | — | ทุกเคส **200 `{ok:true}`** (anti-enumeration); rate limit 5/นาที/IP | No Run |
| auth / forgot | DEV link | AU03_TC002 | ไม่มี SMTP → ลิงก์พิมพ์ใน console | 1. เช็ค `apps/api/.env`<br>2. `SMTP_HOST` ว่าง<br>3. ยิง forgot-password<br>4. ดู console ของ API | `SMTP_HOST` ว่าง | พิมพ์ `[DEV] password reset link for <email>: <url> (SMTP_HOST is not set)`; **ไม่พิมพ์ใน production** | No Run |
| auth / forgot | Token | AU03_TC003 | ลิงก์ไปหน้า reset + ใช้ได้ครั้งเดียว | 1. เปิดลิงก์ `/{locale}/reset-password?token=…`<br>2. กรอกรหัสใหม่<br>3. ส่ง<br>4. ใช้ token เดิมซ้ำ | — | 1. หน้า reset เปิดได้2. `POST /auth/reset-password` → 200; token ใช้ซ้ำไม่ได้400; TTL 30 นาที; hash เก็บใน DB (sha256) | No Run |
| auth / forgot | Resend | AU03_TC004 | กดซ้ำภายใน 60 วิ → เงียบ | 1. forgot<br>2. forgot อีกครั้งทันที | — | ยัง `{ok:true}` แต่ไม่สร้าง token ใหม่/ไม่ส่งเมลซ้ำ (resend <60s ถูกข้ามเงียบ) | No Run |
| auth / forgot | Config | AU03_TC005 | SMTP จริงต้องใช้ App Password | 1. กรอก `SMTP_HOST`/`SMTP_PORT`/`SMTP_USER`/`SMTP_PASS`/`MAIL_FROM` แล้ว restart<br>2. ยิง forgot | มี Gmail 2FA | เมลส่งจริง; `SMTP_PASS` ต้องเป็น App Password 16 ตัว (รหัสธรรมดา → "ป้องกันไม่ให้แอปเข้าถึงบัญชี"); `MAIL_FROM` = ที่อยู่ Gmail นั้น; `node --watch` **ไม่ restart เมื่อ .env เปลี่ยน** | No Run |

---

## AU04 — ตารางสิทธิ์ (Permissions Matrix)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| permissions / matrix | Read | AU04_TC001 | ดู matrix | 1. แอดมินเปิดหน้า Permissions<br>2. ยิง `GET /permissions` | — | คืน `{roles, permissions, labels, categories, grants}`; `GET /permissions/my` ใช้ได้กับทุกคนที่ล็อกอิน (ไม่ต้องมี `permission.view`) | No Run |
| permissions / matrix | Write | AU04_TC002 | แก้ matrix แล้วมีผลทันที | 1. `PUT /permissions` `{grants}` ปลด/เพิ่มสิทธิ์ของ role<br>2. ให้ user ของ role นั้น logout/login ใหม่<br>3. ลองเข้าเมนูที่ถูกเปลี่ยน | `permission.update` | 1. 200; 2. token ใหม่มี effective permission ตาม matrix; 3. เมนู/route เปลี่ยนตาม (frontend mirror อ่าน constant อาจยังโชว์จนกว่า reload — ให้เช็ค API ด้วย) | No Run |
| permissions / matrix | Refresh | AU04_TC003 | Reset / Refresh ต้องใช้ `permission.update` | 1. `POST /permissions/reset`<br>2. `POST /permissions/refresh` จากบัญชีที่ไม่มีสิทธิ์ | — | ทั้งคู่ 403 สำหรับคนไม่มี `permission.update` (refresh เป็น **POST** ไม่ใช่ GET) | No Run |
| permissions / matrix | Whitelist | AU04_TC004 | ตำแหน่งเป็น whitelist ไม่ union กับ role | 1. ไปตารางตำแหน่ง<br>2. ปลด `system.view` ออกจาก Backend<br>3. ล็อกอิน `b@gmail.com` (Backend)<br>4. เปิด `/systems` | — | `b` เข้า `/systems` ไม่ได้แม้ role programmer จะมีสิทธิ์บางตัว — **role ไม่ถูก union** (ถ้าไม่มีตำแหน่งจึงใช้ role default) | No Run |
| permissions / matrix | Backfill | AU04_TC005 | API boot เติมสิทธิ์ที่ขาดจาก default | 1. ลบแถว `role_permissions` ของ `system.view` ของ customer ด้วย SQL<br>2. restart API<br>3. `GET /permissions` | — | แถวกลับมาโดยอัตโนมัติ (`PermissionsService.onModuleInit` backfill จาก `ROLE_PERMISSIONS`) — ฉะนั้นการ "ลบอย่างเดียว" ไม่พอต้องแก้ constant ด้วย | No Run |
| permissions / matrix | Grant codes | AU04_TC006 | โค้ดสิทธิ์ที่ถูกถอดไม่กลับมา | 1. ตรวจ role customer/programmer ไม่มี `status.view`/`priority.view`/`label.view`<br>2. ลบ/เพิ่มตำแหน่งใหม่<br>3. ดู tick default ของตำแหน่งใหม่ | — | 1. ไม่มี 3 โค้ดนี้ (migration 1817 + constant เปลี่ยน)2. ตำแหน่งใหม่ seed จาก `permissionsForRole("customer")` → มี `system.view` tick มาด้วย (ผลข้างเคียงที่จดไว้) | No Run |

---

## 5. ชangelog

| วันที่ | ผู้แก้ | รายการ |
| ------ | ------ | ------ |
| 2026-12-03 | — | สร้างไฟล์ใหม่ — ตรวจ status code กับ controller/service จริง (403 wrong-password, 409 email ซ้ำ, 204 avatar miss, rate limit, route reset-password เพิ่มเติม) |
