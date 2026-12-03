# เทสเคส Manual — ธีม / i18n / Navigation (UI Shell)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `apps/web/src/middleware.ts` · `apps/web/src/i18n/request.ts` · `apps/web/src/i18n/routing.ts` · `apps/web/src/app/[locale]/layout.tsx` · `apps/web/src/lib/theme.ts` · `apps/web/src/lib/permissions.ts` · `apps/web/src/store/auth.store.ts` (useAuthStore)
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A`
> **อัปเดตล่าสุด:** 2026-12-03 — สร้างใหม่ให้ตรงโค้ดปัจจุบัน (แยกจาก docs ของระบบกฎ/บอร์ด)
> **ขอบเขต:** เฉพาะ "เปลือก" ของแอป (locale, theme, layout, nav, auth persistence) — ไม่ครอบเนื้อหาหน้าแต่ละด้าน (ดู `test-cases-*.md` อื่น)

---

## 0. ก่อนเริ่มทดสอบ

- เบราว์เซอร์ที่ล้าง cache/localStorage/sessionStorage แล้ว (หรือใช้โปรไฟล์ใหม่) สำหรับเคส first-load
- บัญชีทดสอบ: `arthitayakha@gmail.com` (admin) · `arthitaya@gmail.com` (customer) · `programmer@gmail.com` (programmer, ตำแหน่ง Frontend) — รหัสผ่าน `123456` ทุกบัญชี
- ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401)
- **บั๊กที่จดไว้ ยังไม่แก้:** ภาษาอังกฤษไม่ render — `i18n/request.ts` รับ `{ locale }` แต่ next-intl v4 ส่ง `requestLocale` (Promise) → locale เป็น `undefined` → fallback `th` เสมอ แม้ `<html lang>` จะเป็น `en`; เคส UI01_TC005–TC007 ต้องทำเครื่องหมาย **Known issue** ไม่ใช่ Failed มั่ว

---

## UI01 — Locale & Routing

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| i18n / middleware | Locale routing | UI01_TC001 | เปิด root → redirect ไป `/th` | 1. เปิด `http://localhost:3000/` (ไม่มี locale) | เบราว์เซอร์สะอาด | 307 redirect ไป `/th` (locale เริ่มต้น = `th`) | No Run |
| i18n / middleware | Locale routing | UI01_TC002 | `/en` เปิดได้แต่เนื้อหาเป็นไทย (Known issue) | 1. เปิด `http://localhost:3000/en/login`<br>2. ดู `<html lang>` และข้อความบนหน้า | — | 1. หน้าโหลด `<html lang="en">`2. **ข้อความยังเป็นภาษาไทยทุกจุด** (บั๊ก i18n/request.ts — ทำเครื่องหมาย Known issue) | No Run |
| i18n / middleware | Locale routing | UI01_TC003 | locale ไม่ถูกต้อง → 404 | 1. เปิด `/xx`<br>2. เปิด `/th/xxxxx` (route ไม่มีจริง) | — | 1. locale `xx` → notFound()/404 ตาม next-intl config2. route `xxxxx` → 404 | No Run |
| i18n / middleware | Locale routing | UI01_TC004 | Navigation ใช้ helper ของ next-intl | 1. ล็อกอินแล้วกดลิงก์ใน sidebar หลายอัน<br>2. สังเกต URL ระหว่างทาง | ล็อกอินแล้ว | URL ทุกอันอยู่ใต้ `/{locale}/…` ไม่หลุดไป route ที่ไม่มี locale (ลิงก์มาจาก `@/i18n/navigation` ไม่ใช่ `next/navigation`) | No Run |
| i18n / messages | Key parity | UI01_TC005 | ข้อความไทยครบทุกหน้าที่ใช้ | 1. เปิดทุกหน้าด้วย `/th/...`<br>2. สแกนหาข้อความ `Notifications.actions.*` / `Settings.*` ที่โผล่เป็น key ดิบ | ล็อกอิน admin | ไม่มี key ดิบโชว์ (เช่น `Notifications.actions.created`) — ทุก key แปลเป็นภาษาไทย | No Run |
| i18n / messages | Key parity | UI01_TC006 | คีย์ที่ "ไม่ใช้แล้วแต่เก็บไว้" ไม่โผล่ใน UI | 1. ดูป๊อปอัพแจ้งเตือน / หน้า settings<br>2. เช็คว่าไม่มีข้อความ daily digest / archive / unlock rule โชว์ | — | key อย่าง `Settings.dailyReminder`, `Notifications.actions.daily_digest`, `Settings.deductionsRoundLabel` รวมถึง `Boards.cancelIssue*` ไม่โผล่ใน UI (keep-unused-keys อยู่ในไฟล์ message แต่ไม่ถูก render) | No Run |
| i18n / messages | Key parity | UI01_TC007 | ประวัติการทำงาน/กฎโชว์ชื่อใหม่ตาม rename | 1. เปลี่ยนชื่อสถานะ "รอรับเรื่อง" ใน `/master-data`<br>2. เปิดแท็บระบบอัตโนมัติ<br>3. ดูชื่อกฎที่อ้างสถานะนั้น | มีกฎอ้างสถานะ | ชื่อกฎอัปเดตเป็นชื่อใหม่ทันที (RuleNameResolver + refresh on rename) | No Run |

---

## UI02 — Theme

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| theme / MUI | ThemeProvider | UI02_TC001 | หน้าเว็บใช้ theme จาก `lib/theme.ts` | 1. เปิด `/th/login`<br>2. ตรวจสีพื้นหลัง/palette ของปุ่ม/การ์ด | — | สีมาจาก theme token (`theme.palette.*`, `theme.custom.loginGradient`, `theme.custom.cardShadow`) ไม่ใช่ hex ที่ฝังใน component | No Run |
| theme / MUI | Theme tokens | UI02_TC002 | palette navy / sky ถูก augment | 1. เปิดหน้าที่ใช้สี navy/sky (navbar/dashboard)<br>2. ตรวจว่าไม่มีสีเพี้ยนหลัง hot reload | — | สี `navy` / `sky` ถูกใช้ผ่าน token (ไม่ hardcode `#...` / `rgba(...)` ใน component) | No Run |
| theme / MUI | CssBaseline | UI02_TC003 | CssBaseline ถูก mount | 1. เปิดหน้าใดก็ได้<br>2. ตรวจ reset ของ margin/build-in font | — | ไม่มี default margin ของ browser; font ตาม theme | No Run |

---

## UI03 — Auth persistence & route gate (ฝั่ง client)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| auth store | Remember me | UI03_TC001 | ไม่ติ๊ก remember → เก็บใน sessionStorage | 1. ล็อกอิน **ไม่ติ๊ก** remember me<br>2. เปิด DevTools<br>3. Application<br>4. Storage<br>5. ปิดแท็บแล้วเปิดใหม่ | — | 1. key `kanban-auth` อยู่ใน **sessionStorage**2. แท็บใหม่ (session ใหม่) ต้องล็อกอินใหม่ | No Run |
| auth store | Remember me | UI03_TC002 | ติ๊ก remember → เก็บใน localStorage | 1. ล็อกอิน **ติ๊ก** remember me<br>2. ตรวจ storage<br>3. ปิด/เปิด browser ใหม่ | — | 1. key `kanban-auth` อยู่ใน **localStorage**2. เปิด browser ใหม่ยังล็อกอินอยู่ | No Run |
| auth store | Logout | UI03_TC003 | ออกจากระบบล้าง state | 1. กด logout<br>2. ตรวจ storage<br>3. กด back ไปหน้าเดิม | ล็อกอินแล้ว | 1. key `kanban-auth` หาย2. หน้าที่กันไว้เด้งไป `/login` (route gate ทำใน useEffect ฝั่ง client) | No Run |
| route gate | Client-side gate | UI03_TC004 | หน้าถูกกันก่อน render เนื้อหา | 1. ออกจากระบบ<br>2. พิมพ์ URL `/th/boards` ตรง ๆ | ไม่ล็อกอิน | เห็น flash ของหน้าได้แล้วเด้ง `/login` (การกันทำฝั่ง client ไม่ใช่ middleware) | No Run |
| permissions | usePermissions | UI03_TC005 | role default ตอนยังไม่ล็อกอิน = customer | 1. เปิด `/th/login`<br>2. ตรวจ `usePermissions()` ผ่าน React DevTools หรือดู nav ที่โชว์ | ไม่ล็อกอิน | `roleName = "customer"`, `can(...)` กับสิทธิ์ admin คืน false | No Run |
| permissions | usePermissions | UI03_TC006 | ตำแหน่งเป็น whitelist (ไม่ union กับ role) | 1. ล็อกอิน `b@gmail.com` (Backend)<br>2. ไป `/master-data`<br>3. ตารางตำแหน่ง ปลด `status.view` ออกจาก Backend<br>4. รีโหลด | มี `system.view` ฯลฯ ในตำแหน่ง | หน้า master-data หายไปสำหรับ b ทันที (role programmer ไม่ถูก union เข้ามา) — กลับติ๊คคืนหลังเทสต์ | No Run |

---

## UI04 — Navigation / Sidebar

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status |
| ------------------------ | ------------------ | ------------ | -------------- | --------- | ------------ | --------------- | ----------- |
| sidebar | Single board | UI04_TC001 | เมนู "บอร์ด" เข้า `/boards` ตรง ๆ | 1. ล็อกอิน admin<br>2. กด "บอร์ด" ใน sidebar | — | ไป `/{locale}/boards` **ไม่มี**หน้ารวมบอร์ด/ตัวเลือกบอร์ด (แอปเป็นบอร์ดเดียว — ไม่มีตาราง/CRUD `boards`) | No Run |
| sidebar | Removed pages | UI04_TC002 | `/automation/**` ทุกอัน redirect ไปแท็บกฎ | 1. พิมพ์ `/th/automation`, `/th/automation/new`, `/th/automation/123`, `/th/automation/runs` | ล็อกอิน admin | ทุก URL 307 → `/th/master-data?tab=automation` (redirect แล้ว**ไม่ auto-open** ป๊อปอัพใด ๆ) | No Run |
| sidebar | Removed pages | UI04_TC003 | `/notifications` เป็น redirect stub | 1. พิมพ์ `/th/notifications` | ล็อกอิน | 307 → `/` — ไม่มีหน้า inbox เต็ม (กล่องเข้าเป็น popover ที่กระดิ่งเท่านั้น) | No Run |
| sidebar | Permission-driven items | UI04_TC004 | เมนู master-data เปิดด้วย `automation.*` ด้วย | 1. ใช้บัญชีที่มีแค่ `automation.view`<br>2. ดู sidebar | ต้อง grant สิทธิ์ทดสอบใน DB | เห็นเมนู "จัดการข้อมูลหลัก" และเข้า `/master-data?tab=automation` ได้ (ANY-of `status.view`/`priority.view`/`label.view`/`automation.*`) | No Run |
| sidebar | Permission-driven items | UI04_TC005 | ลูกค้าเห็น "ข้อมูลระบบ" แบบอ่านอย่างเดียว | 1. ล็อกอิน `arthitaya@gmail.com`<br>2. ดู sidebar<br>3. กด "ข้อมูลระบบ" | ลูกค้ามี `system.view` | เห็นเมนู + หน้า `/systems` โชว์เฉพาะสัญญาของบริษัทตัวเอง; ไม่มีปุ่มเพิ่ม/แก้/ลบ/ต่ออายุ/ซื้อ/ลบรายการ | No Run |

---

## 5. ชangelog

| วันที่ | ผู้แก้ | รายการ |
| ------ | ------ | ------ |
| 2026-12-03 | — | สร้างไฟล์ใหม่ — แยกเคส UI shell (locale/theme/auth/nav) ออกจาก docs ของระบบกฎ–บอร์ด; จด Known issue ภาษาอังกฤษไว้ใน UI01_TC002 |
