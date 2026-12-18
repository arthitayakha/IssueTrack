import { Reflector } from "@nestjs/core";
import { LabelsController } from "../modules/labels/labels.controller";
import { PERMISSIONS_KEY } from "../modules/auth/permissions.decorator";
import type { Permission } from "@kanban/shared";

/**
 * ปุ่ม "+ สร้างป้าย" ในป๊อปอัพการ์ดต้องใช้ได้กับคนแก้การ์ด (programmer) —
 * API ต้องรับ `issue.all.update` ควบคู่กับ `label.*` ของหน้า /labels
 * (RolesGuard เป็น ANY-of) กันไม่ให้ปุ่มโชว์แต่กดแล้ว 403
 */
describe("LabelsController — create/edit from the card popup", () => {
  const reflector = new Reflector();
  const proto = LabelsController.prototype as unknown as Record<
    string,
    (...args: unknown[]) => unknown
  >;

  const cases: Array<[string, Permission]> = [
    ["create", "label.create"],
    ["update", "label.update"],
    ["updateActive", "label.update"],
    ["check", "label.delete"],
    ["remove", "label.delete"],
  ];

  it.each(cases)(
    "%s accepts both %s and issue.all.update",
    (method, masterDataCode) => {
      const meta = reflector.get<Permission[]>(PERMISSIONS_KEY, proto[method]);
      expect(meta).toEqual(
        expect.arrayContaining([masterDataCode, "issue.all.update"]),
      );
    },
  );
});
