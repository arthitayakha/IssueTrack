# Test Data และ Test Environments

## บัญชีทดสอบที่มีใน Local DB

รหัสผ่านของบัญชีทดสอบคือ `123456` ตามข้อมูลปัจจุบันของ local database

| Role | Email | หมายเหตุ |
| --- | --- | --- |
| Admin | `arthitayakha@gmail.com` | Admin หลัก |
| Admin | `admin@gmail.com` | Admin อีกบัญชี |
| Programmer | `programmer@gmail.com` | ตำแหน่ง Frontend |
| Programmer | `b@gmail.com` | ตำแหน่ง Backend |
| Customer | `arthitaya@gmail.com` | สิทธิ์จำกัดตาม Customer |

อย่าใช้ `admin@example.com` หรือ `aom@gmail.com` เป็นบัญชีทดสอบโดยไม่ตรวจสอบฐานข้อมูลก่อน เพราะไม่ใช่บัญชีที่มีอยู่ตามสถานะปัจจุบัน

## ข้อมูลทดสอบที่ควรเตรียม

- Issue ปกติอย่างน้อยหนึ่งรายการ
- Issue ที่มี Comment และ Label
- Issue ที่มีไฟล์แนบ
- Issue ในหลาย Status
- กฎ Automation ที่เปิดและปิดอย่างละหนึ่งรายการ
- Notification ที่อ่านแล้วและยังไม่ได้อ่าน
- ผู้ใช้แต่ละ Role

## Environments

บันทึกอย่างน้อย:

- Browser และ version
- Operating System
- Device หรือ viewport
- API/Web version หรือ commit เมื่อทำ regression
- วันที่และผู้ทดสอบ

ตัวอย่าง:

```text
Chrome 130 / Windows 11 / Desktop
Edge 130 / Windows 11 / Desktop
Safari / iOS 17 / iPhone
Chrome / Android / Mobile
```

## Execution Status

ใช้ค่าเหล่านี้ให้สม่ำเสมอ:

- `Not Start` — ยังไม่ได้ทดสอบ
- `Pass` — ผลจริงตรงกับผลที่คาดหวัง
- `Failed` — ผลจริงไม่ตรงกับผลที่คาดหวัง
- `Blocked` — ทดสอบต่อไม่ได้จาก blocker
- `Retest` — แก้ไขแล้วและรอทดสอบซ้ำ


