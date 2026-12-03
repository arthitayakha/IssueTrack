# Test Case Documentation

เอกสาร Test Case ของระบบทั้งหมดอยู่ในโฟลเดอร์นี้เพียงโฟลเดอร์เดียว

## วิธีอ่านเอกสาร

1. เริ่มจาก `00-test-case-guide.md` เพื่อทำความเข้าใจ Test Case, Test Steps และ Test Execution
2. ใช้ไฟล์ `test-cases-*.md` เป็นไฟล์หลักของแต่ละหน้า/ฟังก์ชัน และทดสอบข้อมูลของหน้านั้นจากไฟล์เดียว
3. ใช้ `test-cases-automation-and-board.md` เป็นไฟล์เดียวของ Automation/Rules, Board, Work Session, Trigger/Action Matrix และ Technical Reference

## หลักการรวมข้อมูล

ชุดเอกสารนี้รวมข้อมูลจากเอกสารเดิมและชุดเอกสารที่จัดรูปแบบใหม่เข้าด้วยกัน ไม่ได้เลือกทับกัน:

```text
ข้อมูลใน docs เดิม + ข้อมูลใน docs2 เดิม = ข้อมูลใน docs ปัจจุบัน
```

ถ้า Test Case เดียวกันมีรายละเอียดคนละส่วน ให้ใช้ข้อมูลร่วมกัน เช่น เพิ่ม Test Steps, Test Data และ Expected Result ให้ครบ ไม่ลบรายละเอียดเดิม เคสของหน้าเดียวกันจะอยู่ในไฟล์เดียว ไม่แยกเป็นไฟล์สรุปซ้ำอีกชุด

## สถานะเอกสาร

- `test-cases-auth-and-permissions.md` เป็นไฟล์เดียวของ Login, Profile, Password และ Permissions
- `test-cases-issues-and-reports.md` เป็นไฟล์เดียวของ Issue, Comment, Label, Attachment และ Reports
- `test-cases-master-data.md` เป็นไฟล์เดียวของข้อมูลหลัก
- `test-cases-automation-and-board.md` เป็นไฟล์เดียวของ Automation/Rules, Board, Work Session และรายละเอียด Trigger/Action
- `test-cases-notifications.md`, `test-cases-systems.md` และ `test-cases-ui-i18n.md` เป็นไฟล์หลักของหน้าตามชื่อ
- `00-test-case-guide.md` และ `10-test-data-and-environments.md` เป็นเอกสารกลาง ไม่ใช่ Test Case ของหน้าซ้ำ
- ค่าเริ่มต้นของ Test Case ที่ยังไม่ได้ทดสอบคือ `Not Start`
- `Pass`, `Failed`, `Blocked` และ `Retest` ใช้เมื่อมีการ Execute จริง

