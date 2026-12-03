import { readFileSync } from "fs";
import { join } from "path";
import {
  INVALID_ACTION_COMBOS,
  RULE_ACTIONS,
  RULE_ACTION_CATEGORIES,
  RULE_TEMPLATE_ACTIONS,
  RULE_ACTION_RECOMMENDATIONS,
  RULE_TRIGGERS,
  RULE_TRIGGER_CATEGORIES,
  getActionByKey,
  getMessageTokens,
  getPickerActions,
  getRecommendedActions,
  getTriggerByKey,
  isActionCompatible,
} from "@kanban/shared";

/**
 * The rules registry is shared by the wizard, the API and the engine, so a
 * typo here breaks all three at once. These tests check the cross-references
 * between them instead of duplicating the data.
 */

const ENGINE_SOURCE = readFileSync(
  join(__dirname, "../modules/rules/rules-engine.service.ts"),
  "utf8",
);

/**
 * Actions still parked as `unsupported`: the registry must not offer them and
 * the engine has no `case` for them (they would only be recorded as `skipped`).
 * Tracked on purpose — `issue.set_time` waits for its semantics while the rest
 * of the time model (start/stop/reset, allow entry, due date) is live.
 */
const ENGINE_PENDING_ACTIONS = ["issue.set_time"];

describe("rules registry integrity", () => {
  it("has unique trigger and action keys", () => {
    const triggerKeys = RULE_TRIGGERS.map((t) => t.key);
    const actionKeys = RULE_ACTIONS.map((a) => a.key);
    expect(new Set(triggerKeys).size).toBe(triggerKeys.length);
    expect(new Set(actionKeys).size).toBe(actionKeys.length);
  });

  it("references only known categories and ships both locales", () => {
    const triggerCategories = new Set(RULE_TRIGGER_CATEGORIES.map((c) => c.key));
    for (const trigger of RULE_TRIGGERS) {
      expect(triggerCategories.has(trigger.category)).toBe(true);
      expect(trigger.label.th.trim()).not.toBe("");
      expect(trigger.label.en.trim()).not.toBe("");
    }
    for (const action of RULE_ACTIONS) {
      expect(action.label.th.trim()).not.toBe("");
      expect(action.label.en.trim()).not.toBe("");
      expect(action.description.th.trim()).not.toBe("");
      expect(action.description.en.trim()).not.toBe("");
      expect(["supported", "unsupported"]).toContain(action.status);
    }
  });

  it("keeps recommendations pointing at real, compatible actions", () => {
    const actionKeys = new Set(RULE_ACTIONS.map((a) => a.key));
    const triggerKeys = new Set(RULE_TRIGGERS.map((t) => t.key));

    for (const [triggerKey, actionKeysForTrigger] of Object.entries(
      RULE_ACTION_RECOMMENDATIONS,
    )) {
      expect(triggerKeys.has(triggerKey)).toBe(true);
      for (const actionKey of actionKeysForTrigger) {
        expect(actionKeys.has(actionKey)).toBe(true);
        // never recommend a combination the picker hides as invalid
        expect(isActionCompatible(triggerKey, actionKey)).toBe(true);
      }
    }
  });

  it("never recommends an action the picker refuses to select", () => {
    const unsupported = new Set(
      RULE_ACTIONS.filter((a) => a.status === "unsupported").map((a) => a.key),
    );
    expect(unsupported.size).toBeGreaterThan(0); // the parked timer actions

    for (const trigger of RULE_TRIGGERS) {
      for (const actionKey of getRecommendedActions(trigger.key)) {
        expect(unsupported.has(actionKey)).toBe(false);
      }
    }
  });

  it("keeps invalid combinations and template slots resolvable", () => {
    const triggerKeys = new Set(RULE_TRIGGERS.map((t) => t.key));
    const actionKeys = new Set(RULE_ACTIONS.map((a) => a.key));
    for (const combo of INVALID_ACTION_COMBOS) {
      expect(triggerKeys.has(combo.trigger)).toBe(true);
      expect(actionKeys.has(combo.action)).toBe(true);
    }

    for (const trigger of RULE_TRIGGERS) {
      const fields = new Set(trigger.fields.map((f) => f.key));
      for (const template of trigger.templates) {
        for (const slot of template.slots) {
          expect(fields.has(slot.field)).toBe(true);
        }
        expect(template.text.th.trim()).not.toBe("");
        expect(template.text.en.trim()).not.toBe("");
      }
    }
  });

  it("hides the echo combos (the action only redoes what the trigger did)", () => {
    const echoCombos: Array<[string, string]> = [
      ["issue.assigned", "issue.assign"],
      ["issue.priority_changed", "issue.set_priority"],
      ["issue.category_changed", "issue.set_category"],
      ["issue.created", "issue.unassign"],
    ];
    for (const [triggerKey, actionKey] of echoCombos) {
      expect(isActionCompatible(triggerKey, actionKey)).toBe(false);
      const offered = RULE_ACTION_CATEGORIES.flatMap((cat) =>
        getPickerActions(triggerKey, cat.key).map((a) => a.key),
      );
      expect(offered).not.toContain(actionKey);
      // a hidden combo must never be recommended either
      expect(getRecommendedActions(triggerKey)).not.toContain(actionKey);
    }
  });

  it("gives every message token a bilingual label", () => {
    for (const trigger of RULE_TRIGGERS) {
      for (const placeholder of getMessageTokens(trigger.key)) {
        expect(placeholder.token.startsWith("{")).toBe(true);
        expect(placeholder.token.endsWith("}")).toBe(true);
        expect(placeholder.label.th.trim()).not.toBe("");
        expect(placeholder.label.en.trim()).not.toBe("");
      }
    }
    // without a trigger the wizard still offers the common tokens
    expect(getMessageTokens(null).length).toBeGreaterThan(0);
  });

  it("offers the common tokens for every trigger", () => {
    const common = getMessageTokens(null).map((p) => p.token);
    for (const trigger of RULE_TRIGGERS) {
      const tokens = getMessageTokens(trigger.key).map((p) => p.token);
      for (const token of common) {
        expect(tokens).toContain(token);
      }
    }
  });

  it("offers only the card title, actor and destination status for card moves", () => {
    expect(getMessageTokens("issue.moved").map((p) => p.token)).toEqual([
      "{ชื่อการ์ด}",
      "{ผู้กระทำ}",
      "{สถานะใหม่}",
    ]);
    // the source-status token is no longer suggested, but old rules still render
    expect(getMessageTokens("issue.moved").map((p) => p.token)).not.toContain("{สถานะเดิม}");
    expect(ENGINE_SOURCE).toContain("{สถานะเดิม}");
  });

  it("renders every offered token in the engine", () => {
    const offered = new Set<string>();
    for (const trigger of RULE_TRIGGERS) {
      for (const placeholder of getMessageTokens(trigger.key)) offered.add(placeholder.token);
    }
    for (const token of offered) {
      expect(ENGINE_SOURCE).toContain(token);
    }
  });

  it("implements every supported action in the engine", () => {
    const supported = RULE_ACTIONS.filter((a) => a.status === "supported").map((a) => a.key);
    for (const key of supported) {
      expect(ENGINE_SOURCE).toContain(`case "${key}":`);
    }
  });

  it("parks the timer actions as unsupported, with no engine case", () => {
    for (const key of ENGINE_PENDING_ACTIONS) {
      const action = RULE_ACTIONS.find((a) => a.key === key);
      expect(action?.status).toBe("unsupported");
      expect(ENGINE_SOURCE).not.toContain(`case "${key}":`);
    }
  });
});

describe("getPickerActions — wizard step ② list", () => {
  it("uses the final action matrix for the Move & Assign templates", () => {
    const cases: Array<[string, string, string[]]> = [
      ["issue.created", "created_any", ["issue.move_status", "issue.add_label", "issue.comment"]],
      ["issue.priority_changed", "priority_changed_to", [
        "issue.add_label",
        "issue.remove_label",
        "issue.comment",
        "issue.move_status",
        "issue.assign",
      ]],
      ["issue.category_changed", "category_changed_to", [
        "issue.assign",
        "issue.add_label",
        "issue.remove_label",
        "issue.comment",
      ]],
      ["work_session.started", "timer_started", ["issue.add_label", "issue.comment"]],
      ["work_session.stopped", "timer_stopped", ["issue.add_label", "issue.remove_label"]],
      ["ma.depleted", "ma_depleted_any", ["issue.add_label"]],
      ["ma.expired", "ma_expired_any", ["issue.add_label"]],
      ["issue.moved", "moved_to", [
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
      ]],
      ["issue.moved", "moved_from", [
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
      ]],
      ["issue.moved", "moved_any", [
        "issue.add_label",
        "issue.remove_label",
        "issue.comment",
        "issue.move_step_only",
        "issue.require_task_type",
      ]],
      ["issue.assigned", "assigned_to", ["issue.add_label", "issue.remove_label", "issue.comment"]],
    ];

    for (const [triggerKey, templateKey, expected] of cases) {
      const offered = RULE_ACTION_CATEGORIES.flatMap((cat) =>
        getPickerActions(triggerKey, cat.key, templateKey).map((action) => action.key),
      );
      expect(offered.sort()).toEqual(expected.sort());
      expect([...RULE_TEMPLATE_ACTIONS[templateKey]].sort()).toEqual(expected.sort());
    }
  });

  it("offers only actions the engine can run for the trigger", () => {
    const unsupported = RULE_ACTIONS.filter((a) => a.status === "unsupported").map((a) => a.key);
    expect(unsupported.length).toBeGreaterThan(0); // the parked timer actions

    for (const trigger of RULE_TRIGGERS) {
      for (const cat of RULE_ACTION_CATEGORIES) {
        for (const action of getPickerActions(trigger.key, cat.key)) {
          expect(action.status).toBe("supported");
          expect(isActionCompatible(trigger.key, action.key)).toBe(true);
        }
      }
    }
  });

  it("never lists an action the picker hides as an invalid combination", () => {
    // issue.assigned → issue.assign just echoes the trigger, so it is hidden
    const all = getPickerActions("issue.assigned", "card").map((a) => a.key);
    expect(all).not.toContain("issue.assign");
    expect(all).toContain("issue.lock");
  });

  it("keeps both customer status switches in the registry (engine reads them) but hides them from every picker", () => {
    // the DB rows are seeded + read by customerEditStatuses()/customerDeleteStatuses();
    // admins never create/edit them through the wizard, same stance as issue.unlock
    for (const key of ["issue.customer_edit_status", "issue.customer_delete_status"]) {
      expect(getActionByKey(key)?.status).toBe("unsupported");
    }
    for (const trigger of RULE_TRIGGERS) {
      for (const cat of RULE_ACTION_CATEGORIES) {
        const offered = getPickerActions(trigger.key, cat.key, "moved_to").map((a) => a.key);
        expect(offered).not.toContain("issue.customer_edit_status");
        expect(offered).not.toContain("issue.customer_delete_status");
      }
    }
  });

  it("offers both board-policy actions for board.policy — and only there", () => {
    const policyActions = RULE_ACTION_CATEGORIES.flatMap((cat) =>
      getPickerActions("board.policy", cat.key).map((a) => a.key),
    );
    // step ② shows the flag rule and the hide rule side by side
    expect(policyActions.sort()).toEqual(["issue.hide_from_board", "issue.notify_stale"]);

    // neither policy leaks into any other trigger's picker (nothing else
    // would ever run them — they are read at query time)
    for (const trigger of RULE_TRIGGERS) {
      if (trigger.key === "board.policy") continue;
      const offered = RULE_ACTION_CATEGORIES.flatMap((cat) =>
        getPickerActions(trigger.key, cat.key).map((a) => a.key),
      );
      expect(offered).not.toContain("issue.notify_stale");
      expect(offered).not.toContain("issue.hide_from_board");
    }
  });

  it("puts the sensible actions first", () => {
    const all = getPickerActions("issue.created", "card");
    const recommended = new Set(getRecommendedActions("issue.created"));
    const flags = all.map((a) => recommended.has(a.key));
    expect(flags).toEqual([...flags].sort((x, y) => Number(y) - Number(x)));
  });

  it("offers each move guard only for the card-moved trigger", () => {
    // both are switches read on the way into a move — anywhere else they
    // would silently act as a global switch nobody meant to create
    const guards = ["issue.move_step_only", "issue.require_task_type"];
    for (const trigger of RULE_TRIGGERS) {
      const offered = RULE_ACTION_CATEGORIES.flatMap((cat) =>
        getPickerActions(trigger.key, cat.key).map((a) => a.key),
      );
      for (const guard of guards) {
        expect(offered.includes(guard)).toBe(trigger.key === "issue.moved");
      }
    }
  });

  it("does not register the removed unlock action", () => {
    expect(RULE_ACTIONS.find((a) => a.key === "issue.unlock")).toBeUndefined();
  });

  it("keeps the whole supported list minus parked / incompatible entries", () => {
    const offered = RULE_ACTION_CATEGORIES.flatMap((cat) =>
      getPickerActions("issue.moved", cat.key).map((a) => a.key),
    );
    const expected = RULE_ACTIONS.filter(
      (a) => a.status === "supported" && isActionCompatible("issue.moved", a.key),
    ).map((a) => a.key);
    expect(offered.sort()).toEqual(expected.sort());
  });
});

/**
 * Seven wizard sentences were retired outright (title/description/deleted/
 * restored/comment/file triggers and the "timer_over" template): none had a
 * rule in the DB, so no migration was needed and the engine hooks went with
 * them. This stops a stale cross-reference from quietly bringing one back.
 */
describe("retired triggers stay deleted", () => {
  it("no longer registers the six retired triggers", () => {
    for (const key of [
      "issue.title_changed",
      "issue.description_changed",
      "issue.deleted",
      "issue.restored",
      "comment.created",
      "attachment.created",
    ]) {
      expect(getTriggerByKey(key)).toBeUndefined();
      expect(RULE_TRIGGERS.some((t) => t.key === key)).toBe(false);
    }
    // the trigger tab is gone; the ACTION category of the same key stays
    expect(RULE_TRIGGER_CATEGORIES.some((c) => c.key === "content")).toBe(false);
    expect(RULE_ACTION_CATEGORIES.some((c) => c.key === "content")).toBe(true);
    // neighbours that only looked similar must survive
    for (const key of [
      "issue.priority_changed",
      "issue.category_changed",
      "work_session.stopped",
    ]) {
      expect(getTriggerByKey(key)).toBeDefined();
    }
  });

  it("no longer offers the timer_over sentence", () => {
    expect(getTriggerByKey("work_session.stopped")?.templates.map((t) => t.key)).toEqual([
      "timer_stopped",
    ]);
    for (const trigger of RULE_TRIGGERS) {
      for (const template of trigger.templates) {
        expect(template.text.th).not.toContain("ใช้เวลาเกิน");
        expect(template.text.en).not.toContain("after more than");
      }
    }
  });
});

describe("i18n parity for the shipped features", () => {
  const readMessages = (locale: "th" | "en"): Record<string, unknown> =>
    JSON.parse(
      readFileSync(join(__dirname, `../../../web/src/messages/${locale}.json`), "utf8").replace(
        /^\uFEFF/,
        "",
      ),
    );

  /** Every leaf of a namespace as `path -> value` pairs. */
  const leaves = (
    node: unknown,
    prefix = "",
  ): Array<[string, string]> =>
    Object.entries(node as Record<string, unknown>).flatMap(([key, child]) =>
      child && typeof child === "object" && !Array.isArray(child)
        ? leaves(child, `${prefix}${key}.`)
        : [[`${prefix}${key}`, String(child)]],
    );

  const namespaceLeaves = (locale: "th" | "en", namespace: string): Array<[string, string]> =>
    leaves(readMessages(locale)[namespace] ?? {}, `${namespace}.`);

  // only the namespaces this feature owns — other pages have pre-existing drift
  const NAMESPACES = ["Automation", "Notifications", "Labels", "Logs", "Filters"];

  it.each(NAMESPACES)("%s has identical keys in th and en", (namespace) => {
    const thKeys = namespaceLeaves("th", namespace).map(([key]) => key).sort();
    const enKeys = namespaceLeaves("en", namespace).map(([key]) => key).sort();

    expect(thKeys.length).toBeGreaterThan(0);
    expect(enKeys).toEqual(thKeys);
  });

  it.each(NAMESPACES)("%s has no empty translations", (namespace) => {
    for (const locale of ["th", "en"] as const) {
      for (const [key, value] of namespaceLeaves(locale, namespace)) {
        expect(`${key}=${value.trim()}`).not.toMatch(/=$/);
      }
    }
  });
});
