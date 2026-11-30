export type RoleName = "admin" | "programmer" | "customer";

export type Permission =
  | "dashboard.own.view"
  | "dashboard.overview.view"
  | "issue.create"
  | "issue.own.view"
  | "issue.all.view"
  | "issue.assigned.view"
  | "issue.detail.view"
  | "issue.own.update"
  | "issue.all.update"
  | "issue.assign"
  | "issue.reassign"
  | "issue.status.update"
  | "issue.delete"
  | "issue.trash.view"
  | "issue.restore"
  | "issue.category.change"
  | "issue.lock"
  | "issue.priority.change"
  | "time.system.view"
  | "time.system.edit"
  | "time.actual.view"
  | "time.actual.edit"
  | "comment.view"
  | "comment.create"
  | "comment.own.update"
  | "comment.own.delete"
  | "comment.all.delete"
  | "user.view"
  | "user.create"
  | "user.update"
  | "user.delete"
  | "app.view"
  | "app.create"
  | "app.update"
  | "app.delete"
  | "system.view"
  | "system.create"
  | "system.update"
  | "system.delete"
  | "company.view"
  | "company.create"
  | "company.update"
  | "company.delete"
  | "category.view"
  | "category.create"
  | "category.update"
  | "category.delete"
  | "category.visibility.update"
  | "status.view"
  | "status.create"
  | "status.update"
  | "status.delete"
  | "priority.view"
  | "priority.create"
  | "priority.update"
  | "priority.delete"
  | "label.view"
  | "label.create"
  | "label.update"
  | "label.delete"
  | "report.view"
  | "report.export"
  | "permission.view"
  | "permission.update"
  | "board.view"
  | "board.column.create"
  | "board.column.update"
  | "board.column.delete"
  | "position.view"
  | "position.create"
  | "position.update"
  | "position.delete"
  | "role.view"
  | "role.create"
  | "role.update"
  | "role.delete"
  | "role.permission.update"
  | "automation.view"
  | "automation.update"
  | "log.view"
  | "log.export";

export const ALL_PERMISSIONS: readonly Permission[] = [
  "dashboard.own.view",
  "dashboard.overview.view",
  "issue.create",
  "issue.own.view",
  "issue.all.view",
  "issue.assigned.view",
  "issue.detail.view",
  "issue.own.update",
  "issue.all.update",
  "issue.assign",
  "issue.reassign",
  "issue.status.update",
  "issue.delete",
  "issue.trash.view",
  "issue.restore",
  "issue.category.change",
  "issue.lock",
  "issue.priority.change",
  "time.system.view",
  "time.system.edit",
  "time.actual.view",
  "time.actual.edit",
  "comment.view",
  "comment.create",
  "comment.own.update",
  "comment.own.delete",
  "comment.all.delete",
  "user.view",
  "user.create",
  "user.update",
  "user.delete",
  "app.view",
  "app.create",
  "app.update",
  "app.delete",
  "system.view",
  "system.create",
  "system.update",
  "system.delete",
  "company.view",
  "company.create",
  "company.update",
  "company.delete",
  "category.view",
  "category.create",
  "category.update",
  "category.delete",
  "category.visibility.update",
  "status.view",
  "status.create",
  "status.update",
  "status.delete",
  "priority.view",
  "priority.create",
  "priority.update",
  "priority.delete",
  "label.view",
  "label.create",
  "label.update",
  "label.delete",
  "report.view",
  "report.export",
  "permission.view",
  "permission.update",
  "board.view",
  "board.column.create",
  "board.column.update",
  "board.column.delete",
  "position.view",
  "position.create",
  "position.update",
  "position.delete",
  "role.view",
  "role.create",
  "role.update",
  "role.delete",
  "role.permission.update",
  "automation.view",
  "automation.update",
  "log.view",
  "log.export",
];

/**
 * Admins get every permission EXCEPT these. `issue.create` is deliberately
 * withheld — "แจ้งปัญหา" is the customer/programmer job; the admin seat triages
 * and assigns on the board instead. The sidebar item AND `/issues/new` both key
 * off that one code, and the API guard honours it too. An explicit deny-list
 * keeps every admin path (frontend fallback, `/permissions/my`, `hasPermission`
 * and the role defaults backfilled on boot) in sync.
 */
export const ADMIN_DENIED_PERMISSIONS: readonly Permission[] = ["issue.create"];

export const ADMIN_PERMISSIONS: readonly Permission[] = ALL_PERMISSIONS.filter(
  (p) => !ADMIN_DENIED_PERMISSIONS.includes(p),
);

export const ROLE_PERMISSIONS: Record<RoleName, readonly Permission[]> = {
  admin: ADMIN_PERMISSIONS,
  programmer: [
    "dashboard.own.view",
    "dashboard.overview.view",
    "issue.create",
    "issue.own.view",
    "issue.assigned.view",
    "issue.detail.view",
    "issue.own.update",
    "issue.all.update",
    "issue.assign",
    "issue.reassign",
    "issue.status.update",
    "issue.delete",
    "issue.trash.view",
    "issue.restore",
    "issue.category.change",
    "issue.priority.change",
    "time.system.view",
    "time.system.edit",
    "time.actual.view",
    "time.actual.edit",
    "comment.view",
    "comment.create",
    "comment.own.update",
    "comment.own.delete",
    "comment.all.delete",
    "board.view",
    "board.column.create",
    "board.column.update",
    "board.column.delete",
    "issue.lock",
  ],
  customer: [
    "dashboard.own.view",
    "issue.create",
    "issue.own.view",
    "issue.assigned.view",
    "issue.detail.view",
    "issue.own.update",
    // permission only — the status where this applies comes from the
    // `issue.customer_delete_status` rule (fallback: entry column), and
    // ownership + status are re-checked server-side before the permanent delete
    "issue.delete",
    "comment.view",
    "comment.create",
    "comment.own.update",
    "comment.own.delete",
    "board.view",
    "board.column.create",
    "board.column.update",
    "board.column.delete",
    "time.actual.view",
    // หน้า `/systems` ของลูกค้า (อ่านอย่างเดียว — เห็นเฉพาะคู่แอป×บริษัทของ
    // ตัวเอง, ดู `apps/viewer-scope.ts`): ดูวันที่หมดอายุ + ชั่วโมง MA คงเหลือ
    // · **จงใจไม่**ใส่ `system.create/update/delete` → ปุ่มเพิ่ม/แก้/ลบ/ต่ออายุ/
    // ซื้อชม. ทุกปุ่มซ่อนอยู่แล้ว และทุก write route คืน 403
    "system.view",
  ],
};

export const ROLE_TEMPLATES: Record<string, readonly Permission[]> = {
  base: [
    "dashboard.own.view",
  ],
  staff: [
    "dashboard.own.view",
    "issue.create",
    "issue.all.view",
    "issue.assigned.view",
    "issue.detail.view",
    "issue.own.update",
    "comment.view",
    "comment.create",
    "comment.own.update",
    "category.view",
    "board.view",
  ],
  manager: [
    "dashboard.own.view",
    "dashboard.overview.view",
    "issue.create",
    "issue.all.view",
    "issue.assigned.view",
    "issue.detail.view",
    "issue.own.update",
    "issue.all.update",
    "issue.assign",
    "issue.reassign",
    "issue.status.update",
    "issue.delete",
    "comment.view",
    "comment.create",
    "comment.own.update",
    "comment.own.delete",
    "comment.all.delete",
    "category.view",
    "board.view",
    "board.column.create",
    "board.column.update",
    "board.column.delete",
    "report.view",
    "report.export",
  ],
  admin: ADMIN_PERMISSIONS,
};

export const ROLE_LABELS: Record<string, string> = {
  admin: "แอดมิน",
  programmer: "โปรแกรมเมอร์",
  customer: "ลูกค้า",
};

export const PERMISSION_LABELS: Record<Permission, string> = {
  "dashboard.own.view": "ดูแดชบอร์ดส่วนตัว",
  "dashboard.overview.view": "ดูภาพรวมแดชบอร์ด",
  "issue.create": "แจ้งปัญหา",
  "issue.own.view": "ดูปัญหาของตัวเอง",
  "issue.all.view": "ดูปัญหาทั้งหมด",
  "issue.assigned.view": "ดูปัญหาที่ได้รับมอบหมาย",
  "issue.detail.view": "ดูรายละเอียดปัญหา",
  "issue.own.update": "แก้ไขปัญหาของตัวเอง",
  "issue.all.update": "แก้ไขปัญหาทั้งหมด",
  "issue.assign": "มอบหมายปัญหา",
  "issue.reassign": "มอบหมายปัญหาใหม่",
  "issue.status.update": "อัปเดตสถานะปัญหา",
  "issue.delete": "ลบปัญหา",
  "issue.trash.view": "ดูรายการยกเลิก",
  "issue.restore": "กู้คืนปัญหา",
  "issue.category.change": "เปลี่ยนหมวดหมู่ปัญหา",
  "issue.lock": "ล็อกปัญหา",
  "issue.priority.change": "เปลี่ยนความสำคัญปัญหา",
  "time.system.view": "ดูเวลาระบบ",
  "time.system.edit": "จับเวลาระบบ",
  "time.actual.view": "ดูเวลาจริง",
  "time.actual.edit": "แก้ไขเวลาจริง",
  "comment.view": "ดูความคิดเห็น",
  "comment.create": "สร้างความคิดเห็น",
  "comment.own.update": "แก้ไขความคิดเห็นของตัวเอง",
  "comment.own.delete": "ลบความคิดเห็นของตัวเอง",
  "comment.all.delete": "ลบความคิดเห็นทั้งหมด",
  "user.view": "ดูผู้ใช้",
  "user.create": "สร้างผู้ใช้",
  "user.update": "แก้ไขผู้ใช้",
  "user.delete": "ลบผู้ใช้",
  "app.view": "ดูแอป",
  "app.create": "สร้างแอป",
  "app.update": "แก้ไขแอป",
  "app.delete": "ลบแอป",
  "system.view": "ดูข้อมูลระบบ",
  "system.create": "สร้างข้อมูลระบบ",
  "system.update": "แก้ไขข้อมูลระบบ",
  "system.delete": "ลบข้อมูลระบบ",
  "company.view": "ดูบริษัท",
  "company.create": "สร้างบริษัท",
  "company.update": "แก้ไขบริษัท",
  "company.delete": "ลบบริษัท",
  "category.view": "ดูหมวดหมู่",
  "category.create": "สร้างหมวดหมู่",
  "category.update": "แก้ไขหมวดหมู่",
  "category.visibility.update": "อัปเดตการมองเห็นหมวดหมู่",
  "category.delete": "ลบหมวดหมู่",
  "status.view": "ดูสถานะ",
  "status.create": "สร้างสถานะ",
  "status.update": "แก้ไขสถานะ",
  "status.delete": "ลบสถานะ",
  "priority.view": "ดูความสำคัญ",
  "priority.create": "สร้างความสำคัญ",
  "priority.update": "แก้ไขความสำคัญ",
  "priority.delete": "ลบความสำคัญ",
  "label.view": "ดูป้ายกำกับ",
  "label.create": "สร้างป้ายกำกับ",
  "label.update": "แก้ไขป้ายกำกับ",
  "label.delete": "ลบป้ายกำกับ",
  "report.view": "ดูรายงาน",
  "report.export": "ส่งออกรายงาน",
  "permission.view": "ดูสิทธิ์",
  "permission.update": "แก้ไขสิทธิ์",
  "board.view": "ดูบอร์ด",
  "board.column.create": "สร้างคอลัมน์ในบอร์ด",
  "board.column.update": "แก้ไขคอลัมน์ในบอร์ด",
  "board.column.delete": "ลบคอลัมน์ในบอร์ด",
  "position.view": "ดูตำแหน่ง",
  "position.create": "สร้างตำแหน่ง",
  "position.update": "แก้ไขตำแหน่ง",
  "position.delete": "ลบตำแหน่ง",
  "role.view": "ดูบทบาท",
  "role.create": "สร้างบทบาท",
  "role.update": "แก้ไขบทบาท",
  "role.delete": "ลบบทบาท",
  "role.permission.update": "แก้ไขสิทธิ์บทบาท",
  "automation.view": "ดูกฎอัตโนมัติ",
  "automation.update": "จัดการกฎอัตโนมัติ",
  "log.view": "ดูประวัติกิจกรรม",
  "log.export": "ส่งออกประวัติกิจกรรม",
};

export const POSITION_TEMPLATES: Record<string, readonly Permission[]> = {
  customer: ROLE_PERMISSIONS.customer,
  staff: ROLE_TEMPLATES.staff,
  manager: ROLE_TEMPLATES.manager,
};

export const PERMISSION_DEPENDENCIES: Record<string, string[]> = {
  "user.create": ["user.view"],
  "user.update": ["user.view"],
  "user.delete": ["user.view"],
  "role.create": ["role.view"],
  "role.update": ["role.view"],
  "role.delete": ["role.view"],
  "position.create": ["position.view"],
  "position.update": ["position.view"],
  "position.delete": ["position.view"],
  "app.create": ["app.view"],
  "app.update": ["app.view"],
  "app.delete": ["app.view"],
  "system.create": ["system.view"],
  "system.update": ["system.view"],
  "system.delete": ["system.view"],
  "company.create": ["company.view"],
  "company.update": ["company.view"],
  "company.delete": ["company.view"],
  "category.create": ["category.view"],
  "category.update": ["category.view"],
  "category.delete": ["category.view"],
  "category.visibility.update": ["category.view"],
  "status.create": ["status.view"],
  "status.update": ["status.view"],
  "status.delete": ["status.view"],
  "priority.create": ["priority.view"],
  "priority.update": ["priority.view"],
  "priority.delete": ["priority.view"],
  "label.create": ["label.view"],
  "label.update": ["label.view"],
  "label.delete": ["label.view"],
  "board.column.create": ["board.view"],
  "board.column.update": ["board.view"],
  "board.column.delete": ["board.view"],
  "comment.create": ["comment.view"],
  "comment.own.update": ["comment.view"],
  "comment.own.delete": ["comment.view"],
  "comment.all.delete": ["comment.view"],
  "issue.own.update": ["issue.own.view"],
  // NOTE: the old `issue.* → issue.all.view` rules (create/delete/assign/
  // reassign/status.update/category.change/priority.change) are gone on
  // purpose — no role template ever satisfied them, and auto-ticking the
  // parent would silently grant "view every issue" (e.g. a customer seeing
  // other people's cards).
  "report.export": ["report.view"],
  "role.permission.update": ["role.view"],
  "permission.update": ["permission.view"],
  "automation.update": ["automation.view"],
  "log.export": ["log.view"],
};

export const ROUTE_ACCESS: Record<string, string> = {
  "dashboard.own.view": "/",
  "board.view": "/boards",
  "comment.view": "/comments",
  "user.view": "/users",
  "permission.update": "/master-data",
  "system.view": "/systems",
  "automation.view": "/automation",
  "report.view": "/reports",
  "log.view": "/logs",
};

export function permissionsForRole(role: string): readonly Permission[] {
  return ROLE_PERMISSIONS[role as RoleName] ?? ROLE_PERMISSIONS.customer;
}

export function roleHasPermission(role: string, permission: Permission): boolean {
  if (role === "admin") return ADMIN_PERMISSIONS.includes(permission);
  return permissionsForRole(role).includes(permission);
}
