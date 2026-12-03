# เทสเคส Matrix — ทุกการกระทำ × ทุกเหตุการณ์ (Wizard Step ① × Step ②)

> **ประเภทเอกสาร:** Manual QA Test Case เชิง matrix — สร้างจากข้อมูลจริงในโค้ด (ไม่ได้เดา)
> **จุดประสงค์:** เลือกเหตุการณ์ 1 รายการใน Step ① แล้ว **เทสทุกการกระทำ** ที่ Step ② แสดงให้เลือก — ฟันธงว่า action ตัวไหน *ใช้ได้ / ทำงานแปลก / ใช้ไม่ได้* เพื่อตัดสินใจ **ลบ action ที่ไม่ควรเก็บ** (เอกสารนี้ไม่แตะโค้ด — การลบค่อยว่ากันหลังรันเทส)
> **แหล่งอ้างอิงโค้ด:** `packages/shared/src/rules.ts` (`RULE_TRIGGERS` / `RULE_ACTIONS` / `INVALID_ACTION_COMBOS` / `MOVE_GUARD_ACTIONS` / `DELETE_GUARD_ACTIONS` / `BOARD_POLICY_ACTIONS` / `RULE_TEMPLATE_ACTIONS` / `UNIQUE_ACTIVE_ACTIONS` / `getPickerActions` / `RULE_ACTION_RECOMMENDATIONS`) · `apps/api/src/modules/rules/rules-engine.service.ts` (`runAction`) · `apps/web/src/components/rules/action-picker.tsx`
> **ขอบเขต:** เหตุการณ์ใน Step ① = **10 รายการ** (ตามที่เห็นจริงใน wizard — รวม 2 เหตุการณ์ MA ใหม่; `board.policy` ก็เป็น trigger แม้ไม่ใช่ event) × **12 template** (แยกเป็น 12 EV — `issue.moved` มี 3 template) × การกระทำที่เห็นจริงใน Step ② ตาม `getPickerActions(trigger, category, template)` — คู่ที่ *ไม่มี* ในเอกสาร = **ถูกซ่อนจาก Step ② โดยเจตนา** (wizard กรองแล้วว่าใช้ไม่ได้ / ซ้ำกับที่ trigger เพิ่งทำไป / unsupported) จึงอยู่นอกขอบเขตการทดสอบ
> **ความสัมพันธ์กับไฟล์เดิม:** `docs/test-cases-rules-and-board.md` (ปรับปรุงให้ตรงโค้ดเช่นกัน) ใช้คู่กับไฟล์นี้ — ไฟล์นี้เป็น matrix แยกต่างหาก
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
