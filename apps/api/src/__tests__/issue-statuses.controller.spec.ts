import { Reflector } from "@nestjs/core";
import { IssueStatusesController } from "../modules/issue-statuses/issue-statuses.controller";
import { PERMISSIONS_KEY } from "../modules/auth/permissions.decorator";
import type { Permission } from "@kanban/shared";

/**
 * "สร้าง/แก้/ลบคอลัมน์ในบอร์ด" ต้องคุมด้วย `board.column.*` — code ที่ผู้ใช้
 * ปลดติ๊กในตารางตำแหน่ง — ควบคู่กับ `status.*` ของหน้า /master-data
 * (RolesGuard เป็น ANY-of อยู่แล้ว) กันไม่ให้ฝั่งใดฝั่งหนึ่งหลุดโดยไม่ตั้งใจ
 */
describe("IssueStatusesController — board.column.* permissions", () => {
  const reflector = new Reflector();
  const proto = IssueStatusesController.prototype as unknown as Record<
    string,
    (...args: unknown[]) => unknown
  >;

  const cases: Array<[string, Permission, Permission]> = [
    ["create", "status.create", "board.column.create"],
    ["reorder", "status.update", "board.column.update"],
    ["update", "status.update", "board.column.update"],
    ["updateActive", "status.update", "board.column.update"],
    ["check", "status.delete", "board.column.delete"],
    ["remove", "status.delete", "board.column.delete"],
  ];

  it.each(cases)(
    "%s accepts both %s and %s",
    (method, masterDataCode, boardCode) => {
      const meta = reflector.get<Permission[]>(PERMISSIONS_KEY, proto[method]);
      expect(meta).toEqual(expect.arrayContaining([masterDataCode, boardCode]));
    },
  );
});
