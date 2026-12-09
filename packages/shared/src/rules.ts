export type RuleFieldType =
  | "status"
  | "priority"
  | "user"
  | "position"
  | "role"
  | "label"
  | "category"
  | "text"
  | "number"
  | "boolean";

export type RuleOperator =
  | "="
  | "!="
  | ">"
  | ">="
  | "<"
  | "<="
  | "in"
  | "not_in"
  | "contains"
  | "not_contains"
  | "is_empty"
  | "is_not_empty";

export interface RuleFieldTypeDef {
  operators: RuleOperator[];
  many: boolean;
  numeric?: boolean;
}

export const RULE_FIELD_TYPES: Record<RuleFieldType, RuleFieldTypeDef> = {
  status: { operators: ["=", "!=", "in", "not_in"], many: false },
  priority: { operators: ["=", "!=", "in", "not_in"], many: false },
  user: { operators: ["=", "!=", "in", "not_in"], many: false },
  position: { operators: ["=", "!=", "in", "not_in"], many: false },
  role: { operators: ["=", "!=", "in", "not_in"], many: false },
  category: { operators: ["=", "!=", "in", "not_in"], many: false },
  label: { operators: ["contains", "not_contains", "is_empty", "is_not_empty"], many: true },
  text: { operators: ["=", "!=", "contains", "not_contains", "is_empty", "is_not_empty"], many: false },
  number: { operators: ["=", "!=", ">", ">=", "<", "<="], many: false, numeric: true },
  boolean: { operators: ["=", "!="], many: false },
};

/** Field types the wizard renders as a dropdown — the rest are free text / number inputs. */
const DROPDOWN_FIELD_TYPES: RuleFieldType[] = [
  "status",
  "priority",
  "category",
  "user",
  "position",
  "role",
  "label",
];

export function isDropdownFieldType(type: RuleFieldType): boolean {
  return DROPDOWN_FIELD_TYPES.includes(type);
}

export interface RuleFieldDef {
  key: string;
  type: RuleFieldType;
  contextKey: string;
}

export interface RuleCondition {
  field: string;
  operator: RuleOperator;
  value: unknown;
  position?: number;
  /** Human-readable value resolved by the API for list rendering. */
  displayValue?: string;
}

export interface RuleTemplateSlotDef {
  name: string;
  field: string;
  type: RuleFieldType;
  /** Force a value before step ② — number slots are optional by default. */
  required?: boolean;
}

export interface RuleTemplateDef {
  key: string;
  text: { th: string; en: string };
  slots: RuleTemplateSlotDef[];
}

export interface RuleTriggerDef {
  key: string;
  category: string;
  phase: "mvp" | "planned";
  label: { th: string; en: string };
  fields: RuleFieldDef[];
  templates: RuleTemplateDef[];
}

/** A variable that can be dropped into a free-text message (auto-comment). */
export interface RulePlaceholder {
  token: string;
  label: { th: string; en: string };
}

export type RuleActionStatus = "supported" | "unsupported";

export interface RuleActionDef {
  key: string;
  category: string;
  status: RuleActionStatus;
  label: { th: string; en: string };
  description: { th: string; en: string };
  configSchema?: Record<string, { type: string; required?: boolean; maxLength?: number }>;
}

export interface RuleDto {
  id: number;
  name: string;
  triggerKey: string;
  templateKey: string | null;
  category: string;
  actionKey: string;
  actionConfig: Record<string, unknown>;
  /** Human-readable action config values, keyed like actionConfig. */
  actionConfigDisplay?: Record<string, string>;
  conditions: RuleCondition[];
  isActive: boolean;
  stopOnError: boolean;
  createdBy: number | null;
  createdAt: string;
  updatedAt: string;
}

/** Who changed a rule and how (audit log behind GET /rules/activity). */
export interface RuleActivityDto {
  id: number;
  /** "rule.created" | "rule.updated" | "rule.deleted" */
  action: string;
  ruleId: number | null;
  ruleName: string | null;
  actorId: number | null;
  actorName: string | null;
  actorRole: string | null;
  createdAt: string;
}

export interface RuleContext {
  [key: string]: unknown;
}

export interface RuleTriggerCategoryDef {
  key: string;
  label: { th: string; en: string };
}

export const RULE_TRIGGER_CATEGORIES: RuleTriggerCategoryDef[] = [
  { key: "card_move", label: { th: "ย้าย & มอบหมายการ์ด", en: "Move & Assign" } },
  { key: "card_change", label: { th: "สร้าง · แก้ไข · ลบการ์ด", en: "Create · Edit · Delete" } },
  // The "content" trigger tab is gone — comment/file triggers were retired;
  // the action category of the same key still holds comment/delete/restore.
  { key: "timing", label: { th: "จับเวลา", en: "Time Tracking" } },
  // display policies — "when the board lists cards", never fired as an event
  { key: "board_policy", label: { th: "บอร์ด", en: "Board" } },
  // MA hours running out is charged outside the card lifecycle: the bell fires
  // it after a time entry. Contract expiry is a separate signal — neither one
  // stands for the other, and each has its own rule + master-data label.
  { key: "ma", label: { th: "ชั่วโมง MA", en: "MA Hours" } },
];

export const RULE_TRIGGERS: RuleTriggerDef[] = [
  /**
   * Fired by `MaUsageService.checkAndNotify()` right after the MA-depleted
   * bell/email (once per exhaustion episode). It has no conditions — the
   * trigger itself IS the condition — and its job is to let an admin attach
   * a master-data label (action `issue.add_label`) so the board can show that
   * label's own name/colour on the card. Nothing here names a label.
   */
  {
    key: "ma.depleted",
    category: "ma",
    phase: "mvp",
    label: { th: "ชั่วโมง MA หมดแล้ว", en: "MA hours exhausted" },
    fields: [],
    templates: [
      {
        key: "ma_depleted_any",
        text: { th: "เมื่อชั่วโมง MA หมด", en: "When MA hours run out" },
        slots: [],
      },
    ],
  },
  /**
   * Contract expiry, kept SEPARATE from `ma.depleted`: buying hours never
   * changes the due date, so it cannot clear this label — only a renewal can.
   * Fired once when a pair reaches its expiry day; the label stays until a
   * renewal pushes the date forward (a policy read at query time as well).
   */
  {
    key: "ma.expired",
    category: "ma",
    phase: "mvp",
    label: { th: "MA หมดอายุ", en: "MA contract expired" },
    fields: [],
    templates: [
      {
        key: "ma_expired_any",
        text: { th: "เมื่อสัญญา MA หมดอายุ", en: "When the MA contract expires" },
        slots: [],
      },
    ],
  },
  {
    key: "issue.moved",
    category: "card_move",
    phase: "mvp",
    label: { th: "การ์ดถูกลาก", en: "Card moved" },
    fields: [
      { key: "to_status", type: "status", contextKey: "toStatusId" },
      { key: "actor_role", type: "role", contextKey: "actorRole" },
    ],
    templates: [
      { key: "moved_to", text: { th: "เมื่อการ์ดถูกลากไปยัง {status}", en: "When a card is moved to {status}" }, slots: [{ name: "status", field: "to_status", type: "status" }] },
      // slot-less so the "one step at a time" guard can be phrased as a plain
      // "whenever a card is moved" rule instead of naming a status
      { key: "moved_any", text: { th: "เมื่อมีการย้ายการ์ด", en: "When a card is moved" }, slots: [] },
    ],
  },
  {
    key: "issue.assigned",
    category: "card_move",
    phase: "mvp",
    label: { th: "การ์ดถูกมอบหมาย", en: "Card assigned" },
    fields: [
      { key: "to_assignee", type: "position", contextKey: "assigneePositionId" },
      { key: "actor_role", type: "role", contextKey: "actorRole" },
    ],
    templates: [
      { key: "assigned_to", text: { th: "เมื่อการ์ดถูกมอบหมายให้ {position}", en: "When a card is assigned to {position}" }, slots: [{ name: "position", field: "to_assignee", type: "position" }] },
    ],
  },
  {
    key: "issue.created",
    category: "card_change",
    phase: "mvp",
    label: { th: "สร้างการ์ดใหม่", en: "Card created" },
    fields: [
      { key: "status", type: "status", contextKey: "toStatusId" },
      { key: "priority", type: "priority", contextKey: "priorityId" },
      { key: "category", type: "category", contextKey: "categoryId" },
      { key: "reporter", type: "user", contextKey: "reporterId" },
      { key: "actor_role", type: "role", contextKey: "actorRole" },
    ],
    templates: [
      // status-less so the landing status can be configured as a rule
      // (e.g. "new card → move to X") instead of being hard-coded.
      { key: "created_any", text: { th: "เมื่อมีการ์ดใหม่ถูกสร้าง", en: "When a new card is created" }, slots: [] },
    ],
  },
  // Comment / file triggers were removed — notifications and activity logs
  // still run on those events, but there is no automation hook any more.
  // Title / description change triggers were removed — the wizard sentences
  // were unused and the matching engine hooks are gone with them.
  {
    key: "issue.priority_changed",
    category: "card_change",
    phase: "planned",
    label: { th: "เปลี่ยนความสำคัญ", en: "Priority changed" },
    fields: [
      { key: "priority", type: "priority", contextKey: "newValue" },
      { key: "old_priority", type: "priority", contextKey: "oldValue" },
    ],
    templates: [
      { key: "priority_changed_to", text: { th: "เมื่อความสำคัญเป็น {priority}", en: "When the priority is {priority}" }, slots: [{ name: "priority", field: "priority", type: "priority" }] },
    ],
  },
  {
    key: "issue.category_changed",
    category: "card_change",
    phase: "planned",
    label: { th: "เปลี่ยนหมวดหมู่", en: "Category changed" },
    fields: [
      { key: "category", type: "category", contextKey: "newValue" },
      { key: "old_category", type: "category", contextKey: "oldValue" },
    ],
    templates: [
      { key: "category_changed_to", text: { th: "เมื่อหมวดหมู่เป็น {category}", en: "When the category is {category}" }, slots: [{ name: "category", field: "category", type: "category" }] },
    ],
  },
  // Soft-delete / restore triggers were removed for the same reason — the
  // recycle bin stays a plain data operation, not an automation event.
  {
    key: "work_session.started",
    category: "timing",
    phase: "mvp",
    label: { th: "เริ่มจับเวลา", en: "Timer started" },
    fields: [
      { key: "status", type: "status", contextKey: "toStatusId" },
      { key: "assignee", type: "user", contextKey: "actorId" },
    ],
    templates: [
      { key: "timer_started", text: { th: "เมื่อเริ่มจับเวลา", en: "When the timer starts" }, slots: [] },
    ],
  },
  {
    key: "work_session.stopped",
    category: "timing",
    phase: "mvp",
    label: { th: "หยุดจับเวลา", en: "Timer stopped" },
    fields: [
      { key: "status", type: "status", contextKey: "fromStatusId" },
      { key: "duration", type: "number", contextKey: "durationMinutes" },
    ],
    templates: [
      { key: "timer_stopped", text: { th: "เมื่อหยุดจับเวลา", en: "When the timer stops" }, slots: [] },
    ],
  },
  {
    // a display *policy*, not an event — nothing ever fires this key; the
    // daily 09:00 sweep (stale-cards.service) rings the bell and the board /
    // folder draw a red border from the active rules of its action
    // (staleRules). The sentence carries the status and the day count so the
    // generated rule name reads complete.
    key: "board.policy",
    category: "board_policy",
    phase: "mvp",
    label: { th: "การ์ดค้างในสถานะ", en: "Cards sitting in a status" },
    fields: [
      { key: "status", type: "status", contextKey: "toStatusId" },
      { key: "days", type: "number", contextKey: "staleDays" },
    ],
    templates: [
      {
        key: "stale_in_status",
        text: {
          th: "การ์ดในสถานะ {status} ที่ค้างอยู่เกิน {days} วัน",
          en: "Cards in {status} that sit for more than {days} days",
        },
        slots: [
          { name: "status", field: "status", type: "status" },
          // number slots are optional by default — this one carries the policy
          { name: "days", field: "days", type: "number", required: true },
        ],
      },
    ],
  },
];

export const RULE_ACTION_CATEGORIES: Array<{ key: string; label: { th: string; en: string } }> = [
  { key: "card", label: { th: "การ์ด & สถานะ", en: "Cards & Status" } },
  { key: "labels", label: { th: "ป้าย & หมวด & ลำดับ", en: "Labels, Categories & Priority" } },
  { key: "time", label: { th: "เวลา", en: "Time" } },
  { key: "content", label: { th: "เนื้อหา", en: "Content" } },
  { key: "display", label: { th: "การแสดงผล", en: "Display" } },
];

export const RULE_ACTIONS: RuleActionDef[] = [
  // ── card & status ───────────────────────────────────────────────
  {
    key: "issue.lock",
    category: "card",
    status: "supported",
    label: { th: "ล็อกการ์ด", en: "Lock card" },
    description: { th: "ล็อกการ์ดนี้เพื่อไม่ให้แก้ไขหรือลากย้าย", en: "Lock the card so it cannot be edited or moved" },
    // no configSchema on purpose — the old `reason` field is removed (user: "ไม่ต้อง
    // มีใส่เหตุผล ทุกอันเลย"); clicking the card now just selects it, nothing expands.
    // The engine never read `config.reason` (actionConfig is free-form JSON), so no
    // API/migration/test change; i18n keys + param-labels case stay per the keep-keys rule.
  },
  {
    key: "issue.move_status",
    category: "card",
    status: "supported",
    label: { th: "ย้ายการ์ดไปสถานะอื่น", en: "Move card to a status" },
    description: { th: "ย้ายการ์ดไปยังสถานะที่กำหนดโดยอัตโนมัติ", en: "Automatically move the card to a chosen status" },
    configSchema: { targetStatus: { type: "status", required: true } },
  },
  {
    // the same shape as `issue.move_step_only`: a switch read before the move,
    // not a per-event action. The gated column is picked in STEP ① ("เมื่อการ์ด
    // ถูกย้ายไปยัง …") so the wizard has a single status dropdown; the same
    // parser feeds the board's drop preview and `IssuesService.move()`. Rules
    // seeded before that change kept their status in `actionConfig.status` —
    // the parser still falls back to it so the existing gate does not vanish.
    key: "issue.require_task_type",
    category: "card",
    status: "supported",
    label: { th: "บังคับเลือกประเภทงานก่อนลาก", en: "Require a task type before moving" },
    description: {
      th: "เปิดกฎนี้แล้วการ์ดในสถานะที่เลือกในขั้นที่ ① จะลากไปสถานะไหนไม่ได้เลย จนกว่าจะเลือกประเภทงาน (บั๊ก / MA / Requirement) ที่รายละเอียดการ์ด — pause กฎเมื่อไหร่ก็ลากได้ตามเดิม",
      en: "While this rule is on, cards in the status picked in step ① cannot be dragged anywhere until a task type (Bug / MA / Requirement) is set in the card detail — pause the rule to drag freely again",
    },
    // No configSchema — the status comes from step ①'s condition.
  },
  {
    // A read-at-delete-time switch, not an event reaction: the status where a
    // customer may PERMANENTLY delete their own card is picked in STEP ① (the
    // `to_status` condition), like the task-type gate, so the board's delete
    // button and `IssuesService.remove()` can never disagree. Pause the rule
    // (or have none) and the entry column is used again — fail-safe. The
    // permission itself stays `issue.delete`; this only picks the status.
    // A hidden switch, like `issue.customer_edit_status`: the status lives in
    // the DB (rule 166 locally) and RulesEngineService reads it at delete time,
    // but the wizard never offers it as a create/edit action.
    key: "issue.customer_delete_status",
    category: "card",
    status: "unsupported",
    label: { th: "กำหนดสถานะที่ลูกค้าลบงานได้", en: "Set status where customers may delete" },
    description: {
      th: "ลูกค้าลบงานตัวเองได้ถาวรเฉพาะงานที่อยู่ในสถานะที่เลือกไว้ในขั้นที่ ① (เมื่อการ์ดถูกลากไปยัง ...) — สถานะอื่นลบไม่ได้, pause กฎเมื่อไหร่กลับไปใช้คอลัมน์แรกตามเดิม",
      en: "Customers may permanently delete their own cards only in the status picked in step ① (when a card is moved to ...) — other statuses are refused; pause the rule to fall back to the first column",
    },
    // No configSchema — the status comes from step ①'s `to_status` condition
    // (just like the status lock), so the wizard has a single dropdown.
  },
  {
    // Same read-at-write shape as `issue.customer_delete_status`, but scoped
    // to EDITING: the status where a customer may change the title /
    // description of their own card is picked in STEP ① (the `to_status`
    // condition), so this switch can move independently of the delete one.
    // Pausing it falls back to the entry column — fail-safe, never "anywhere".
    // A hidden switch: the status lives in the DB (seeded by migration) and
    // RulesEngineService reads it at edit time, but the wizard never offers it
    // as a create/edit action — same stance as `issue.unlock` (unsupported).
    key: "issue.customer_edit_status",
    category: "card",
    status: "unsupported",
    label: { th: "กำหนดสถานะที่ลูกค้าแก้หัวข้อ/คำอธิบายได้", en: "Set status where customers may edit title/description" },
    description: {
      th: "ลูกค้าแก้หัวข้อและคำอธิบายของงานตัวเองได้เฉพาะงานที่อยู่ในสถานะที่เลือกไว้ในขั้นที่ ① (เมื่อการ์ดถูกลากไปยัง ...) — สถานะอื่นแก้ไม่ได้, pause กฎเมื่อไหร่กลับไปใช้คอลัมน์แรกตามเดิม",
      en: "Customers may edit the title and description of their own cards only in the status picked in step ① (when a card is moved to ...) — other statuses are refused; pause the rule to fall back to the first column",
    },
    // No configSchema — the status comes from step ①'s `to_status` condition.
  },
  {
    // acts as an on/off switch, not a per-event action: while any rule with
    // this key is active the server refuses a drag that skips a column, and
    // pausing it brings free dragging back. Its conditions are ignored on
    // purpose — the board's preview and the server's check share one flag.
    key: "issue.move_step_only",
    category: "card",
    status: "supported",
    label: { th: "บังคับลากทีละคอลัมน์", en: "Only allow moving one column at a time" },
    description: {
      th: "เปิดกฎนี้แล้วลากการ์ดได้เฉพาะคอลัมน์ที่อยู่ติดกัน (ไปข้างหน้า/ถอยหลัง 1 ขั้น ลากข้ามไม่ได้) — ปิดกฎนี้เมื่ออยากให้ลากไปสถานะไหนก็ได้",
      en: "While this rule is on, cards can only be dragged to the adjacent column (one step forward or back, no skipping) — pause it to drag a card to any status again",
    },
  },
  {
    key: "issue.assign",
    category: "card",
    status: "supported",
    label: { th: "มอบหมายการ์ด", en: "Assign card" },
    description: { th: "มอบหมายการ์ดให้ผู้ที่ถือตำแหน่งที่เลือก", en: "Assign the card to whoever holds the chosen position" },
    configSchema: { position: { type: "position", required: true } },
  },
  {
    key: "issue.unassign",
    category: "card",
    status: "supported",
    label: { th: "ถอดมอบหมาย", en: "Unassign card" },
    description: { th: "ลบผู้รับผิดชอบออกจากการ์ด", en: "Remove the assignee from the card" },
  },
  {
    key: "issue.open_analysis",
    category: "card",
    status: "supported",
    label: { th: "เปิดให้กรอก วิเคราะห์/สาเหตุ", en: "Open analysis / cause field" },
    description: {
      th: "ปลดล็อกให้กรอกฟิลด์วิเคราะห์/สาเหตุ ตอนที่เหตุการณ์นี้เกิดขึ้น (เช่น ตอนการ์ดถูกกลากไปยังสถานะที่เลือกไว้ในขั้นที่ 1)",
      en: "Unlock the analysis/cause field when this event happens (e.g. when the card is moved to the status picked in step 1)",
    },
  },
  {
    key: "issue.open_resolution",
    category: "card",
    status: "supported",
    label: { th: "เปิดให้กรอก การแก้ไข", en: "Open resolution field" },
    description: {
      th: "ปลดล็อกให้กรอกฟิลด์การแก้ไข ตอนที่เหตุการณ์นี้เกิดขึ้น (เช่น ตอนการ์ดถูกกลากไปยังสถานะที่เลือกไว้ในขั้นที่ 1)",
      en: "Unlock the resolution field when this event happens (e.g. when the card is moved to the status picked in step 1)",
    },
  },

  // ── labels, categories & priority ───────────────────────────────
  {
    key: "issue.add_label",
    category: "labels",
    status: "supported",
    label: { th: "เพิ่มป้ายกำกับ", en: "Add label" },
    description: { th: "เพิ่มป้ายกำกับให้การ์ด", en: "Add a label to the card" },
    configSchema: { label: { type: "label", required: true } },
  },
  {
    key: "issue.remove_label",
    category: "labels",
    status: "supported",
    label: { th: "ลบป้ายกำกับ", en: "Remove label" },
    description: { th: "เอาป้ายกำกับออกจากการ์ด", en: "Remove a label from the card" },
    configSchema: { label: { type: "label", required: true } },
  },
  {
    key: "issue.set_category",
    category: "labels",
    status: "supported",
    label: { th: "เปลี่ยนหมวดหมู่", en: "Set category" },
    description: { th: "เปลี่ยนหมวดหมู่ของการ์ด", en: "Change the card category" },
    configSchema: { category: { type: "category", required: true } },
  },
  {
    key: "issue.set_priority",
    category: "labels",
    status: "supported",
    label: { th: "เปลี่ยนความสำคัญ", en: "Set priority" },
    description: { th: "เปลี่ยนระดับความสำคัญของการ์ด", en: "Change the card priority" },
    configSchema: { priority: { type: "priority", required: true } },
  },

  // ── time ────────────────────────────────────────────────────────
  // Time tracking is rule-driven: these actions are what turns a drag into a
  // start/stop/reset of the card's timer (the card itself has no buttons).
  {
    key: "work_session.start",
    category: "time",
    status: "supported",
    label: { th: "เริ่มจับเวลา", en: "Start timer" },
    description: {
      th: "เริ่มจับเวลาให้การ์ด (ข้ามไปถ้ามีช่วงเวลาที่กำลังวิ่งอยู่แล้ว) — มักใช้คู่กับเงื่อนไข “ลากเข้าสถานะ …”",
      en: "Start timing the card (skipped when a session is already running) — usually paired with a “moved into status …” condition",
    },
  },
  {
    key: "work_session.stop",
    category: "time",
    status: "supported",
    label: { th: "หยุดจับเวลา", en: "Stop timer" },
    description: {
      th: "หยุดจับเวลาของการ์ดและบวกรวมเข้ายอดสะสม (ข้ามถ้ายังไม่ได้เริ่ม) — มักใช้คู่กับเงื่อนไข “ลากออกจากสถานะ …”",
      en: "Stop the card's timer and add it to the accumulated total (skipped when nothing is running) — usually paired with a “moved away from status …” condition",
    },
  },
  {
    key: "work_session.reset",
    category: "time",
    status: "supported",
    label: { th: "รีเซ็ตเวลา", en: "Reset time" },
    description: {
      th: "ล้างเวลาทั้งหมดของการ์ด — ลบช่วงเวลาที่เคยจับทั้งยอดสะสมเป็น 0 (เช่น เมื่อออกจากสถานะ “เสร็จสิ้น” แล้วงานถูกตีกลับ)",
      en: "Wipe the card's time — deletes every recorded session and resets the total to 0 (e.g. when leaving the “done” status after a rejected fix)",
    },
  },
  {
    key: "issue.allow_time_entry",
    category: "time",
    status: "supported",
    label: { th: "อนุญาตกรอกเวลาจริง", en: "Allow actual time entry" },
    description: {
      th: "เปิดช่องกรอก “เวลาแก้ไขจริง” ให้การ์ดตามเงื่อนไขที่กำหนด (การย้าย/สร้างการ์ดจะล็อกกลับอัตโนมัติ)",
      en: "Unlock the “actual fix time” field for the card where the conditions match (moving/creating the card re-locks it automatically)",
    },
  },
  {
    key: "issue.set_time",
    category: "time",
    status: "unsupported",
    label: { th: "ตั้งเวลาแก้ไขจริง", en: "Set actual fix time" },
    description: {
      th: "บันทึกเวลาที่ใช้แก้ไขจริงจากนาฬิกาจับเวลา — ยังไม่เปิดใช้",
      en: "Record the actual fix time from the timer — parked until the time model is settled",
    },
  },

  // ── content ─────────────────────────────────────────────────────
  {
    key: "issue.comment",
    category: "content",
    status: "supported",
    label: { th: "เพิ่มคอมเมนต์อัตโนมัติ", en: "Add a comment" },
    description: { th: "โพสต์คอมเมนต์ในการ์ดให้อัตโนมัติ", en: "Post a comment on the card automatically" },
    configSchema: { text: { type: "text", required: true, maxLength: 1000 } },
  },
  {
    key: "issue.delete",
    category: "content",
    status: "supported",
    label: { th: "ลบการ์ด", en: "Delete card" },
    description: { th: "ย้ายการ์ดไป \"ยกเลิก\" (กู้คืนได้)", en: "Move the card to Cancelled (recoverable)" },
  },
  {
    key: "issue.restore",
    category: "content",
    status: "supported",
    label: { th: "กู้คืนการ์ด", en: "Restore card" },
    description: { th: "กู้คืนการ์ดจาก \"ยกเลิก\"", en: "Restore the card from Cancelled" },
  },
  // ── display policy ──────────────────────────────────────────────
  {
    // policy, not an event: only ever paired with the `board.policy` trigger
    // (isActionCompatible). Two consumers read the active rules of this key
    // — the sentence's status + days:
    //   * the daily 09:00 sweep (stale-cards.service) notifies the assignee
    //     and every admin every day until the card reaches เสร็จสิ้น (moving
    //     the card restarts the day count);
    //   * the board/folder draw a red border on the card (move-policy's
    //     staleRules + statusChangedAt in the payload).
    // Nothing is hidden or deleted — the table shows every card too.
    key: "issue.notify_stale",
    category: "display",
    status: "supported",
    label: { th: "แจ้งเตือน + ตีกรอบการ์ดค้าง", en: "Notify & flag stale cards" },
    description: {
      th: "เมื่อการ์ดค้างในสถานะเกินจำนวนวันที่กำหนด — ตีกรอบแดงที่บอร์ด/โฟลเดอร์ และแจ้งผู้รับผิดชอบ + แอดมินทุกวัน 09:00 จนกว่าจะปิดงานเป็นเสร็จสิ้น (ถ้าย้ายสถานะจะเริ่มนับใหม่) ไม่มีการลบข้อมูล",
      en: "Once a card sits in the status past the chosen days — draws a red border on the board/folder and notifies the assignee + every admin daily at 09:00 until the card reaches Done (moving it restarts the count). Nothing is deleted",
    },
  },
  {
    // the OTHER half of the board policy — same trigger/sentence (status +
    // days), read at query time and never fired as an event. The board's
    // per-column fetch sends `hideStaleDone=1` so `IssuesService.findAll`
    // cuts these rows out of the response (count/search included); the
    // folder filters client-side off move-policy's `hideStaleRules`. The
    // table never asks → it still shows every card. Fail-open: no active
    // rule, or a NULL `status_changed_at` (unknown age) → nothing hides.
    key: "issue.hide_from_board",
    category: "display",
    status: "supported",
    label: { th: "ซ่อนออกจากบอร์ด", en: "Hide from board" },
    description: {
      th: "เมื่อการ์ดค้างในสถานะเกินจำนวนวันที่กำหนด — ไม่ส่งการ์ดนี้ให้หน้าบอร์ด/โฟลเดอร์ (ตัวเลขหัวคอลัมน์กับค้นหาลดตาม) หน้าตารางยังแสดงครบทุกใบ ไม่มีการลบข้อมูล · pause กฎเมื่อไหร่การ์ดกลับมาทันที",
      en: "Once a card sits in the status past the chosen days — stops sending that card to the board/folder (column counts and search drop with it). The table still shows every card, nothing is deleted · pausing the rule brings the cards straight back",
    },
  },
];

export const RULE_FIELD_LABELS: Record<string, { th: string; en: string }> = {
  to_status: { th: "สถานะปลายทาง", en: "Destination status" },
  from_status: { th: "สถานะต้นทาง", en: "Source status" },
  status: { th: "สถานะ", en: "Status" },
  actor_role: { th: "บทบาทผู้ทำ", en: "Actor role" },
  to_assignee: { th: "ตำแหน่งผู้รับมอบหมาย", en: "Assigned position" },
  from_assignee: { th: "ผู้ถูกถอดมอบหมาย", en: "Previous assignee" },
  assignee: { th: "ผู้รับผิดชอบ", en: "Assignee" },
  reporter: { th: "ผู้แจ้งปัญหา", en: "Reporter" },
  comment_author: { th: "ผู้เขียนคอมเมนต์", en: "Comment author" },
  attachment_author: { th: "ผู้แนบไฟล์", en: "Attachment uploader" },
  priority: { th: "ความสำคัญ", en: "Priority" },
  old_priority: { th: "ความสำคัญเดิม", en: "Previous priority" },
  category: { th: "หมวดหมู่", en: "Category" },
  old_category: { th: "หมวดหมู่เดิม", en: "Previous category" },
  title: { th: "ชื่อการ์ด", en: "Card title" },
  old_title: { th: "ชื่อการ์ดเดิม", en: "Previous title" },
  description: { th: "รายละเอียด", en: "Description" },
  old_description: { th: "รายละเอียดเดิม", en: "Previous description" },
  duration: { th: "เวลา (นาที)", en: "Duration (minutes)" },
  days: { th: "จำนวนวัน", en: "Number of days" },
};

export function getFieldLabel(key: string, locale: "th" | "en" = "th"): string {
  const label = RULE_FIELD_LABELS[key];
  if (!label) return key;
  return locale === "en" ? label.en : label.th;
}

export function getTriggersByCategory(category: string): RuleTriggerDef[] {
  return RULE_TRIGGERS.filter((t) => t.category === category);
}

export function getActionsByCategory(category: string): RuleActionDef[] {
  return RULE_ACTIONS.filter((a) => a.category === category);
}

/**
 * Combinations where the action just repeats (or undoes) the trigger itself.
 * They are hidden from the action picker instead of being blocked.
 */
export const INVALID_ACTION_COMBOS: Array<{ trigger: string; action: string }> = [
  { trigger: "work_session.started", action: "work_session.start" },
  { trigger: "work_session.stopped", action: "work_session.stop" },
  { trigger: "issue.moved", action: "issue.move_status" },
  // echoes: the action only redoes what the trigger just did
  { trigger: "issue.assigned", action: "issue.assign" },
  { trigger: "issue.priority_changed", action: "issue.set_priority" },
  { trigger: "issue.category_changed", action: "issue.set_category" },
  // a brand-new card has nobody to unassign
  { trigger: "issue.created", action: "issue.unassign" },
  // a brand-new card has no timer to stop/reset yet
  { trigger: "issue.created", action: "work_session.stop" },
  { trigger: "issue.created", action: "work_session.reset" },
];

/**
 * The move guards — switches consulted on the way INTO a move (the server
 * checks them in `IssuesService.move()` before writing), never as reactions
 * to some other event: paired with any trigger but `issue.moved` they would
 * silently act as a global switch nobody meant to create, so the picker
 * hides them everywhere else. Shared by both guards so a third one cannot
 * forget the rule.
 */
const MOVE_GUARD_ACTIONS = new Set(["issue.move_step_only", "issue.require_task_type"]);

/**
 * The customer status switches — status pickers read before a write (delete /
 * edit), so they travel with the other read-at-write guards and are never
 * fired as an event. Each is a separate switch so changing where a customer
 * may delete never silently changes where they may edit, and vice versa.
 */
const CUSTOMER_SCOPE_ACTIONS = new Set([
  "issue.customer_delete_status",
  "issue.customer_edit_status",
]);

/**
 * The board-policy actions — read at query time (border/sweep/SQL filter),
 * never fired as an event. They travel as a pair with the `board.policy`
 * trigger: that trigger offers exactly these, and these show up for no
 * other trigger (nothing else would ever run them).
 */
const BOARD_POLICY_ACTIONS = new Set(["issue.notify_stale", "issue.hide_from_board"]);

/**
 * Final action policy for the four rows in the Move & Assign card tab.
 * These are intentionally explicit: this tab is workflow-specific, so an
 * action that is technically executable can still be invalid for the row.
 */
export const RULE_TEMPLATE_ACTIONS: Record<string, ReadonlySet<string>> = {
  created_any: new Set(["issue.move_status", "issue.add_label", "issue.comment"]),
  priority_changed_to: new Set([
    "issue.add_label",
    "issue.remove_label",
    "issue.move_status",
    "issue.assign",
  ]),
  category_changed_to: new Set([
    "issue.assign",
    "issue.add_label",
    "issue.remove_label",
  ]),
  timer_started: new Set(["issue.add_label"]),
  timer_stopped: new Set(["issue.add_label", "issue.remove_label"]),
  ma_depleted_any: new Set(["issue.add_label"]),
  ma_expired_any: new Set(["issue.add_label"]),
  moved_to: new Set([
    "issue.lock",
    "issue.require_task_type",
    "issue.open_analysis",
    "issue.open_resolution",
    "issue.add_label",
    "issue.remove_label",
    "work_session.start",
    "work_session.stop",
    "work_session.reset",
    "issue.allow_time_entry",
    "issue.comment",
  ]),
  moved_any: new Set([
    "issue.comment",
    "issue.move_step_only",
  ]),
  assigned_to: new Set(["issue.add_label", "issue.remove_label", "issue.comment"]),
};

/** Only one active movement-policy rule may exist for each of these switches. */
export const UNIQUE_ACTIVE_ACTIONS = new Set([
  "issue.move_step_only",
  "issue.require_task_type",
  "issue.customer_delete_status",
  "issue.customer_edit_status",
]);

function templateActionSet(triggerKey: string | null, templateKey?: string | null): ReadonlySet<string> | null {
  if (!templateKey) return null;
  if (
    triggerKey === "issue.moved" ||
    triggerKey === "issue.assigned" ||
    triggerKey === "issue.created" ||
    triggerKey === "issue.priority_changed" ||
    triggerKey === "issue.category_changed" ||
    triggerKey === "work_session.started" ||
    triggerKey === "work_session.stopped" ||
    triggerKey === "ma.depleted" ||
    triggerKey === "ma.expired"
  ) {
    return RULE_TEMPLATE_ACTIONS[templateKey] ?? null;
  }
  return null;
}

export function isActionCompatible(
  triggerKey: string | null,
  actionKey: string,
  templateKey?: string | null,
): boolean {
  const templateActions = templateActionSet(triggerKey, templateKey);
  if (templateActions) return templateActions.has(actionKey);
  if (!triggerKey) return true;
  if (triggerKey === "board.policy") return BOARD_POLICY_ACTIONS.has(actionKey);
  if (BOARD_POLICY_ACTIONS.has(actionKey)) return false;
  // a move guard only makes sense on the way into a move (`issue.moved`)
  if (MOVE_GUARD_ACTIONS.has(actionKey)) return triggerKey === "issue.moved";
  // same for the customer status switches — read when a delete / edit is
  // attempted, not fired by any event, so they must not become global rules
  if (CUSTOMER_SCOPE_ACTIONS.has(actionKey)) return triggerKey === "issue.moved";
  return !INVALID_ACTION_COMBOS.some((c) => c.trigger === triggerKey && c.action === actionKey);
}

/** Actions that make sense for a trigger — listed first in the picker. */
export const RULE_ACTION_RECOMMENDATIONS: Record<string, string[]> = {
  "issue.moved": [
    "issue.move_step_only",
    "issue.require_task_type",
    "work_session.start",
    "work_session.stop",
    "work_session.reset",
    "issue.allow_time_entry",
    "issue.lock",
    "issue.set_priority",
    "issue.open_analysis",
    "issue.open_resolution",
  ],
  "issue.created": [
    "issue.move_status",
    "issue.assign",
    "issue.add_label",
    "issue.set_priority",
    // a card created straight into a timed / time-entry status can start there
    "work_session.start",
    "issue.allow_time_entry",
  ],
  "issue.assigned": ["issue.comment"],
  // a fresh comment / attachment is a good moment to tag the card
  // (e.g. a "รอคำตอบ" / "มีเอกสารแนบ" label)
  // e.g. priority jumps to urgent → tag the card "เร่งด่วน"
  "issue.priority_changed": ["issue.add_label"],
  // no set_category here: category_changed → set_category is an echo combo
  // and is hidden from the picker (see INVALID_ACTION_COMBOS)
  "issue.category_changed": [],
  // the policy trigger offers exactly these two (isActionCompatible)
  "board.policy": ["issue.notify_stale", "issue.hide_from_board"],
  "work_session.started": ["issue.set_time", "issue.add_label"],
  "work_session.stopped": ["issue.set_time"],
  // the whole point of the trigger: tag the card with the label the admin
  // picked in master data (no label name/id is baked into code)
  "ma.depleted": ["issue.add_label"],
  "ma.expired": ["issue.add_label"],
};

export function getRecommendedActions(triggerKey: string | null, templateKey?: string | null): string[] {
  if (!triggerKey) return [];
  const templateActions = templateActionSet(triggerKey, templateKey);
  if (templateActions) {
    return [...templateActions].filter((key) =>
      RULE_ACTIONS.some((action) => action.key === key && action.status === "supported"),
    );
  }
  const recommended = RULE_ACTION_RECOMMENDATIONS[triggerKey] ?? [];
  // never push an action the picker refuses to select (parked / unsupported)
  const supported = new Set(
    RULE_ACTIONS.filter((a) => a.status === "supported").map((a) => a.key),
  );
  return recommended.filter((key) => supported.has(key));
}

/**
 * What the step-② action picker offers for a trigger: only the actions the
 * engine can actually run (`supported`) and that make sense with the trigger
 * (compatible), with the sensible ones listed first. Parked / unsupported
 * actions are hidden entirely — the picker never offers what cannot work.
 */
export function getPickerActions(
  triggerKey: string | null,
  category: string,
  templateKey?: string | null,
): RuleActionDef[] {
  const recommended = new Set(getRecommendedActions(triggerKey, templateKey));
  return getActionsByCategory(category)
    .filter(
      (action) =>
        action.status === "supported" && isActionCompatible(triggerKey, action.key, templateKey),
    )
    .sort((a, b) => Number(recommended.has(b.key)) - Number(recommended.has(a.key)));
}

/** Tokens every message can use — the card it happened on and who did it. */
const COMMON_MESSAGE_TOKENS: RulePlaceholder[] = [
  { token: "{ชื่อการ์ด}", label: { th: "ชื่อของการ์ดที่เกิดเหตุ", en: "Title of the card involved" } },
  { token: "{ผู้กระทำ}", label: { th: "คนที่ทำสิ่งนี้ (สร้าง / แก้ไข / ย้าย)", en: "Who performed the action" } },
];

/** Extra tokens that only exist for a specific trigger. */
const TRIGGER_MESSAGE_TOKENS: Record<string, RulePlaceholder[]> = {
  // Only the destination status is offered — the wizard used to suggest the
  // source status too, which produced awkward comments. The engine still
  // renders {สถานะเดิม} for rules that already use it.
  "issue.moved": [
    { token: "{สถานะใหม่}", label: { th: "สถานะหลังย้าย", en: "Status after the move" } },
  ],
  "issue.assigned": [{ token: "{ตำแหน่ง}", label: { th: "ตำแหน่งที่มอบหมาย", en: "Assigned position" } }],
  "issue.priority_changed": [
    { token: "{ความสำคัญใหม่}", label: { th: "ความสำคัญใหม่", en: "New priority" } },
  ],
  "issue.category_changed": [{ token: "{หมวดหมู่ใหม่}", label: { th: "หมวดหมู่ใหม่", en: "New category" } }],
  "work_session.stopped": [
    { token: "{ระยะเวลา}", label: { th: "เวลาที่ใช้ทำ (นาที)", en: "Time spent (minutes)" } },
  ],
};

/**
 * Tokens offered under a free-text message field for the chosen trigger —
 * the engine substitutes them when the rule actually runs.
 */
export function getMessageTokens(triggerKey: string | null): RulePlaceholder[] {
  if (!triggerKey) return COMMON_MESSAGE_TOKENS;
  return [...COMMON_MESSAGE_TOKENS, ...(TRIGGER_MESSAGE_TOKENS[triggerKey] ?? [])];
}

export function getTriggerByKey(key: string): RuleTriggerDef | undefined {
  return RULE_TRIGGERS.find((t) => t.key === key);
}

export function getActionByKey(key: string): RuleActionDef | undefined {
  return RULE_ACTIONS.find((a) => a.key === key);
}

export function getCategoryLabel(key: string, locale: "th" | "en" = "th"): string {
  const cat = RULE_TRIGGER_CATEGORIES.find((c) => c.key === key);
  if (!cat) return key;
  return locale === "en" ? cat.label.en : cat.label.th;
}

function getTemplate(triggerKey: string, templateKey: string): RuleTemplateDef | undefined {
  const trigger = getTriggerByKey(triggerKey);
  return trigger?.templates.find((t) => t.key === templateKey);
}

/**
 * Translate a trigger's template + conditions into a human sentence.
 * Placeholders like {status} / {user} are replaced by resolveValue(field, value).
 */
export function buildRuleSentence(
  triggerKey: string,
  templateKey: string | null,
  conditions: RuleCondition[],
  resolveValue: (field: string, value: unknown) => string,
): { th: string; en: string } {
  if (!templateKey) return { th: "", en: "" };
  const template = getTemplate(triggerKey, templateKey);
  if (!template) return { th: "", en: "" };

  const replacements = new Map<string, string>();
  for (const slot of template.slots) {
    const cond = conditions.find((c) => c.field === slot.field);
    replacements.set(slot.name, resolveValue(slot.field, cond?.value));
  }

  const render = (text: string): string =>
    text.replace(/\{(\w+)\}/g, (_m, name: string) => replacements.get(name) ?? `{${name}}`);

  return { th: render(template.text.th), en: render(template.text.en) };
}

/**
 * The rule title shown in the list and stored on create/edit. It is a plain
 * snapshot string — the API can regenerate it from the rule's *live* reference
 * names so renaming a status/position/priority/category/user updates every
 * rule that mentions it (see `buildRuleNameResolver` on the API side).
 *
 * The wizard passes its own i18n fallbacks; the defaults match the Thai
 * messages so a server-side regeneration can never invent a different wording.
 */
export interface BuildRuleNameInput {
  triggerKey: string;
  templateKey: string | null;
  conditions: Array<{ field: string; value: unknown }>;
  actionKey: string;
  actionConfig?: Record<string, unknown> | null;
  resolveValue: (field: string, value: unknown) => string;
  fallbackWhen?: string;
  fallbackThen?: string;
}

export function buildRuleName(input: BuildRuleNameInput): string {
  const trigger = getTriggerByKey(input.triggerKey);
  const sentence = buildRuleSentence(
    input.triggerKey,
    input.templateKey,
    input.conditions as RuleCondition[],
    input.resolveValue,
  );
  const when =
    sentence.th || trigger?.label.th || input.fallbackWhen || "ยังไม่ได้เลือกเหตุการณ์";
  const action = getActionByKey(input.actionKey);
  const reason = input.actionConfig?.reason;
  const then = action
    ? `${action.label.th}${reason ? ` (${String(reason)})` : ""}`
    : input.fallbackThen || "ยังไม่ได้เลือกการกระทำ";
  const name = `${when} → ${then}`;
  return name.length > 150 ? `${name.slice(0, 147)}…` : name;
}

function asArray(value: unknown): unknown[] {
  if (Array.isArray(value)) return value;
  if (value == null) return [];
  return [value];
}

function valuesEqual(actual: unknown, expected: unknown, numeric: boolean): boolean {
  if (numeric) {
    const a = Number(actual);
    const b = Number(expected);
    if (Number.isNaN(a) || Number.isNaN(b)) return false;
    return a === b;
  }
  const sa = actual == null ? "" : String(actual);
  const sb = expected == null ? "" : String(expected);
  return sa === sb;
}

/**
 * Everything that makes a rule *itself*: what fires, the picked condition
 * values, the action and its config. Names, authors and on/off state are NOT
 * part of it — two rules sharing a signature are the same rule, so the API
 * answers 409 on a second copy while the wizard warns before saving.
 *
 * Comparison is by value and order-independent: conditions and config keys are
 * sorted (by their own JSON, so equal tuples always land the same way),
 * numbers and their string form are equal (`3` ≡ `"3"`), and blank config
 * values are dropped — an untouched field must not split one rule in two.
 * Conditions with an empty value are kept: a stored clause really is
 * different from a clause nobody wrote.
 *
 * The status picked in the sentence ("เมื่อการ์ดถูกย้ายไปยัง" → `to_status`)
 * lives in `conditions`, which is exactly why the same trigger/action with
 * ANOTHER status has a different signature and may be added.
 */
export interface RuleSignatureInput {
  triggerKey: string;
  templateKey?: string | null;
  actionKey: string;
  actionConfig?: Record<string, unknown> | null;
  conditions?: Array<{ field?: string; operator?: string; value?: unknown }> | null;
}

/**
 * Returns the destination statuses selected by a rule sentence. Label add/remove
 * conflicts are scoped to overlapping destinations, regardless of event type.
 */
export function ruleDestinationStatusIds(rule: Pick<RuleSignatureInput, "conditions">): Set<string> {
  const ids = new Set<string>();
  for (const condition of rule.conditions ?? []) {
    if (condition.field !== "to_status") continue;
    if (condition.operator !== "=" && condition.operator !== "in") continue;
    for (const value of String(condition.value ?? "").split(",")) {
      const normalized = value.trim();
      if (normalized) ids.add(normalized);
    }
  }
  return ids;
}

/** Timer mutations are mutually exclusive for the same event and status. */
export const TIMER_ACTION_KEYS = new Set([
  "work_session.start",
  "work_session.stop",
  "work_session.reset",
]);

function ruleStatusIds(rule: Pick<RuleSignatureInput, "conditions" | "actionConfig">): Set<string> {
  const ids = new Set<string>();
  for (const condition of rule.conditions ?? []) {
    if (!["status", "to_status", "from_status"].includes(condition.field ?? "")) continue;
    if (condition.operator !== "=" && condition.operator !== "in") continue;
    for (const value of String(condition.value ?? "").split(",")) {
      const normalized = value.trim();
      if (normalized) ids.add(normalized);
    }
  }
  const configured = String(rule.actionConfig?.status ?? "").trim();
  if (configured) ids.add(configured);
  return ids;
}

/** Same timer action family + event + overlapping status = conflict. */
export function timerActionConflict(a: RuleSignatureInput, b: RuleSignatureInput): boolean {
  if (!TIMER_ACTION_KEYS.has(a.actionKey) || !TIMER_ACTION_KEYS.has(b.actionKey)) return false;
  if (a.triggerKey !== b.triggerKey) return false;
  const aStatuses = ruleStatusIds(a);
  const bStatuses = ruleStatusIds(b);
  if (aStatuses.size === 0 || bStatuses.size === 0) return true;
  for (const statusId of aStatuses) if (bStatuses.has(statusId)) return true;
  return false;
}

/** Whether two active rules add/remove the same label for the same destination. */
export function opposingLabelRuleConflict(a: RuleSignatureInput, b: RuleSignatureInput): boolean {
  const opposingActions =
    (a.actionKey === "issue.add_label" && b.actionKey === "issue.remove_label") ||
    (a.actionKey === "issue.remove_label" && b.actionKey === "issue.add_label");
  if (!opposingActions) return false;
  if (labelOf(a) !== labelOf(b)) return false;

  return ruleDestinationStatusesOverlap(a, b);
}

/** The configured label id, normalised so " 7 " and 7 compare equal. */
function labelOf(rule: Pick<RuleSignatureInput, "actionConfig">): string {
  return String(rule.actionConfig?.label ?? "").trim();
}

/**
 * Whether two label actions overlap in at least one applicable status.
 *
 * A rule with NO destination status applies globally — it overlaps one that
 * names a status, but two global rules are only considered overlapping when
 * their other conditions agree (so different events / conditions stay free).
 */
export function ruleDestinationStatusesOverlap(
  a: Pick<RuleSignatureInput, "conditions">,
  b: Pick<RuleSignatureInput, "conditions">,
): boolean {
  const aStatuses = ruleDestinationStatusIds(a);
  const bStatuses = ruleDestinationStatusIds(b);
  if (aStatuses.size === 0 && bStatuses.size === 0) return true;
  if (aStatuses.size === 0 || bStatuses.size === 0) return true;
  for (const statusId of aStatuses) if (bStatuses.has(statusId)) return true;
  return false;
}

/**
 * Two label rules are the same action only when they touch the SAME label.
 * A different label is a different piece of automation and may coexist even
 * inside the same status / on the same event — the user's ruling: "คนละป้าย
 * ได้" (opposite actions on the same label are still rejected, see below).
 */
export function labelActionConflict(a: RuleSignatureInput, b: RuleSignatureInput): boolean {
  const labelActions = new Set(["issue.add_label", "issue.remove_label"]);
  if (!labelActions.has(a.actionKey) || !labelActions.has(b.actionKey)) return false;
  // Label actions from different events are independent and may coexist. For
  // example, an MA event can add its label globally while a card-moved event
  // adds another label for a particular destination status.
  if (a.triggerKey !== b.triggerKey) return false;
  if (labelOf(a) !== labelOf(b)) return false;
  if (!ruleDestinationStatusesOverlap(a, b)) return false;
  // Same event + same label + overlapping status: add/add or add/remove are
  // both a conflict (one add/remove pair per label per scope).
  return true;
}

/** `null` / `undefined` / `3` / `" 3 "` all reduce to the same comparable text. */
function signatureValue(value: unknown): string {
  if (value === null || value === undefined) return "";
  return String(value).trim();
}

/** Total order on `[key, ...]` tuples — JSON form, never the bare `toString()` join. */
function byJson(a: string[], b: string[]): number {
  const left = JSON.stringify(a);
  const right = JSON.stringify(b);
  return left < right ? -1 : left > right ? 1 : 0;
}

/**
 * Stable identity of a rule, shared by `RulesService` (409 on a copy) and the
 * rule wizard (warn + disable Save). Serialized with `JSON.stringify` so two
 * different shapes can never collapse into the same string.
 */
export function ruleSignature(rule: RuleSignatureInput): string {
  const conditions = (rule.conditions ?? [])
    .map((c) => [(c.field ?? "").trim(), (c.operator ?? "=").trim(), signatureValue(c.value)])
    .sort(byJson);

  const actionConfig = Object.entries(rule.actionConfig ?? {})
    .map(([key, value]) => [key.trim(), signatureValue(value)])
    .filter(([, value]) => value !== "")
    .sort(byJson);

  return JSON.stringify({
    trigger: rule.triggerKey.trim(),
    template: (rule.templateKey ?? "").trim(),
    action: rule.actionKey.trim(),
    conditions,
    actionConfig,
  });
}

/**
 * Pure condition matcher — lives in shared so API & web use the same semantics.
 * Conditions within one rule are always AND-ed together.
 */
export function evaluateCondition(
  cond: RuleCondition,
  ctx: RuleContext,
  trigger: RuleTriggerDef,
): boolean {
  const field = trigger.fields.find((f) => f.key === cond.field);
  if (!field) return false;

  const typeDef = RULE_FIELD_TYPES[field.type];
  if (!typeDef.operators.includes(cond.operator)) return false;

  const actual = ctx[field.contextKey];
  const expected = cond.value;

  switch (cond.operator) {
    case "=": {
      const actualArr = asArray(actual);
      const expectedArr = asArray(expected);
      const found = typeDef.many
        ? actualArr.some((v) => valuesEqual(v, expectedArr[0], Boolean(typeDef.numeric)))
        : valuesEqual(actual, expected, Boolean(typeDef.numeric));
      return typeDef.many ? found : found;
    }
    case "!=": {
      const actualArr = asArray(actual);
      const expectedArr = asArray(expected);
      const found = typeDef.many
        ? actualArr.some((v) => valuesEqual(v, expectedArr[0], Boolean(typeDef.numeric)))
        : valuesEqual(actual, expected, Boolean(typeDef.numeric));
      return typeDef.many ? !found : !found;
    }
    case "in": {
      const actualArr = asArray(actual);
      const expectedArr = asArray(expected);
      return expectedArr.some((e) => actualArr.some((a) => valuesEqual(a, e, Boolean(typeDef.numeric))));
    }
    case "not_in": {
      const actualArr = asArray(actual);
      const expectedArr = asArray(expected);
      const ok = expectedArr.some((e) => actualArr.some((a) => valuesEqual(a, e, Boolean(typeDef.numeric))));
      return !ok;
    }
    case "contains":
    case "not_contains": {
      const arr = asArray(actual);
      const expectedArr = asArray(expected);
      const hit = arr.includes(expectedArr[0]);
      return cond.operator === "contains" ? hit : !hit;
    }
    case "is_empty":
      return asArray(actual).length === 0;
    case "is_not_empty":
      return asArray(actual).length > 0;
    case ">":
    case ">=":
    case "<":
    case "<=": {
      const a = Number(actual);
      const b = Number(expected);
      if (Number.isNaN(a) || Number.isNaN(b)) return false;
      switch (cond.operator) {
        case ">":
          return a > b;
        case ">=":
          return a >= b;
        case "<":
          return a < b;
        default:
          return a <= b;
      }
    }
    default:
      return false;
  }
}
