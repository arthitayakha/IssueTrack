# คู่มือการเขียน Test Case

เอกสารนี้อธิบายวิธีคิดและบันทึก Test Case สำหรับ Kanban Issue Tracker ก่อนอ่านเอกสาร Test Case ของแต่ละฟังก์ชัน

## Test Case คืออะไร

Test Case คือกรณีทดสอบหนึ่งกรณีที่บอกว่าเราจะตรวจสอบพฤติกรรมใดของระบบ โดยระบุเงื่อนไขก่อนเริ่ม ข้อมูล ขั้นตอน และผลลัพธ์ที่คาดหวัง

หนึ่งแถวหรือหนึ่งรายการควรแทน **หนึ่งสิ่งที่ต้องการยืนยัน** เช่น Login สำเร็จ หรือสร้าง Issue โดยไม่กรอกหัวข้อ

## Test Case กับ Test Execution

- **Test Case** = สิ่งที่ควรทดสอบ
- **Test Execution** = ผลเมื่อมีคนนำ Test Case ไปทดสอบจริง

Test Case เดียวกันสามารถ Execute หลายครั้งบน Chrome, Edge, iOS หรือ Android ได้ จึงใช้ `Test Case ID` เดิม แต่บันทึก Tester, วันที่, Environment, Actual Result และ Status แยกกัน

## ฟิลด์มาตรฐาน

| Field | ความหมาย |
| --- | --- |
| Test Case ID | รหัส เช่น `AUTH_LOGIN_001` |
| Test Function | หมวดหรือฟังก์ชัน เช่น Authentication |
| Test Title | ชื่อสั้นและชัดเจน |
| Description | สิ่งที่ต้องการตรวจสอบ |
| Pre-condition | สิ่งที่ต้องพร้อมก่อนเริ่ม |
| Test Steps | ขั้นตอนที่ทำตามได้ทีละข้อ |
| Test Data | บัญชีหรือข้อมูลที่ใช้ |
| Expected Result | ผลลัพธ์ที่ระบบควรแสดงหรือทำ |
| Actual Result | ผลที่เกิดขึ้นจริงเมื่อ Execute |
| Status | `Not Start`, `Pass`, `Failed`, `Blocked`, `Retest` |
| Severity | ความรุนแรงหากพบปัญหา |
| Priority | ความสำคัญในการทดสอบหรือแก้ไข |
| Environment | Browser, OS หรืออุปกรณ์ |
| Note | Bug ID หรือข้อมูลเพิ่มเติม |

## วิธีคิด Test Case

ทุกฟังก์ชันควรพิจารณาอย่างน้อย 4 แบบ:

1. **Normal case**: ข้อมูลถูกต้องและใช้งานสำเร็จ
2. **Negative case**: ข้อมูลผิด ข้อมูลไม่ครบ หรือทำผิดลำดับ
3. **Permission case**: Role ที่ไม่มีสิทธิ์พยายามใช้งาน
4. **Boundary/environment case**: ค่าขอบเขต Browser อุปกรณ์ หรือสถานะพิเศษ

ตัวอย่างฟังก์ชันสร้าง Issue:

```text
ISSUE_CREATE_001  สร้าง Issue ด้วยข้อมูลครบถ้วน
ISSUE_CREATE_002  สร้าง Issue โดยไม่กรอกหัวข้อ
ISSUE_CREATE_003  ผู้ใช้ไม่มีสิทธิ์สร้าง Issue
ISSUE_CREATE_004  กรอกค่าที่ยาวถึงขีดจำกัด
```

## ตัวอย่างหนึ่ง Test Case

| Field | ตัวอย่าง |
| --- | --- |
| ID | `AUTH_LOGIN_001` |
| Title | Login ด้วยข้อมูลที่ถูกต้อง |
| Pre-condition | มีบัญชีผู้ใช้และอยู่ที่หน้า Login |
| Steps | 1. เปิดหน้า Login<br>2. กรอกอีเมลที่ถูกต้อง<br>3. กรอกรหัสผ่านที่ถูกต้อง<br>4. กดปุ่ม Login |
| Test Data | บัญชีทดสอบที่มีอยู่ใน `10-test-data-and-environments.md` |
| Expected | Login สำเร็จและไปยังหน้าหลัก/บอร์ด |
| Initial status | `Not Start` |

## วิธีตัดสินผลการ Execute

- `Pass`: Actual Result ตรงกับ Expected Result
- `Failed`: Actual Result ไม่ตรงกับ Expected Result
- `Blocked`: ทดสอบต่อไม่ได้เพราะระบบหรือข้อมูลอื่นขัดข้อง
- `Retest`: แก้ไขแล้วและต้องทดสอบซ้ำ
- `Not Start`: ยังไม่มีการ Execute

ถ้า Failed ให้บันทึก Actual Result ที่สังเกตได้จริง พร้อม Bug ID ใน Note อย่าเขียนเพียงว่า “ไม่ผ่าน”

## หลักการเขียน Test Steps

เขียนหนึ่งการกระทำต่อหนึ่งลำดับ และใช้คำกริยาที่ผู้ทดสอบทำตามได้จริง เช่น:

```text
1. เปิดหน้า Login
2. กรอกอีเมลที่ถูกต้อง
3. กรอกรหัสผ่านที่ถูกต้อง
4. กดปุ่ม Login
```

หลีกเลี่ยงขั้นตอนที่กว้างเกินไป เช่น “ทดสอบระบบ” หรือ “ตรวจสอบว่าทำงานได้” ให้ระบุว่าต้องเปิดหน้าไหน กดปุ่มใด กรอกข้อมูลอะไร และตรวจสอบจุดใด

## ระดับ Severity และ Priority

- `Critical`: ระบบหลักใช้ไม่ได้หรือมีความเสี่ยงด้านสิทธิ์/ข้อมูล
- `Major`: ฟังก์ชันสำคัญผิดพลาดแต่ยังมีทางทำงานอื่น
- `Minor`: ฟังก์ชันรองหรือการแสดงผลมีปัญหา
- `Trivial`: ความผิดพลาดเล็กน้อย เช่น ข้อความหรือระยะห่าง

Priority ระบุลำดับที่ควรจัดการ เช่น `High`, `Medium`, `Low` ไม่จำเป็นต้องเท่ากับ Severity เสมอไป


