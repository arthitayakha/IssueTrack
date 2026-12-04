# เทสเคส Manual — Automation / Rules / Board / Work Sessions

> ไฟล์นี้รวม Test Case ของหน้าระบบอัตโนมัติและหน้าบอร์ด รวม Trigger × Action Matrix และ Technical Reference ของ Rule Engine ไว้ที่เดียว เพื่อไม่ต้องทดสอบหน้าเดิมจากหลายไฟล์

## ส่วนที่ 1 — Test Cases: Rules และ Board

# เทสเคส Manual — หน้ากฎอัตโนมัติ (/master-data?tab=automation) & หน้าบอร์ด (/boards)

> **ประเภทเอกสาร:** Manual QA Test Case (ตรวจด้วยมือ) — ต่างจาก e2e อัตโนมัติใน `apps/api/test/e2e/`
> **อ้างอิงโค้ด:** `packages/shared/src/rules.ts` · `apps/api/src/modules/rules/rules-engine.service.ts` · `apps/api/src/modules/issues/issues.service.ts` · `apps/web/src/app/[locale]/boards/page.tsx` · `apps/web/src/components/rules/`
> **จำนวนเคส:** 143 เคส (TS01–TS10 — ปรับปรุงให้ตรงโค้ดปัจจุบัน)
> **วิธีใช้:** ทำตาม Test Step เรียงลำดับ → เทียบ Expected result → เปลี่ยน Test status จาก `No Run` เป็น `Passed` / `Failed` / `Incomplete` / `Deferred` / `Blocked` / `N/A` และจดหมายเหตุเมื่อ Failed
> **อัปเดตล่าสุด:** 2026-12-03 — ย้าย path `/automation/**` ไป `/master-data?tab=automation` + ป๊อปอัพ; ลบ trigger ที่ถูกถอด; เพิ่ม `ma.depleted` / `ma.expired` / `issue.require_task_type` / `issue.customer_delete_status`; แก้บัญชีทดสอบ (`aom@gmail.com` หายไป); ลบเคส archive/unlock rule ที่ไม่มีแล้ว

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456` ทุกบัญชี)

| บทบาท | อีเมล | ใช้ทดสอบอะไร |
| --- | --- | --- |
| admin | `arthitayakha@gmail.com` (id 1)<br />`admin@gmail.com` (id 24) | สร้าง/แก้/ลบกฎ, ทุกเคสหลัก — **มี 2 คน ใช้ทดสอบ fan-out แจ้งเตือนข้ามแอดมินได้** |
| programmer | `programmer@gmail.com` (ตำแหน่ง Frontend)<br />`b@gmail.com` (ตำแหน่ง Backend) | ไม่มี `automation.*`; **มีตำแหน่ง → ใช้ permission ของตำแหน่งเป็น whitelist** (Frontend ให้เพิ่มหลายตัว, Backend ให้ `issue.delete`) |
| customer | `arthitaya@gmail.com` (id 2) | ไม่มีตำแหน่ง — จำกัดสิทธิ์ตาม role จริง (**ไม่มี** `issue.delete` / `issue.all.update` / `time.actual.edit` / `automation.*`); มี `system.view` แบบอ่านอย่างเดียว |

> ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401) — ใช้ `arthitayakha@gmail.com` (admin) แทนทุกที่
> ⚠️ **สิทธิ์ effective = ตำแหน่งถ้ามี (whitelist) มิฉะนั้น = role** — programmer ทั้งสองคนมีตำแหน่ง ดังนั้นบางเคสที่คิดว่า "ไม่มีสิทธิ์" อาจมีจริงมาจากตำแหน่ง เช่น `b@gmail.com` (Backend) **มี `issue.delete`** ลบการ์ดได้ทุกสถานะ ขณะที่ customer (`arthitaya`) ไม่มีเลย ลบไม่ได้แม้แต่ในคอลัมน์แรก

### 0.2 ข้อมูลตั้งต้นที่ต้องเตรียมก่อนเริ่ม

- สถานะอย่างน้อย **4 คอลัมน์** (เช่น รอรับเรื่อง → รอดำเนินการ → กำลังดำเนินการ → เสร็จสิ้น)
- **Position** 2 ตัวพร้อม user แล้ว: **Frontend** (`programmer@gmail.com`) และ **Backend** (`b@gmail.com`) — ใช้กับ action "มอบหมาย" และเป็นแหล่ง permission ของ programmer
- **Label** ≥ 2 ตัว · **Category** ≥ 2 ตัว · **Priority** ≥ 2 ระดับ
- ผู้ใช้แต่ละบัญชีรู้จัก "การ์ดทดสอบ" ของตัวเอง (สร้างใหม่ตอนเริ่มแต่ละ TS จะดีที่สุด)

### 0.3 กติกาสำคัญ (อ่านก่อนทุกครั้ง)

1. **ก่อนเริ่มแต่ละกลุ่ม TS: pause กฎอื่นทั้งหมด** ใน `/master-data?tab=automation` และเหลือไว้เฉพาะกฎที่เคสนั้นใช้ — ไม่งั้นผลทดสอบปนกัน
   - หน้า `/automation`, `/automation/new`, `/automation/[id]`, `/automation/runs` **ถูกลบหมด** (307 redirect มาที่แท็บนี้) — รายการกฎคือแท็บ "ระบบอัตโนมัติ" (แท็บที่ 7); สร้าง/แก้เป็นป๊อปอัพ `rule-wizard-dialog.tsx` (ปุ่ม "สร้างกฎ" / ไอคอน ✏️ แถว), ประวัติเป็นป๊อปอัพ `run-history-dialog.tsx` (ปุ่ม "ดูประวัติการทำงาน") — redirect แล้ว**ไม่ auto-open**
2. **มีกฎ seed เปิดอยู่ 3 ตัวที่เป็น "guard"** — pause ก่อน แล้ว **resume คืนหลังจบเคสเสมอ**:
   - `issue.move_step_only` → 400 เมื่อลากข้ามคอลัมน์
   - `issue.require_task_type` (`{"status":1}` = รอรับเรื่อง) → 422 เมื่อยังไม่เลือกประเภทงาน + ล็อกช่องกรอก
   - `issue.customer_delete_status` (ถ้ามี) → กันลูกค้าลบนอกคอลัมน์ที่กำหนด
3. **Skip reason เห็นแค่ใน log เซิร์ฟเวอร์** (ฝั่ง API) — UI ไม่แสดง เช่น `timer already running` / `no user to own the timer` / `label already present`
4. **สร้างกฎซ้ำไม่ได้** — `ruleSignature()` คือ trigger + template + action + conditions + config; ซ้ำแล้ว 409 (wizard เตือนและ disable ปุ่มบันทึก)
5. **กฎ `require_task_type` / `move_step_only` / `customer_delete_status` / `notify_stale` / `hide_from_board` เป็นสวิตซ์/นโยบาย** — engine คืน `skipped` เสมอเมื่อมี event ยิงผ่าน ผลเกิดจากการอ่านกฎตอนลบ/ลาก/query แทน

### 0.4 ข้อเท็จจริงของระบบที่นักทดสอบต้องรู้

| # | ความจริงของระบบ | ผลกระทบต่อการทดสอบ |
| - | ---------------- | -------------------- |
| 1 | `GET /rules/activity` (ป๊อปอัพประวัติการทำงาน) แสดงแค่ audit `rule.created` / `rule.updated` / `rule.deleted` | **ห้ามใช้ยืนยันว่ากฎ "รัน" จริง** — ให้ดูผลบนการ์ด/บอร์ดแทน |
| 2 | Action ที่เขียนข้อมูลตรง (`set_priority`, `move_status`, `assign`, `lock`, `delete`, `restore`, label, timer …) **ไม่สร้าง notification และไม่สร้าง activity log** — ยกเว้น `move_status` (แจ้งเมื่อเปลี่ยนจริง), `assign`/`unassign` (แจ้งมอบหมาย), `comment` (activity `comment.created`) | อย่าคาดหวังแจ้งเตือน/ประวัติจากการกระทำเหล่านี้ |
| 3 | Rule action **ไม่ trigger rule ตัวอื่นต่อ** (เอนจินกัน re-entry เอง) | กฎ A ย้ายการ์ด → ไม่ทำให้กฎ trigger "การ์ดถูกลาก" ตัวอื่นยิงตาม |
| 4 | `work_session.started` / `work_session.stopped` **จุดจาก UI ตรง ๆ ไม่ได้** (บอร์ดไม่มีปุ่มจับเวลา — นาฬิกาเดินเพราะ rule) | ทดสอบผ่าน rule ตอนลาก หรือยิง API `POST /work-sessions/issue/:id/start` และ `/stop` |
| 5 | **Trigger ที่ถูกถอดแล้ว:** `issue.title_changed` / `issue.description_changed` / `issue.deleted` / `issue.restored` / `comment.created` / `attachment.created` — notification/activity และป้าย "ค้าง N วัน" ยังเกิดจากโค้ดปกติ แต่**ไม่มี automation hook** | อย่าสร้างกฎด้วย trigger เหล่านี้ (wizard ไม่เสนอ; ยิง API ตรงก็ไม่มี event ไปหา engine) |
| 6 | กฎ `move_step_only` **เมินเงื่อนไขของตัวเอง** (ตั้งอะไรก็เหมือนกัน) · `require_task_type` ก็เมินเช่นกัน (อ่านแค่ status จาก Step ①) | อย่าทดสอบความต่างของเงื่อนไขในกฎเหล่านี้ (ยกเว้นการเปลี่ยนสถานะที่จับ) |
| 7 | เงื่อนไขในกฎ 1 ใบ = **AND เท่านั้น** (ยังไม่มี OR ในระบบ) | เคสหลายเงื่อนไขต้อง "จริงพร้อมกันทุกข้อ" |
| 8 | **สิทธิ์:** `/master-data` กับเมนู sidebar รับ `automation.view || automation.update` ด้วย; `RuleList` ซ่อนสวิตซ์/แก้/ลบเมื่อไม่มี `automation.update`; ป๊อปอัพประวัติใช้ `automation.view` | เคสสิทธิ์ต้องแยก "ดูได้แต่แก้ไม่ได้" ให้ชัด |
| 9 | **สิทธิ์ effective = ตำแหน่งถ้ามี (whitelist) มิฉะนั้น = role** | ก่อนเขียน/รันเคสสิทธิ์ ให้เช็คตำแหน่งของบัญชีนั้นก่อน — อย่าเหมาว่า "programmer ไม่มีสิทธิ์ X" เสมอไป |
| 10 | ไม่มี endpoint `PATCH /notifications/:id/archive` และไม่มี daily digest / reminder อีกแล้ว | ลบเคส archive ออก; กระดิ่งอ่าน = `PATCH /notifications/:id/read` (แถวยังอยู่ใน DB) |
| 11 | **`issue.unlock` เป็น `unsupported`** — wizard ไม่เสนอ "ปลดล็อกการ์ด"; `unlockAvailable` เป็น false เสมอ | สถานะที่ล็อกคือผนึก — pause กฎล็อกในแท็บระบบอัตโนมัติคือทางเดียว (อีกทางคือ one-shot flag รายใบที่ยังปลดได้ผ่าน `PUT /issues/:id/unlock`) |
| 12 | `issue.delete` / `issue.restore` = soft เท่านั้น (`deletedAt`) เรียก "ยกเลิก" ใน UI — ไม่มีสถานะ "ยกเลิก" อีกแล้ว (ถูกลบโดย migration `1831000000000`) | อย่าหาคอลัมน์ "ยกเลิก" บนบอร์ด |

---

## TS01 — หน้ากฎ: สร้าง / แก้ไข / ลบ / เปิด-ปิดกฎ (Wizard & CRUD)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC001   | สร้างกฎผ่าน wizard 3 ขั้นตอนสำเร็จ                                                                     | 1. ล็อกอิน `arthitayakha@gmail.com`<br>2. ไป `/master-data?tab=automation`<br>3. ปุ่ม "สร้างกฎ"<br>4. Step ①: เหตุการณ์ "การ์ดถูกลาก"<br>5. template "เมื่อการ์ดถูกลากไปยัง {status}" = รอรับเรื่อง<br>6. Step ②: การกระทำ "เพิ่มป้ายกำกับ" = ป้าย "รอดำเนินการ"<br>7. Step ③: ตรวจประโยคสรุป<br>8. บันทึก | กฎอื่น pause หมดแล้ว / มี label "รอดำเนินการ" | 1. สร้างสำเร็จ ป๊อปอัพปิด → รายการในแท็บ refetch เห็นกฎใหม่ เปิดใช้งานอยู่ (isActive = true)2. แอดมินคนอื่น (`admin@gmail.com`) ได้แจ้งเตือน `rule_created`3. ป๊อปอัพประวัติการทำงานมีแถว `rule.created` | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC002   | Step ① ไม่เลือก template → ไปต่อไม่ได้                                                                    | 1. เปิดป๊อปอัพ "สร้างกฎ"<br>2. เลือกเหตุการณ์ "การ์ดถูกลาก" แต่**ไม่เลือก** template<br>3. กด "ถัดไป" | ล็อกอิน admin                                                    | 1. ขึ้นข้อความ error ตาม i18n (errTemplate)2. ค้างอยู่ Step ① ไม่ไป Step ②                                                                                                                                                                                                                                                 | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC003   | Template ที่มี slot แต่ไม่กรอกค่า → บันทึกไม่ได้                                                | 1. เลือก template "ลากไป {status}" แต่**ไม่เลือกสถานะ**<br>2. พยายามไปขั้นถัดไป / บันทึก | อยู่ใน wizard                                                     | ช่องที่ว่างถูกไฮไลต์ error และไปต่อ/บันทึกไม่ได้                                                                                                                                                                                                                                                 | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC004   | Action ที่เป็น echo ถูกซ่อนจากตัวเลือก                                                                | 1. เลือกเหตุการณ์ "การ์ดถูกลาก"<br>2. template "ลากไป {status}"<br>3. ไป Step ②<br>4. กวาดดูทุก category ของ action | อยู่ใน wizard                                                     | ไม่เห็น action "ย้ายการ์ดไปสถานะอื่น" (`issue.move_status`) ในตัวเลือกเลย (เป็น echo ของ trigger)                                                                                                                                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC005   | Action ที่ยังไม่รองรับ (`issue.set_time` / `issue.unlock`) ไม่โผล่                                      | 1. เลือกเหตุการณ์ "เริ่มจับเวลา"<br>2. ไป Step ② ทุก category<br>3. กลับไปเลือก "การ์ดถูกลาก"<br>4. ดูทุก category อีกครั้ง | อยู่ใน wizard                                                     | ไม่เห็น action "ตั้งเวลาแก้ไขจริง" และ "ปลดล็อกการ์ด" (status = unsupported ถูกซ่อนทั้งหมด)                                                                                                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC006   | Action ที่แนะนำเรียงขึ้นก่อน                                                                              | 1. เลือกเหตุการณ์ "การ์ดถูกลาก"<br>2. template "ลากไป {status}"<br>3. ไป Step ② แล้วสังเกตลำดับ | อยู่ใน wizard                                                     | กลุ่ม action ที่แนะนำ (บังคับเลือกประเภทงาน, กำหนดสถานะที่ลูกค้าลบได้, เริ่ม/หยุด/รีเซ็ตเวลา, อนุญาตกรอกเวลา, ล็อก, เปิดวิเคราะห์/การแก้ไข) ขึ้นก่อน action อื่นในกลุ่มเดียวกัน (ตาม `getRecommendedActions()`)                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC007   | เหตุการณ์ที่ไม่ใช่ "การ์ดถูกลาก" ไม่เห็น action "บังคับลากทีละคอลัมน์" | 1. สร้างกฎใหม่<br>2. เลือกเหตุการณ์ "สร้างการ์ดใหม่"<br>3. ไป Step ② | อยู่ใน wizard                                                     | ไม่เห็น action "บังคับลากการ์ดทีละคอลัมน์" และ "บังคับเลือกประเภทงานก่อนลาก" (MOVE_GUARD_ACTIONS ซ่อนทุกเหตุการณ์ยกเว้น `issue.moved`)                                                                                                                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC008   | สร้างกฎสำเร็จ → แอดมินทุกคนได้แจ้งเตือน                                                   | 1. แอดมิน A (`arthitayakha`) สร้างกฎอะไรก็ได้<br>2. สลับไปล็อกอินแอดมิน B (`admin@gmail.com`)<br>3. เปิดกระดิ่งแจ้งเตือน | มีแอดมิน active ≥ 2 คน                                       | B ได้รับแจ้งเตือน `rule_created` ชื่อกฎถูกต้อง + ลิงก์ไป `/automation/{id}` (redirect มาที่แท็บระบบอัตโนมัติ) / ตัว A **ไม่ได้**รับแจ้งเตือนของตัวเอง                                                                                                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC009   | ป๊อปอัพประวัติการทำงานแสดง audit trail                                                                             | 1. สร้างกฎ 1 ใบ<br>2. แก้ไข<br>3. ลบกฎอีกใบ<br>4. กด "ดูประวัติการทำงาน" | เพิ่งทำขั้นตอนบน                                        | เห็นแถว `rule.created` / `rule.updated` / `rule.deleted` เรียงใหม่ก่อน ระบุชื่อกฎ + คนกระทำ + บทบาท + เวลา                                                                                                                                                                        | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC010   | แก้ไขกฎ → conditions ถูกแทนที่ทั้งชุด                                                                  | 1. สร้างกฎมีเงื่อนไข 2 แถว<br>2. แก้ไขกฎ<br>3. เปลี่ยนเงื่อนไขเหลือ 1 แถว<br>4. บันทึก<br>5. เปิดดูกฎอีกครั้ง | มีกฎเดิม 2 เงื่อนไข                                     | เงื่อนไขถูกแทนที่เป็นชุดใหม่ (เหลือ 1 แถวจริง ไม่ผสมกับของเดิม) + ประวัติมี `rule.updated`                                                                                                                                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC011   | Pause กฎ → เหตุการณ์เดิมไม่ทำอะไร                                                                     | 1. สร้างกฎ (ลากเข้าสถานะ X<br>2. เพิ่มป้าย)<br>3. ลากการ์ดเข้า X<br>4. เห็นป้ายโผล่<br>5. Pause กฎในรายการ<br>6. ลากการ์ดเข้า X อีกครั้ง | มีการ์ดทดสอบ                                                | ขั้นที่ 2: ป้ายโผล่ / ขั้นที่ 4: **ไม่มีอะไรเกิดขึ้น** + แอดมินคนอื่น (`admin@gmail.com`) ได้แจ้งเตือน `rule_updated`                                                                                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC012   | Resume กฎ "บังคับลากทีละคอลัมน์" → บอร์ดกันกระโดดกลับทันที                       | 1. Pause กฎ "บังคับลากการ์ดทีละคอลัมน์"<br>2. ลากข้ามหลายคอลัมน์<br>3. ผ่าน<br>4. Resume กฎเดิม<br>5. ลากข้ามหลายคอลัมน์อีกครั้ง | กฎ move_step_only อยู่ในระบบ                                | ขั้นที่ 4: ถูกกันอีกครั้ง (ไม่มี preview + ข้อความ invalidTransition) — การเปิด/ปิดมีผลทันที ไม่ต้องรออะไร                                                                                                                                                             | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC013   | ลบกฎ → หายจาก list + หยุดทำงาน                                                                             | 1. สร้างกฎ 1 ใบ (ลากเข้า X<br>2. เพิ่มป้าย)<br>3. ลากการ์ดเข้า X<br>4. ป้ายโผล่<br>5. ลบกฎ<br>6. ลากการ์ดเข้า X อีกครั้ง | มีการ์ดทดสอบ                                                | 1. กฎหายจากรายการ2. ประวัติมี `rule.deleted`3. ขั้นที่ 4: ไม่มีป้ายโผล่4. **มี** แจ้งเตือน `rule_deleted` ไปหาแอดมิน ( RulesService.remove ไม่ifications — แก้จากเอกสารเก่าที่บอกว่าไม่แจ้ง)                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC014   | กฎที่ถูกลบไปแล้ว → จัดการ 404 ได้โดย UI ไม่พัง                                              | 1. เปิดแท็บใน 2 แท็บของเบราว์เซอร์ (ลบกฎ X ในแท็บแรก)<br>2. ในแท็บสอง toggle หรือลบกฎ X เดิม | มีกฎ X อยู่                                                     | ขึ้นข้อความ error ที่อ่านได้ (ไม่ใช่หน้าขาว/crash) และรายการยังใช้ได้ตามปกติ                                                                                                                                                                                                        | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC015   | ป๊อปอัพประวัติ filter ตามกฎเดียวได้                                                                         | 1. สร้างกฎ 2 ใบ ทำกิจกรรมสลับกัน<br>2. เปิดประวัติแล้ว filter เฉพาะกฎแรก | ≥ 2 กฎ                                                               | เห็นเฉพาะแถวของกฎที่เลือก + pagination ทำงาน (เปลี่ยนหน้าได้ เรียงใหม่ก่อน)                                                                                                                                                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC016   | ไม่มี `automation.*` → เข้าแท็บกฎไม่ได้                                                                | 1. ล็อกอิน `arthitaya@gmail.com` (customer — ไม่มี `automation.*`)<br>2. เปิด `/master-data?tab=automation`<br>3. ยิง API `GET /rules` ตรง ๆ | —                                                                      | 1. หน้า/แท็บถูกกัน (ไม่เห็นเนื้อหา)2. API ตอบ 403                                                                                                                                                                                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC017   | มี `automation.view` แต่ไม่มี `automation.update`                                                                | 1. ใช้บัญชีที่มีแค่ `automation.view`<br>2. เปิดแท็บ<br>3. ดูกฎได้<br>4. พยายามสร้าง/แก้/toggle/ลบ<br>5. ยิง `POST /rules` ตรง ๆ | ต้อง grant สิทธิ์ test นี้ใน DB ก่อน                 | 1. ดูรายการ/เปิดป๊อปอัพประวัติได้2. ปุ่มสร้าง/แก้/toggle/ลบ ใช้ไม่ได้3. API ตอบ 403                                                                                                                                                                                                                   | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | สร้าง/แก้ไข/ลบ/เปิด-ปิดกฎ (Wizard & CRUD) | TS01_TC018   | กฎซ้ำ (same signature) → 409 + wizard เตือน                                                            | 1. สร้างกฎ "ลากเข้า รอรับเรื่อง<br>2. เพิ่มป้าย A"<br>3. สร้างกฎเดิมอีกใบ (trigger/template/action/config/conditions เหมือนกัน)<br>4. ยิง `POST /rules` ตรง ๆ ซ้ำ | มีกฎแรกอยู่                                                      | 1. wizard เตือนและปุ่มบันทึก disabled / 2. API ตอบ 409                                                                                                                                                                                                                                                        | No Run      |  |  |

---

## TS02 — หน้ากฎ: ทุกเหตุการณ์ (Triggers — 10 ตัวปัจจุบัน)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC019   | การ์ดถูกลาก → เข้าสถานะที่กำหนด (`to_status =`)                     | 1. สร้างกฎ template "ลากไป {status}" = กำลังดำเนินการ<br>2. เพิ่มป้าย "รอดำเนินการ"<br>3. ลากการ์ด รอรับเรื่อง<br>4. กำลังดำเนินการ | pause กฎ move_step_only                                                      | การ์ดย้ายจริง + ป้าย "รอดำเนินการ" โผล่บนการ์ด                                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC020   | การ์ดถูกลาก → เงื่อนไขสถานะปลายทางไม่ตรง → ไม่ทำงาน | 1. ใช้กฎเดิม TS02_TC<br>2. 019<br>3. ลากการ์ด รอรับเรื่อง<br>4. **เสร็จสิ้น** (ไม่ใช่สถานะที่ตั้ง) | กฎเดิมยัง active                                                      | การ์ดย้าย แต่ **ไม่มีป้าย**ถูกเพิ่ม (กฎไม่ทำงาน)                                                                                                                                            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC021   | การ์ดถูกลาก → ออกจากสถานะที่กำหนด (`from_status`)                 | 1. สร้างกฎ template "ลากออกจาก {status}" = กำลังดำเนินการ<br>2. เพิ่มป้าย "ออกจากขั้นตอนงาน"<br>3. ลากการ์ด กำลังดำเนินการ<br>4. รอตรวจสอบ | pause กฎ move_step_only                                                      | ป้ายถูกเพิ่มเฉพาะตอน "ออกจาก" กำลังดำเนินการ (ไม่ใช่ตอนเข้า)                                                                                                                        | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC022   | การ์ดถูกลาก → template ไม่ระบุสถานะ (moved_any)                            | 1. สร้างกฎ template "เมื่อมีการย้ายการ์ด"<br>2. เพิ่มป้าย "เคยถูกลาก"<br>3. ลากการ์ดไปคอลัมน์ใดก็ได้ | pause กฎ move_step_only                                                      | ทุกการลากไม่ว่าไปคอลัมน์ไหน ป้ายถูกเพิ่ม                                                                                                                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC023   | การ์ดถูกมอบหมาย → position ตรง (`to_assignee`)                                | 1. สร้างกฎ "การ์ดถูกมอบหมายให้ {position}" = Frontend<br>2. คอมเมนต์ "งานเข้าแล้ว"<br>3. ใน detail เปลี่ยนผู้รับเป็น `programmer@gmail.com` | position ของ programmer มีอยู่จริง                                | คอมเมนต์ "งานเข้าแล้ว" โผล่ในการ์ด + ผู้รับใหม่ได้รับแจ้งเตือนมอบหมาย                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC024   | การ์ดถูกมอบหมาย → position ไม่ตรง → ไม่ทำงาน                        | 1. ใช้กฎเดิม TS02_TC<br>2. 023<br>3. มอบหมายให้คนที่ **ไม่ใช่** position นั้น (`b@gmail.com` Backend) | มี user position อื่น                                                    | มอบหมายสำเร็จ แต่ **ไม่มี**คอมเมนต์อัตโนมัติถูกเพิ่ม                                                                                                                                 | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC025   | สร้างการ์ดใหม่ (created_any)                                                         | 1. สร้างกฎ "เมื่อมีการ์ดใหม่ถูกสร้าง"<br>2. เพิ่มป้าย "ใหม่"<br>3. สร้างการ์ดจากปุ่ม "+" บนคอลัมน์ รอรับเรื่อง | —                                                                             | การ์ดใหม่มีป้าย "ใหม่" ติดมาทันทีที่สร้างเสร็จ (ผลเห็นใน response แรก)                                                                                                              | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC026   | สร้างการ์ดใหม่ + เงื่อนไข priority                                           | 1. สร้างกฎ created_any + เงื่อนไข ความสำคัญ = สูง<br>2. เพิ่มป้าย "ด่วน"<br>3. สร้างการ์ด **ระบุ priority = สูง**<br>4. สร้างการ์ด **ไม่ระบุ priority** | กฎเดิม active                                                            | การ์ดแรกได้ป้าย "ด่วน" / การ์ดที่สอง **ไม่ได้**ป้าย                                                                                                                                        | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC027   | เปลี่ยนความสำคัญ + token {ความสำคัญใหม่}                              | 1. สร้างกฎ "เมื่อความ重要性เป็น {priority}" = สูง<br>2. เพิ่มป้าย "เร่งด่วน"<br>3. แก้ความสำคัญการ์ดเป็น สูง<br>4. แก้กลับเป็น ต่ำ | —                                                                             | ขั้นที่ 2: ป้าย "เร่งด่วน" โผล่ / ขั้นที่ 3: ไม่มีอะไรเพิ่ม                                                                                                                       | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC028   | เปลี่ยนหมวดหมู่ (แก้ใน detail)                                           | 1. สร้างกฎ "เมื่อหมวดหมู่เป็น {category}" = error<br>2. ตั้งความสำคัญ = สูง<br>3. แก้หมวดหมู่การ์ดเป็น error<br>4. แก้กลับเป็นหมวดอื่น | กฎเดิม active                                                            | ขั้นที่ 2: ความสำคัญเปลี่ยนเป็นสูง / ขั้นที่ 3: ไม่มีการเปลี่ยนแปลงเพิ่ม                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC029   | เริ่มจับเวลา (work_session.started) → เพิ่มป้าย                                                    | 1. สร้างกฎ "เมื่อเริ่มจับเวลา"<br>2. เพิ่มป้าย "กำลังทำ"<br>3. ยิง API `POST /work-sessions/issue/{id}/start` | การ์ดมีผู้รับมอบหมาย                                       | ป้าย "กำลังทำ" โผล่ + มี session วิ่งอยู่ (ตรวจผ่าน detail การ์ดมี ⏱ วิ่ง)                                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC030   | หยุดจับเวลา (work_session.stopped) + duration field                                    | 1. สร้างกฎ "เมื่อหยุดจับเวลา" + เงื่อนไข เวลา(นาที) `>` 0<br>2. คอมเมนต์ "ใช้เวลา {ระยะเวลา} นาที"<br>3. start รอ ~65 วินาที แล้ว stop ผ่าน API | รอเวลาอย่างน้อย 1 นาทีเพื่อให้ durationMinutes ≥ 1 | คอมเมนต์อัตโนมัติแสดงจำนวนนาทีจริง (ปัดเศษจากวินาที)                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC031   | ชั่วโมง MA หมดแล้ว (ma.depleted — ใหม่) → เพิ่มป้าย                                | 1. ตั้งค่า MA ของ pair ให้ต่ำ (เช่น 1 ชม.)<br>2. สร้างกฎ "ชั่วโมง MA หมดแล้ว"<br>3. เพิ่มป้าย "MA หมด"<br>4. กรอกเวลา MA ผ่าน `PUT /issues/:id/time` ให้เกินโควต้า | `ma_notified_at` ของ pair ยังเป็น NULL (ยังไม่เคยแจ้งรอบนี้) | กระดิ่ง `ma_depleted` + อีเมล + ป้าย "MA หมด" โผล่บนการ์ด; ซ้ำอีกครั้งในรอบเดิม → **ไม่เพิ่มป้ายซ้ำ** (engine skip `label already present` และ latch กัน ring ซ้ำ) | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC032   | MA หมดอายุ (ma.expired — ใหม่) → เพิ่มป้าย                                                | 1. สร้างกฎ "MA หมดอายุ"<br>2. เพิ่มป้าย "สัญญาหมด"<br>3. แก้/ต่ออายุ pair ให้วันหมดอายุถึงวันปัจจุบัน<br>4. โหลด `/systems` (reconcile) หรือรอ cron 09:00 | มี pair ใน `/systems`                                           | กระดิ่ง `app_expired` + ป้าย "สัญญาหมด" โผล่บนการ์ด; **ซื้อชั่วโมงอย่างเดียวไม่清除ป้าย** (ต้องต่ออายุเลื่อนวัน)                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกเหตุการณ์ (Triggers) | TS02_TC033   | board.policy — การ์ดค้างเกิน N วัน (2 action)                                              | 1. สร้างกฎ "การ์ดในสถานะ {status} ที่ค้างอยู่เกิน {days} วัน" = รอตรวจสอบ / 0 วัน<br>2. แจ้งเตือน + ตีกรอบ / ซ่อนออกจากบอร์ด<br>3. ย้ายการ์ดเข้า รอตรวจสอบ<br>4. เปิดบอร์ด/โฟลเดอร์/ตาราง | days บังคับกรอก; `statusChangedAt` มีค่า | บอร์ด/โฟลเดอร์: กรอบแดง + **การ์ดหายจากบอร์ด** (ตัวเลขหัวคอลัมน์ลดด้วย); **ตารางยังเห็นครบ**; 09:00 แจ้งผู้รับ + แอดมิน; pause กฎ → กลับมาทันที                              | No Run      |  |  |

---

## TS03 — หน้ากฎ: ทุกการกระทำ (Actions)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC034   | ล็อกการ์ด (issue.lock) — แบบมีเงื่อนไขสถานะ = status lock แช่แข็งทั้งคอลัมน์                                                              | 1. สร้างกฎ "ลากไป เสร็จสิ้น"<br>2. ล็อกการ์ด<br>3. ลากการ์ด A เข้า เสร็จสิ้น<br>4. ดูการ์ด B / C ที่ **นั่งอยู่ใน เสร็จสิ้น อยู่ก่อนแล้ว**<br>5. พยายามลากการ์ด A/B ออกจาก เสร็จสิ้น | pause กฎ move_step_only                                        | 1. การ์ด A ย้าย + เห็นไอคอนล็อก / คลิก detail ไม่ได้ / ลากต่อไม่ได้<br>2. การ์ด B/C ที่อยู่ก่อนก็**ถูกล็อกทันทีเช่นกัน** (status lock = คำนวณตอนอ่าน ไม่เขียน flag รายใบ)<br>3. ลากออก → **409 Conflict** ("This card is locked in its status") ไม่ใช่ 400<br>4. pause กฎ → ปลดทันที; ไม่มี notify/activity จากการถูกกัน     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC035   | ล็อกการ์ดแบบไม่มีเงื่อนไขสถานะ = per-card lock (เขียน `is_locked`)                                                              | 1. สร้างกฎ trigger "สร้างการ์ดใหม่"<br>2. ล็อกการ์ด<br>3. สร้างการ์ด D<br>4. ดูการ์ดอื่นในคอลัมน์เดียวกัน | กฎ lock แบบไม่มีเงื่อนไข active                                        | 1. การ์ด D ถูกล็อก (มี flag รายใบ `is_locked`)<br>2. การ์ดอื่นในคอลัมน์เดียวกัน**ไม่โดน**ล็อก (ต่างจาก status lock)<br>3. ลากการ์ด D → 409; flag ค้างแม้ pause กฎ ต้องปลดด้วย `PUT /issues/:id/unlock`      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC036   | บังคับเลือกประเภทงานก่อนลาก (issue.require_task_type — ใหม่)                                             | 1. ยืนยันกฎ "บังคับเลือกประเภทงานก่อนลาก" active (`{"status":1}` = รอรับเรื่อง)<br>2. การ์ดใน รอรับเรื่อง **ยังไม่มี** task_type<br>3. ลากไป กำลังดำเนินการ<br>4. เปิด detail<br>5. ช่อง "ประเภทงาน"<br>6. เลือกประเภทงาน = MA แล้วลากใหม่<br>7. Pause กฎ<br>8. ลากการ์ดอีกใบที่ยังไม่มีประเภท | กฎ require_task_type active; 4 คอลัมน์                                        | 1. ลาก → **snap-back** + ข้อความ `Boards.taskTypeRequired`, API ตรงตอบ **422** ก่อนเขียนข้อมูล<br>2. detail โชว์ข้อความ "ยังไม่ระบุ" แบบแก้ไม่ได้ (`canEditTaskType = false`)<br>3. เลือกประเภทแล้วลากผ่าน<br>4. pause → ลากได้อิสระ + ช่องกรอกปลดล็อกทันที                                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC037   | กำหนดสถานะที่ลูกค้าลบงานได้ (issue.customer_delete_status — ใหม่)                                          | 1. สร้างกฎ template "ลากไป รอรับเรื่อง"<br>2. กำหนดสถานะที่ลูกค้าลบได้<br>3. ล็อกอิน `arthitaya@gmail.com`<br>4. ดูเมนู `...` การ์ดใน รอรับเรื่อง vs คอลัมน์อื่น<br>5. Pause กฎ<br>6. ดูใหม่ | customer ไม่มี `issue.delete` → ต้อง grant ผ่านตำแหน่งเพื่อเห็นปุ่ม            | 1. ปุ่ม "ลบ" โผล่เฉพาะคอลัมน์ที่กฎชื่อ (คอลัมน์อื่นหาย); ยิง `DELETE` ตรงนอกคอลัมน์ → 403<br>2. pause → กลับไปใช้คอลัมน์แรกตามเดิม (fail-safe)                                                                                                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC038   | ย้ายการ์ดไปสถานะอื่น (move_status) — ข้าม guard ได้     | 1. **เปิด** กฎ move_step_only และ require_task_type<br>2. สร้างกฎ "สร้างการ์ดใหม่"<br>3. ย้ายไปสถานะ เสร็จสิ้น<br>4. สร้างการ์ดใหม่ | กฎกันลาก active                                          | การ์ดใหม่ไปโผล่คอลัมน์ เสร็จสิ้น ทันที (action เขียนตรง ข้าม guard ได้) + stamp `statusChangedAt` ใหม่ + **แจ้งเปลี่ยนสถานะ**                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC039   | move_status — สถานะเป้าหมายไม่มีจริง → skipped                       | 1. ยิง API `POST /rules` ด้วย `actionConfig.targetStatus = 99999`<br>2. จุดชนวนกฎ | กฎบังคับสร้างผ่าน API                           | เหตุการณ์เกิดปกติ request ไม่พัง / การ์ด **ไม่ถูกย้าย** (skip: `status 99999 not found` ใน log)                                                                                                | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC040   | บังคับลากทีละคอลัมน์ (move_step_only) — กันข้ามคอลัมน์    | 1. ยืนยันกฎ move_step_only active<br>2. ลากการ์ด รอรับเรื่อง<br>3. กำลังดำเนินการ (ข้าม 1 คอลัมน์)<br>4. ยิง API `PUT /issues/{id}/move` ตรง | 4 คอลัมน์เรียงตาม position                        | 1. ระหว่างลาก: ไม่มี preview การ์ดค้างที่เดิม2. ปล่อย: ข้อความ invalidTransition3. API ตอบ 4004. **ไม่มี** notify/activity ใด ๆ (ตรวจก่อนเขียนข้อมูล) | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC041   | move_step_only — ลากข้างกันผ่าน + ลากอิสระเมื่อ pause            | 1. ลากการ์ด รอรับเรื่อง<br>2. รอดำเนินการ (ข้างกัน) — ต้องผ่าน<br>3. Pause กฎ move_step_only<br>4. ลากข้าม 2-3 คอลัมน์ | กฎกันลาก active ในขั้นที่ 1                     | ขั้นที่ 1: ย้ายสำเร็จพร้อม notify / ขั้นที่ 3: ลากข้ามอิสระ + `GET /issues/move-policy` คืน `{ stepOnly: false }`                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC042   | move_step_only — เงื่อนไขของกฎนี้ถูกเมิน                             | 1. แก้กฎ move_step_only ใส่เงื่อนไข เช่น บทบาทผู้ทำ = customer<br>2. แอดมินลากข้ามคอลัมน์ | กฎกันลาก active                                          | ยังถูกกันเหมือนเดิมทุกประการ (เงื่อนไขถูกเมินโดยเจตนา ให้ preview ฝั่งบอร์ดกับ check ฝั่งเซิร์ฟเวอร์ตรงกัน)                                   | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC043   | มอบหมายการ์ด (issue.assign) — เลือกคนของ position                     | 1. position "Frontend" มี user active 2 คน (id ต่ำ/สูง)<br>2. สร้างกฎ "ลากเข้า กำลังดำเนินการ"<br>3. มอบหมายให้ position Frontend<br>4. ลากการ์ดที่ยังไม่มีผู้รับ เข้า กำลังดำเนินการ | 2 user ใน position เดียวกัน                            | การ์ดถูกมอบให้ user ที่ **id ต่ำสุด** ของ position นั้น + แจ้งผู้รับใหม่ + ผู้แจ้ง; ไม่มี activity log จาก action                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC044   | assign — ไม่มี user active ใน position → skipped                                    | 1. สร้าง position ใหม่ที่ **ไม่มี user**<br>2. สร้างกฎ assign position นี้<br>3. จุดชนวน | position ว่างเปล่า                                      | การ์ด **ไม่มีผู้รับ** — request ไม่พัง (skip: `no active user holds position`)                                                                                                                            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC045   | ถอดมอบหมาย (issue.unassign)                                                        | 1. สร้างกฎ "ลากเข้า รอรับเรื่อง"<br>2. ถอดมอบหมาย<br>3. มอบหมายการ์ดให้ programmer<br>4. ลากการ์ดเข้า รอรับเรื่อง | pause กฎ move_step_only                                        | การ์ดไม่มีผู้รับมอบหมาย (avatar กลับเป็นรูปคนเทา) + แจ้งคนที่ถูกปลด + แอดมินทุกคน                                                                                                                                             | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC046   | เปิดฟิลด์วิเคราะห์/สาเหตุ (open_analysis)                            | 1. สร้างกฎ "ลากเข้า รอตรวจสอบ"<br>2. เปิดให้กรอกวิเคราะห์/สาเหตุ<br>3. ลากการ์ดเข้า รอตรวจสอบ<br>4. เปิด detail การ์ด | pause กฎ move_step_only                                        | เห็นฟิลด์ "สาเหตุ" แก้ได้ทันทีใน detail (statusGates อ่านตอนเปิดการ์ด ไม่ต้องลากใหม่) + บันทึกค่าได้                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC047   | เปิดฟิลด์การแก้ไข (open_resolution)                                         | 1. ทำเหมือน TC046 แต่เลือก "เปิดให้กรอก การแก้ไข"<br>2. ลากเข้าสถานะที่ตั้ง แล้วเปิด detail | pause กฎ move_step_only                                        | เห็นฟิลด์ "วิธีแก้ไข" แก้ได้ + บันทึกได้                                                                                                                                                            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC048   | เพิ่มป้ายกำกับ (add_label)                                                     | 1. สร้างกฎ "ชั่วโมง MA หมดแล้ว"<br>2. เพิ่มป้าย "MA หมด"<br>3. จุดชนวน | มี label "MA หมด"                                      | strip สีป้าย "MA หมด" โผล่บนการ์ด (สูงสุด 4 ชิ้น + "+N")                                                                                                                                   | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC049   | add_label — ป้ายมีอยู่แล้ว → skipped                                         | 1. ใช้กฎเดิม TC<br>2. 048<br>3. จุดชนวนซ้ำ | การ์ดมีป้ายอยู่                                   | ป้าย **ไม่ซ้ำ** (มีแค่ 1 ชิ้น) — request ไม่พัง (skip: `label already present`)                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC050   | ลบป้ายกำกับ (remove_label) + skip                                                 | 1. สร้างกฎ "ลากเข้า เสร็จสิ้น"<br>2. ลบป้าย "รอคำตอบ"<br>3. ลากการ์ดที่ **มี**ป้ายนี้เข้า เสร็จสิ้น<br>4. ลากการ์ดที่ **ไม่มี**ป้ายนี้เข้า เสร็จสิ้น | pause กฎ move_step_only                                        | ขั้นที่ 2: strip หายไป / ขั้นที่ 3: ไม่มี error (skip: `label not present`)                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC051   | เปลี่ยนหมวดหมู่ด้วย rule (set_category)                                   | 1. สร้างกฎ "ชั่วโมง MA หมดอายุ"<br>2. ตั้งหมวด = error<br>3. จุดชนวน | กฎเดิม active                                              | การ์ดได้หมวด error ทันที + **ไม่มี** notify/activity จากตัว action (เขียนตรง)                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC052   | เปลี่ยนความสำคัญด้วย rule (set_priority)                                 | 1. สร้างกฎ "ลากเข้า รอตรวจสอบ"<br>2. ตั้งความสำคัญ = สูง<br>3. ลากการ์ด (ความสำคัญเดิม ต่ำ) เข้า รอตรวจสอบ | pause กฎ move_step_only                                        | chip ความสำคัญเปลี่ยนเป็นสูงบนการ์ด (เปลี่ยนสีตาม PRIORITY_COLORS)                                                                                                                         | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC053   | เริ่มจับเวลา (work_session.start) — เจ้าของ = ผู้รับมอบหมาย | 1. มอบหมายการ์ดให้ programmer<br>2. สร้างกฎ "ลากเข้า กำลังดำเนินการ"<br>3. เริ่มจับเวลา<br>4. ลากการ์ดเข้า กำลังดำเนินการ | pause กฎ move_step_only                                        | นาฬิกา 00:00 ใต้การ์ด + จุดเขียวเต้น + เจ้าของ timer = programmer (คนที่รับมอบหมาย)                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC054   | work_session.start — timer วิ่งอยู่แล้ว → skipped                              | 1. ใช้กฎเดิม TC<br>2. 053<br>3. ลากการ์ดเข้า กำลังดำเนินการ (timer เริ่มแล้ว)<br>4. ลากออกไปแล้วลากกลับเข้ามา **โดยไม่มี rule stop** | ปิด rule stop ชั่วคราว                                | ไม่มี session ที่สองถูกสร้าง (skip: `timer already running` ใน log)                                                                                                                                               | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC055   | work_session.start — การ์ดไม่มีผู้รับ → เจ้าของ = คนที่ลาก  | 1. การ์ด **ยังไม่มี**ผู้รับมอบหมาย<br>2. ลากเข้า กำลังดำเนินการ ด้วยแอดมิน (กฎเดิม TC053) | pause กฎ move_step_only                                        | นาฬิกาเริ่มวิ่ง เจ้าของ timer = แอดมินที่ลาก (fallback: actor)                                                                                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC056   | หยุดจับเวลา (work_session.stop)                                                   | 1. สร้างกฎ "ลากออกจาก กำลังดำเนินการ"<br>2. หยุดจับเวลา<br>3. ลากการ์ดออกจาก กำลังดำเนินการ (มี timer วิ่งอยู่) | timer วิ่งจริง ≥ 1 นาทีจะได้เห็นผลชัด | จุดเขียวหาย นาฬิกาค้างค่าที่สะสม + trackedDuration บวกเข้าการ์ด                                                                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC057   | work_session.stop — ไม่มี timer → skipped                                             | 1. ใช้กฎเดิม TC<br>2. 056<br>3. ลากการ์ดที่ **ไม่มี** timer วิ่ง ออกจาก กำลังดำเนินการ | กฎเดิม active                                              | ไม่มี error, ไม่มี session ถูกสร้าง (skip: `no running timer`)                                                                                                                                                       | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC058   | รีเซ็ตเวลา (work_session.reset)                                                    | 1. สร้างกฎ "ลากเข้า รอรับเรื่อง"<br>2. รีเซ็ตเวลา<br>3. สะสมเวลาไว้หลาย session (stop ไปแล้ว)<br>4. ลากการ์ดเข้า รอรับเรื่อง | pause กฎ move_step_only                                        | ทุก session หายหมด + เวลาสะสม = 0 (นาฬิกาแสดง 00:00)                                                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC059   | อนุญาตกรอกเวลาจริง (allow_time_entry)                                      | 1. สร้างกฎ "ลากเข้า เสร็จสิ้น"<br>2. อนุญาตกรอกเวลาจริง<br>3. ลากการ์ดเข้า เสร็จสิ้น<br>4. เปิด detail<br>5. ส่วนเวลา | มีสิทธิ์ `time.actual.view` + `time.actual.edit`     | เห็นแถว "เวลาแก้ไขจริง" พร้อมช่องกรอก ชม/นาที + แก้ได้จริง + บันทึกค่าได้                                                                                                                         | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC060   | allow_time_entry — ลากต่อ → ถูกล็อกกลับ                                   | 1. จาก TC059 กรอกเวลา 2 ชม.<br>2. ลากการ์ดไปคอลัมน์อื่น (ไม่มี rule allow ในสถานะนี้)<br>3. เปิด detail อีกครั้ง | กฎเดิม active                                              | แถวเวลายัง **เห็นอยู่** (ever-granted) แต่กลายเป็น **แก้ไม่ได้** (readonly) — ล็อกกลับอัตโนมัติทุกครั้งที่ย้าย                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC061   | เพิ่มคอมเมนต์อัตโนมัติ + token ครบชุด                            | 1. สร้างกฎ "ลากไป {status}"<br>2. คอมเมนต์ "การ์ด {ชื่อการ์ด} โดย {ผู้กระทำ} ไป {สถานะใหม่}"<br>3. ลากการ์ด รอรับเรื่อง<br>4. กำลังดำเนินการ | pause กฎ move_step_only                                        | คอมเมนต์แสดงชื่อการ์ดจริง + ชื่อคนลากจริง + ชื่อสถานะปลายทางจริงครบทุก token                                                                                                                     | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC062   | issue.comment — token ที่ไม่รู้จักถูกปล่อยไว้ตามตัวอักษร  | 1. สร้างกฎ "ชั่วโมง MA หมดแล้ว"<br>2. คอมเมนต์ "ทดสอบ {tokenที่ไม่มีจริง}"<br>3. จุดชนวน | —                                                               | คอมเมนต์แสดง "{tokenที่ไม่มีจริง}" ตามตัวอักษร ไม่ crash, ไม่为空                                                                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC063   | issue.comment — เขียน activity log อัตโนมัติ                                  | 1. จาก rules ที่คอมเมนต์อัตโนมัติ (TC061)<br>2. เปิด detail การ์ด<br>3. แท็บประวัติ | กฎคอมเมนต์ทำงานแล้ว                           | เห็นแถว `comment.created` ในประวัติการ์ด (actor = เจ้าของคอมเมนต์ตามที่ engine resolve)                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC064   | ลบการ์ดด้วย rule (issue.delete) — soft delete ไปถังขยะ                           | 1. แอดมิน (`arthitayakha`) สร้างกฎ "ชั่วโมง MA หมดแล้ว"<br>2. ลบการ์ด<br>3. จุดชนวน | —                                                   | การ์ดถูก soft delete (`deletedAt = now()`) ไปยังถังขยะ UI "ยกเลิก" — **ข้าม** cond ของ UI (engine เขียนตรง ไม่ผ่าน `IssuesService.remove()`); kufiya คืนได้ผ่าน `PUT /issues/:id/restore`; ไม่มี notify/activity                                              | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC065   | issue.delete — ลบซ้ำ → skipped                                                        | 1. จากกฎเดิม TC<br>2. 064<br>3. จุดชนวนซ้ำในการ์ดที่อยู่ในถังขยะแล้ว | การ์ดอยู่ในถังขยะ                               | ไม่มี error (skip: `already deleted`)                                                                                                                                                                                             | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC066   | กู้คืนการ์ดด้วย rule (issue.restore) — ผ่าน API เท่านั้น                                          | 1. ยิง API สร้างกฎ trigger "การ์ดใหม่ถูกสร้าง"<br>2. กู้คืนการ์ด (engine ยังมี case ให้กฎเก่า)<br>3. ลบการ์ดก่อน<br>4. สร้างการ์ดใหม่เพื่อจุดชนวน | กฎ restore บังคับผ่าน API (wizard ไม่เสนอ)            | การ์ดในถังถูกคืน (`deletedAt = null`); ถ้าการ์ดไม่ได้อยู่ในถัง → skip `not in trash`; ไม่มี notify/activity                                                                                                                              | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC067   | actionConfig ว่างสำหรับ action ที่ต้องมี config                           | 1. ยิง API `POST /rules` ด้วย action `add_label` แต่ `actionConfig = {}`<br>2. จุดชนวน | บังคับสร้างผ่าน API                               | เหตุการณ์เกิดปกติ request ไม่พัง / ไม่มีป้ายถูกเพิ่ม (skip: `no label configured` ใน log)                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | ทุกการกระทำ (Actions) | TS03_TC068   | หลายกฎทำงานเหตุการณ์เดียวกัน (lock + set_priority)               | 1. สร้างกฎ A "ลากเข้า เสร็จสิ้น"<br>2. ล็อกการ์ด<br>3. สร้างกฎ B (ทีหลัง) "ลากเข้า เสร็จสิ้น"<br>4. ตั้งความสำคัญ = สูง<br>5. ลากการ์ดเข้า เสร็จสิ้น | pause กฎ move_step_only                                        | การ์ด **ทั้งถูกล็อกและเปลี่ยนความสำคัญ** ในครั้งเดียว (รันตามลำดับสร้างกฎ)                                                                                    | No Run      |  |  |

---

## TS04 — หน้ากฎ: เงื่อนไขและคอมโบ (Conditions & Combos)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC069   | เงื่อนไข `=`                                                        | 1. กฎลากเข้า กำลังดำเนินการ (เงื่อนไข to_status = id ของกำลังดำเนินการ)<br>2. เพิ่มป้าย<br>3. ลากเข้ากำลังดำเนินการ vs คอลัมน์อื่น | pause กฎ move_step_only                                  | เข้าสถานะตรง = ทำงาน / ไม่ตรง = ไม่ทำงาน                                                                                                                                                                                                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC070   | เงื่อนไข `!=`                                                       | 1. กฎลากเข้า เสร็จสิ้น + เงื่อนไข บทบาทผู้ทำ `!=` admin<br>2. เพิ่มป้าย<br>3. แอดมินลากดูก่อน แล้วให้ programmer ลาก | pause กฎ move_step_only                                  | แอดมินลาก → ไม่มีป้าย / programmer ลาก → ป้ายโผล่                                                                                                                                                                                                                                                                                                           | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC071   | เงื่อนไข `in` (หลายค่า)                                      | 1. กฎลากเข้า + เงื่อนไข to_status `in` "รอตรวจสอบ, เสร็จสิ้น"<br>2. เพิ่มป้าย "ขั้นสุดท้าย"<br>3. ลากเข้าทั้งสองสถานะ + คอลัมน์อื่น | pause กฎ move_step_only                                  | ลากเข้าทั้งสองที่ → ป้ายโผล่ / คอลัมน์อื่น → ไม่โผล่                                                                                                                                                                                                                                                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC072   | เงื่อนไข `not_in`                                                   | 1. กฎ "การ์ดถูกมอบหมาย" + เงื่อนไข ตำแหน่ง `not_in` "Backend"<br>2. เพิ่มป้าย<br>3. มอบหมายให้ Frontend / Backend | 2 position มี user                                  | Frontend → ป้ายโผล่ / Backend → ไม่โผล่                                                                                                                                                                                                                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC073   | เงื่อนไข `contains` (บน label — field หลายค่า)                                    | 1. กฎ "สร้างการ์ดใหม่" + เงื่อนไข ป้ายกำกับ `contains` "bug"<br>2. เพิ่มป้าย "BUG"<br>3. สร้างการ์ด **มีป้ายชื่อมีคำว่า bug** / ไม่มี | มี label "bug"                                        | การ์ดที่มีป้าย → ป้าย BUG โผล่ / การ์ดไม่มี → ไม่โผล่                                                                                                                                                                                                                                                                                            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC074   | เงื่อนไข `not_contains`                                             | 1. กฎ created_any + เงื่อนไข ป้าย `not_contains` "TEST"<br>2. เพิ่มป้าย<br>3. สร้างการ์ดมีป้าย "TEST" / ไม่มี | กฎเดิม active                                        | การ์ดมีป้าย TEST → ไม่โผล่ / ไม่มี → ป้ายโผล่                                                                                                                                                                                                                                                                                                                 | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC075   | เงื่อนไข `is_empty`                                                 | 1. กฎ created_any + เงื่อนไข หมวดหมู่ `is_empty`<br>2. เพิ่มป้าย "เติมหมวด"<br>3. สร้างการ์ด **ไม่ระบุ**หมวด / **ระบุ**หมวด | —                                                 | การ์ดไม่มีหมวด → ป้ายโผล่ / มีหมวด → ไม่โผล่                                                                                                                                                                                                                                                                                                | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC076   | เงื่อนไข `is_not_empty`                                             | 1. กฎ created_any + เงื่อนไข หมวด `is_not_empty`<br>2. เพิ่มป้าย<br>3. สร้างการ์ดระบุหมวด / ไม่ระบุ | กฎเดิม active                                        | การ์ดมีหมวด → ป้ายโผล่ / ไม่มี → ไม่โผล่                                                                                                                                                                                                                                                                                                                 | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC077   | เงื่อนไข `>` (duration > 30 นาที)                               | 1. กฎ "หยุดจับเวลา" + เงื่อนไข เวลา(นาที) `>` 30<br>2. เพิ่มป้าย "ใช้เวลานาน"<br>3. stop ทันที (0 นาที)<br>4. (ทางเลือก) แก้ `started_at` ใน DB ให้ย้อนหลัง 31 นาที แล้ว stop | เคสที่ 3 ต้องเข้าถึง DB                   | ขั้นที่ 2: ไม่มีป้าย / ขั้นที่ 3: ป้าย "ใช้เวลานาน" โผล่                                                                                                                                                                                                                                                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC078   | เงื่อนไข `>=` (ขอบพอดี)                                  | 1. กฎ "หยุดจับเวลา" + เงื่อนไข เวลา `>=` 30<br>2. เพิ่มป้าย<br>3. ตั้ง `started_at` ย้อนหลัง **พอดี 30 นาที** แล้ว stop | เข้าถึง DB ได้                                   | ป้ายโผล่ (ค่าพอดี 30 = ผ่าน เพราะ `>=` รวมขอบ)                                                                                                                                                                                                                                                                                                             | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC079   | เงื่อนไข `<`                                                        | 1. กฎ "หยุดจับเวลา" + เงื่อนไข เวลา `<` 5 นาที<br>2. คอมเมนต์ "งานเล็ก ใช้เวลา {ระยะเวลา} นาที"<br>3. stop หลังรอ ~1 นาที | รอ ~60 วินาที                                      | คอมเมนต์โผล่ (1 นาที < 5)                                                                                                                                                                                                                                                                                                                                                  | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC080   | เงื่อนไข `<=`                                                       | 1. กฎ "หยุดจับเวลา" + เงื่อนไข เวลา `<=` 1<br>2. คอมเมนต์ "ไม่เกิน 1 นาที"<br>3. stop หลังรอ ~50 วินาที (ได้ 1 นาทีพอดี หลังปัดเศษ) | รอ ~50 วินาที                                      | คอมเมนต์ "ไม่เกิน 1 นาที" โผล่ (ขอบพอดี = ผ่าน)                                                                                                                                                                                                                                                                                                          | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC081   | หลายเงื่อนไข = AND (ไม่มี OR)                                | 1. กฎลากเข้า กำลังดำเนินการ + เงื่อนไข 2 แถว: to_status = กำลังดำเนินการ **และ** บทบาทผู้ทำ = admin<br>2. เพิ่มป้าย "ขั้นตอนงาน"<br>3. แอดมินลากเข้า<br>4. ดูป้าย<br>5. ให้ programmer ลากเข้า<br>6. ดูป้าย | แอดมิน + programmer ทดสอบได้                 | ขั้นที่ 2: ป้ายโผล่ (ครบ AND) / ขั้นที่ 3: ไม่โผล่ (บทบาทไม่ตรง) — ทุกเงื่อนไขต้องจริงพร้อมกัน                                                                                                                                                                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC082   | ฟิลด์ `actor_role` ครบทุกบทบาท                              | 1. กฎ "การ์ดถูกมอบหมาย" + เงื่อนไข บทบาทผู้ทำ = customer<br>2. เพิ่มป้าย "จากลูกค้า"<br>3. customer / programmer / admin มอบหมายการ์ดคนละใบ | 3 บทบาททดสอบได้                               | เฉพาะ customer ที่มอบหมาย → ป้ายโผล่                                                                                                                                                                                                                                                                                                                             | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC083   | ฟิลด์ `from_status` + operator ผสม                                  | 1. กฎลากออกจาก + เงื่อนไข from_status `in` "กำลังดำเนินการ, รอตรวจสอบ"<br>2. เพิ่มป้าย "ออกจากขั้นกลาง"<br>3. ลากออกจากทั้งสอง / ลากออกจาก รอรับเรื่อง | pause กฎ move_step_only                                  | ออกจากสองสถานะที่ตั้ง → ป้ายโผล่ / ออกจาก รอรับเรื่อง → ไม่โผล่                                                                                                                                                                                                                                                                                    | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC084   | ฟิลด์ `reporter` (ผู้แจ้งปัญหา) ตอนสร้างการ์ด | 1. กฎ created_any + เงื่อนไข ผู้แจ้งปัญหา = `arthitaya@gmail.com` (customer)<br>2. เพิ่มป้าย "จากลูกค้า"<br>3. arthitaya สร้างการ์ด / admin สร้างการ์ด | บัญชี arthitaya สร้างการ์ดได้ (มี `issue.create`)          | เฉพาะการ์ดที่ arthitaya สร้าง → ป้ายโผล่ / การ์ดที่ admin สร้าง → ไม่โผล่<br>⚠️ `reporter` = customer_id — บัญชี staff สร้างการ์ดจะไม่มีผู้แจ้งปัญหา ใช้ `b@gmail.com` ทดสอบเคสนี้ไม่ได้                                                                                                                                                                                                                                                                                                                                | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC085   | คอมโบ echo ถูกซ่อนจาก picker                      | 1. สร้าง wizard ใหม่ เลือกเหตุการณ์ทีละตัว (9 ตัว)<br>2. ทุก step ② กวาดดู action ที่ **หายไป** | รู้รายการ `INVALID_ACTION_COMBOS` + `RULE_TEMPLATE_ACTIONS` | ทุกคู่ echo ถูกซ่อนเสมอ (moved+move_status, assigned+assign, priority_changed+set_priority, category_changed+set_category, started+start, stopped+stop, created+unassign/stop/reset); guard ซ่อนนอก `issue.moved`; board policy เห็นแค่ 2 action; MA เห็นแค่ add_label | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC086   | บังคับคอมโบ echo ผ่าน API → server รับ           | 1. ยิง `POST /rules` ด้วย trigger `issue.created` + action `issue.unassign` (คู่ต้องห้าม)<br>2. จุดชนวน | บังคับผ่าน API                                   | ⚠️ **Known limitation:** server รับกฎนี้ (ไม่ validate คอมโบ) — ต่างจาก UI ที่ซ่อน จดเป็นข้อสังเกตให้ dev ทราบ                                                                                                                                                                                                                | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | เงื่อนไขและคอมโบ (Conditions & Combos) | TS04_TC087   | กฎซ้ำ signature → 409                                        | 1. ยิง `POST /rules` ซ้ำกฎเดิม (trigger/template/action/config/conditions เหมือนกัน)<br>2. เปลี่ยน config แล้วสร้างใหม่ | มีกฎเดิมอยู่                                      | ขั้นที่ 1: 409 / ขั้นที่ 2: สร้างได้ (config ต่าง = signature ต่าง)                                                                                                                                                                                                                                                   | No Run      |  |  |

---

## TS05 — หน้ากฎ: พฤติกรรมเอนจิน (Engine Behavior)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC088   | ลำดับ timer actions: reset → stop → start เสมอ                                                   | 1. สร้าง 3 กฎ trigger "ลากออกจาก เสร็จสิ้น": รีเซ็ตเวลา / หยุดเวลา / เริ่มเวลา (สร้างสลับลำดับ)<br>2. ลากการ์ดออกจาก เสร็จสิ้น (มี timer วิ่งอยู่) | pause กฎ move_step_only   | เวลาถูกรีเซ็ตก่อน (0) → stop (ข้ามเพราะไม่มีอะไร) → start ใหม่ = นาฬิกาเริ่มจาก 0 — **ไม่ใช่**ตามลำดับสร้างกฎ            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC089   | ลากข้ามสถานะ timed a → b (2 sessions แยกสะอาด)                                         | 1. กฎ A "ลากเข้า กำลังดำเนินการ"<br>2. เริ่มเวลา<br>3. กฎ B "ลากออกจาก กำลังดำเนินการ"<br>4. หยุดเวลา<br>5. ลากการ์ดเข้า กำลังดำเนินการ รอสักครู่ แล้วลากต่อไป รอตรวจสอบ | 2 กฎประกอบคู่    | มี 2 sessions แยกกัน: session แรกปิดที่เวลาที่หยุด, session สองเริ่มใหม่ — ไม่ทับกัน                                                                      | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC090   | stopOnError = true → หยุดทันทีเมื่อ rule แรกพัง                                        | 1. กฎ A (สร้างก่อน) — add_label config ผิดรูป (ยิง API ตรง) + stopOnError = true<br>2. กฎ B (สร้างทีหลัง) — set_priority ปกติ<br>3. จุดชนวนเหตุการณ์เดียวกัน | 2 กฎ active               | กฎ A พัง → **กฎ B ไม่ทำงาน** (priority ไม่เปลี่ยน) + request ของ user ไม่พัง                                                                                       | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC091   | stopOnError = false → rule ถัดไปทำงานต่อ                                                      | 1. ทำเหมือน TC090 แต่ stopOnError = false<br>2. จุดชนวนอีกครั้ง | กฎ A ยัง config ผิด | กฎ A พัง แต่ **กฎ B ยังทำงาน** (priority เปลี่ยน)                                                                                                                            | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC092   | fail-safe: actionConfig ผิดรูป → request ไม่พัง                                                | 1. ยิง API สร้างกฎ action `issue.set_priority` ด้วย `actionConfig.priority = "abc"`<br>2. จุดชนวน<br>3. ลอง action อื่น config ผิด เช่น `add_label` label ไม่มีจริง | บังคับผ่าน API    | ทุกเคส: เหตุการณ์หลัก **สำเร็จปกติ** — กฎที่พังถูก log warn เฉย ๆ ไม่ส่งผลกระทบ                        | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC093   | ไม่มี chain: rule ที่ย้ายการ์ดไม่จุด trigger "การ์ดถูกลาก" ตัวอื่น | 1. กฎ A "ลากเข้า กำลังดำเนินการ"<br>2. ย้ายไป เสร็จสิ้น (move_status)<br>3. กฎ B "ลากเข้า เสร็จสิ้น"<br>4. เพิ่มป้าย "ถึงแล้ว"<br>5. ลากการ์ดเข้า กำลังดำเนินการ | pause กฎ move_step_only   | การ์ดไปอยู่คอลัมน์ เสร็จสิ้น จริง (จากกฎ A) แต่ **กฎ B ไม่ยิงตาม** — ป้าย "ถึงแล้ว" ไม่โผล่ (engine กัน re-entry) | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC094   | หลายกฎ trigger เดียวกัน → รันตาม createdAt ASC                                         | 1. สร้างกฎ C1 (ก่อน)<br>2. เพิ่มป้าย "ตัวที่ 1"<br>3. สร้างกฎ C2 (ทีหลัง)<br>4. เพิ่มป้าย "ตัวที่ 2"<br>5. จุดชนวน (created_any)<br>6. ดูคำสั่ง SQL log / ผลรวมของป้าย | 2 กฎ active               | ทั้งสองกฎทำงาน ป้ายทั้งคู่โผล่ (C1 ก่อน C2 ตามเวลาสร้าง)                                                                                                       | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC095   | statusGates: rule ใหม่ครอบคลุมการ์ดที่นั่งอยู่ก่อนแล้ว                  | 1. การ์ดนั่งอยู่ใน รอตรวจสอบ อยู่ก่อน<br>2. **ค่อย**สร้างกฎ "ลากเข้า รอตรวจสอบ"<br>3. เปิดให้กรอกวิเคราะห์/สาเหตุ<br>4. เปิด detail การ์ด (ไม่ต้องลากอะไรเลย) | pause กฎ move_step_only   | เห็นฟิลด์ "สาเหตุ" โผล่ทันที — rule ที่สร้างทีหลังมีผลกับการ์ดเดิมที่อยู่ในสถานะนั้นแล้ว                                       | No Run      |  |  |
| หน้ากฎ /master-data?tab=automation | พฤติกรรมเอนจิน (Engine Behavior) | TS05_TC096   | แอดมิน fan-out ตอน created / moved                                                                 | 1. มีแอดมิน active 2 คน (arthitayakha + admin@gmail.com)<br>2. arthitayakha สร้างการ์ด<br>3. admin@gmail.com เปิดกระดิ่ง<br>4. arthitayakha ลากการ์ด<br>5. ดูอีกครั้ง | แอดมิน 2 คน (มีจริงในระบบ)      | แอดมินทุกคน (ยกเว้นคนกระทำ) ได้แจ้งเตือนทั้งตอนสร้างและตอนย้าย + การ์ดที่ยังไม่มีผู้รับก็ส่งถึงแอดมินได้   | No Run      |  |  |

---

## TS06 — หน้าบอร์ด: โหลดข้อมูลและแสดงผล

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้าบอร์ด /boards | โหลดข้อมูลและแสดงผล | TS06_TC097   | คอลัมน์ของบอร์ด = สถานะ                    | 1. เปิด `/boards`<br>2. นับคอลัมน์เทียบกับ `/master-data`<br>3. แท็บสถานะ<br>4. กด "+ เพิ่มคอลัมน์" ใส่ชื่อใหม่<br>5. กลับไปเช็ค `/master-data` | มีสิทธิ์จัดการสถานะ                       | 1. คอลัมน์บนบอร์ดตรงกับรายการสถานะทุกตัว (ไม่มี `/columns` endpoint)2. คอลัมน์ใหม่ = สถานะใหม่จริง (เพิ่มใน master-data ด้วย)     | No Run      |  |  |
| หน้าบอร์ด /boards | โหลดข้อมูลและแสดงผล | TS06_TC098   | การ์ดใหม่สุดอยู่บน + load more               | 1. สร้างการ์ดใหม่ในคอลัมน์ที่มีการ์ดเยอะ<br>2. สังเกตตำแหน่งการ์ด<br>3. scroll ไปล่างสุดของคอลัมน์ | คอลัมน์มีการ์ดเกิน 1 หน้า              | การ์ดใหม่อยู่ **บนสุด** (`sortBy=statusChangedAt&sortOrder=desc` — วันที่เข้าคอลัมน์ ไม่ใช่วันที่สร้าง) / scroll ล่าง → โหลดการ์ดเก่าเพิ่มต่อท้าย (ไม่ใช่ขึ้นบน) | No Run      |  |  |
| หน้าบอร์ด /boards | โหลดข้อมูลและแสดงผล | TS06_TC099   | แสดงป้าย/ความสำคัญ/ผู้รับบนการ์ด | 1. สร้างการ์ดมี: ป้าย 2-5 ตัว + priority + ผู้รับมอบหมาย<br>2. สังเกตหน้าตาการ์ด<br>3. กดป้ายเพื่อขยาย | ข้อมูลครบทุกอย่าง                           | เห็น strip สีป้าย (**สูงสุด 4 ชิ้น** ที่เหลือย่อเป็น "+N") + chip ความสำคัญ (สีแดง/เหลือง/เขียวตามระดับ) + avatar ตัวอักษรแรกของผู้รับ; กด → ขยายเป็นชื่อป้ายทั้งหมด | No Run      |  |  |
| หน้าบอร์ด /boards | โหลดข้อมูลและแสดงผล | TS06_TC100   | คอลัมน์ว่าง + drop target                           | 1. สร้างคอลัมน์ใหม่ที่ไม่มีการ์ด<br>2. สังเกตข้อความ<br>3. เริ่มลากการ์ดจากคอลัมน์อื่นมาค้างเหนือคอลัมน์นี้ | pause กฎ move_step_only (ถ้าต้องการให้ถึง) | คอลัมน์ว่างแสดง "ไม่มีการ์ด" / ตอนลากผ่านเปลี่ยนเป็น "วางที่นี่" + กรอบเส้นประไฮไลต์                                                  | No Run      |  |  |
| หน้าบอร์ด /boards | โหลดข้อมูลและแสดงผล | TS06_TC101   | ตัวกรองบริษัท = บริษัทของผู้แจ้ง (ไม่ใช่แอป)             | 1. สร้างการ์ดโดยผู้แจ้งที่ผูก `company_id`<br>2. เลือกบริษัทนั้นในตัวกรองบอร์ด<br>3. ดูการ์ดที่ไม่มีผู้แจ้ง/มีผู้แจ้ง但没有บริษัท | มีผู้แจ้งหลายบริษัท                       | เห็นเฉพาะการ์ดของผู้แจ้งในบริษัทนั้น (เส้นทาง card → reporter → company); การ์ดไม่มีผู้แจ้ง → ซ่อนเมื่อเลือกบริษัท; `/reports` ใช้เส้นทางเดียวกัน | No Run      |  |  |

---

## TS07 — หน้าบอร์ด: ลากการ์ด (Drag & Drop)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC102   | ลากอิสระ (กฎกันลาก pause) — ครบวงจร                              | 1. Pause กฎ move_step_only และ require_task_type<br>2. ลากการ์ด รอรับเรื่อง<br>3. รอดำเนินการ<br>4. ดู: ผู้รับมอบหมาย / ผู้แจ้ง / แอดมินคนอื่น (admin@gmail.com)<br>5. เปิด detail<br>6. แท็บประวัติ | การ์ดมีผู้รับ + ผู้แจ้ง    | 1. Preview ย้ายทันทีตอนลาก + บันทึกสำเร็จ2. ผู้รับ+ผู้แจ้ง+แอดมินทุกคน (admin@gmail.com) ได้แจ้งเตือน (คนลากไม่ได้)3. ประวัติมี "ลาก: รอรับเรื่อง → รอดำเนินการ"4. `move-policy` คืน `{ stepOnly: false }`  | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC103   | กฎกันลากเปิด — ข้ามคอลัมน์ต้องไม่มี preview             | 1. Resume กฎ move_step_only<br>2. ลากการ์ด รอรับเรื่อง<br>3. กำลังดำเนินการ (ข้าม 1)<br>4. สังเกตระหว่างค้างลาก<br>5. ปล่อยเมาส์ | กฎกันลาก active                        | 1. คอลัมน์ปลายทาง **ไม่ไฮไลต์** การ์ดไม่ย้าย preview2. ปล่อย → ข้อความ "ลากได้เฉพาะคอลัมน์ที่อยู่ติดกัน" (invalidTransition)3. ข้อมูลไม่เปลี่ยน + **ไม่มี** notify/activity ใด ๆ | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC104   | กฎกันลากเปิด — เรียก API ตรง ต้อง 400                           | 1. ยิง `PUT /issues/{id}/move` ข้าม 2 คอลัมน์ ตรง ๆ | กฎกันลาก active                        | ตอบ HTTP 400 ข้อความ step-only guard — ไม่มี notification/activity ถูกสร้าง (ตรวจก่อนเขียน)                                                                                                                                                                                                    | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC105   | กฎกันลากเปิด — ลากข้างกันต้องผ่าน                         | 1. ลากการ์ด รอรับเรื่อง<br>2. รอดำเนินการ (ติดกัน)<br>3. ลากกลับ | กฎกันลาก active                        | ทั้งสองทิศทางสำเร็จ preview + บันทึก + notify ครบ                                                                                                                                                                                                                       | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC106   | task-type gate — ไม่เลือกประเภทงานลากไม่ได้ (422)          | 1. การ์ดใน รอรับเรื่อง ไม่มี task_type (กฎ require_task_type active)<br>2. ลากออก<br>3. ดูข้อความ<br>4. ยิง `PUT /issues/{id}/move` ตรง<br>5. เปิด detail<br>6. เลือก MA<br>7. ลากใหม่ | กฎ require_task_type active            | 1/2. snap-back + `Boards.taskTypeRequired`, API ตรง 422 ก่อนเขียนข้อมูล3. เลือกประเภทแล้วลากผ่าน (422 หาย)                                                                                                                                                     | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC107   | การ์ดไม่มีสถานะ (statusId = null) → วางคอลัมน์ไหนก็ได้ | 1. สร้างการ์ดผ่าน API โดยไม่ระบุสถานะ<br>2. ลากไปคอลัมน์ใดก็ได้ (ข้ามหลายคอลัมน์ด้วย) | กฎกันลาก active (ทดสอบ fail open) | ผ่านเสมอ — การ์ดถูกวางที่คอลัมน์ปลายทาง (guard fail open กับการ์ดที่วางบันไดไม่ได้)                                                                                                                                                   | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC108   | ปล่อยผิดที่ / กด ESC กลางคัน                                         | 1. เริ่มลากแล้วปล่อยลงพื้นที่ว่าง (ไม่ใช่คอลัมน์)<br>2. เริ่มลากแล้วกด ESC<br>3. ลากแล้วปล่อยลง **คอลัมน์เดิม** | pause กฎ move_step_only                      | ทั้ง 3 กรณี: การ์ดกลับที่เดิม ไม่มี request move ถูกยิง ไม่มี error (ทั้งคอลัมน์ต้นทางและปลายทางถูก reload กัน duplicate preview)                                                                                                                            | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC109   | เรียงลำดับคอลัมน์                                                       | 1. ลากหัวคอลัมน์สลับซ้าย/ขวา<br>2. Refresh หน้า<br>3. ลากการ์ดข้ามคอลัมน์ (ถ้ากฎกันลากเปิด) | สิทธิ์จัดการสถานะ             | ลำดับเปลี่ยน + อยู่ถาวรหลัง refresh + กฎกันลากเชื่อมโยงกับลำดับใหม่ (adjacency = position ตามลำดับแสดงผล)                                                                                                                        | No Run      |  |  |
| หน้าบอร์ด /boards | ลากการ์ด (Drag & Drop) | TS07_TC110   | ลากไปมี rule ยิง lock ระหว่างทาง                                     | 1. กฎ "ลากเข้า เสร็จสิ้น"<br>2. ล็อกการ์ด<br>3. ลากการ์ดเข้า เสร็จสิ้น | pause กฎ move_step_only                      | การ์ดอยู่คอลัมน์ใหม่ **+ สถานะล็อกทันที** (ไอคอนล็อก + ลากต่อไม่ได้) — engine ยิงหลังบันทึกจริง                                                                                                                      | No Run      |  |  |

---

## TS08 — หน้าบอร์ด: ล็อกการ์ดและถังขยะ

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC111   | การ์ดล็อก — ปิดกั้นทุกการกระทำ           | 1. ใช้การ์ดที่ถูกล็อก (จาก status lock TC034 หรือ per-card TC035)<br>2. Hover การ์ด<br>3. คลิกการ์ด<br>4. พยายามลาก<br>5. ยิง `PUT /issues/{id}/move` ตรง ๆ | การ์ดอยู่ในสถานะล็อก                | 1. cursor = not-allowed / คลิกเปิด detail ไม่ได้ / ลากไม่ได้ (listeners ปิด) + เห็นไอคอนล็อก<br>2. API ตรงตอบ **409 Conflict** (ไม่ใช่ 400 — แยกจาก step-only guard) + ข้อความ lockedCard บนบอร์ด<br>3. ไม่มี notify/activity จากการถูกกัน                                                       | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC112   | 409 (ล็อก) vs 400 (ทีละคอลัมน์) — แยกกันชัดเจน           | 1. กฎ lock เปิด + กฎ move_step_only เปิด<br>2. ลากการ์ดออกจากสถานะล็อก (ข้าม/ไม่ข้างกันก็ได้)<br>3. ดู HTTP code<br>4. ลากการ์ดปกติข้ามหลายคอลัมน์ (ไม่ได้ล็อก)<br>5. ดู HTTP code | 2 rules active                | ขั้นที่ 2: **409** (lock check มาก่อน step-only) / ขั้นที่ 3: **400** — บอร์ดแสดงข้อความต่างกัน: lockedCard vs invalidTransition                                                       | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC113   | ปลดล็อก flag รายใบผ่าน `PUT /issues/:id/unlock` (one-shot)    | 1. ใช้การ์ดที่ถูก per-card lock (TC035)<br>2. ยิง `PUT /issues/:id/unlock`<br>3. ลากการ์ดกลับเข้า สถานะที่ยังถูกล็อก (กฎ status lock ยัง active) | มีสิทธิ์ `issue.all.update` (แอดมิน)    | ขั้นที่ 2: `is_locked = false` + `lock_exempted = true` การ์ดลาก/คลิก/แก้ได้<br>ขั้นที่ 3: ย้ายสำเร็จครั้งเดียว (exempt ถูก consume) **แล้วถูกล็อกใหม่ทันที** ที่เข้าสถานะล็อก — ไม่ใช่ปลดถาวร                                                                                                                                                    | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC114   | ไม่มีปุ่มปลดล็อกบนบอร์ด + customer ปลดไม่ได้                            | 1. ดูการ์ดล็อกบนบอร์ด — `unlockAvailable = false` เสมอ<br>2. ล็อกอิน `arthitaya@gmail.com` (customer)<br>3. ดูเมนู `...`<br>4. ยิง `PUT /issues/:id/unlock` ตรงด้วย token customer | การ์ดล็อก                                  | 1. **ไม่เห็น**ปุ่มปลดล็อกเลย (action ถูกถอดออกจาก wizard) — สถานะผนึก ต้อง pause กฎล็อกเอง<br>2. customer เห็นไอคอนล็อกเฉย ๆ ไม่มีปุ่ม/เมนูปลด<br>3. API ตอบ 403 (ไม่มี `issue.all.update`)                                                                                                                                                     | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC115   | Pause กฎ lock → การ์ดปลดทันที (status lock = read time) | 1. กฎ "ลากเข้า เสร็จสิ้น<br>2. ล็อก" active<br>3. การ์ดใน เสร็จสิ้น ถูกล็อก (TC034)<br>4. Pause กฎนั้น<br>5. รีเฟรชบอร์ด<br>6. ลองลากการ์ดออกจาก เสร็จสิ้น | กฎ lock สถานะ active              | การ์ดทุกใบใน เสร็จสิ้น ปลดล็อกทันทีที่ pause (ไม่ต้อง unlock รายใบ) — status lock คำนวณตอนอ่าน ไม่มี flag ค้างใน DB | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC116   | ถังขยะ — รายการและชื่อคนลบ                   | 1. ลบการ์ด 2 ใบ (คนละบัญชี)<br>2. เปิดถังขยะจากบอร์ด (ปุ่ม "ยกเลิก") | มีสิทธิ์เปิดถังขยะ (`issue.trash.view`)    | เห็นการ์ดทั้งสอง + ชื่อคนลบแต่ละใบ + เรียงล่าสุดก่อน                                                                                           | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC117   | กู้คืนการ์ดจากถังขยะ                             | 1. กู้คืนการ์ดหนึ่งใบ (`PUT /issues/:id/restore`)<br>2. ดูบอร์ด + detail | การ์ดมีข้อมูลเดิม                      | การ์ดกลับขึ้นบอร์ดคอลัมน์เดิม + ข้อมูล (ผู้รับ/ป้าย/เวลา) คงเดิม — **ไม่มี** trigger restored อีกแล้ว (trigger ถูกถอด)                                   | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC118   | customer — ไม่มี `issue.delete` → ไม่เห็นเมนูลบเลย + เงื่อนไขคอลัมน์                   | 1. ล็อกอิน `arthitaya@gmail.com` (customer)<br>2. ดูเมนู `...` ของการ์ดใน รอรับเรื่อง<br>3. ดูเมนู `...` ของการ์ดใน กำลังดำเนินการ | customer เห็นการ์ดทั้งสองคอลัมน์ | ขั้นที่ 2 **และ** 3: **ไม่เห็น**เมนูลบเลยทั้งคู่ — customer ไม่มี `issue.delete` ใน role → `canDelete = false` ก่อนถึงเงื่อนไขคอลัมน์<br>⚠️ เงื่อนไข "คอลัมน์แรกเท่านั้น" ฝั่ง UI มีผลเฉพาะ customer ที่ **มี** `issue.delete` (เช่น ได้จากตำแหน่ง) — ถ้าอยากทดสอบต้องเพิ่ม `issue.delete` ให้ customer ผ่านตำแหน่งก่อน                                                    | No Run      |  |  |
| หน้าบอร์ด /boards | ล็อกการ์ดและถังขยะ | TS08_TC119   | customer ฝืนลบผ่าน API → 403 (คนละ 403 กัน)                | 1. ยิง `DELETE /issues/{id}` ของการ์ดใน กำลังดำเนินการ ด้วย token `arthitaya@gmail.com`<br>2. (ทางเลือก) เพิ่ม `issue.delete` ให้ customer ผ่านตำแหน่ง แล้ว `issue.customer_delete_status` ชี้คอลัมน์อื่น แล้วยิงซ้ำ | customer token (ไม่มี `issue.delete`)                                          | ขั้นที่ 1: ตอบ **403 จาก RolesGuard** (ไม่มีสิทธิ์ `issue.delete`) — ยังไม่ถึง service check<br>ขั้นที่ 2: ตอบ **403 จาก service** (คอลัมน์ไม่ตรงตาม `customerDeleteStatuses()`) — สองข้อความนี้คนละจุดกัน อย่าสับสน                                                                                                                                      | No Run      |  |  |

---

## TS09 — หน้าบอร์ด: เวลา (Timer & Time Entry)

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC120   | นาฬิกาเดินใต้การ์ด                                                       | 1. กฎ "ลากเข้า กำลังดำเนินการ"<br>2. เริ่มจับเวลา<br>3. ลากการ์ดเข้า<br>4. สังเกตใต้การ์ด ~10 วินาที | pause กฎ move_step_only             | เห็นนาฬิกา HH:MM ใต้การ์ด + จุดเขียวเต้น + ตัวเลขเดินจริงทุกวินาที                                                                                            | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC121   | หลายการ์ดมี timer พร้อมกัน                                              | 1. ลากการ์ด 3 ใบเข้าสถานะ timed (กฎเดิม)<br>2. สังเกตนาฬิกาทั้ง 3 ใบ | 3 การ์ดมีผู้รับ          | นาฬิกาทั้ง 3 ใบเดินเข้ากัน (shared clock ไม่เพี้ยน)                                                                                                                                | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC122   | หยุดเวลา → ค่าคงเหลือค้างบนการ์ด                             | 1. กฎ "ลากออกจาก กำลังดำเนินการ"<br>2. หยุดเวลา<br>3. รอ ~1-2 นาที แล้วลากออก | 2 กฎประกอบคู่              | จุดเขียวหาย + นาฬิกาค้างค่าที่สะสม (ไม่หาย ไม่รีเซ็ต)                                                                                                                | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC123   | รีเซ็ตเวลา → 00:00                                                              | 1. กฎ "ลากเข้า รอรับเรื่อง"<br>2. รีเซ็ตเวลา<br>3. ลากการ์ด (มีเวลาสะสม) เข้า รอรับเรื่อง | กฎ reset active                     | นาฬิกากลับเป็น 00:00 + เวลาสะสมในการ์ด = 0                                                                                                                                            | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC124   | กล่อง ⏱ ใน detail — สำหรับการ์ดที่กฎครอบคลุม              | 1. กฎ "ลากเข้า กำลังดำเนินการ"<br>2. เริ่มจับเวลา (active)<br>3. เปิด detail การ์ดที่อยู่ใน กำลังดำเนินการ (แม้ยังไม่เคยจับเวลา) | มีสิทธิ์ `time.system.view` | เห็นกล่อง ⏱ + เวลาวิ่งจริงทีละวินาที (statusGates อ่านตอนเปิด ไม่ต้องรอ trigger)                                                                               | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC125   | การ์ดไม่เคยถูกจับเวลา + ไม่มี rule ครอบ → ไม่เห็น ⏱ | 1. Pause กฎ start ทั้งหมด<br>2. เลือกการ์ดที่ **ไม่เคย**มี timer<br>3. เปิด detail | กฎ start pause หมด               | ไม่เห็นกล่อง ⏱ เลย (timeBoxVisible = false)                                                                                                                                                        | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC126   | เวลาแก้ไขจริง — กรอกและบันทึก                                   | 1. กฎ allow_time_entry ยิงบนการ์ด (TC059)<br>2. กรอก 2 ชม. 30 นาที<br>3. บันทึก<br>4. เปิดดูใหม่ | มีสิทธิ์ `time.actual.edit` | ค่าคงอยู่ แสดงเป็น 02:30:00 (HH:MM:SS)                                                                                                                                                            | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC127   | ไม่มีสิทธิ์ time.actual.edit → ดูอย่างเดียว                        | 1. บัญชีมีแค่ `time.actual.view`<br>2. เปิด detail การ์ดที่ unlock แล้ว | บัญชีจำกัดสิทธิ์      | เห็นแถวเวลาจริง + ค่า แต่ **ไม่มีช่องกรอก/ปุ่มบันทึก**                                                                                                           | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC128   | แก้ฟิลด์ สาเหตุ / วิธีแก้ไข ใน detail                             | 1. rule open_analysis + open_resolution ยิงบนการ์ด (TC046/047)<br>2. คลิกแก้ "สาเหตุ"<br>3. บันทึก<br>4. แก้ "วิธีแก้ไข"<br>5. บันทึก<br>6. ดูประวัติ | 2 ฟิลด์เปิดอยู่          | ทั้งสองบันทึกได้ + ข้อความเปลี่ยนเป็นค่าใหม่ + มี activity `card.edited` ในประวัติ                                                                           | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC129   | ตารางมุมมอง Table — คอลัมน์เวลา 3 สถานะ                        | 1. สลับเป็นมุมมองตาราง<br>2. ดูคอลัมน์ "เวลาที่จับได้" และ "เวลาแก้ไขจริง"<br>3. กรณี: ไม่เคยจับ / จับค้างวิ่ง / มีค่า banked | สลับ view ได้จาก toolbar    | ไม่เคยจับ → "—" / วิ่งอยู่ → นาฬิกาเขียว + จุดเต้น / banked → นาฬิกาขาวคงค่า / เวลาจริงที่กรอก → แสดงในคอลัมน์ของตัวเอง | No Run      |  |  |
| หน้าบอร์ด /boards | เวลา (Timer & Time Entry) | TS09_TC130   | ประเภทงานล็อกช่อง-grอก (task type gate) — กรอก MA ได้เฉพาะในคอลัมน์ที่กฎชื่อ | 1. กฎ require_task_type ชี้ รอรับเรื่อง<br>2. เปิด detail การ์ดใน รอรับเรื่อง<br>3. เลือก MA<br>4. ลากไปคอลัมน์อื่น<br>5. เปิด detail อีกครั้ง | กฎ active              | ใน รอรับเรื่อง เห็น dropdown เลือกได้ / นอกคอลัมน์นั้นโชว์เป็นข้อความธรรมดาแก้ไม่ได้ — และเป็นตัวเดียวกันที่ใช้หักชั่วโมง MA                                                | No Run      |  |  |

---

## TS10 — หน้าบอร์ด: แจ้งเตือนและสิทธิ์

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC131   | notify ข้ามคนกระทำ (A ลาก ของ B)                 | 1. การ์ด: ผู้รับ = programmer@gmail.com (B) / ผู้แจ้ง = arthitaya@gmail.com (C)<br>2. แอดมิน A (arthitayakha) ลากการ์ด<br>3. เปิดกระดิ่งของ B, C, A และแอดมินคนอื่น (admin@gmail.com) | 4 บัญชี active (arthitayakha, admin, programmer, arthitaya)                       | B + C + แอดมินทุกคน (admin@gmail.com) ได้รับแจ้งเตือน "ย้าย" / A (arthitayakha) **ไม่ได้**รับของตัวเอง                                                           | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC132   | กระดิ่ง navbar — ตัวเลข unread                      | 1. สร้างเหตุการณ์แจ้งเตือนใหม่ 2-3 รายการ<br>2. สังเกตตัวเลขบนกระดิ่ง<br>3. คลิกเปิด dropdown | มีแจ้งเตือนค้าง            | ตัวเลขตรงกับจำนวนที่ยังไม่อ่าน + poll ทุก 10 วิ (count และแถวพร้อมกัน) + SSE ยิง toast สด                                                                                                     | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC133   | mark read + read all                                              | 1. กดอ่านทีละรายการ<br>2. ตัวเลขลด<br>3. กดอ่านทั้งหมด<br>4. ตัวเลขเป็น<br>5. 0<br>6. ยิง `PATCH /notifications/read-all` ตรง | มี unread อยู่                      | ตัวเลขลดตามจริง / read-all ตอบ `{ read: n }` / refresh แล้วไม่กลับมา (แถวยังอยู่ใน DB แต่ `is_read = true`, ดึงกลับได้ผ่าน `GET /notifications/read`)                                       | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC134   | ไม่มีหน้า inbox เต็ม + ไม่มี archive/daily digest                | 1. เปิด `/notifications`<br>2. ยิง `PATCH /notifications/:id/archive` ตรง<br>3. เช็คว่ามีแถว `type = 'daily_digest'` หรือไม่ | —                                  | 1. `/notifications` 307 redirect ไป `/` — มีแค่ popover ใน navbar2. API ตอบ 404 (route ไม่มี)3. ไม่มี daily_digest ใหม่ (ถูกถอดโดย migration `1832000000000`)                                                                     | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC135   | กระดิ่งโชว์แถว system (ma_depleted / app_expired) ไม่มี priority chip | 1. จุดชนวน ma_depleted หรือ app_expired<br>2. เปิดกระดิ่ง + ดู toast สด | มี pair ใน `/systems`     | แถวโชว์เป็น system row พร้อม action label ตาม `Notifications.actions.*` (ไม่มี chip สีความสำคัญ — ถอดออกตามคำสั่งผู้ใช้; priority ยังอยู่ฝั่ง server ใช้กำหนดความถี่ซ้ำ)                                        | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC136   | แจ้งเตือนความสำคัญ milestone ถึงผู้แจ้ง (อีเมล)                                | 1. ลากการ์ด 1<br>2. 2<br>3. 3<br>4. 4 (รอรับเรื่อง/รอดำเนินการ/กำลังดำเนินการ/เสร็จสิ้น)<br>5. ดูอีเมลของผู้แจ้ง | SMTP_HOST ตั้งค่าแล้ว (DEV log ถ้าไม่) | เฉพาะ status 2 (รับเรื่อง) และ 4 (เสร็จสิ้น) ที่ส่งอีเมลไทยถึงผู้แจ้ง พร้อมลิงก์ `/boards?issue=<id>` — ทุกครั้งที่เข้าคอลัมน์ (ไม่มี latch กันซ้ำ)                                                                        | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC137   | ลูกค้าเห็นเฉพาะสัญญาของตัวเองบน `/systems`                                    | 1. ล็อกอิน `arthitaya@gmail.com` (ไม่มี company_id)<br>2. เปิด `/systems`<br>3. ผูก company_id ให้ผู้ใช้ แล้วรีเฟรช | มี `system.view` ใน role customer | ขั้นที่ 2: ตารางว่าง + ข้อความ `Settings.noCompany` / ขั้นที่ 3: เห็นเฉพาะ pair ของบริษัทตัวเอง + ปุ่มแก้/ซื้อ/ต่ออายุ **ไม่โผล่** (ไม่มี `system.update`) — ยิง write route ตรง → 403                                      | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC138   | คอมเมนต์ใน detail → notify ผู้รับ/ผู้แจ้ง | 1. โพสต์คอมเมนต์ในการ์ดของคนอื่น<br>2. เช็คกระดิ่งผู้รับมอบหมาย + ผู้แจ้ง | การ์ดมีผู้รับ+ผู้แจ้ง | ทั้งสองได้แจ้งเตือน "คอมเมนต์" / คนเขียนไม่ได้ของตัวเอง / **ไม่มี automation trigger `comment.created`** (ถูกถอด)                                                                                               | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC139   | เปลี่ยนความสำคัญ/หมวดใน detail → notify + กฎที่ผูกยังทำงาน              | 1. สร้างกฎ priority_changed<br>2. ป้าย "ด่วน"<br>3. แก้เฉพาะความ importance<br>4. แก้เฉพาะหมวด (กฎ category_changed<br>5. ป้าย "หมวด") | 2 กฎ active             | ป้ายตาม trigger ที่เปลี่ยนจริงเท่านั้น + แจ้งเตือนตาม policy ของบอร์ด (ไม่มี trigger title/description อีกแล้ว)                                                                                                                                                          | No Run      |  |  |
| หน้าบอร์ด /boards | แจ้งเตือนและสิทธิ์ | TS10_TC140   | มอบหมายใน detail → activity + notify + กฎ assigned              | 1. เปลี่ยนผู้รับมอบหมายใน detail<br>2. เช็ค: ผู้รับใหม่ได้แจ้งเตือน / ผู้แจ้งได้ / ประวัติการ์ด | กฎ assigned ผูกอยู่ (TS02_TC023) | ผู้รับใหม่ + ผู้แจ้ง ได้แจ้งเตือน + activity `card.assigned` แสดง "มอบหมายให้ {ชื่อ}" + กฎที่ผูก assigned ทำงาน                         | No Run      |  |  |

---

## ภาคผนวก · ตาราง Coverage (Trigger × Action ที่ทดสอบแล้ว — 9 trigger ปัจจุบัน)

> ✅ = มี TC ครอบคลุม · 🔒 = คอมโบถูกซ่อนจาก picker (ยืนยันใน TS04_TC085/086) · — = ไม่เสนอคู่นี้

| Trigger ↓ / Action → | lock | require_task_type | customer_delete_status | move_status | move_step_only | assign/unassign | open_analysis /resolution | add/remove_label | set_category / priority | start/stop/reset | allow_time_entry | comment | delete/restore |
| ------------------------- | ---- | ----------------- | ---------------------- | ----------- | -------------- | --------------- | ------------------------- | ---------------- | ----------------------- | ---------------- | ---------------- | ------- | -------------- |
| issue.moved (moved_to) | ✅TC034 | ✅TC036 | ✅TC037 | 🔒 | — (template moved_any) | ✅TC043-045 | ✅TC046-047 | ✅TC048-050 | ✅TC052 | ✅TC053-058 | ✅TC059-060 | ✅TC061-063 | — |
| issue.moved (moved_from) | — | ✅TC036 | ✅TC037 | 🔒 | — | ✅TC043-045 | ✅TC046-047 | ✅TC048-050 | ✅TC052 | ✅TC053-058 | ✅TC059-060 | ✅TC061-063 | — |
| issue.moved (moved_any) | — | ✅TC036 (fail-open) | — | 🔒 | ✅TC040-042 | — | — | ✅TC048-050 | — | — | — | ✅TC061-063 | — |
| issue.assigned | — | — | — | 🔒 | 🔒 | 🔒(echo) | — | ✅TC048-050 | 🔒(set_priority echo ไม่ใช่) | — | — | ✅TC061-063 | — |
| issue.created | ✅TC035 | — | — | ✅TC038-039 | 🔒 | 🔒(unassign) | — | ✅TC048-050 | ✅TC051-052 | ✅TC053 | ✅TC059 | ✅TC061 | — |
| issue.priority_changed | — | — | — | ✅TC038 | 🔒 | ✅TC043 | — | ✅TC048 | 🔒(echo) | — | — | ✅TC061 | — |
| issue.category_changed | — | — | — | — | 🔒 | ✅TC043 | — | ✅TC048 | 🔒(echo) | — | — | ✅TC061 | — |
| work_session.started | — | — | — | 🔒 | 🔒 | 🔒 | — | ✅TC048 | — | 🔒(echo start) | — | ✅TC061 | — |
| work_session.stopped | — | — | — | 🔒 | 🔒 | 🔒 | — | ✅TC048-050 | — | 🔒(echo stop) | — | — | — |
| ma.depleted | — | — | — | 🔒 | 🔒 | 🔒 | — | ✅TC031/048/064 | 🔒 | 🔒 | 🔒 | ✅TC062 | ✅TC064-065 |
| ma.expired | — | — | — | 🔒 | 🔒 | 🔒 | — | ✅TC032/051 | 🔒 | 🔒 | 🔒 | 🔒 | — |
| board.policy | — | — | — | 🔒 | 🔒 | 🔒 | — | — | — | — | — | — | — (แค่ notify_stale + hide_from_board → TS02_TC033) |

> หมายเหตุ: ช่อง ✅ ที่ไม่มี TC ระบุเฉพาะ = กลไกเดียวกับคู่ที่มี TC ตัวอย่าง (engine ตัวเดียวกัน ต่างแค่ trigger context) — ถ้าต้องการ TC เฉพาะตัวเพิ่ม ให้บอกได้เลย
> รายละเอียดคู่ trigger × action ที่เป็นไปได้ทั้งหมด ดู `ภาคผนวก Matrix ในไฟล์นี้`

---

**ประวัติเอกสาร**

| วันที่ | ผู้แก้ | รายละเอียด |
| ------------ | ------------ | --------------------------------------------------------------- |
| 2026-10-29   | —           | สร้างเอกสารครั้งแรก (140 เคส, TS01–TS10) |
| 2026-10-29   | —           | แก้บัญชีทดสอบตรง DB จริง (5 บัญชี, แอดมิน 2 คน: aom + admin@gmail.com, `b@gmail.com` เป็น programmer ตำแหน่ง Backend), เพิ่มข้อเท็จจริงข้อ 9 (สิทธิ์ = role ∪ ตำแหน่ง), แก้เคสที่อ้างบทบาทผิด, อัปเดตเคสล็อกเป็นฟีเจอร์ status lock → รวม 143 เคส |
| 2026-12-03   | —           | อัปเดตให้ตรงโค้ดปัจจุบัน: ย้าย `/automation/**` → `/master-data?tab=automation` + ป๊อปอัพ; ลบ `aom@gmail.com` → `arthitayakha@gmail.com`; ลบ trigger ที่ถูกถอด (title/description/delete/restore/comment/attachment); เพิ่ม `ma.depleted` / `ma.expired` / `issue.require_task_type` / `issue.customer_delete_status`; ลบเคส archive/daily digest/unlock rule (action ถูกถอด); แก้ coverage table เหลือ 10 trigger จริง |

---

## ส่วนที่ 2 — Test Cases: Trigger × Action Matrix

# เทสเคส Matrix — ทุกการกระทำ × ทุกเหตุการณ์ (Wizard Step ① × Step ②)

> **ประเภทเอกสาร:** Manual QA Test Case เชิง matrix — สร้างจากข้อมูลจริงในโค้ด (ไม่ได้เดา)
> **จุดประสงค์:** เลือกเหตุการณ์ 1 รายการใน Step ① แล้ว **เทสทุกการกระทำ** ที่ Step ② แสดงให้เลือก — ฟันธงว่า action ตัวไหน *ใช้ได้ / ทำงานแปลก / ใช้ไม่ได้* เพื่อตัดสินใจ **ลบ action ที่ไม่ควรเก็บ** (เอกสารนี้ไม่แตะโค้ด — การลบค่อยว่ากันหลังรันเทส)
> **แหล่งอ้างอิงโค้ด:** `packages/shared/src/rules.ts` (`RULE_TRIGGERS` / `RULE_ACTIONS` / `INVALID_ACTION_COMBOS` / `MOVE_GUARD_ACTIONS` / `DELETE_GUARD_ACTIONS` / `BOARD_POLICY_ACTIONS` / `RULE_TEMPLATE_ACTIONS` / `UNIQUE_ACTIVE_ACTIONS` / `getPickerActions` / `RULE_ACTION_RECOMMENDATIONS`) · `apps/api/src/modules/rules/rules-engine.service.ts` (`runAction`) · `apps/web/src/components/rules/action-picker.tsx`
> **ขอบเขต:** เหตุการณ์ใน Step ① = **10 รายการ** (ตามที่เห็นจริงใน wizard — รวม 2 เหตุการณ์ MA ใหม่; `board.policy` ก็เป็น trigger แม้ไม่ใช่ event) × **12 template** (แยกเป็น 12 EV — `issue.moved` มี 3 template) × การกระทำที่เห็นจริงใน Step ② ตาม `getPickerActions(trigger, category, template)` — คู่ที่ *ไม่มี* ในเอกสาร = **ถูกซ่อนจาก Step ② โดยเจตนา** (wizard กรองแล้วว่าใช้ไม่ได้ / ซ้ำกับที่ trigger เพิ่งทำไป / unsupported) จึงอยู่นอกขอบเขตการทดสอบ
> **ความสัมพันธ์กับไฟล์เดิม:** `docs/test-cases-automation-and-board.md` (ปรับปรุงให้ตรงโค้ดเช่นกัน) ใช้คู่กับไฟล์นี้ — ไฟล์นี้เป็น matrix แยกต่างหาก
> **อัปเดตล่าสุด:** ตรงกับ registry ปัจจุบัน — เพิ่ม `ma.depleted` / `ma.expired`, `issue.require_task_type`, `issue.customer_delete_status`; ลบ trigger ที่ถูกถอด (title/description/delete/restore/comment/attachment); `issue.unlock` เป็น `unsupported` จึงไม่ปรากฏในตารางใด

---

## 0. ก่อนเริ่มทดสอบ

### 0.1 บัญชีทดสอบ (รหัสผ่าน `123456` ทุกบัญชี)

| บทบาท | อีเมล | ใช้ทดสอบอะไร |
| --- | --- | --- |
| admin | `arthitayakha@gmail.com` (id 1) · `admin@gmail.com` (id 24) | สร้าง/แก้/ลบกฎ, เคสหลัก, ปลดล็อกการ์ด — มี 2 คน ใช้ทดสอบ fan-out แจ้งเตือนข้ามแอดมิน |
| programmer | `programmer@gmail.com` (Frontend) · `b@gmail.com` (Backend) | ไม่มี `automation.*`; มีตำแหน่ง → permission มาจาก**ตำแหน่งเท่านั้น (whitelist)** ไม่ใช่ union กับ role (`b@gmail.com` มี `issue.delete`) |
| customer | `arthitaya@gmail.com` (id 2) | ไม่มีตำแหน่ง — จำกัดสิทธิ์ตาม role จริง; มี `system.view` แบบอ่านอย่างเดียว (ดู `/systems` เฉพาะบริษัทตัวเอง) |

> ⚠️ `aom@gmail.com` จากเอกสารเก่า **หายไปแล้ว** (login 401) — อย่าใช้
> ⚠️ **สิทธิ์ effective = ตำแหน่งถ้ามี (whitelist) มิฉะนั้น = role** — อย่าเหมาว่า "programmer ไม่มีสิทธิ์ X" เสมอไป ให้เช็คตำแหน่งของบัญชีนั้นก่อน

### 0.2 กติกาสำคัญ (อ่านก่อนทุกครั้ง)

1. **ก่อนเริ่มแต่ละ EV: pause กฎอื่นทั้งหมด** ใน `/master-data?tab=automation` — เหลือไว้เฉพาะกฎของ EV นั้น ไม่งั้นผลทดสอบปนกัน (หน้า `/automation` ถูกลบแล้ว ทุกหน้า redirect มาที่แท็บนี้; สร้าง/แก้เปิดเป็นป๊อปอัพ `rule-wizard-dialog.tsx`, ประวัติเปิดจากปุ่ม "ดูประวัติการทำงาน" เป็นป๊อปอัพ `run-history-dialog.tsx`)
2. **มีกฎ seed เปิดอยู่ 3 ตัวที่เป็น "guard"** — ต้องระวัง/ pause ตามความเหมาะสม:
   - `issue.move_step_only` ("บังคับลากการ์ดทีละคอลัมน์") → 400 เมื่อลากข้าม
   - `issue.require_task_type` ("บังคับเลือกประเภทงานก่อนลาก", `{"status":1}` = รอรับเรื่อง) → 422 เมื่อการ์ดในคอลัมน์นั้นยังไม่มี `task_type`; และล็อกช่องกรอก (สคริปต์ภาพที่ 3)
   - `issue.customer_delete_status` (ถ้ามี) → กันลูกค้าลบนอกคอลัมน์ที่กำหนด
   - pause กฎเหล่านี้ก่อน แล้ว **resume คืนหลังจบเสมอ** (ยกเว้น EV ที่กำลังเทส action นั้นเอง)
3. **กฎ `require_task_type` / `move_step_only` / `customer_delete_status` / `notify_stale` / `hide_from_board` เป็น "switch/nโยบาย" ไม่ใช่ event** — engine คืน `skipped` เสมอเมื่อมี event ยิงผ่าน ผลเกิดจากการอ่านกฎตอนลบ/ลาก/query แทน
4. **skip reason เห็นแค่ใน log เซิร์ฟเวอร์ (ฝั่ง API)** — UI ไม่แสดง เช่น `timer already running` / `not in trash` / `label already present`
5. ทำ **ทีละ action**: เลือก action ในแท็บ → บันทึก → จุดชนวน → ตรวจผล → กลับไปแก้กฎเปลี่ยน action ถัดไป (หรือลบแล้วสร้างใหม่) → **pause กฎก่อนเปลี่ยนแถว**
6. **กฎซ้ำกันไม่ได้** — `ruleSignature()` ใช้ trigger + template + action + conditions + config เป็นตัวระบุ; ถ้า signature เดิมจะได้ 409 (และ wizard เตือนก่อนบันทึก) → เปลี่ยน.action/color/status จึงสร้างกฎใหม่ได้
7. **`UNIQUE_ACTIVE_ACTIONS`** — มีกฎ active ได้แค่ 1 ใบต่อ `issue.move_step_only` และ `issue.require_task_type` (กันสวิตซ์ซ้อน)

### 0.3 ผลจริง (กรอกเอง) — legend

| กรอกว่า | ความหมาย |
| --- | --- |
| `ยังไม่รัน` | ค่าเริ่มต้นทุกแถว — เปลี่ยนเป็นค่าด้านล่างหลังรัน |
| `ผ่าน` | ทำงานตามที่คาดไว้ในเอกสาร |
| `ไม่ทำงาน` | ไม่มีอะไรเกิดขึ้นทั้งที่ควรเกิด |
| `แปลก` | ทำงาน แต่ผลไม่สมเหตุสมผล / ขัดคาดการณ์ / อันตราย |
| `ลบ?` | ทำเครื่องหมาย + เขียนเหตุผลที่คอลัมน์ "หมายเหตุ" → ใช้ตัดสินใจลบทิ้ง action นั้น |

> ★ ในคอลัมน์ Action = action ที่ระบบ **แนะนำให้เลือกก่อน** (เรียงบนสุดในแท็บ Step ② ตาม `getRecommendedActions()`) — ไม่ได้หมายความว่าต้องผ่านเสมอ

### 0.4 วิธีจุดชนวนแต่ละเหตุการณ์ (ใช้ซ้ำทุก EV)

| ID | เหตุการณ์ใน Step ① | trigger key | template | วิธีจุดชนวน | จุดสังเกตผล |
| --- | --- | --- | --- | --- | --- |
| EV01 | เมื่อการ์ดถูกลากไปยัง {status} | `issue.moved` | `moved_to` | ลากการ์ดใน `/boards` **เข้า**สถานะตามที่เลือกใน Step ① | บอร์ด + detail การ์ด |
| EV02 | เมื่อการ์ดถูกลากออกจาก {status} | `issue.moved` | `moved_from` | ลากการ์ด **ออกจาก**สถานะที่เลือกไปคอลัมน์อื่น | บอร์ด + detail การ์ด |
| EV03 | เมื่อมีการย้ายการ์ด | `issue.moved` | `moved_any` | ลากการ์ดไปคอลัมน์ไหนก็ได้ | บอร์ด + detail การ์ด |
| EV04 | เมื่อการ์ดถูกมอบหมายให้ {position} | `issue.assigned` | `assigned_to` | เมนู `...` ของการ์ด → มอบหมายให้คนที่ถือ**ตำแหน่งเดียวกับที่กฎตั้งไว้** | ผู้รับในบัตร + กล่องแจ้งเตือน |
| EV05 | เมื่อมีการ์ดใหม่ถูกสร้าง | `issue.created` | `created_any` | กรอกฟอร์ม `/issues/new` แล้วส่ง | การ์ดใหม่บนบอร์ด |
| EV06 | เมื่อความสำคัญเป็น {priority} | `issue.priority_changed` | `priority_changed_to` | เปิด detail → เปลี่ยนความสำคัญ **เป็นค่าที่เลือก** | ชิปความสำคัญ |
| EV07 | เมื่อหมวดหมู่เป็น {category} | `issue.category_changed` | `category_changed_to` | เปิด detail → เปลี่ยนหมวดหมู่ **เป็นค่าที่เลือก** | หมวดหมู่ในบัตร |
| EV08 | เมื่อเริ่มจับเวลา | `work_session.started` | `timer_started` | บอร์ดไม่มีปุ่มจับเวลา → ยิง API `POST /work-sessions/issue/{id}/start` (DevTools/curl) | จุดเขียว + นาฬิกา |
| EV09 | เมื่อหยุดจับเวลา | `work_session.stopped` | `timer_stopped` | มี session วิ่งอยู่ก่อน → `POST /work-sessions/issue/{id}/stop` | นาฬิกาหยุด + trackedDuration |
| EV10 | ชั่วโมง MA หมดแล้ว | `ma.depleted` | `ma_depleted_any` | ยิง `PUT /issues/:id/time` ด้วยชั่วโมง MA จนเกินโควต้า pair (ล็อก `ma_notified_at` ต้องยังเป็น NULL) | กระดิ่ง `ma_depleted` + อีเมล + ป้ายที่กฎเพิ่ม |
| EV11 | MA หมดอายุ | `ma.expired` | `ma_expired_any` | ใน `/systems` ต่ออายุ/แก้วันหมดอายุของ pair ให้ถึงวันปัจจุบัน (cron 09:00 หรือ reconcile ตอนโหลด) | กระดิ่ง `app_expired` + ป้ายที่กฎเพิ่ม |
| EV12 | การ์ดในสถานะ {status} ที่ค้างอยู่เกิน {days} วัน | `board.policy` | `stale_in_status` | **ไม่ใช่ event — ไม่ต้องจุดชนวน**: ตั้ง **days = 0** → ย้ายการ์ดเข้าสถานะนั้นก่อน (ให้ `statusChangedAt` มีค่า) → เปิดบอร์ด/โฟลเดอร์ | บอร์ด (กรอบแดง/การ์ดหาย) + แจ้งเตือน + ตาราง |

### 0.5 ข้อเท็จจริงของเอนจินที่ต้องรู้ (ก่อนอ่านคอลัมน์ "ผลที่คาดหวัง")

1. **action ต่อไปนี้ engine คืน `skipped` เสมอ** เพราะเป็น "สวิตซ์/นโยบาย" ที่อ่านตอนอื่น ไม่ใช่ event:
   - `issue.move_step_only` → `checked before the move, not on it`
   - `issue.require_task_type` → `checked before the move, not on it`
   - `issue.customer_delete_status` → `checked before the delete, not on an event`
   - `issue.notify_stale` → `checked by the daily sweep, not on the event`
   - `issue.hide_from_board` → `checked at query time, not on the event`
2. **skip reason ที่เป็นไปได้** (ดูใน log): `timer already running` · `no running timer` · `no user to own the timer (assign the card first)` · `label already present` · `label not present` · `already deleted` · `not in trash` · `no priority/category/position/label configured` · `no active user holds position` · `no message configured` · `status lock is enforced at read time, not per card` · `no target status configured` · `status ... not found` · `no user available to own the comment` · `no issue in context`
3. **action ที่เขียนข้อมูลตรง → ไม่มี notification และไม่มี activity log** (set_priority, set_category, lock, open_analysis, open_resolution, delete, restore, allow_time_entry, start/stop/reset timer, add/remove label) — **ยกเว้น 3 ตัว:** `issue.move_status` แจ้งเปลี่ยนสถานะ (เฉพาะเมื่อสถานะเปลี่ยนจริง + sync MA label), `issue.assign`/`issue.unassign` แจ้งมอบหมาย, `issue.comment` สร้าง activity `comment.created` (automated) — **แต่ comment ของกฎไม่ส่ง notification**
4. **action ไม่ trigger rule ตัวอื่นต่อ** (เอนจินกัน re-entry เอง)
5. **`issue.lock` มี 2 ทาง:** ถ้ากฎมีเงื่อนไข `to_status` (EV01) = **status lock** — คำนวณตอนอ่าน ล็อกทุกใบในสถานะ, pause ปลดทันที, ไม่มี flag ค้าง; ถ้าไม่มี = เขียน **flag รายใบ** `is_locked` — **ค้างแม้ pause กฎ** ต้องปลดด้วย `PUT /issues/:id/unlock`
6. **`work_session.start` หาเจ้าของ timer 3 ขั้น:** ผู้รับการ์ด → ผู้กระทำ → ผู้สร้างกฎ (ไม่เจอ = skip)
7. **`issue.move_status` เขียนตรง ๆ ได้แม้มี guard** — ไม่ถูก step-only/task-type กัน (engine เรียก `issues.update()` โดยตรง) พร้อม stamp `statusChangedAt` ใหม่และ reset `staleNotifiedAt`
8. **`issue.delete` / `issue.restore` = soft delete เท่านั้น** (`deletedAt` / `deletedBy`) — ย้ายเข้า/ออกถังขยะ UI "ยกเลิก" ไม่มีการลบถาวร
9. **action ที่ไม่มีอยู่แล้ว/ไม่เสนอ:** `issue.title_changed` · `issue.description_changed` · `comment.created` · `attachment.created` · `issue.deleted` · `issue.restored` ถูกถอดจาก wizard; `issue.set_time` และ `issue.unlock` เป็น `status: "unsupported"` (ซ่อนจาก picker) — ทุกตัว **ไม่อยู่ในขอบเขตเอกสารนี้**

---

## หมวด 1 · ย้าย & มอบหมายการ์ด

## EV01 — เมื่อการ์ดถูกลากไปยัง {status} · `issue.moved` + template `moved_to` (12 การกระทำ)

- **หมวด Step ①:** ย้าย & มอบหมายการ์ด · **Condition:** `to_status` (สถานะปลายทาง)
- **★ แนะนำใน Step ②:** `issue.lock`, `issue.require_task_type`, `issue.customer_delete_status`, `issue.open_analysis`, `issue.open_resolution`, `work_session.start/stop/reset`, `issue.allow_time_entry` (เรียงตาม `RULE_ACTION_RECOMMENDATIONS`)
- **จุดชนวน:** ลากการ์ด **เข้า**สถานะที่เลือก · **ขั้นตอนร่วม:** pause กฎอื่น → ทำทีละ action → จุดชนวน → ตรวจผล → เปลี่ยน action

### แท็บ การ์ด & สถานะ (5)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV01-C1 | ล็อกการ์ด `issue.lock` | ★ | กฎมีเงื่อนไข `to_status` → **status lock**: engine คืน skip (`status lock is enforced at read time`) แต่การ์ด**ทุกใบในสถานะปลายทางถูกล็อกทันที** — ลากออก = 409, pause กฎ = ปลดทันที ไม่มี flag ค้าง | ยังไม่รัน | |
| EV01-C2 | บังคับเลือกประเภทงานก่อนลาก `issue.require_task_type` | ★ | engine คืน skip — ผลจริง = การ์ดในคอลัมน์ที่เลือก **ลากไม่ได้จนกว่า `task_type` จะมีค่า** (`IssuesService.move()` โยน 422 ก่อนเขียน; บอร์ดงด preview + snap-back); ช่องประเภทงานใน detail กลายเป็นข้อความ "ยังไม่ระบุ" แก้ไม่ได้ (`canEditTaskType = false`) — pause กฎ = ลากได้และช่องปลดล็อกทันที | ยังไม่รัน | ตรวจภาพที่ 3; ระวัง预约 gฎเดิมที่ seed ไว้ |
| EV01-C3 | กำหนดสถานะที่ลูกค้าลบงานได้ `issue.customer_delete_status` | ★ | engine คืน skip (`checked before the delete`) — ผลจริง = ลูกค้าลบได้**เฉพาะ**การ์ดในคอลัมน์ที่เลือก (ปุ่ม "ลบ" โผล่เฉพาะที่นั่น), คอลัมน์อื่นปุ่มหาย/API ปฏิเสธ; pause กฎ = กลับไปใช้คอลัมน์แรก | ยังไม่รัน | ทดสอบด้วย `arthitaya@gmail.com` |
| EV01-C4 | เปิดให้กรอก วิเคราะห์/สาเหตุ `issue.open_analysis` | ★ | ตั้ง `isAnalysisOpen = true` → ฟิลด์วิเคราะห์/สาเหตุใน detail ปลดล็อกให้กรอกได้; ไม่มี notify/activity | ยังไม่รัน | |
| EV01-C5 | เปิดให้กรอก การแก้ไข `issue.open_resolution` | ★ | ตั้ง `isResolutionOpen = true` → ฟิลด์การแก้ไขปลดล็อกให้กรอกได้; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV01-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายที่เลือกให้การ์ด (ชิปโผล่) — skip ถ้ามีอยู่แล้ว (`label already present`); ไม่มี notify/activity | ยังไม่รัน | |
| EV01-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าการ์ดไม่มีป้ายนั้น (`label not present`); ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เวลา (4)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV01-T1 | เริ่มจับเวลา `work_session.start` | ★ | เปิด session ใหม่ → จุดเขียว + นาฬิกาวิ่ง — skip ถ้าวิ่งอยู่แล้ว (`timer already running`) หรือหาเจ้าของไม่ได้ (`no user to own the timer`: ผู้รับ → ผู้กระทำ → ผู้สร้างกฎ); ไม่มี notify | ยังไม่รัน | |
| EV01-T2 | หยุดจับเวลา `work_session.stop` | ★ | ปิด session → นาฬิกาหยุด + `trackedDuration` บวกเพิ่ม — skip ถ้าไม่มี session วิ่ง (`no running timer`); ไม่มี notify | ยังไม่รัน | |
| EV01-T3 | รีเซ็ตเวลา `work_session.reset` | ★ | ลบ **ทุก** session ของการ์ด + `trackedDuration = 0` (รวมตัวที่วิ่งอยู่) — ไม่มี skip; ไม่มี notify | ยังไม่รัน | |
| EV01-T4 | อนุญาตกรอกเวลาจริง `issue.allow_time_entry` | ★ | ตั้ง `timeEntryUnlocked = true` → ช่อง "เวลาแก้ไขจริง" ใน detail ปลดล็อก — **ลาก/สร้างครั้งหน้าล็อกกลับอัตโนมัติ**; ไม่มี notify | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV01-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config (แทน `{ชื่อการ์ด}`/`{ผู้กระทำ}`/`{สถานะใหม่}` ได้) + activity `comment.created` (automated) — ผู้เขียน = ผู้กระทำ (fallback ผู้สร้างกฎ); skip ถ้าไม่มีข้อความ; **ไม่มี notification** | ยังไม่รัน | |

## EV02 — เมื่อการ์ดถูกลากออกจาก {status} · `issue.moved` + template `moved_from` (11 การกระทำ)

- **หมวด Step ①:** ย้าย & มอบหมายการ์ด · **Condition:** `from_status` (สถานะต้นทาง)
- **★ แนะนำใน Step ②:** เหมือน EV01 (ยกเว้น `issue.lock` —条件的 `from_status` ไม่ใช่ status lock)
- **จุดชนวน:** ลากการ์ด **ออกจาก**สถานะที่เลือกไปคอลัมน์อื่น · **ขั้นตอนร่วม:** ตาม §0.2

### แท็บ การ์ด & สถานะ (4)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV02-C1 | บังคับเลือกประเภทงานก่อนลาก `issue.require_task_type` | ★ | engine คืน skip — ผลจริง = การ์ดในคอลัมน์ที่เลือก (ต้นทาง) ลากออกไม่ได้จนกว่า `task_type` จะมีค่า (422 + snap-back); ช่องประเภทงานล็อก; pause = ปลด | ยังไม่รัน | |
| EV02-C2 | กำหนดสถานะที่ลูกค้าลบงานได้ `issue.customer_delete_status` | ★ | engine คืน skip — ผลจริง = ลูกค้าลบได้เฉพาะการ์ดในคอลัมน์ต้นทาง; pause = คอลัมน์แรก | ยังไม่รัน | |
| EV02-C3 | เปิดให้กรอก วิเคราะห์/สาเหตุ `issue.open_analysis` | ★ | ตั้ง `isAnalysisOpen = true` → ฟิลด์วิเคราะห์ปลดล็อก; ไม่มี notify/activity | ยังไม่รัน | |
| EV02-C4 | เปิดให้กรอก การแก้ไข `issue.open_resolution` | ★ | ตั้ง `isResolutionOpen = true` → ฟิลด์การแก้ไขปลดล็อก; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV02-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายที่เลือก (ชิปโผล่) — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV02-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เวลา (4)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV02-T1 | เริ่มจับเวลา `work_session.start` | ★ | เปิด session ใหม่ → จุดเขียว + นาฬิกาวิ่ง — skip ถ้าวิ่งอยู่แล้ว / หาเจ้าของไม่ได้; ไม่มี notify | ยังไม่รัน | |
| EV02-T2 | หยุดจับเวลา `work_session.stop` | ★ | ปิด session → นาฬิกาหยุด + `trackedDuration` บวกเพิ่ม — skip ถ้าไม่มี session วิ่ง; ไม่มี notify | ยังไม่รัน | |
| EV02-T3 | รีเซ็ตเวลา `work_session.reset` | ★ | ลบ **ทุก** session + `trackedDuration = 0` — ไม่มี skip; ไม่มี notify | ยังไม่รัน | |
| EV02-T4 | อนุญาตกรอกเวลาจริง `issue.allow_time_entry` | ★ | ช่อง "เวลาแก้ไขจริง" ปลดล็อก — ลาก/สร้างครั้งหน้าล็อกกลับอัตโนมัติ; ไม่มี notify | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV02-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## EV03 — เมื่อมีการย้ายการ์ด · `issue.moved` + template `moved_any` (5 การกระทำ)

- **หมวด Step ①:** ย้าย & มอบหมายการ์ด · **ไม่มี condition** (template ไม่มี slot)
- **★ แนะนำใน Step ②:** `issue.move_step_only`, `issue.require_task_type`
- **จุดชนวน:** ลากการ์ดไปคอลัมน์ไหนก็ได้ · **ขั้นตอนร่วม:** ตาม §0.2
- **หมายเหตุ:** template นี้**ไม่มี slot** → ใช้กับ guard แบบ "ไม่ระบุสถานะ" (`moved_any`) — ในภาพที่ 2 ตามจริงแล้ว "บังคับลากทีละคอลัมน์" อยู่ในแท็บ **การ์ด & สถานะ**

### แท็บ การ์ด & สถานะ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV03-C1 | บังคับลากทีละคอลัมน์ `issue.move_step_only` | ★ | engine คืน skip — ผลจริง = **เปิดตาข่ายทันทีที่กฎ active**: ลากข้ามคอลัมน์ → ไม่มี preview + `Boards.invalidTransition` + API 400; pause = ลากอิสระ; **เงื่อนไขในกฎถูกเมินโดยเจตนา** | ยังไม่รัน | |
| EV03-C2 | บังคับเลือกประเภทงานก่อนลาก `issue.require_task_type` | ★ | engine คืน skip — แต่ `moved_any` ไม่มี slot → ตัว parser ไม่เจอ status → **gate ไม่มีผล** (fail-open: ไม่มีสถานะให้จับ) → การ์ดลากได้ปกติ → ประเมินว่าควรซ่อน action นี้จาก template นี้ไหม | ยังไม่รัน | ⚠ อาจเป็นจุดที่ควรแก้ registry |

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV03-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายที่เลือก (ชิปโผล่) — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV03-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV03-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## EV04 — เมื่อการ์ดถูกมอบหมายให้ {position} · `issue.assigned` + template `assigned_to` (3 การกระทำ)

- **หมวด Step ①:** ย้าย & มอบหมายการ์ด · **Condition:** `to_assignee` (ตำแหน่ง — ต้องมอบหมายให้คนที่ถือตำแหน่งนั้น ไม่งั้นเงื่อนไขไม่ผ่าน)
- **★ แนะนำใน Step ②:** `issue.comment` (ตัวเดียว)
- **จุดชนวน:** เมนู `...` → มอบหมายให้คนของตำแหน่งที่ตั้งไว้ · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะ / เวลา ไม่มี action ที่เข้ากันได้เลย → wizard ซ่อนแท็บ (ภาพที่ 2 เห็นแค่ "ป้าย & หมวด & ลำดับ" + "เนื้อหา")

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV04-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายที่เลือก (ชิปโผล่) — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV04-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV04-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | ★ | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated) — ผู้เขียน = ผู้กระทำ (fallback ผู้สร้างกฎ); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## หมวด 2 · สร้าง · แก้ไข · ลบการ์ด

## EV05 — เมื่อมีการ์ดใหม่ถูกสร้าง · `issue.created` + template `created_any` (3 การกระทำ)

- **หมวด Step ①:** สร้าง · แก้ไข · ลบการ์ด · **ไม่มี condition**
- **★ แนะนำใน Step ②:** `issue.move_status`, `issue.add_label`, `issue.comment`
- **จุดชนวน:** กรอกฟอร์ม `/issues/new` แล้วส่ง · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะเห็นแค่ "ย้ายการ์ดไปสถานะอื่น" (action อื่นถูก `RULE_TEMPLATE_ACTIONS.created_any` ปฏิเสธ); เวลาหายหมด; เนื้อหาเห็นแค่ comment

### แท็บ การ์ด & สถานะ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV05-C1 | ย้ายการ์ดไปสถานะอื่น `issue.move_status` | ★ | **การ์ดใหม่ถูกย้ายไปสถานะที่ตั้งอัตโนมัติ** (landing status ตั้งเป็น rule แทน hard-code) + stamp `statusChangedAt` ใหม่ + reset `staleNotifiedAt` + **แจ้งเปลี่ยนสถานะ**; skip ถ้าสถานะไม่ถูกต้อง; ไม่มี activity log | ยังไม่รัน | ชื่อใน picker เป็น "สถานะเริ่มต้น" (`defaultStatusActionLabel`) |

### แท็บ ป้าย & หมวด & ลำดับ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV05-L1 | เพิ่มป้ายกำกับ `issue.add_label` | ★ | **ป้ายถูกใส่ให้การ์ดใหม่ทันที** (ชิปโผล่) — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV05-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | **คอมเมนต์แรกถูกโพสต์อัตโนมัติทันทีที่สร้างการ์ด** + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## EV06 — เมื่อความสำคัญเป็น {priority} · `issue.priority_changed` + template `priority_changed_to` (5 การกระทำ)

- **หมวด Step ①:** สร้าง · แก้ไข · ลบการ์ด · **Condition:** `priority` (ใหม่ต้องตรงค่าที่เลือก)
- **★ แนะนำใน Step ②:** `issue.add_label` (ตัวเดียว)
- **จุดชนวน:** detail → เปลี่ยนความสำคัญ **เป็นค่าที่เลือก** · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** เวลาไม่มี action เข้ากันได้ → ซ่อน; `issue.set_priority` ถูกซ่อน (echo)

### แท็บ การ์ด & สถานะ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV06-C1 | ย้ายการ์ดไปสถานะอื่น `issue.move_status` | – | ย้ายไปสถานะที่ตั้งทันที + แจ้งเปลี่ยนสถานะ (เมื่อเปลี่ยนจริง); skip ถ้าสถานะไม่พบ; ไม่มี activity log | ยังไม่รัน | |
| EV06-C2 | มอบหมายการ์ด `issue.assign` | – | มอบหมายให้คนแรกที่ active ถือตำแหน่งที่เลือก + แจ้งผู้รับ + ผู้แจ้ง; skip ถ้าไม่มีคนถือตำแหน่ง | ยังไม่รัน | |

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV06-L1 | เพิ่มป้ายกำกับ `issue.add_label` | ★ | เพิ่มป้ายทันทีที่ความสำคัญเปลี่ยน (ชิปโผล่) — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV06-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV06-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## EV07 — เมื่อหมวดหมู่เป็น {category} · `issue.category_changed` + template `category_changed_to` (4 การกระทำ)

- **หมวด Step ①:** สร้าง · แก้ไข · ลบการ์ด · **Condition:** `category` (ใหม่ต้องตรงค่าที่เลือก)
- **★ แนะนำใน Step ②:** ไม่มี (`RULE_ACTION_RECOMMENDATIONS["issue.category_changed"] = []`)
- **จุดชนวน:** detail → เปลี่ยนหมวดหมู่ **เป็นค่าที่เลือก** · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะเห็นแค่ "มอบหมายการ์ด" (`set_category` ถูกซ่อนเพราะ echo; `move_status` ไม่มีใน template set); เวลาหาย

### แท็บ การ์ด & สถานะ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV07-C1 | มอบหมายการ์ด `issue.assign` | – | มอบหมายให้คนแรกที่ active ถือตำแหน่งที่เลือก + แจ้งผู้รับ + ผู้แจ้ง; skip ถ้าไม่มีคนถือตำแหน่ง | ยังไม่รัน | |

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV07-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายที่เลือกทันทีที่หมวดเปลี่ยน — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV07-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV07-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

---

## หมวด 3 · จับเวลา

## EV08 — เมื่อเริ่มจับเวลา · `work_session.started` + template `timer_started` (2 การกระทำ)

- **หมวด Step ①:** จับเวลา · **ไม่มี condition**
- **★ แนะนำใน Step ②:** `issue.add_label` (ตัวเดียว — `issue.set_time` ที่ระบบแนะนำเป็น unsupported ถูกซ่อน)
- **จุดชนวน:** ยิง API `POST /work-sessions/issue/{id}/start` · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะ / เวลา ไม่มี action เข้ากันได้ (`work_session.start` ถูกซ่อนเพราะ echo, `RULE_TEMPLATE_ACTIONS.timer_started` จำกัดเหลือ label+comment)

### แท็บ ป้าย & หมวด & ลำดับ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV08-L1 | เพิ่มป้ายกำกับ `issue.add_label` | ★ | เพิ่มป้ายทันทีที่เริ่มจับเวลา — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |

### แท็บ เนื้อหา (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV08-N1 | เพิ่มคอมเมนต์อัตโนมัติ `issue.comment` | – | โพสต์คอมเมนต์ตาม config + activity `comment.created` (automated); skip ถ้าไม่มีข้อความ; ไม่มี notification | ยังไม่รัน | |

## EV09 — เมื่อหยุดจับเวลา · `work_session.stopped` + template `timer_stopped` (2 การกระทำ)

- **หมวด Step ①:** จับเวลา · **ไม่มี condition**
- **★ แนะนำใน Step ②:** ไม่มี (`issue.set_time` ที่ระบบแนะนำเป็น unsupported ถูกซ่อน)
- **จุดชนวน:** มี session วิ่งอยู่ → `POST /work-sessions/issue/{id}/stop` · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะ / เวลา / เนื้อหา ไม่มี action (`work_session.stop` echo; template set จำกัดแค่ label)

### แท็บ ป้าย & หมวด & ลำดับ (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV09-L1 | เพิ่มป้ายกำกับ `issue.add_label` | – | เพิ่มป้ายทันทีที่หยุดจับเวลา — skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity | ยังไม่รัน | |
| EV09-L2 | ลบป้ายกำกับ `issue.remove_label` | – | เอาป้ายที่เลือกออก — skip ถ้าไม่มีป้ายนั้น; ไม่มี notify/activity | ยังไม่รัน | |

---

## หมวด 4 · ชั่วโมง MA (ใหม่)

## EV10 — ชั่วโมง MA หมดแล้ว · `ma.depleted` + template `ma_depleted_any` (1 การกระทำ)

- **หมวด Step ①:** ชั่วโมง MA · **ไม่มี condition** (trigger ตัวเองคือเงื่อนไข — ยิงจาก `MaUsageService.checkAndNotify()` หลังกระดิ่ง/อีเมล ครั้งเดียวต่อรอบ)
- **★ แนะนำใน Step ②:** `issue.add_label` (ตัวเดียว)
- **จุดชนวน:** ตั้งค่า MA ของ pair ให้ต่ำ → กรอกเวลา MA ผ่าน `PUT /issues/:id/time` ให้เกิน → ระบบ stamp `ma_notified_at` แล้ว ยิง trigger · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** การ์ด & สถานะ / เวลา / เนื้อหา ไม่มี action เข้ากันได้ → wizard เห็นแค่แท็บ "ป้าย & หมวด & ลำดับ"

### แท็บ ป้าย & หมวด & ลำดับ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV10-L1 | เพิ่มป้ายกำกับ `issue.add_label` | ★ | **ป้ายที่เลือกถูกใส่ให้การ์ดที่ทำให้ MA หมด** — แอดมินตั้งชื่อ/สีป้ายใน master-data แล้วกฎไม่ต้องระบุชื่อป้ายเลย; skip ถ้ามีอยู่แล้ว (`label already present`); ไม่มี notify/activity (กระดิ่ง/อีเมล `ma_depleted` เกิดจาก `MaUsageService` ไม่ใช่ action นี้) | ยังไม่รัน | ตรวจป้ายบนบอร์ดตามจำนวนป้ายที่โชว์ได้ (สูงสุด 4 + "+N") |

## EV11 — MA หมดอายุ · `ma.expired` + template `ma_expired_any` (1 การกระทำ)

- **หมวด Step ①:** ชั่วโมง MA · **ไม่มี condition** (แยกจาก `ma.depleted`: ซื้อชั่วโมงไม่เลื่อนวันหมดอายุ มีแค่การต่ออายุที่เลื่อน)
- **★ แนะนำใน Step ②:** `issue.add_label` (ตัวเดียว)
- **จุดชนวน:** ตั้งวันหมดอายุของ pair ให้ถึงวันปัจจุบัน → cron 09:00 หรือ reconcile ตอนโหลด `/systems` ยิง trigger ครั้งเดียว · **ขั้นตอนร่วม:** ตาม §0.2
- **แท็บที่หายไป:** เหมือน EV10

### แท็บ ป้าย & หมวด & ลำดับ (1)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV11-L1 | เพิ่มป้ายกำกับ `issue.add_label` | ★ | **ป้ายที่เลือกถูกใส่ให้การ์ดของ pair ที่สัญญาหมดอายุ** — ป้ายค้างจนกว่าจะต่ออายุเลื่อนวัน (ไม่หายเมื่อซื้อชั่วโมง); skip ถ้ามีอยู่แล้ว; ไม่มี notify/activity ของ action เอง | ยังไม่รัน | อย่าสับสนกับป้าย `ma_depleted` — คนละ trigger คนละความหมาย |

---

## หมวด 5 · บอร์ด

## EV12 — การ์ดในสถานะ {status} ที่ค้างอยู่เกิน {days} วัน · `board.policy` + template `stale_in_status` (2 การกระทำ)

- **หมวด Step ①:** บอร์ด · **Condition:** `status` + `days` (**days บังคับกรอก**)
- **★ แนะนำใน Step ②:** `issue.notify_stale`, `issue.hide_from_board` (ทั้งคู่ — นี่คือแท็บ "การแสดงผล" ในภาพที่ 2)
- **จุดชนวน:** ⚠ **ไม่ใช่ event** — engine คืน skip เสมอ · **วิธีทดสอบ:** ตั้ง **days = 0** → ย้ายการ์ดเข้าสถานะนั้นก่อน (ให้ `statusChangedAt` มีค่า — NULL = ไม่ถือว่าค้าง) → เปิด `/boards` หรือโฟลเดอร์ดูผล → pause กฎเพื่อดูว่าการ์ดกลับมา
- **แท็บที่เห็น:** เหลือแท็บ **การแสดงผล** แท็บเดียว (4 แท็บแรกไม่มี action ให้เห็นเลย — `action-picker` ซ่อนแท็บว่าง)

### แท็บ การแสดงผล (2)

| ID | Action | ★ | ผลที่คาดหวัง (จากโค้ดจริง) | ผลจริง | หมายเหตุ / ควรลบ? |
| --- | --- | --- | --- | --- | --- |
| EV12-D1 | แจ้งเตือน + ตีกรอบการ์ดค้าง `issue.notify_stale` | ★ | engine คืน skip (`checked by the daily sweep`) — ผลจริง = การ์ดในสถานะนี้ที่ค้างเกิน N วัน (เทียบ `statusChangedAt`) → **กรอบแดง** บนบอร์ด/โฟลเดอร์ + **แจ้งผู้รับผิดชอบ + แอดมินทุกวัน 09:00** (ครั้งเดียวต่อการค้าง 1 รอบ — `staleNotifiedAt`); ไม่มีอะไรถูกซ่อน/ลบ; `statusChangedAt` = NULL → ไม่ถือว่าค้าง; **ไม่มีในหน้าตาราง**; pause กฎ = กรอบแดงหายทันที | ยังไม่รัน | |
| EV12-D2 | ซ่อนออกจากบอร์ด `issue.hide_from_board` | ★ | engine คืน skip (`checked at query time`) — ผลจริง = คอลัมน์บอร์ดส่ง `?hideStaleDone=1` → การ์ดค้าง **หายจากบอร์ด** (ตัวเลขหัวคอลัมน์ + ค้นหาลดด้วย), โฟลเดอร์กรอง client-side, **หน้าตารางยังเห็นครบทุกใบ**; fail-open (ไม่มีกฎ active / `statusChangedAt` NULL → ไม่ซ่อน); pause กฎ → การ์ดกลับมาทันที; ไม่มีการลบข้อมูล | ยังไม่รัน | |

---

## ภาคผนวก A — การกระทำที่ **ไม่ปรากฏ** ใน matrix นี้ (และเหตุผล)

| Action | เหตุผลที่ไม่มีแถวเทสต์ |
| --- | --- |
| `issue.unlock` | `status: "unsupported"` → wizard ซ่อนหมด (คำสั่งพี่: ล็อกสถานะคือผนึก, ปลดได้ด้วย pause กฎเท่านั้น); engine ยังมี case ไว้สำหรับกฎเก่า/flag รายใบ |
| `issue.set_time` | `status: "unsupported"` → wizard ซ่อนหมด (`RULE_ACTION_RECOMMENDATIONS` ยังแนะนำอยู่แต่ `getRecommendedActions()` กรองทิ้ง) |
| `issue.move_status` ใน EV01/EV02/EV03 | echo — trigger เพิ่งลากการ์ดไปสถานะแล้ว (`INVALID_ACTION_COMBOS`) |
| `issue.assign` ใน EV04 | echo — trigger เพิ่งมอบหมาย (`INVALID_ACTION_COMBOS`) |
| `issue.set_priority` ใน EV06 | echo — trigger เพิ่งเปลี่ยนความสำคัญ |
| `issue.set_category` ใน EV07 | echo — trigger เพิ่งเปลี่ยนหมวดหมู่ |
| `work_session.start` ใน EV08 / `work_session.stop` ใน EV09 | echo — trigger เพิ่งเริ่ม/หยุด timer |
| `issue.unassign` / `work_session.stop` / `work_session.reset` ใน EV05 | การ์ดใหม่ยังไม่มีผู้รับ/เวลาให้ถอด-หยุด-รีเซ็ต |
| `issue.customer_delete_status` นอก EV01/EV02 | `DELETE_GUARD_ACTIONS` อนุญาตเฉพาะ `issue.moved` |
| `issue.move_step_only` นอก EV03 | `MOVE_GUARD_ACTIONS` อนุญาตเฉพาะ `issue.moved` (แต่ template `moved_to`/`moved_from` ไม่มีใน set → เหลือแค่ `moved_any`) |
| `issue.require_task_type` นอก EV01/EV02/EV03 | เดิม — เฉพาะ `issue.moved` |
| `issue.notify_stale` / `issue.hide_from_board` นอก EV12 | `BOARD_POLICY_ACTIONS` เฉพาะ `board.policy` |
| `issue.lock` ใน EV02 | เงื่อนไขเป็น `from_status` ไม่ใช่ `to_status` → ไม่ใช่ status lock และ `RULE_TEMPLATE_ACTIONS.moved_from` ไม่มี `issue.lock` |
| trigger `issue.title_changed`, `issue.description_changed`, `issue.deleted`, `issue.restored`, `comment.created`, `attachment.created` | ถูกถอดออกจาก `RULE_TRIGGERS` แล้ว (notification/activity ยังเกิดจากโค้ดปกติ แต่ไม่มี automation hook) |
| template `timer_over` (`work_session.stopped` + duration > N) | ไม่มีใน registry — เหลือแค่ `timer_stopped` (ไม่มี slot) |

## ภาคผนวก B — สรุปจำนวนแถว (ตรงกับ `getPickerActions()`)

| EV | trigger / template | จำนวน action | แท็บที่โชว์จริง |
| --- | --- | --- | --- |
| EV01 | `issue.moved` / `moved_to` | 12 | card 5 · labels 2 · time 4 · content 1 |
| EV02 | `issue.moved` / `moved_from` | 11 | card 4 · labels 2 · time 4 · content 1 |
| EV03 | `issue.moved` / `moved_any` | 5 | card 2 · labels 2 · content 1 |
| EV04 | `issue.assigned` / `assigned_to` | 3 | labels 2 · content 1 |
| EV05 | `issue.created` / `created_any` | 3 | card 1 · labels 1 · content 1 |
| EV06 | `issue.priority_changed` / `priority_changed_to` | 5 | card 2 · labels 2 · content 1 |
| EV07 | `issue.category_changed` / `category_changed_to` | 4 | card 1 · labels 2 · content 1 |
| EV08 | `work_session.started` / `timer_started` | 2 | labels 1 · content 1 |
| EV09 | `work_session.stopped` / `timer_stopped` | 2 | labels 2 |
| EV10 | `ma.depleted` / `ma_depleted_any` | 1 | labels 1 |
| EV11 | `ma.expired` / `ma_expired_any` | 1 | labels 1 |
| EV12 | `board.policy` / `stale_in_status` | 2 | display 2 |

> หมายเหตุ: จำนวนในคอลัมน์ "จำนวน action" = ผลรวมของแต่ละแท็บ (ตรงกับ `getPickerActions()` ที่รันจริงจาก `packages/shared/src/rules.ts`) — **ถ้าพบความคลาดเคลื่อนให้ถือตารางแถวเป็นแหล่งความจริง** แล้วแก้จำนวนในตารางสรุปนี้ด้วย

---

## MA-BOARD — MA / วันหมดอายุ / ประเภทงานบนบอร์ด

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| board / expiry | Expiry badge | MA_BOARD_TC001 | เหลือวันหมดอายุ 5 วัน | 1. เตรียมข้อมูลระบบให้เหลือวันหมดอายุ 5 วัน<br>2. เปิด `/boards`<br>3. ค้นหาการ์ดของคู่แอป/บริษัท<br>4. ตรวจ badge สี ข้อความ และ tooltip | มี Issue ของคู่แอป/บริษัท | แสดงสถานะใกล้หมดอายุและจำนวนวันตามระบบปัจจุบัน | No Run |  |  |
| board / expiry | Expiry badge | MA_BOARD_TC002 | เหลือวันหมดอายุ 1 วัน | 1. เตรียมข้อมูลให้เหลือวันหมดอายุ 1 วัน<br>2. เปิด Board<br>3. ตรวจการ์ดและข้อความวันหมดอายุ | มี Issue ที่ผูกกับข้อมูลระบบ | แสดงสถานะวิกฤต/ใกล้หมดอายุตาม UI ปัจจุบัน | No Run |  |  |
| board / expiry | Expiry badge | MA_BOARD_TC003 | วันหมดอายุเป็นวันนี้ | 1. เตรียมข้อมูลให้วันหมดอายุเป็นวันที่ทดสอบ<br>2. Refresh Board<br>3. ตรวจข้อความและสีของการ์ด<br>4. ทดลองเปิดรายละเอียด | มี Issue ของคู่แอป/บริษัท | แสดงสถานะหมดอายุของวันปัจจุบันตามระบบ | No Run |  |  |
| board / expiry | Expiry badge | MA_BOARD_TC004 | วันหมดอายุผ่านมาแล้ว 1 วัน | 1. เตรียมข้อมูลให้วันหมดอายุผ่านมาแล้ว 1 วัน<br>2. เปิด Board<br>3. ตรวจ badge/label และรายละเอียด Issue | มี Issue ที่ยังไม่ถูกลบ | แสดงสถานะหมดอายุและจำนวนวันที่ผ่านมาตามระบบ | No Run |  |  |
| board / task type | Move guard | MA_BOARD_TC005 | MA หมด เลือก Bug แล้วลาก | 1. เตรียม MA เป็น 0<br>2. เปิดรายละเอียด Issue<br>3. เลือกประเภท Bug<br>4. บันทึก<br>5. ลากการ์ดไป Status อื่น<br>6. ตรวจผลการย้าย | มีกฎหรือเงื่อนไข Move ที่ใช้งานอยู่ | ตรวจว่าการ์ด Bug แสดงผลและถูก/ไม่ถูกกันการลากตาม guard ปัจจุบัน | No Run |  |  |
| board / task type | Move guard | MA_BOARD_TC006 | MA หมด เลือก MA แล้วลาก | 1. เตรียม MA เป็น 0<br>2. เปิดรายละเอียด Issue<br>3. เลือกประเภท MA<br>4. บันทึก<br>5. ลากการ์ดไป Status อื่น | MA หมดและมี Issue | ระบบแสดงข้อความ/ปฏิเสธการลากตาม MA/task-type guard ปัจจุบัน | No Run |  |  |
| board / task type | Move guard | MA_BOARD_TC007 | ชั่วโมง MA หมด เลือก Bug แล้วลาก | 1. เตรียมชั่วโมง MA ถูกใช้จนหมด<br>2. เลือกประเภท Bug<br>3. บันทึก<br>4. ลากการ์ดไปแต่ละ Status ที่เกี่ยวข้อง<br>5. บันทึก response และข้อความ | มี Issue และกฎที่เกี่ยวข้อง | ผลการลากของ Bug ตรงกับกฎปัจจุบัน | No Run |  |  |
| board / task type | Move guard | MA_BOARD_TC008 | ชั่วโมง MA หมด เลือก MA แล้วลาก | 1. เตรียมชั่วโมง MA เป็น 0<br>2. เลือกประเภท MA<br>3. บันทึก<br>4. ทดลองลากไป Status อื่น | มี Issue ที่ผูกกับคู่แอป/บริษัท | ระบบแสดงผลตาม guard ของ MA ที่หมด | No Run |  |  |
| board / task type | Move guard | MA_BOARD_TC009 | ไม่เลือกประเภทงานแล้วลาก | 1. เปิดรายละเอียด Issue ที่ยังไม่ระบุประเภท<br>2. ปิดรายละเอียด<br>3. ลากการ์ดไปแต่ละ Status<br>4. ตรวจข้อความและ HTTP response | มีกฎ `issue.require_task_type` ชี้ Status ต้นทาง | การ์ดถูกกันเมื่อออกจาก Status ที่บังคับ และข้อความบอกให้เลือกประเภทงาน | No Run |  |  |
| board / task type | Clear and retry | MA_BOARD_TC010 | เลือกประเภทงานครั้งแรกแล้วล้าง | 1. เปิดรายละเอียด Issue<br>2. เลือกประเภทงานครั้งแรก<br>3. บันทึก<br>4. เปิดรายละเอียดอีกครั้ง<br>5. กดล้างประเภทงาน<br>6. บันทึกและลองลาก | มีกฎบังคับประเภทงาน | ค่าเป็น “ยังไม่ระบุ” และ Move Guard กลับมาทำงานตามสถานะปัจจุบัน | No Run |  |  |
| board / task type | Clear and retry | MA_BOARD_TC011 | เลือกและล้างประเภทงาน 3–4 รอบ | 1. เลือกประเภทงานและบันทึก<br>2. ล้างและบันทึก<br>3. ทำซ้ำรวม 3–4 รอบ<br>4. Refresh Board<br>5. ตรวจรายละเอียดและลองลาก | มี Issue เดิมและกฎประเภทงาน | ค่าไม่ค้างผิดจากรอบก่อน ไม่มีข้อมูลซ้ำ และ guard ใช้ค่ารอบล่าสุด | No Run |  |  |

## AUTO-DUP — กฎซ้ำและการเปิด/ปิดกฎ

| Module | Test Scenario Name | Test Case ID | Test Case Name | Test Step | Prerequisite | Expected result | Test status | Severity | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| automation / duplicate | Different status | AUTO_DUP_TC001 | Trigger เดิมแต่คนละ Status | 1. เปิดแท็บ Automation<br>2. กดสร้างกฎ<br>3. เลือก Trigger ที่ต้องการ<br>4. เลือก Status A<br>5. เลือก Action<br>6. บันทึกกฎ<br>7. สร้างกฎใหม่ด้วย Trigger เดิม<br>8. เลือก Status B<br>9. เลือก Action และบันทึก | มี Status A และ B และมีสิทธิ์ `automation.update` | ระบบตรวจว่าคนละ Status เป็นเงื่อนไขคนละชุด และแสดงผลการสร้างตาม validation ปัจจุบัน | No Run |  |  |
| automation / duplicate | Same condition | AUTO_DUP_TC002 | Trigger และ Status เดิม | 1. สร้างกฎด้วย Trigger และ Status ที่กำหนด<br>2. เลือก Action<br>3. บันทึกกฎแรก<br>4. สร้างกฎใหม่ด้วย Trigger และ Status เดิม<br>5. เลือก Action<br>6. กดบันทึก<br>7. ตรวจข้อความและรายการกฎ | มีกฎแรกอยู่แล้วและมีสิทธิ์แก้ไขกฎ | ระบบยอมให้สร้างหรือแจ้ง Duplicate ตามกติกาปัจจุบัน และต้องไม่บันทึกข้อมูลซ้ำโดยไม่แสดงผลให้ผู้ใช้ทราบ | No Run |  |  |
| automation / duplicate | Same action | AUTO_DUP_TC003 | Trigger และ Action เดิม | 1. สร้างกฎด้วย Trigger ที่กำหนด<br>2. เลือก Action ที่กำหนด<br>3. บันทึกกฎ<br>4. สร้างกฎใหม่ด้วย Trigger และ Action เดิม<br>5. บันทึก<br>6. จุดชนวนเหตุการณ์<br>7. เปิด Run History และตรวจผล | มีข้อมูลสำหรับจุดชนวน Trigger | ระบบจัดการกฎซ้ำตาม validation/engine ปัจจุบัน และไม่ทำ Action ซ้ำผิดกติกา | No Run |  |  |
| automation / duplicate | Disabled rule | AUTO_DUP_TC004 | ปิดกฎเดิมแล้วสร้างกฎซ้ำ | 1. เปิดรายการกฎ<br>2. ปิดการใช้งานกฎเดิม<br>3. สร้างกฎใหม่ด้วย Trigger และ Action เดิม<br>4. บันทึกกฎใหม่<br>5. จุดชนวนเหตุการณ์<br>6. ตรวจผลบน Issue/Board และ Run History | กฎเดิมปิดอยู่และมีสิทธิ์ `automation.update` | กฎที่ปิดไม่ทำงาน ส่วนกฎใหม่ทำงานตามสถานะและเงื่อนไขของกฎใหม่ | No Run |  |  |

## ส่วนที่ 3 — Technical Reference: Triggers และ Actions

# Triggers & Actions — ระบบกฎอัตโนมัติ (Rule Engine)

> **สถานะ:** แผนฉบับสมบูรณิ (v4) — รอเริ่มลงมือ
> **อัปเดตล่าสุด:** 2026-10-22
> **รูปแบบ UI:** อ้างอิง Trello Automation (เลือกเงื่อนไขแบบประโยค)
> **ที่อยู่ของ UI:** ปุ่ม "⚡ กฎอัตโนมัติ" ข้างๆ "+ เพิ่มสถานะ" ในหน้า `/settings` → แท็บ "สถานะ"
> **Route ของหน้ากฎ:** `/settings/rules` · `/settings/rules/new` · `/settings/rules/[id]/edit` · `/settings/rules/runs`
> (หน้าเต็มแบบ Trello — ไม่มีแท็บ "กฎ" แยก, ไม่มี sidebar, ไม่เพิ่มรายการในเมนูซ้าย)

---

## สารบัญ

1. [ภาพรวม](#1-ภาพรวม)
2. [สถานะปัจจุบันในโค้ด (ตรวจสอบกับ DB จริงแล้ว)](#2-สถานะปัจจุบันในโค้ด-ตรวจสอบกับ-db-จริงแล้ว)
3. [แนวคิด: 2 ระบบล็อกที่ต้องแยกให้ชัด](#3-แนวคิด-2-ระบบล็อกที่ต้องแยกให้ชัด)
4. [โมเดลกฎ: Trigger → Condition → Action](#4-โมเดลกฎ-trigger--condition--action)
5. [โครงสร้างข้อมูล (3 ตาราง + 2 คอลัมน์)](#5-โครงสร้างข้อมูล-3-ตาราง--2-คอลัมน์)
6. [Registry: `packages/shared/src/rules.ts`](#6-registry-packagessharedsrcrules.ts)
7. [การทำงานของกฎ](#7-การทำงานของกฎ)
8. [API](#8-api)
9. [UI](#9-ui)
10. [สิทธิ์ (Permissions)](#10-สิทธิ์-permissions)
11. [Migration Runner](#11-migration-runner)
12. [แผนงาน 4 เฟส + 10 commits](#12-แผนงาน-4-เฟส--10-commits)
13. [ความเสี่ยง](#13-ความเสี่ยง)
14. [ขอบเขตที่ไม่ทำ](#14-ขอบเขตที่ไม่ทำ)
15. [การตัดสินใจที่ตกลงแล้ว](#15-การตัดสินใจที่ตกลงแล้ว)
16. [หมายเหตุเรื่อง working tree](#16-หมายเหตุเรื่อง-working-tree)

---

## 1. ภาพรวม

เป้าหมายคือให้แอดมินสร้าง **กฎ "เมื่อ X แล้ว Y"** ด้วยตัวเอง เพื่ออัตโนมัติ:

- 🔒 **ล็อก / ปลดล็อกการ์ด**
- 🚫 **ห้ามทำรายการ** (ตรวจก่อนทำ → ตอบ 403 พร้อมเหตุผล)
- 🔔 **แจ้งเตือน** (กล่องจดหมายใน navbar)

หลักการสำคัญ: **ครอบคลุมเกือบทุกอย่าง** — เพิ่มกฎหรือ action ใหม่ในอนาคตได้โดยไม่ต้องแก้ schema

```
┌──────────────────────────────────────────────────────────────────┐
│  UI (Trello-like, หน้าเต็ม)                                    │
│  /settings/rules            รายการกฎ (แถบ filter)               │
│  /settings/rules/new        wizard 3 ขั้นตอน (สร้างใหม่)         │
│  /settings/rules/[id]/edit  wizard 3 ขั้นตอน (แก้ไข)              │
│  /settings/rules/runs       ประวัติการทำงาน                      │
│  ─────────────────────────────────────────────────────────────   │
│  /settings → แท็บ "สถานะ"                                      │
│  [⚡ กฎอัตโนมัติ]  →  /settings/rules                          │
│  [✏️ แก้ไขสถานะ]  →  Dialog แก้ไข (มีสวิตช์ล็อกคอลัมน์)          │
└──────────────────────────┬───────────────────────────────────────┘
                           │ REST
┌──────────────────────────▼───────────────────────────────────────┐
│  RulesController   /rules · /rules/simulate · /rules/runs        │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ RulesService (cache: Map<triggerKey, Rule[]>)              │  │
│  │   ↓ pre-check (block)  ↓ post-execute (lock/unlock/notify) │  │
│  │ RulesExecutor → RuleRun (บันทึกทุกครั้งที่ยิง)           │  │
│  └────────────┬─────────────────────────────┬─────────────────┘  │
└───────────────┼─────────────────────────────┼────────────────────┘
                │                             │
      ┌─────────▼────────┐          ┌─────────▼─────────┐
      │  IssuesService    │          │ NotificationsService│
      │  move / create /  │          │ create / list /    │
      │  update / assign / │          │ markRead / unread  │
      │  remove / restore │          └─────────┬─────────┘
      └─────────┬────────┘                    │
                │                             ▼
      ┌─────────▼─────────────────────────  🔔 กระดิ่งใน navbar
      │  issues / issue_statuses / comments   (dropdown + badge
      │  attachments / work_sessions          จำนวนที่ยังไม่อ่าน)
      │  activity_logs / notifications
      └──────────────────────────────────────
```

---

## 2. สถานะปัจจุบันในโค้ด (ตรวจสอบกับ DB จริงแล้ว)

> ตรวจทั้งโค้ดใน `apps/api`, `apps/web` และ query ฐานข้อมูล `trackdb` จริง เมื่อ 2026-10-22

### 2.1 สิ่งที่ "มีอยู่แต่ใช้ไม่ได้"

| # | ปัญหา | หลักฐาน / จุดที่พบ |
|---|-------|--------------------|
| 1 | **ไม่มี API ล็อก/ปลดล็อก** | `apps/api/src/modules/issues/issues.controller.ts` ไม่มี route `lock`/`unlock` แต่ `apps/web/src/lib/board-api.ts` เรียกอยู่ → **404** |
| 2 | **`toResponse()` ไม่คืน `isLocked`** | `issues.service.ts:500` — ไม่มี field `isLocked` ใน response → ฝั่ง FE เห็น `undefined` เสมอ → UI ล็อกไม่เคยทำงาน |
| 3 | **`move()` ไม่เช็คสถานะล็อก** | `issues.service.ts:280` — ลากการ์ดที่ถูกล็อกได้ตามปกติ |
| 4 | **`Issue` entity มีแค่ `isLocked`** | `issues/entities/issue.entity.ts:101` — ไม่มี `lockedAt` / `lockedBy` / `lockReason` / `lockSource` |
| 5 | **`issue_statuses.is_locked` มีใน DB แต่ไม่ถูก map** | `issue-status.entity.ts` ไม่มี field `isLocked` → ใช้ไม่ได้, ไม่มี endpoint, ไม่มี UI — และสถานะ `done` (id=4) **ถูกล็อกค้างอยู่แล้ว มี 3 การ์ดในนั้น** |
| 6 | **`issue.unlock` (id 296) และ `board.column.unlock` (id 295) ไม่ถูก grant ให้ใครเลย** | มีในตาราง `permissions` แต่ `role_permissions` ว่างสำหรับ 2 code นี้ + ไม่มีใน `packages/shared/src/permissions.ts` |
| 7 | **FE gate ปลดล็อกผิด** | ใช้ `can("issue.all.update")` แทน `issue.unlock` |
| 8 | **Timer ไม่เคยถูกเรียก** | `useTimer`, `<TimerDisplay>`, `<TimerHistory>`, `startTimer`, `stopTimer` มีอยู่แต่ไม่มีที่ไหน import → ตาราง `work_sessions` มี 0 แถว |
| 9 | **`status.timer_enabled` / `time_entry_enabled` ไม่มีโค้ดอ่าน** | ไม่มีที่ไหนอ้างถึงค่าทั้งสอง |
| 10 | **`notifications` มีแค่ entity** | `modules/notifications/entities/notification.entity.ts` มีอย่างเดียว — ไม่มี service/controller, ไม่มี inbox UI → ตาราง 0 แถว |
| 11 | **Migration runner ใช้ไม่ได้** | `apps/api/run-migration.ts` hardcode แค่ 2 ไฟล์; `package.json` ชี้ `dist/data-source.js` ที่ไม่มีอยู่จริง; `apps/api/src/data-source.ts` ไม่มีไฟล์ |
| 12 | **DB ไม่ตรงกับ migration files** | ✅ **ส่วน `board_columns` แก้แล้ว** — ตาราง `board_columns` (5 แถว) กับ `issues.column_id` **ถูกลบโดย migration TS `1826000000000-DropBoardColumnsAndIssueColumnId`** แล้ว (SQL `0025` ที่ควรจะ merge ข้อมูลไม่เคยถูก apply และถูกทำเครื่องหมาย SUPERSEDED ไว้); ยังเหลือค้าง: `0018-remove-is-locked.sql`, `0026-add-programmer-user-view.sql` ไม่เคยถูก apply; ตาราง `migrations` มี **39** แถว TypeORM migration (เดิมบันทึกว่า 4 — ข้อมูลเก่า) |
| 13 | **ไฟล์ `.sql` ไม่ idempotent** | `0001-add-position-fk.sql` fail ทันทีบน DB ปัจจุบัน → ต้อง baseline ไม่ใช่ replay |

### 2.2 สิทธิ์ใน DB ปัจจุบัน

| Role | จำนวน grant |
|------|------------|
| `admin` | 67 |
| `programmer` | 35 |
| `customer` | 20 |

- `permission.update` → **admin เท่านั้น** (หน้า `/settings` จึงเป็น admin-only โดยธรรมชาติ)
- `issue.lock` → admin + programmer
- `issue.unlock` → **ไม่มีใคร**
- `board.column.unlock` → **ไม่มีใคร**

### 2.3 โครงสร้าง `role_permissions`

```
id        uuid  DEFAULT gen_random_uuid()
permission varchar
role_id   int
UNIQUE (role_id, permission)
```
→ `INSERT ... ON CONFLICT (role_id, permission) DO NOTHING` ใช้ได้

### 2.4 ตาราง `notifications` (มีอยู่แล้ว)

```
id, user_id, issue_id, app_id, company_id, actor_id, context, link, title, type, priority, is_read, read_at, created_at
```
ทุก trigger เป็น issue-scoped อยู่แล้ว → `issue_id` ใส่ได้เสมอ (แถวระบบเช่น `rule_created` ไม่ผูกงาน → `NULL`)
— ไม่เก็บ `actor_name` (join จาก `users` ตอนอ่าน) และไม่มี `message` / `is_archived`
— `type` คือ action ที่โค้ดเขียนตอนเกิดเหตุ (API ส่งกลับเป็น `action`)
— **อ่าน = UPDATE** (`is_read` / `read_at`, migration `1840`) แถวยังอยู่ใน DB → ดึงประวัติได้ผ่าน `GET /notifications/read`

### 2.5 ตาราง `activity_logs` (reuse ได้)

```
id, actor_id, action, board_id, entity_id, detail, created_at
```
→ ใช้เขียน log `rule.fired` / `rule.error` ได้
(`actor_name` / `actor_role` ถูกตัดออก — ชื่อ/บทบาท join จาก `users`+`roles` ตอนอ่าน)

---

## 3. แนวคิด: 2 ระบบล็อกที่ต้องแยกให้ชัด

### ระบบที่ 1: Column Lock (ล็อกคอลัมน์ / สถานะ)

- **ล็อกระดับ:** คอลัมน์ (สถานะ)
- **พฤติกรรม:** การ์ด **เข้าได้ ห้ามออก**
- **ใครล็อก:** admin / programmer (toggle ในหน้าสถานะ)
- **ใครปลด:** admin / programmer
- **สร้างกฎเองได้:** ไม่ได้ (เป็น toggle ในหน้าเท่านั้น)
- **เก็บที่:** คอลัมน์ `issue_statuses.is_locked` (มีอยู่แล้วใน DB แต่ยังไม่ได้ map)

### ระบบที่ 2: Card Lock Rule (ล็อกการ์ดผ่านกฎ)

- **ล็อกระดับ:** รายการ์ด
- **พฤติกรรม:** การ์ดถูกล็อก → **ลากย้ายไม่ได้เลย**
- **ใครล็อก:** ระบบอัตโนมัติตามกฎ (เช่น ลากไป Doing → ล็อก)
- **ใครปลด:** admin + programmer
- **สร้างกฎเองได้:** ได้ (เลือกเงื่อนไข + การกระทำเอง)
- **เก็บที่:** `issues.is_locked` + `locked_at` / `locked_by` / `lock_reason` / `lock_source`

### ตารางเปรียบเทียบ

| | Column Lock | Card Lock Rule |
|---|---|---|
| ล็อกที่ | คอลัมน์ | การ์ด |
| พฤติกรรม | เข้าได้ ห้ามออก | ลากไม่ได้เลย |
| ใครล็อก | admin / programmer | ระบบ (ตามกฎ) |
| ใครปลด | admin / programmer | admin + programmer |
| สร้างกฎเอง | ไม่ได้ | ได้ |

---

## 4. โมเดลกฎ: Trigger → Condition → Action

```
เมื่อ [Trigger]  +  [เงื่อนไข]  →  แล้ว [Action]
```

- **Trigger** = เหตุการณ์ที่เกิดขึ้นในระบบ (`issue.moved`, `comment.created`, …)
- **Condition** = เงื่อนไขที่ต้องผ่าน (field / operator / value) — เงื่อนไขหลายข้อ = **AND**
- **Action** = สิ่งที่ระบบทำอัตโนมัติ (`issue.lock`, `notify`, `block`, …)

### 4.1 เคส Trigger ที่รองรับ (13 ตัว — เปิดใช้ 5 ตัวใน MVP)

**✅ = เปิดใช้ใน MVP (Phase 3)  ·  ⏳ = เตรียมไว้ใน registry เปิดเฟส 2**

| หมวด | Trigger | คีย์ | MVP |
|------|---------|------|:---:|
| ย้าย & มอบหมายการ์ด | การ์ดถูกลาก | `issue.moved` | ✅ |
| ย้าย & มอบหมายการ์ด | การ์ดถูกมอบหมาย | `issue.assigned` | ✅ |
| สร้าง · แก้ไข · ลบการ์ด | สร้างการ์ดใหม่ | `issue.created` | ✅ |
| สร้าง · แก้ไข · ลบการ์ด | เปลี่ยนชื่อการ์ด | `issue.title_changed` | ⏳ |
| สร้าง · แก้ไข · ลบการ์ด | เปลี่ยนรายละเอียด | `issue.description_changed` | ⏳ |
| สร้าง · แก้ไข · ลบการ์ด | เปลี่ยนความสำคัญ | `issue.priority_changed` | ⏳ |
| สร้าง · แก้ไข · ลบการ์ด | เปลี่ยนหมวดหมู่ | `issue.category_changed` | ⏳ |
| สร้าง · แก้ไข · ลบการ์ด | ลบการ์ด | `issue.deleted` | ⏳ |
| สร้าง · แก้ไข · ลบการ์ด | กู้คืนการ์ด | `issue.restored` | ⏳ |
| คอมเมนต์ & ไฟล์แนบ | มีคอมเมนต์ใหม่ | `comment.created` | ✅ |
| คอมเมนต์ & ไฟล์แนบ | มีไฟล์แนบ | `attachment.created` | ✅ |
| จับเวลา | เริ่มจับเวลา | `work_session.started` | ⏳ |
| จับเวลา | หยุดจับเวลา | `work_session.stopped` | ⏳ |

> ❌ **ตัด `issue.updated` ออก** — "แก้ไขการ์ด" = แตะ field ไหนก็เข้าเงื่อนไข
> → เขียนกฎกับมันไม่ได้ว่าจะทำอะไร (ล็อกการ์ดทุกใบที่แก้ชื่อ? เหมือนกัน)
> → แตกออกเป็น 4 trigger เฉพาะทางแทน

#### ทำไม 5 ตัวแรกถึงครอบคลุม 90%

จาก workflow จริงของระบบ: ลูกค้าแจ้งปัญหา → มอบหมายโปรแกรมเมอร์ → ทำงาน → ส่งกลับ → ปิด

| Trigger | ใช้ทำอะไรได้จริง |
|---------|----------------|
| `issue.created` | ลูกค้าแจ้งปัญหาใหม่ → แจ้งเตือนทีม + ล็อกสถานะเริ่มต้น |
| `issue.assigned` | มอบหมายงาน → แจ้งเตือนโปรแกรมเมอร์ |
| `issue.moved` | ลากเข้า Doing → เริ่มจับเวลา · ลากเข้า Done → ล็อกการ์ด |
| `comment.created` | ลูกค้าถามเพิ่ม → แจ้งเตือนผู้รับผิดชอบ |
| `attachment.created` | ส่งรูปหลักฐาน → แจ้งเตือน |

### 4.2 เคส Action ที่รองรับ (4 ตัวใช้จริง + 8 ตัวสำรอง)

| Action | คีย์ | พารามิเตอร์ |
|--------|------|------------|
| ล็อกการ์ด | `issue.lock` | เหตุผล (ไม่บังคับ) |
| ปลดล็อกการ์ด | `issue.unlock` | — |
| ห้ามทำรายการนี้ | `block` | เหตุผล (บังคับ) |
| แจ้งเตือน | `notify` | ผู้รับ, ข้อความ |

**Action สำรอง (ต่อยอดได้โดยไม่แก้ schema):**
`issue.add_label`, `issue.remove_label`, `issue.move_status`, `issue.assign`, `issue.comment`, `issue.set_priority`, `issue.set_due_date`, `work_session.start`

### 4.3 ปัญหาเฉพาะที่ต้องจัดการ

| ปัญหา | วิธีจัดการ |
|--------|----------|
| กฎซ้ำกัน / ขัดแย้ง | กฎมี `priority` (int) → เรียงจากน้อยไปมาก, เท่ากันใช้ `created_at`; กฎ `block` ตรวจก่อนกฎอื่นเสมอ |
| กฎ "ห้ามเคลื่อนย้าย" | เก็บ `block_reason` → ตอบ **403 + เหตุผล** → ฝั่ง FE แสดง toast error; บันทึก activity log ว่ามีคนพยายามทำแต่ถูกบล็อก |
| กฎซ้อนกัน (Chain) | **ไม่ให้ซ้อน** — action ที่กฎทำจะไม่ยิง trigger ของกฎอื่น (กัน infinite loop) |
| กฎ error | **Error isolation** — action หนึ่งพัง ไม่กระทบอื่น และไม่ rollback รายการหลัก |
| Performance | แมป `trigger → rules` ใน memory (`Map`) + refresh ทุกครั้งที่มี CRUD |
| กฎถูกปิด/ลบ | มี `is_active` → ปิดชั่วคราวแล้วเปิดใหม่ได้ |

---

## 5. โครงสร้างข้อมูล (3 ตาราง + 2 คอลัมน์)

### 5.1 ตาราง `rules`

```sql
CREATE TABLE rules (
  id              SERIAL PRIMARY KEY,
  name            VARCHAR(150) NOT NULL,
  description     TEXT,
  trigger_key     VARCHAR(64) NOT NULL,       -- "issue.moved"  (ไม่ใช้คำว่า trigger เพราะเป็นคำสงวน)
  template_key    VARCHAR(64),                -- ★ จำ template ที่ใช้ → แสดงกลับเป็นประโยคตอนแก้ไข
  category        VARCHAR(64),                -- ★ หมวด → ใช้กับ dropdown filter
  action_key      VARCHAR(64) NOT NULL,       -- "issue.lock"
  action_config   JSONB NOT NULL DEFAULT '{}',-- ★ JSONB → action ใหม่ไม่ต้อง ALTER TABLE
  condition_group VARCHAR(4) DEFAULT 'AND',
  priority        INT DEFAULT 5,
  is_active       BOOLEAN DEFAULT false,
  stop_on_error   BOOLEAN DEFAULT false,
  created_by      INT,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);
```

### 5.2 ตาราง `rule_conditions`

```sql
CREATE TABLE rule_conditions (
  id              SERIAL PRIMARY KEY,
  rule_id         INT NOT NULL REFERENCES rules(id) ON DELETE CASCADE,
  field           VARCHAR(64) NOT NULL,   -- "to_status"
  operator        VARCHAR(16) NOT NULL,   -- "="
  value           TEXT,                   -- "3"
  value_type      VARCHAR(16) DEFAULT 'text',
  condition_group VARCHAR(4) DEFAULT 'AND',
  position        INT DEFAULT 0
);
```

### 5.3 ตาราง `rule_runs` (ประวัติการทำงาน)

```sql
CREATE TABLE rule_runs (
  id            SERIAL PRIMARY KEY,
  rule_id       INT REFERENCES rules(id) ON DELETE SET NULL,
  rule_name     VARCHAR(150),
  trigger_key   VARCHAR(64),
  trigger_event JSONB,                          -- ★ snapshot ของ event ตอนที่ยิง
  issue_id      INT,
  status        VARCHAR(16) NOT NULL,     -- success | error | blocked
  action_result JSONB,
  error_message TEXT,
  duration_ms   INT,                      -- ★ เวลาที่ใช้ (วัด performance)
  actor_id      INT,
  actor_name    VARCHAR(150),
  created_at    TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_rule_runs_rule_created ON rule_runs (rule_id, created_at DESC);
CREATE INDEX idx_rule_runs_issue       ON rule_runs (issue_id);
CREATE INDEX idx_rule_runs_status      ON rule_runs (status, created_at DESC);
```

### 5.4 จุดสำคัญ

- **`action_config` เป็น JSONB** = เพิ่ม action ใหม่ได้โดยไม่ต้อง ALTER TABLE (หลัก "ครอบคลุมเกือบทุกอย่าง")
- **โหมดประโยค** กับ **โหมด Advanced** ใช้ตาราง `rule_conditions` ชุดเดียวกันเป๊ะ
- `template_key` + `category` คือ 2 คอลัมน์เดียวที่เพิ่มจากแบบเดิม
- ⚠️ **`notifications.issue_id` ต้อง ALTER เป็น NULLABLE** — ตอนนี้เป็น `NOT NULL`
  → กฎที่แจ้งเตือนโดยไม่ผูกกับการ์ด (เช่น "แจ้งเตือนทีมทั้งหมด") จะใส่ไม่ได้

```sql
ALTER TABLE notifications ALTER COLUMN issue_id DROP NOT NULL;
```

---

## 6. Registry: `packages/shared/src/rules.ts`

ไฟล์ใหม่ใน `packages/shared` (ใช้ร่วมกันทั้ง API และ Web — ถูก import เป็น raw TS ไม่ต้อง build)

### 6.1 ชั้นที่ 1 — หมวด (แท็บ)

> ⚠️ **ชื่อแท็บต้องบอกว่า "ข้างในมีอะไร"** — ชื่อกว้าง ๆ แบบ "การเปลี่ยนแปลงการ์ด" ทำให้ผู้ใช้งง
> และ **ชื่อแท็บต้องไม่ทับซ้อนกับชื่อ trigger** (เช่น trigger `issue.moved` ชื่อ "การ์ดถูกลาก")

```ts
export const RULE_TRIGGER_CATEGORIES = [
  { key: "card_move",   label: { th: "ย้าย & มอบหมายการ์ด",     en: "Move & Assign" } },
  { key: "card_change", label: { th: "สร้าง · แก้ไข · ลบการ์ด",  en: "Create · Edit · Delete" } },
  { key: "content",     label: { th: "คอมเมนต์ & ไฟล์แนบ",        en: "Comments & Files" } },
  { key: "timing",      label: { th: "จับเวลา",                   en: "Time Tracking" } },
];
```

| หมวด | trigger ที่อยู่ในหมวด | เปิดใช้ MVP |
|------|---------------------|:---:|
| ย้าย & มอบหมายการ์ด | `issue.moved` · `issue.assigned` | ทั้งคู่ |
| สร้าง · แก้ไข · ลบการ์ด | `issue.created` · `issue.title_changed` · `issue.description_changed` · `issue.priority_changed` · `issue.category_changed` · `issue.deleted` · `issue.restored` | `issue.created` |
| คอมเมนต์ & ไฟล์แนบ | `comment.created` · `attachment.created` | ทั้งคู่ |
| จับเวลา | `work_session.started` · `work_session.stopped` | — |

### 6.2 ชั้นที่ 2 — Trigger (มี `fields` สำหรับโหมด Advanced + `templates` สำหรับโหมดประโยค)

> **สำคัญ:** `fields` ประกาศ **ต่อ trigger** (ไม่ใช่ตาราง global) → แต่ละเหตุการณ์มี field ที่ใช้ได้เฉพาะของมัน
> และ `contextKey` บอกว่า field นั้นจะดึงค่าจาก context ตรงไหน

#### MVP — เปิดใช้ 5 ตัว

```ts
export const RULE_TRIGGERS = [
  {
    key: "issue.moved",
    category: "card_move",
    label: { th: "การ์ดถูกลาก", en: "Card moved" },
    fields: [
      { key: "to_status",   type: "status",   contextKey: "toStatusId" },
      { key: "from_status", type: "status",   contextKey: "fromStatusId" },
      { key: "actor_role",  type: "role",     contextKey: "actorRole" },
    ],
    templates: [
      { key: "moved_to",   text: "เมื่อการ์ดถูกลากไปยัง {status}",
        slots: [{ name: "status", field: "to_status", type: "status" }] },
      { key: "moved_from", text: "เมื่อการ์ดถูกลากออกจาก {status}",
        slots: [{ name: "status", field: "from_status", type: "status" }] },
      { key: "moved_any",  text: "เมื่อการ์ดถูกลาก", slots: [] },
    ],
  },
  {
    key: "issue.assigned",
    category: "card_move",
    label: { th: "การ์ดถูกมอบหมาย", en: "Card assigned" },
    fields: [
      { key: "to_assignee",   type: "user", contextKey: "assigneeId" },
      { key: "from_assignee", type: "user", contextKey: "previousAssigneeId" },
      { key: "actor_role",    type: "role", contextKey: "actorRole" },
    ],
    templates: [
      { key: "assigned_to",   text: "เมื่อการ์ดถูกมอบหมายให้ {user}",
        slots: [{ name: "user", field: "to_assignee", type: "user" }] },
      { key: "assigned_from", text: "เมื่อการ์ดถูกถอดมอบหมายจาก {user}",
        slots: [{ name: "user", field: "from_assignee", type: "user" }] },
    ],
  },
  {
    key: "issue.created",
    category: "card_change",
    label: { th: "สร้างการ์ดใหม่", en: "Card created" },
    fields: [
      { key: "status",      type: "status",   contextKey: "toStatusId" },
      { key: "priority",    type: "priority", contextKey: "priorityId" },
      { key: "category",    type: "category", contextKey: "categoryId" },
      { key: "reporter",    type: "user",     contextKey: "reporterId" },
      { key: "actor_role",  type: "role",     contextKey: "actorRole" },
    ],
    templates: [
      { key: "created_in", text: "เมื่อมีการ์ดใหม่ถูกสร้างใน {status}",
        slots: [{ name: "status", field: "status", type: "status" }] },
      { key: "created_any", text: "เมื่อมีการ์ดใหม่ถูกสร้าง", slots: [] },
    ],
  },
  {
    key: "comment.created",
    category: "content",
    label: { th: "มีคอมเมนต์ใหม่", en: "Comment added" },
    fields: [
      { key: "comment_author", type: "user", contextKey: "actorId" },
      { key: "actor_role",     type: "role", contextKey: "actorRole" },
      { key: "status",         type: "status", contextKey: "toStatusId" },
    ],
    templates: [
      { key: "comment_new", text: "เมื่อมีคอมเมนต์ใหม่", slots: [] },
      { key: "comment_by",  text: "เมื่อมีคอมเมนต์ใหม่ โดย {user}",
        slots: [{ name: "user", field: "comment_author", type: "user" }] },
    ],
  },
  {
    key: "attachment.created",
    category: "content",
    label: { th: "มีไฟล์ถูกแนบ", en: "File attached" },
    fields: [
      { key: "attachment_author", type: "user", contextKey: "actorId" },
      { key: "actor_role",        type: "role", contextKey: "actorRole" },
    ],
    templates: [
      { key: "attachment_new", text: "เมื่อมีไฟล์ถูกแนบ", slots: [] },
      { key: "attachment_by",  text: "เมื่อมีไฟล์ถูกแนบ โดย {user}",
        slots: [{ name: "user", field: "attachment_author", type: "user" }] },
    ],
  },
];
```

#### เฟส 2 — เตรียมไว้ใน registry แต่ยังไม่เปิดใช้

```ts
// ── แตก issue.updated ออกเป็นเฉพาะทาง ──────────────────────────
{
  key: "issue.title_changed",
  category: "card_change",
  label: { th: "เปลี่ยนชื่อการ์ด", en: "Title changed" },
  fields: [
    { key: "title",     type: "text", contextKey: "newValue" },
    { key: "old_title", type: "text", contextKey: "oldValue" },
  ],
  templates: [
    { key: "title_changed",    text: "เมื่อเปลี่ยนชื่อการ์ด", slots: [] },
    { key: "title_changed_to", text: "เมื่อเปลี่ยนชื่อการ์ดเป็น {title}",
      slots: [{ name: "title", field: "title", type: "text" }] },
  ],
},
{
  key: "issue.description_changed",
  category: "card_change",
  label: { th: "เปลี่ยนรายละเอียด", en: "Description changed" },
  fields: [
    { key: "description",     type: "text", contextKey: "newValue" },
    { key: "old_description", type: "text", contextKey: "oldValue" },
  ],
  templates: [{ key: "description_changed", text: "เมื่อเปลี่ยนรายละเอียดการ์ด", slots: [] }],
},
{
  key: "issue.priority_changed",
  category: "card_change",
  label: { th: "เปลี่ยนความสำคัญ", en: "Priority changed" },
  fields: [
    { key: "priority",     type: "priority", contextKey: "newValue" },
    { key: "old_priority", type: "priority", contextKey: "oldValue" },
  ],
  templates: [
    { key: "priority_changed_to", text: "เมื่อเปลี่ยนความสำคัญเป็น {priority}",
      slots: [{ name: "priority", field: "priority", type: "priority" }] },
  ],
},
{
  key: "issue.category_changed",
  category: "card_change",
  label: { th: "เปลี่ยนหมวดหมู่", en: "Category changed" },
  fields: [
    { key: "category",     type: "category", contextKey: "newValue" },
    { key: "old_category", type: "category", contextKey: "oldValue" },
  ],
  templates: [{ key: "category_changed", text: "เมื่อเปลี่ยนหมวดหมู่ของการ์ด", slots: [] }],
},
{
  key: "issue.deleted",
  category: "card_change",
  label: { th: "ลบการ์ด", en: "Card deleted" },
  fields: [{ key: "status", type: "status", contextKey: "fromStatusId" }],
  templates: [{ key: "deleted_any", text: "เมื่อการ์ดถูกลบ", slots: [] }],
},
{
  key: "issue.restored",
  category: "card_change",
  label: { th: "กู้คืนการ์ด", en: "Card restored" },
  fields: [{ key: "status", type: "status", contextKey: "toStatusId" }],
  templates: [{ key: "restored_any", text: "เมื่อการ์ดถูกกู้คืน", slots: [] }],
},
{
  key: "work_session.started",
  category: "timing",
  label: { th: "เริ่มจับเวลา", en: "Timer started" },
  fields: [
    { key: "status",   type: "status", contextKey: "toStatusId" },
    { key: "assignee", type: "user",   contextKey: "actorId" },
  ],
  templates: [{ key: "timer_started", text: "เมื่อเริ่มจับเวลา", slots: [] }],
},
{
  key: "work_session.stopped",
  category: "timing",
  label: { th: "หยุดจับเวลา", en: "Timer stopped" },
  fields: [
    { key: "status",     type: "status", contextKey: "fromStatusId" },
    { key: "duration",   type: "number", contextKey: "durationMinutes" },
  ],
  templates: [
    { key: "timer_stopped", text: "เมื่อหยุดจับเวลา", slots: [] },
    { key: "timer_over",   text: "เมื่อหยุดจับเวลาแล้วใช้เวลาเกิน {minutes} นาที",
      slots: [{ name: "minutes", field: "duration", type: "number" }] },
  ],
},
```

> **หมายเหตุ:** ทุก trigger แตก `issue.updated` ออกแล้ว → ไม่มี trigger ไหนกว้างเกินจนเขียนกฎไม่ได้
> `issue.title_changed` / `description_changed` ใช้ `contextKey: "newValue"` / `"oldValue"`
> → service ส่งค่าเก่า/ใหม่มาใน context ได้เลย

### 6.3 ชั้นที่ 3 — Action

```ts
export const RULE_ACTIONS = [
  { key: "issue.lock",   label: { th: "ล็อกการ์ด",   en: "Lock card" },
    description: { th: "ล็อกการ์ดนี้เพื่อไม่ให้แก้ไขหรือลากย้าย",
                   en: "Lock the card so it cannot be edited or moved" },
    slots: [{ name: "reason", type: "text", optional: true }] },

  { key: "issue.unlock", label: { th: "ปลดล็อกการ์ด", en: "Unlock card" },
    description: { th: "ปลดล็อกการ์ดที่ถูกล็อกอยู่", en: "Unlock a locked card" },
    slots: [] },

  { key: "block",        label: { th: "ห้ามทำรายการนี้", en: "Block the action" },
    description: { th: "บล็อกการกระทำ พร้อมข้อความบอกเหตุผล",
                   en: "Block the operation with a reason" },
    slots: [{ name: "reason", type: "text", required: true }] },

  { key: "notify",       label: { th: "แจ้งเตือน",    en: "Send notification" },
    description: { th: "ส่งข้อความแจ้งเตือนให้ผู้ที่เกี่ยวข้อง",
                   en: "Notify the relevant people" },
    slots: [{ name: "target", type: "notify_target" }, { name: "message", type: "text" }] },
];
```

### 6.4 ชนิด field → operator ที่อนุญาต (ตารางร่วม)

```ts
export type RuleFieldType =
  | "status" | "priority" | "user" | "role"
  | "label" | "category" | "text" | "number" | "boolean";

export type RuleOperator =
  | "=" | "!=" | ">" | ">=" | "<" | "<="
  | "in" | "not_in"
  | "contains" | "not_contains" | "is_empty" | "is_not_empty";

export interface RuleFieldTypeDef {
  operators: RuleOperator[];
  many: boolean;          // เก็บเป็น list ได้ไหม
  numeric?: boolean;      // รองรับ > >= < <= ไหม
}

export const RULE_FIELD_TYPES: Record<RuleFieldType, RuleFieldTypeDef> = {
  status:   { operators: ["=", "!=", "in", "not_in"], many: false },
  priority: { operators: ["=", "!=", "in", "not_in"], many: false },
  user:     { operators: ["=", "!=", "in", "not_in"], many: false },
  role:     { operators: ["=", "!=", "in", "not_in"], many: false },
  category: { operators: ["=", "!=", "in", "not_in"], many: false },
  label:    { operators: ["contains", "not_contains", "is_empty", "is_not_empty"], many: true },
  text:     { operators: ["=", "!=", "contains", "not_contains", "is_empty", "is_not_empty"], many: false },
  number:   { operators: ["=", "!=", ">", ">=", "<", "<="], many: false, numeric: true },
  boolean:  { operators: ["=", "!="], many: false },
};

export interface RuleFieldDef {
  key: string;
  label: { th: string; en: string };
  type: RuleFieldType;
  contextKey: string;      // ← ดึงค่าจาก event context
}
```

> **จุดสำคัญ:** field **ไม่ได้ประกาศเป็นตาราง global** แต่ประกาศ **ต่อ trigger** ใน `RULE_TRIGGERS[].fields`
> → แต่ละเหตุการณ์มี field ที่ใช้ได้เฉพาะของมัน · โหมด Advanced เรนเดอร์จากรายการนี้
> → **เพิ่ม trigger ใหม่ = แก้ registry อย่างเดียว ไม่ต้องแตะ engine**

### 6.5 Matcher เป็น pure function (อยู่ใน shared → unit-test ได้ ไม่แตะ DB)

```ts
export type RuleContext = Record<string, unknown>;   // flat context เช่น { toStatusId: 3, actorRole: "admin" }

export function evaluateCondition(
  cond: RuleCondition,
  ctx: RuleContext,
  trigger: RuleTrigger,        // ← เอา fields ของ trigger ที่ยิงมา
): boolean {
  const field = trigger.fields.find((f) => f.key === cond.field);
  if (!field) return false;

  const typeDef = RULE_FIELD_TYPES[field.type];
  if (!typeDef.operators.includes(cond.operator)) return false;   // operator ไม่อนุญาตกับ field นี้

  const actual = ctx[field.contextKey];
  const expected = cond.value;

  switch (cond.operator) {
    case "=":          return typeDef.many ? asArray(actual).includes(expected) : actual === expected;
    case "!=":         return typeDef.many ? !asArray(actual).includes(expected) : actual !== expected;
    case "in":         return asArray(expected).includes(actual);
    case "not_in":     return !asArray(expected).includes(actual);
    case "contains":   return asArray(actual).includes(expected);
    case "not_contains": return !asArray(actual).includes(expected);
    case "is_empty":   return isEmpty(actual);
    case "is_not_empty": return !isEmpty(actual);
    case ">": case ">=": case "<": case "<=": {
      const a = Number(actual); const b = Number(expected);
      if (Number.isNaN(a) || Number.isNaN(b)) return false;
      return cond.operator === ">"  ? a >  b
           : cond.operator === ">=" ? a >= b
           : cond.operator === "<"  ? a <  b
           :                          a <= b;
    }
    default:           return false;
  }
}
```

### 6.6 Template resolution อยู่ใน shared (single source of truth)

> เดิมวางว่า "แปลงฝั่ง UI" — **ไม่ถูก** เพราะ API จะตรวจความถูกต้องไม่ได้
> ย้ายมาไว้ใน shared → web ใช้สร้างเงื่อนไข · api ใช้ validate ว่าค่าที่ส่งมาตรงกับ template

```ts
export function resolveTemplate(templateKey: string, slots: Record<string, unknown>): RuleCondition[] {
  const tpl = findTemplate(templateKey);
  if (!tpl) throw new Error(`Unknown template: ${templateKey}`);
  return tpl.slots.map((slot, i) => ({
    field: slot.field,                 // ← template ระบุ field ตรง ๆ
    operator: slot.operator ?? "=",
    value: String(slots[slot.name] ?? ""),
    position: i,
  }));
}
```

### 6.7 Action config แบบ typed — registry มี `configSchema`

```ts
{
  key: "block",
  configSchema: {
    reason: { type: "string", required: true, maxLength: 500, placeholders: true },
  },
}
```
→ API ตรวจ `action_config` ก่อนเขียน JSONB → ไม่มีข้อมูลขยะในตาราง

---

## 7. การทำงานของกฎ

### 7.1 Engine แยกเป็น 2 contract ชัดเจน

```ts
// PRE-CHECK — เรียกก่อนทำรายการ, throw 403 ถ้าตรง
assertAllowed(triggerKey: string, ctx: RuleContext, actor: ActorInfo): void

// POST-EXECUTE — เรียกหลังทำรายการสำเร็จ, ไม่ throw
dispatch(triggerKey: string, ctx: RuleContext, actor: ActorInfo): Promise<void>
```

→ **โครงสร้างบังคับว่า action `block` ไม่มีทางทำงานหลังรายการเสร็จ**
→ `ctx` เป็น flat context ที่ผู้เรียกส่งมาเอง (service รู้ว่ามีอะไรในเหตุการณ์นั้น)

```
PRE-CHECK (ก่อนทำรายการ)              POST-EXECUTE (หลังทำรายการสำเร็จ)
──────────────────────────              ────────────────────────────────
assertAllowed()                        dispatch()
  ↓                                      ↓
กฎที่ action = "block"                กฎที่ action = lock / unlock / notify
  ↓                                      ↓
evaluateCondition() ทุกเงื่อนไข            evaluateCondition() ทุกเงื่อนไข
  ↓ ผ่านทั้งหมด                           ↓ ผ่านทั้งหมด
throw ForbiddenException(403)            ทำ action (try/catch ต่อ action)
  + เหตุผลจาก action_config.reason        + บันทึก rule_runs (success)
  + resolve placeholder ในข้อความ           + error → บันทึก rule_runs (error)
  + บันทึก rule_runs (status = blocked)      (ไม่ rollback รายการหลัก)
  + บันทึก activity_logs
```

### 7.2 ตัวอย่างการเรียกจาก service

```ts
// issues.service.ts → move()
await this.rules.assertAllowed("issue.moved", {
  toStatusId: targetStatus.id,
  fromStatusId: issue.statusId,
  issueId: issue.id,
  priorityId: issue.priorityId,
  labelIds: (issue.labels ?? []).map((l) => l.id),
  actorRole: actor?.role ?? null,
}, actor);

// ... ทำการลากการ์ด ...

await this.rules.dispatch("issue.moved", { /* context เดิม */ }, actor);
```

### 7.3 Validation — ตอนบันทึก **และ** ตอนเปิดใช้งาน

```
ตรวจ: trigger มีใน registry? · action มี? · action_config ผ่าน configSchema?
      · field มีใน RULE_FIELDS? · operator อนุญาตกับ field ไหม?
      · value แปลงเป็น type ของ field ได้ไหม?
ผลลัพธ์: 400 พร้อม error ราย field
→ ปุ่ม "เปิดใช้งาน" จะกดได้ก็ต่อเมื่อผ่าน validation เท่านั้น
```

### 7.4 Placeholder ในข้อความ / เหตุผล

```
เหตุผล: "ต้องให้ {actor} อนุมัติก่อน {status}"
→ resolve จาก context ตอน execute
```

### 7.5 หลักการ

- ❌ **ไม่มี chaining** — action ที่กฎทำจะไม่ยิง trigger ของกฎอื่น
- ✅ **Error isolation** — action หนึ่งพัง ไม่กระทบอื่น, ไม่ rollback รายการหลัก
- 📝 **ทุกครั้งที่ยิง → บันทึก `rule_runs`** (พร้อม `duration_ms` + `trigger_event` snapshot)
- ⚡ **Cache:** `Map<triggerKey, Rule[]>` ใน memory, refresh ทุก CRUD
- 🔁 **Priority:** เรียงตาม `priority` จากน้อย → มาก; `block` ตรวจก่อนเสมอ
- 🧩 **ไม่ import IssuesModule** — RulesService ใช้ repository ตรง เพื่อกัน circular dependency
- 🔒 **Optimistic locking** — client ส่ง `updatedAt` → server เทียบ → ไม่ตรง = 409 Conflict
- 🚧 **Registry drift** — ถ้า registry ลบ action/trigger ที่กฎใช้อยู่ → กฎนั้นถูกข้าม + ทำเครื่องหมาย `invalid` (ไม่ crash)

### 7.6 จุดที่ติด hook ในโค้ดจริง

**MVP — 5 ตัว (hook จริง)**

| Event | ไฟล์ / ฟังก์ชัน | Context ที่ส่ง |
|-------|-----------------|--------------|
| `issue.created` | `issues.service.ts` → `create()` | `toStatusId`, `priorityId`, `categoryId`, `reporterId`, `actorRole` |
| `issue.moved` | `issues.service.ts` → `move()` | `toStatusId`, `fromStatusId`, `issueId`, `actorRole` |
| `issue.assigned` | `issues.service.ts` → `assign()` | `assigneeId`, `previousAssigneeId`, `actorRole` |
| `comment.created` | `comments.service.ts` → `create()` | `actorId`, `actorRole`, `toStatusId`, `issueId` |
| `attachment.created` | `attachments.service.ts` → `create()` | `actorId`, `actorRole`, `issueId` |

**เฟส 2 — 8 ตัว (hook จริง)**

| Event | ไฟล์ / ฟังก์ชัน | Context ที่ส่ง |
|-------|-----------------|--------------|
| `issue.title_changed` | `issues.service.ts` → `update()` | `newValue`, `oldValue`, `issueId` |
| `issue.description_changed` | `issues.service.ts` → `update()` | `newValue`, `oldValue`, `issueId` |
| `issue.priority_changed` | `issues.service.ts` → `update()` | `newValue`, `oldValue`, `issueId` |
| `issue.category_changed` | `issues.service.ts` → `update()` | `newValue`, `oldValue`, `issueId` |
| `issue.deleted` | `issues.service.ts` → `remove()` | `fromStatusId`, `issueId` |
| `issue.restored` | `issues.service.ts` → `restore()` | `toStatusId`, `issueId` |
| `work_session.started` | `work-sessions.service.ts` | `toStatusId`, `actorId` |
| `work_session.stopped` | `work-sessions.service.ts` | `fromStatusId`, `durationMinutes` |

> ⚠️ ทั้ง 4 trigger แบบ `*_changed` ติด hook ที่ `update()` เดียวกัน
> → service ต้องเช็คว่า field ไหนเปลี่ยนจริง แล้วยิง trigger ที่ตรงกับ field นั้นเท่านั้น

---

## 8. API

### 8.1 Rules

| Method | Route | หมายเหตุ |
|--------|-------|-----------|
| `GET` | `/rules` | รายการกฎ + เงื่อนไข (filter: `category`, `actionKey`, `isActive`) |
| `GET` | `/rules/:id` | รายละเอียดกฎ |
| `POST` | `/rules` | สร้างกฎ — validate ก่อนบันทึก → 400 พร้อม error ราย field |
| `PUT` | `/rules/:id` | แก้ไขกฎ — ต้องส่ง `updatedAt` → 409 ถ้าถูกแก้ไขโดยคนอื่น |
| `DELETE` | `/rules/:id` | ลบกฎ |
| `PATCH` | `/rules/:id/toggle` | เปิด/ปิด — เปิดได้ต่อเมื่อผ่าน validation |
| `POST` | `/rules/simulate` | 🧪 **dry-run** — ใส่ event ปลอม → บอกว่ากฎไหนจะทำงาน + อะไรจะถูก block |
| `GET` | `/rules/runs` | 📜 **ประวัติการทำงาน** (filter: `ruleId`, `status`, `issueId`, `page`) |

ทุก route ใช้ `@Permissions("permission.update")` + `@UseGuards(RolesGuard)`
(ไม่สร้าง permission ใหม่ — ใช้ตัวเดิมที่อยู่ในหน้า `/settings`)

### 8.2 Issues (Phase 0)

| Method | Route | Permission |
|--------|-------|------------|
| `PUT` | `/issues/:id/lock` | `issue.lock` |
| `PUT` | `/issues/:id/unlock` | `issue.unlock` |

### 8.3 Issue Statuses (Phase 1)

| Method | Route | Permission |
|--------|-------|------------|
| `PATCH` | `/issue-statuses/:id/lock` | `board.column.unlock` |

### 8.4 Notifications

| Method | Route | หมายเหตุ |
|--------|-------|-----------|
| `GET` | `/notifications` | รายการของผู้ใช้ปัจจุบัน |
| `GET` | `/notifications/unread-count` | ตัวเลขบนกระดิ่ง 🔔 |
| `PATCH` | `/notifications/:id/read` | ทำเครื่องหมายว่าอ่านแล้ว |
| `PATCH` | `/notifications/read-all` | อ่านทั้งหมด |

---

## 9. UI

### 9.1 โครงสร้าง route (หน้าเต็ม แบบ Trello)

```
/settings                      → Master Data (แท็บเดิม ไม่แตะ)
/settings/rules                → ⚡ หน้ารายการกฎ          ← เปิดจากปุ่ม ⚡
/settings/rules/new            → wizard 3 ขั้น (สร้างใหม่)
/settings/rules/[id]/edit      → wizard 3 ขั้น (แก้ไข)
/settings/rules/runs           → ประวัติการทำงาน (แยกหน้า ไม่ซ้อน Dialog)
```

- **ไม่มีแท็บ "กฎ"** — ลบออกจาก `tabs` array (`settings/page.tsx:818`)
- **ไม่เพิ่มรายการใน sidebar** — เข้าผ่านปุ่ม ⚡ เท่านั้น
- ไม่มี sidebar ซ้ายในหน้ากฎ → ใช้ **แถบ filter** แทน (ต่างจาก Trello โดยตั้งใจ)

### 9.1.1 ปุ่ม "⚡ กฎอัตโนมัติ" ข้างๆ "+ เพิ่มสถานะ" (จุดเข้า)

**หน้าตั้งค่า → แท็บ "สถานะ"**

```
┌──────────────────────────────────────────────────────────────────────┐
│  สถานะ                    [⚡ กฎอัตโนมัติ]  [ + เพิ่มสถานะ ]           │
│  ลากเพื่อเรียงลำดับสถานะ                                             │
├──────────────────────────────────────────────────────────────────────┤
│  ≡ [1] ● Backlog   งานที่เข้ามาใหม่      [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
│  ≡ [2] ● Todo      งานที่พร้อมทำ         [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
│  ≡ [3] ● Doing     งานที่กำลังทำ        [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
│  ≡ [4] ● Review    กรณีเทสต               [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
│  ≡ [5] ● done      งานที่ทำเสร็จแล้ว    [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
│  ≡ [6] ● 9          —                      [เปิดใช้งาน]  [◐] [✏️] [🗑️] │
└──────────────────────────────────────────────────────────────────────┘
```

```tsx
// settings/page.tsx:920 — หัวแท็บ "สถานะ"
<Box sx={{ display: "flex", gap: 1 }}>
  <Button variant="outlined" startIcon={<BoltIcon />} onClick={() => router.push("/settings/rules")}>
    {t("automationRules")}
  </Button>
  {can("status.create") && (
    <Button variant="contained" startIcon={<AddIcon />} onClick={openAddStatus}>
      {t("addStatus")}
    </Button>
  )}
</Box>
```

> ใช้ `useRouter` จาก `@/i18n/navigation` (ไม่ใช่ `next/navigation`) ตาม convention ของโปรเจกต์

### 9.1.2 หน้ารายการกฎ (`/settings/rules`)

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│  ⚡ กฎอัตโนมัติ                  [ประวัติการทำงาน]        [+ สร้างกฎ]          │
├──────────────────────────────────────────────────────────────────────────────────┤
│  [ ทุกกฎ (6) ] [ เปิดอยู่ (4) ] [ ปิดอยู่ (2) ]   [🔍 ค้นหา…] [หมวด ▾] [การกระทำ ▾]│
├──────────────────────────────────────────────────────────────────────────────────┤
│  ⣿ 🔒 ล็อกการ์ดเมื่อเสร็จ                                        ● เปิดอยู่  [⋮] │
│     เมื่อ  การ์ดถูกลากไปยัง Doing                                                    │
│     แล้ว  ล็อกการ์ด                                          ทำงาน 12 ครั้ง · 5 นาทีที่แล้ว│
├──────────────────────────────────────────────────────────────────────────────────┤
│  ⣿ 🔔 แจ้งเตือนเมื่อมีคอมเมนต์                                    ○ ปิดอยู่  [⋮] │
│     เมื่อ  มีคอมเมนต์ใหม่                                                           │
│     แล้ว  ส่งแจ้งเตือนหาผู้รับหมายงาน                                                │
└──────────────────────────────────────────────────────────────────────────────────┘
```

- แถบ filter: สถานะ (ทุกกฎ / เปิดอยู่ / ปิดอยู่) · ค้นหา · หมวด · action
- "⋮" = เมนูจุดสามจุด (แก้ไข / เปิด-ปิด / ลบ / ดูประวัติ)
- แสดงจำนวนครั้งที่ทำงานล่าสุด + เวลาอัปเดตล่าสุด → อ่านสถานะกฎได้เร็ว
- ปุ่ม "ประวัติการทำงาน" → `/settings/rules/runs`

### 9.2 Wizard 3 ขั้นตอน (หน้าเต็มแบบ Trello)

> อยู่ที่ `/settings/rules/new` (สร้างใหม่) และ `/settings/rules/[id]/edit` (แก้ไข)
> ปุ่ม "← ย้อนกลับ" ในขั้นที่ ② จะกลับไปหน้ารายการกฎ

#### ขั้นที่ ① เลือกเหตุการณ์

> ชื่อขั้นตรงกับ Trello — **"Select trigger"** ไม่ใช่ condition
> เพราะสิ่งที่ผู้ใช้เลือกจริง ๆ คือ **เหตุการณ์** ส่วน "เงื่อนไข" คือ dropdown ในประโยค

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│  ← ย้อนกลับ                                            ยกเลิก       บันทึกกฎ (ปิด) │
├──────────────────────────────────────────────────────────────────────────────────┤
│   ① เลือกเหตุการณ์  ──────────▶  ② เลือกการกระทำ  ──────────▶  ③ ตรวจและบันทึก        │
├──────────────────────────────────────────────────────────────────────────────────┤
│                                                                                   │
│  เลือกเหตุการณ์ที่ต้องการตรวจจับ                                                  │
│  เลือกได้ 1 เหตุการณ์ต่อกฎ — เลือกใหม่จะแทนที่ของเดิม                           │
│                                                              [ โหมดขั้นสูง ○─── ]  │
│                                                                                   │
│  ┌───────────────┬──────────────────┬──────────────┬──────────────┐                │
│  │ ย้าย &        │ สร้าง · แก้ไข ·   │ คอมเมนต์ &   │ จับเวลา     │                │
│  │ มอบหมายการ์ด  │ ลบการ์ด           │ ไฟล์แนบ      │              │                │
│  └───────────────┴──────────────────┴──────────────┴──────────────┘                │
│                                                                                   │
│  ┌───────────────────────────────────────────────────────────────────────────┐    │
│  │ ▸ เมื่อการ์ดถูกลากไปยัง   [ ทุกสถานะ ▾ ]   โดย [ ทุกคน ▾ ]             │    │
│  │ ▸ เมื่อการ์ดถูกลากออกจาก  [ ทุกสถานะ ▾ ]   โดย [ ทุกคน ▾ ]             │    │
│  │ ▸ เมื่อการ์ดถูกมอบหมายให้ [ ทุกคน ▾ ]                                   │    │
│  │ ▸ เมื่อการ์ดถูกถอดมอบหมายจาก [ ทุกคน ▾ ]                               │    │
│  └───────────────────────────────────────────────────────────────────────────┘    │
│                                                                                   │
│  [+ เพิ่มเงื่อนไข]  ← เพิ่ม "เงื่อนไขย่อย" บนเหตุการณ์ข้างบน (ไม่ใช่เหตุการณ์ใหม่) │
└──────────────────────────────────────────────────────────────────────────────────┘
```

**กฎการตั้งชื่อแท็บ (สำคัญ — ชื่อต้องบอกว่าข้างในมีอะไร)**

| เดิม (กำกวม) | ใหม่ (ชัด) | ข้างในมี |
|-----------|-----------|---------|
| การเคลื่อนการ์ด | **ย้าย & มอบหมายการ์ด** | ลากไปสถานะ · ลากออกจากสถานะ · มอบหมายให้ · ถอดมอบหมาย |
| สร้าง · แก้ไข · ลบการ์ด | **สร้าง · แก้ไข · ลบการ์ด** | สร้างใหม่ · แก้ไข · เปลี่ยนความสำคัญ · ลบ · กู้คืน |
| คอมเมนต์ & ไฟล์แนบ | **คอมเมนต์ & ไฟล์แนบ** | มีคอมเมนต์ใหม่ · มีไฟล์ถูกแนบ |
| การจับเวลา | **จับเวลา** | เริ่มจับเวลา · หยุดจับเวลา |

**กฎ "1 เหตุการณ์ต่อกฎ"**
- `rules.trigger_key` เก็บได้ค่าเดียว → 1 กฎ = 1 เหตุการณ์ + เงื่อนไขย่อยหลายข้อ
- ครอบคลุมกรณี "ลากไป Doing **และ** เป็นของ admin" ได้ครบอยู่แล้ว
- ค่า **"ทุกสถานะ / ทุกคน" = ไม่กรอง** → ไม่สร้างเงื่อนไขในบรรทัดนั้น

**โหมดขั้นสูง** (เปิดสวิตช์ → แสดงเป็นตาราง)

```
┌──────────────────────┬───────────┬──────────────────┐
│ ฟิลด์                 │ เงื่อนไข   │ ค่า              │
├──────────────────────┼───────────┼──────────────────┤
│ สถานะปลายทาง   [▼]   │     =     │ Doing        [▼] │
│ บทบาทผู้ทำ     [▼]   │    in     │ admin, pm    [▼] │
│ [+ เพิ่มเงื่อนไข]       │           │                  │
└──────────────────────┴───────────┴──────────────────┘
```

- ฟิลด์/ค่าที่ให้เลือก **กรองตามเหตุการณ์ที่เลือกไว้** (ไม่ใช่ทั้ง 25 field)
- ปุ่ม "บันทึกกฎ" **ปิด** จนกว่าจะผ่าน validation ทุกขั้น
- ไม่มีปุ่ม `+` ท้ายแถว (ซ้ำกับ `+ เพิ่มเงื่อนไข` ข้างล่าง) — ใช้ปุ่มข้างล่างจุดเดียว

**ตัวอย่างการเก็บข้อมูล**

เลือก **"เมื่อการ์ดถูกลากไปยัง [Doing]"**

```
rules
  trigger_key  = "issue.moved"
  template_key = "moved_to"
  category     = "card_move"

rule_conditions
  { field: "to_status",  operator: "=", value: "3" }         ← จากช่อง [Doing]
  { field: "actor_role", operator: "=", value: "admin" }      ← จากช่อง [ทุกคน] (ถ้าเลือก)
```

#### ขั้นที่ ② เลือกการกระทำ

```
┌──────────────────────────────────────────────────────────────────┐
│  เลือกการกระทำ                                                     │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │ 🔒 ล็อกการ์ด                                                 │ │
│  │   ล็อกการ์ดนี้เพื่อไม่ให้แก้ไขหรือลากย้าย                   │ │
│  └─────────────────────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │ 🔓 ปลดล็อกการ์ด                                              │ │
│  │   ปลดล็อกการ์ดที่ถูกล็อกอยู่                                 │ │
│  └─────────────────────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │ 🚫 ห้ามทำรายการนี้                                           │ │
│  │   เหตุผล: [ ต้องให้ลูกค้าอนุมัติก่อน            ]            │ │
│  └─────────────────────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │ 🔔 แจ้งเตือน                                                │ │
│  │   ส่งให้: [ ผู้รับหมายงาน ▼ ]                               │ │
│  │   ข้อความ: [ มีคอมเมนต์ใหม่                   ]             │ │
│  └─────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

#### ขั้นที่ ③ ตรวจและบันทึก

```
┌──────────────────────────────────────────────────────────────────┐
│  ตรวจสอบก่อนบันทึก                                                  │
│  เมื่อการ์ดถูกลากไปยัง Doing                                        │
│  แล้ว ล็อกการ์ด                                                    │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │ 🧪 ทดสอบกฎ — ลองกับการ์ดตัวอย่าง                             │ │
│  │   → กฎนี้จะทำงาน ✓ เงื่อนไขผ่านทั้งหมด         [ ทดสอบ ]    │ │
│  └─────────────────────────────────────────────────────────────┘ │
│  Priority [5]   ☑ เปิดใช้งาน                                        │
│  [ยกเลิก]  [บันทึกกฎ]                                              │
└──────────────────────────────────────────────────────────────────┘
```

### 9.3 ไฟล์ UI ที่ต้องสร้าง / แก้ไข

```
+ apps/web/src/app/[locale]/settings/rules/page.tsx           ★ หน้ารายการกฎ
+ apps/web/src/app/[locale]/settings/rules/new/page.tsx       ★ wizard (สร้างใหม่)
+ apps/web/src/app/[locale]/settings/rules/[id]/edit/page.tsx ★ wizard (แก้ไข)
+ apps/web/src/app/[locale]/settings/rules/runs/page.tsx      ★ ประวัติการทำงาน

+ apps/web/src/components/rules/rule-wizard.tsx          ★ wizard 3 ขั้นตอน
+ apps/web/src/components/rules/trigger-picker.tsx       ★ แท็บหมวด + ประโยค + ปุ่ม +
+ apps/web/src/components/rules/action-picker.tsx        ★ การ์ด action + ช่อง param
+ apps/web/src/components/rules/advanced-conditions.tsx  ★ field/operator/value
+ apps/web/src/components/rules/rule-list.tsx            ★ รายการกฎ
+ apps/web/src/components/rules/rule-run-history.tsx     ★ ประวัติจาก rule_runs
+ apps/web/src/lib/rules-api.ts                          ★ fetch wrapper

+ apps/web/src/components/notifications/notification-bell.tsx  ★ กระดิ่ง + dropdown + badge
✎ apps/web/src/components/dashboard/navbar.tsx                 ★ แทรก <NotificationBell/>

✎ apps/web/src/app/[locale]/settings/page.tsx   ★ ปุ่ม ⚡ กฎอัตโนมัติ + สวิตช์ล็อกใน dialog แก้ไขสถานะ
✎ apps/web/src/app/[locale]/boards/page.tsx    ★ 🔒 บนหัวคอลัมน์ + ปุ่มจับเวลา + chip เวลา
✎ apps/web/src/app/[locale]/users/page.tsx     ★ เพิ่ม permission code 2 ตัวใน PERMISSION_GROUPS

+ apps/web/src/components/timer/timer-button.tsx  ★ ปุ่ม "จับเวลา"
✎ apps/web/src/messages/{th,en}.json            ★ namespace "rules", "timer", "notifications"
```

### 9.4 กระดิ่งแจ้งเตือนใน navbar

```
┌─────────────────────────────┐
│  🔔 (3)          ผู้ใช้ ▾   │
└─────────────────────────────┘
      │
      ▼
┌─────────────────────────────┐
│ 🔔 การแจ้งเตือน      อ่านทั้งหมด │
├─────────────────────────────┤
│ ● มีคอมเมนต์ใหม่            │
│   การ์ด #12 · 5 นาทีที่แล้ว   │
│ ○ การ์ดถูกล็อก              │
│   การ์ด #15 · 1 ชั่วโมงที่แล้ว │
└─────────────────────────────┘
```

---

## 10. สิทธิ์ (Permissions)

### 10.1 ตารางสิทธิ์ที่ต้องเพิ่ม

| ที่ | สิ่งที่เพิ่ม |
|----|------------|
| `packages/shared/src/permissions.ts` → `Permission` | `"issue.unlock"`, `"board.column.unlock"` |
| → `ALL_PERMISSIONS` | **ต้องเพิ่มด้วย** |
| → `PERMISSION_LABELS` | ป้ายภาษาไทย |
| → `ROLE_PERMISSIONS.programmer` | เพิ่ม 2 code |
| `apps/web/src/app/[locale]/users/page.tsx` → `PERMISSION_GROUPS` | เพิ่ม 2 code |
| SQL migration | `INSERT ... ON CONFLICT (role_id, permission) DO NOTHING` |

> ⚠️ **สำคัญ:** ถ้าไม่เพิ่มใน `ALL_PERMISSIONS` เมื่อแอดมินกดบันทึกตารางสิทธิ์
> `PermissionsService.updateMatrix()` จะ **ลบ grant ทั้งหมดแล้ว insert ใหม่เฉพาะที่อยู่ในรายการ**
> → grant ทั้งหมดของ `issue.unlock` / `board.column.unlock` จะหายทันที

### 10.2 นิยามสิทธิ์ที่เพิ่ม

| Code | ความหมาย |
|------|----------|
| `issue.unlock` | ปลดล็อกการ์ดที่ถูกล็อก |
| `board.column.unlock` | ปลดล็อกคอลัมน์ (และเปิด/ปิดการล็อกคอลัมน์) |

---

## 11. Migration Runner

### 11.1 ปัญหาปัจจุบัน

- `apps/api/run-migration.ts` — hardcode แค่ `0001`, `0002`
- `package.json` → `"migration:run": "dist/data-source.js"` — ไฟล์นี้ไม่มีอยู่ (`apps/api/src/data-source.ts` ไม่มี)
- ไฟล์ `.sql` ไม่ idempotent → `0001` fail ทันทีบน DB ปัจจุบัน
- DB ปัจจุบันไม่ตรงกับ migration files (บางไฟล์ไม่เคยถูก apply)

### 11.2 แนวทางใหม่ — Ledger-based

```
✎ apps/api/run-migration.ts     →  rewrite
✎ apps/api/package.json         →  "migration:run": "tsx run-migration.ts"
```

1. สร้างตาราง ledger:

```sql
CREATE TABLE IF NOT EXISTS sql_migrations (
  filename   VARCHAR(255) PRIMARY KEY,
  checksum   VARCHAR(64),
  applied_at TIMESTAMPTZ DEFAULT now()
);
```

2. อ่านไฟล์ `.sql` ทั้งหมดใน `apps/api/migrations/` เรียงตามชื่อ
3. ข้ามไฟล์ที่บันทึกใน ledger แล้ว
4. รันทีละไฟล์ใน transaction → บันทึกลง ledger
5. รองรับ `--baseline` → ทำเครื่องหมายว่าไฟล์ที่มีอยู่แล้วว่า applied
   (ใช้ตอน DB ปัจจุบันถูกต้องอยู่แล้ว ไม่ต้อง replay)

---

## 12. แผนงาน 4 เฟส + 10 commits

### 12.1 Phase 0 — ปุ่มล็อก/ปลดล็อกให้ใช้ได้จริง

**ไฟล์**
```
✎ apps/api/src/modules/issues/issues.controller.ts     เพิ่ม PUT lock / unlock
✎ apps/api/src/modules/issues/issues.service.ts         lock() / unlock() + enforce + toResponse
✎ apps/api/src/modules/issues/entities/issue.entity.ts เพิ่ม lockedAt/lockedBy/lockSource/lockReason
✎ packages/shared/src/permissions.ts                   เพิ่ม 2 permission code
✎ apps/web/src/app/[locale]/users/page.tsx             เพิ่ม PERMISSION_GROUPS
+ apps/api/migrations/0028-add-rule-engine.sql         ส่วน grant permission
```

**รายละเอียด**
- `PUT /issues/:id/lock` (`issue.lock`) · `PUT /issues/:id/unlock` (`issue.unlock`)
- `toResponse()` เพิ่ม `isLocked`, `lockedAt`, `lockedByName`, `lockReason`
- `move()` → `if (issue.isLocked) throw ForbiddenException(...)`
- เพิ่ม 2 permission code ใน `Permission` / **`ALL_PERMISSIONS`** / `PERMISSION_LABELS` / `ROLE_PERMISSIONS.programmer`
- SQL grant ให้ `programmer` ทั้ง 2 code

### 12.2 Phase 1 — ล็อกคอลัมน์ (เข้าได้ ห้ามออก)

| หัวข้อ | รายละเอียด |
|--------|------------|
| Entity | map `is_locked` ใน `IssueStatus` |
| API | `PATCH /issue-statuses/:id/lock` (`board.column.unlock`) |
| Enforce | `move()` → ถ้า `sourceStatus.isLocked` → 403 `"ไม่สามารถลากออกจากคอลัมน์ที่ล็อกได้"` |
| UI (ตั้งค่า) | **สวิตช์ "ล็อกคอลัมน์นี้" ใน Dialog "แก้ไขสถานะ"** (ช่องว่างที่ `settings/page.tsx:1164-1166`) |
| UI (บอร์ด) | 🔒 บนหัวคอลัมน์ใน `/boards` + tooltip "ลากออกไม่ได้" |
| Migration | ต้อง reset `issue_statuses.is_locked = false` (สถานะ `done` ถูกล็อกค้างจาก migration เก่า และมีการ์ดค้าง 3 ใบ) |

**Dialog "แก้ไขสถานะ" หลังเพิ่มสวิตช์**

```
┌────────────────────────────────────────────┐
│  แก้ไขสถานะ                            [×] │
├────────────────────────────────────────────┤
│  ชื่อ      [ Doing                 ]      │
│  รายละเอียด [ งานที่กำลังทำ         ]      │
│                                            │
│  ┌────────────────────────────────────────┐ │
│  │ ☑ ล็อกคอลัมน์นี้                        │ │
│  │   การ์ดเข้าคอลัมน์นี้ได้ แต่ลากออกไม่ได้ │ │
│  └────────────────────────────────────────┘ │
│                                            │
│           [ยกเลิก]  [บันทึก]               │
└────────────────────────────────────────────┘
```

> หมายเหตุ: `statusForm.timerEnabled` ถูกเก็บใน state และส่งไป API อยู่แล้ว
> (`settings/page.tsx:330, 525, 537`) แต่ **ไม่มี UI** — ช่องว่างนี้เหลือจากการลบไป
> ระหว่างทาง สามารถเพิ่มสวิตช์ "จับเวลาได้ในสถานะนี้" ในช่องเดียวกันได้ (Phase 2)

### 12.3 Phase 2 — Timer UI (API พร้อมแล้ว แต่ไม่เคยมี UI)

```
+ apps/web/src/components/timer/timer-button.tsx   ★ ปุ่ม "จับเวลา"
✎ apps/web/src/app/[locale]/boards/page.tsx        ★ แท็บ "จับเวลา" ใน IssueDetailDialog
✎ apps/web/src/app/[locale]/boards/page.tsx        ★ chip เวลาที่จับใน TrelloCardContent
✎ apps/web/src/messages/{th,en}.json              ★ namespace "timer"
```

- เคารพ `status.timerEnabled` — ปุ่มจับเวลาโชว์เฉพาะสถานะที่เปิดไว้
- ปัจจุบัน `timer_enabled = false` ทุกสถานะ → ต้องเปิดให้ `Doing`

### 12.4 Phase 3 — Rule Engine

```
+ packages/shared/src/rules.ts               ★ registry (หมวด / trigger / template / action / field / operator)
✎ packages/shared/src/index.ts               ★ export rules

+ apps/api/src/modules/rules/rule.entity.ts
+ apps/api/src/modules/rules/rule-condition.entity.ts
+ apps/api/src/modules/rules/rule-run.entity.ts
+ apps/api/src/modules/rules/rules.service.ts       ★ CRUD + cache + dispatch
+ apps/api/src/modules/rules/rules.matcher.ts       ★ pure matcher (เรียก evaluateCondition จาก shared)
+ apps/api/src/modules/rules/rules.validator.ts     ★ validate rule ก่อนบันทึก/ก่อนเปิดใช้งาน
+ apps/api/src/modules/rules/rules.executor.ts     ★ สั่ง action + เขียน rule_runs
+ apps/api/src/modules/rules/rules.controller.ts   ★ REST + simulate
+ apps/api/src/modules/rules/rules.module.ts

+ apps/api/src/modules/notifications/notifications.service.ts
+ apps/api/src/modules/notifications/notifications.controller.ts

+ apps/api/migrations/0028-add-rule-engine.sql   ★ 3 ตาราง + 2 คอลัมน์ + index
                                                  ★ reset is_locked + grant permission
                                                  ★ notifications.issue_id → NULLABLE
```

### 12.5 ลำดับ 10 commits

```
1.  fix(api): add issue lock/unlock endpoints and enforce locked cards
2.  fix(api): sync unlock permissions between shared package and database
3.  feat(api): add column lock toggle for issue statuses
4.  feat(web): add manual timer UI and tracked time on cards
5.  feat(shared): add rule registry with categories, triggers, templates and actions
6.  feat(api): add rule engine with generalized conditions and execution log
7.  feat(api): add notifications service and unread count endpoint
8.  feat(web): add rules pages with template picker and advanced conditions
9.  feat(web): add notification bell to navbar
10. chore(api): make sql migration runner ledger-based
```

**ก่อน commit แต่ละครั้ง:** `npm run lint` + `npm run typecheck`
(`npm test` ใช้ไม่ได้ — ไม่มี jest config และไม่มีไฟล์เทสต์)

---

## 13. ความเสี่ยง

| ความเสี่ยง | การรับมือ |
|-----------|-----------|
| กฎ `block` ผิด → ทีมลากการ์ดไม่ได้ | dry-run ในขั้น ③ + toggle เปิด/ปิด + 403 พร้อมเหตุผล |
| กฎ `issue.lock` ผิด → ล็อกการ์ดเป็นร้อยใบ | dry-run + ปลดล็อกมือได้ทุกใบ + `lock_source` บอกว่าล็อกโดยกฎ |
| กฎวนไม่จบ | ไม่มี chaining + action ไม่ยิง trigger |
| action หนึ่งพังแล้วรายการหลักพัง | error isolation + ไม่ rollback |
| สิทธิ์ unlock หายเมื่อแอดมินบันทึกตารางสิทธิ์ | เพิ่มใน `ALL_PERMISSIONS` |
| `timer_enabled` = false ทุกสถานะ | ต้องเปิดให้ `Doing` |
| ไฟล์ `.sql` ไม่ idempotent | runner ledger-based + `--baseline` |
| คำว่า `trigger` เป็นคำสงวน | ใช้คอลัมน์ `trigger_key` |
| กฎเดิมค้างจากสถานะ `done` ที่ถูกล็อก | migration reset `is_locked = false` + ปลดล็อกการ์ด 3 ใบที่ค้าง |
| registry เปลี่ยนแล้วกฎเก่าพัง | ตรวจ registry ตอนอ่านกฎ → ข้าม + ทำเครื่องหมาย `invalid` (ไม่ crash) |
| 2 คนแก้กฎพร้อมกันแล้วข้อมูลหาย | optimistic locking ด้วย `updatedAt` → 409 Conflict |
| `notifications.issue_id` เป็น `NOT NULL` | ALTER เป็น NULLABLE ใน migration เดียวกัน |
| `action_config` JSONB ข้อมูลขยะ | registry มี `configSchema` → validate ก่อนเขียน |

---

## 14. ขอบเขตที่ไม่ทำ

| สิ่ง | เหตุผล |
|------|--------|
| Timer action (จับเวลาอัตโนมัติ) | ยังไม่มี scheduler และยังไม่อยู่ใน 4 action ที่เลือก |
| Scheduler / `@nestjs/schedule` | ยังไม่มี due date และ trigger เป็น event-based เท่านั้น |
| Trigger แบบเวลา (ถึง deadline, ไม่มี activity นาน) | ต้องมี scheduler ก่อน |
| `boards` table / board CRUD / board selector | โปรเจกต์เป็น **บอร์ดเดียว** (ตาม `AGENTS.md`) |
| เงื่อนไขนับจำนวน ("มีการ์ด 1 ใบในคอลัมน์") | Trello มี แต่เรายังไม่มี — เพิ่มทีหลังได้ |
| Card buttons (ปุ่มบนการ์ด) | ยังไม่มีฟีเจอร์ปุ่มบนการ์ด |
| Permission `rule.*` ใหม่ | ใช้ `permission.update` ตามที่ตกลง |
| ตาราง `rule_folders` / sidebar ซ้าย | ไม่มี sidebar ตามที่ตกลง — ใช้ dropdown filter ด้านบน |
| หน้า `/rules` แยก (ระดับ top-level) | อยู่ใต้ `/settings/rules` — ไม่เพิ่มรายการในเมนูซ้าย |
| Sidebar ในหน้ากฎ | ใช้แถบ filter แทน (ตามที่ตกลงว่าไม่ต้องมี sidebar) |

---

## 15. การตัดสินใจที่ตกลงแล้ว

| หัวข้อ | การตัดสินใจ |
|--------|-------------|
| UI หน้ากฎ | ปุ่ม **"⚡ กฎอัตโนมัติ"** ข้างๆ "+ เพิ่มสถานะ" ในหน้า `/settings` → แท็บ "สถานะ" |
| Route หน้ากฎ | `/settings/rules` (รายการ) · `/settings/rules/new` · `/settings/rules/[id]/edit` · `/settings/rules/runs` — **หน้าเต็มแบบ Trello** |
| เมนูซ้าย | ไม่เพิ่มรายการ (เข้าผ่านปุ่ม ⚡ เท่านั้น) |
| Sidebar ในหน้ากฎ | ❌ ไม่มี → ใช้แถบ filter แทน (ต่างจาก Trello โดยตั้งใจ) |
| ประวัติการทำงาน | หน้าแยก `/settings/rules/runs` (ไม่ซ้อน Dialog) |
| ตั้งค่าล็อกคอลัมน์ | สวิตช์ "ล็อกคอลัมน์นี้" ใน Dialog "แก้ไขสถานะ" (ไม่ใช่ไอคอนในแถว) |
| Matcher | **pure function** ใน `packages/shared` — ดึงค่าจาก `field.contextKey` → เพิ่ม field/trigger ใหม่ = แก้ registry อย่างเดียว |
| Template resolution | ย้ายเข้า `packages/shared` (`resolveTemplate`) → web สร้าง / api validate ใช้ตัวเดียวกัน |
| Engine contract | แยก `assertAllowed()` (pre-check) กับ `dispatch()` (post-execute) → action `block` ทำงานหลังรายการไม่ได้ |
| Validation | ตรวจทุกกฎตอนบันทึก **และ** ตอนเปิดใช้งาน → 400 พร้อม error ราย field |
| Action config | registry มี `configSchema` → ตรวจ JSONB ก่อนบันทึก |
| Concurrent edit | optimistic locking ด้วย `updatedAt` → 409 Conflict |
| Placeholder | ข้อความ/เหตุผลรองรับ `{actor}`, `{status}`, `{issue}` → resolve จาก context |
| `notifications.issue_id` | เปลี่ยนเป็น NULLABLE (เดิม `NOT NULL` → กฎแจ้งเตือนที่ไม่ผูกกับการ์ดใส่ไม่ได้) |
| Registry drift | กฎที่อ้าง trigger/action ที่ถูกลบจาก registry → ข้าม + ทำเครื่องหมาย `invalid` (ไม่ crash) |
| Sidebar | ❌ ไม่มี → dropdown filter ด้านบน |
| รูปแบบเงื่อนไข | โหมดประโยค (default) + สวิตช์ Advanced (default = ปิด) |
| Wizard | 3 ขั้น: **① เลือกเหตุการณ์** → ② เลือกการกระทำ → ③ ตรวจและบันทึก (ชื่อขั้นตรงกับ Trello "Select trigger") |
| ชื่อแท็บหมวด | ต้องบอกว่าข้างในมีอะไร: `ย้าย & มอบหมายการ์ด` · `สร้าง · แก้ไข · ลบการ์ด` · `คอมเมนต์ & ไฟล์แนบ` · `จับเวลา` |
| เหตุการณ์ต่อกฎ | 1 เหตุการณ์ต่อกฎ (`rules.trigger_key` เก็บได้ค่าเดียว) + เงื่อนไขย่อยหลายข้อ |
| ค่า "ทุกสถานะ / ทุกคน" | = ไม่กรอง → ไม่สร้างเงื่อนไขในบรรทัดนั้น |
| ปุ่ม `+` ท้ายแถว | ไม่มี (ซ้ำกับ `+ เพิ่มเงื่อนไข` ข้างล่าง) |
| Action | 4 ตัว: `issue.lock`, `issue.unlock`, `notify`, `block` |
| Trigger | 13 ตัวใน registry (เปิดใช้ MVP 5 ตัว) + 4 หมวด |
| Trigger ที่เปิดใช้ใน MVP | `issue.created` · `issue.assigned` · `issue.moved` · `comment.created` · `attachment.created` |
| `issue.updated` | ❌ **ตัดออก** — กว้างเกินจนเขียนกฎไม่ได้ → แตกเป็น `title_changed` / `description_changed` / `priority_changed` / `category_changed` (เฟส 2) |
| Field ของ trigger | ประกาศ **ต่อ trigger** (`RULE_TRIGGERS[].fields`) ไม่ใช่ตาราง global → เพิ่ม trigger = แก้ registry อย่างเดียว |
| ชนิด field → operator | ตารางร่วม `RULE_FIELD_TYPES` (9 ชนิด) → matcher เช็ค operator ให้อัตโนมัติ |
| Permission บริหารกฎ | `permission.update` (ไม่เพิ่มใหม่) |
| Blocking rule | pre-check → HTTP 403 + เหตุผล ก่อนทำรายการ |
| Dry-run | ✅ มี `POST /rules/simulate` ในขั้นที่ ③ |
| Notification | ระดับ B — กระดิ่ง 🔔 + dropdown + badge ใน navbar |
| Trigger | event-based เท่านั้น ไม่มี scheduler |
| Timer | action ไม่ทำ / UI (จับเวลา) ทำ |
| ประวัติการทำงาน | ตาราง `rule_runs` + UI ในแท็บกฎ |
| Chaining | ไม่มี |
| Error isolation | มี — ไม่ rollback รายการหลัก |
| Cache | `Map<trigger, Rule[]>` refresh ทุก CRUD |
| Module coupling | RulesService ใช้ repository ตรง ไม่ import IssuesModule |
| โครงสร้างข้อมูล | 3 ตาราง + 2 คอลัมน์ (`template_key`, `category`) + `action_config` เป็น JSONB |
| การ migrate | runner แบบ ledger + รองรับ `--baseline` |

---

## 16. หมายเหตุเรื่อง working tree

มีงานที่ **ยังไม่ commit** อยู่ใน tree อยู่แล้ว (ไม่ใช่ของงานนี้):

```
M apps/api/src/modules/comments/comments.service.ts
M apps/api/src/modules/issues/issues.controller.ts
M apps/api/src/modules/issues/issues.service.ts
M apps/web/src/app/[locale]/boards/page.tsx
M apps/web/src/app/[locale]/settings/page.tsx
M apps/web/src/lib/board-api.ts
M apps/web/src/lib/theme.ts
M apps/web/src/messages/en.json
M apps/web/src/messages/th.json
M ไฟล์ Automation/Board ปัจจุบัน
```

- commit ล่าสุด = `810b34e`
- เมื่อเริ่ม commit 1 ต้องระวัง **ไม่ให้กินงานเหล่านี้** — ใช้ `git add` เฉพาะไฟล์ที่เกี่ยวกับ Phase 0
- `ไฟล์ Automation/Board ปัจจุบัน` เป็นไฟล์เดียวที่จะถูกแก้ในงานนี้ (เอกสารนี้)

---

## 17. ขั้นตอนถัดไป

เริ่ม **Phase 0 / Commit 1**:

```
fix(api): add issue lock/unlock endpoints and enforce locked cards
```

- เพิ่ม `PUT /issues/:id/lock` · `PUT /issues/:id/unlock`
- `toResponse()` เพิ่ม `isLocked`, `lockedAt`, `lockedByName`, `lockReason`
- `move()` throw 403 เมื่อการ์ดถูกล็อก
- entity เพิ่ม `lockedAt`, `lockedBy`, `lockSource`, `lockReason`
