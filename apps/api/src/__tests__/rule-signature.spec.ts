import { labelActionConflict, opposingLabelRuleConflict, ruleSignature, type RuleSignatureInput } from "@kanban/shared";

/**
 * `ruleSignature` is the single definition of "the same rule": RulesService
 * answers 409 when it matches, the wizard disables Save. The interesting cases
 * are the ones that must NOT collide — above all the status picked in the
 * sentence, which is a condition value and therefore part of the identity.
 */
describe("ruleSignature", () => {
  const base: RuleSignatureInput = {
    triggerKey: "issue.moved",
    templateKey: "moved_to",
    actionKey: "issue.lock",
    actionConfig: { reason: "done" },
    conditions: [{ field: "to_status", operator: "=", value: "4" }],
  };

  it("matches the identical rule", () => {
    expect(ruleSignature({ ...base })).toBe(ruleSignature({ ...base }));
  });

  it("changes when another status is picked (the dropdown case)", () => {
    const other = { ...base, conditions: [{ field: "to_status", operator: "=", value: "5" }] };
    expect(ruleSignature(other)).not.toBe(ruleSignature(base));
  });

  it("changes when a condition appears or disappears", () => {
    expect(ruleSignature({ ...base, conditions: [] })).not.toBe(ruleSignature(base));
    expect(
      ruleSignature({
        ...base,
        conditions: [...(base.conditions ?? []), { field: "category", operator: "=", value: "2" }],
      }),
    ).not.toBe(ruleSignature(base));
  });

  it("ignores the order the conditions were written in", () => {
    const swapped: RuleSignatureInput = {
      ...base,
      conditions: [
        { field: "category", operator: "=", value: "2" },
        { field: "to_status", operator: "=", value: "4" },
      ],
    };
    const other: RuleSignatureInput = {
      ...base,
      conditions: [
        { field: "to_status", operator: "=", value: "4" },
        { field: "category", operator: "=", value: "2" },
      ],
    };
    expect(ruleSignature(swapped)).toBe(ruleSignature(other));
  });

  it("treats numbers and their string form as the same value", () => {
    expect(ruleSignature({ ...base, actionConfig: { priority: 3 } })).toBe(
      ruleSignature({ ...base, actionConfig: { priority: "3" } }),
    );
    expect(ruleSignature({ ...base, conditions: [{ field: "to_status", operator: "=", value: 4 }] })).toBe(
      ruleSignature({ ...base, conditions: [{ field: "to_status", operator: "=", value: "4" }] }),
    );
  });

  it("drops blank config values so an untouched field splits nothing", () => {
    expect(ruleSignature({ ...base, actionConfig: { reason: "done", target: "" } })).toBe(
      ruleSignature(base),
    );
    expect(ruleSignature({ ...base, actionConfig: { reason: "done", target: null } })).toBe(
      ruleSignature(base),
    );
  });

  it("changes when the action or its config changes", () => {
    expect(ruleSignature({ ...base, actionKey: "issue.move_step_only" })).not.toBe(
      ruleSignature(base),
    );
    expect(ruleSignature({ ...base, actionConfig: { reason: "other" } })).not.toBe(
      ruleSignature(base),
    );
  });

  it("changes when the trigger changes, and treats a null template as blank", () => {
    expect(ruleSignature({ ...base, triggerKey: "issue.created" })).not.toBe(ruleSignature(base));
    expect(ruleSignature({ ...base, templateKey: null })).not.toBe(ruleSignature(base));
    expect(ruleSignature({ ...base, templateKey: "" })).toBe(ruleSignature({ ...base, templateKey: null }));
  });

  it("never returns the same string for two different shapes", () => {
    // field/value boundaries must not be re-interpretable: ONE condition whose
    // value carries a quote-comma pair is never two conditions
    const one: RuleSignatureInput = {
      triggerKey: "issue.moved",
      templateKey: "moved_to",
      actionKey: "issue.lock",
      conditions: [{ field: "to_status", operator: "=", value: 'a","b' }],
    };
    const two: RuleSignatureInput = {
      triggerKey: "issue.moved",
      templateKey: "moved_to",
      actionKey: "issue.lock",
      conditions: [
        { field: "to_status", operator: "=", value: "a" },
        { field: 'b"', operator: "=", value: "" },
      ],
    };
    expect(ruleSignature(one)).not.toBe(ruleSignature(two));
  });
});

describe("opposingLabelRuleConflict", () => {
  const base: RuleSignatureInput = {
    triggerKey: "issue.moved",
    templateKey: "moved_to",
    actionKey: "issue.add_label",
    actionConfig: { label: "7" },
    conditions: [{ field: "to_status", operator: "=", value: "4" }],
  };

  it("rejects adding and removing the same label in the same status", () => {
    expect(
      opposingLabelRuleConflict(base, {
        ...base,
        actionKey: "issue.remove_label",
      }),
    ).toBe(true);
  });

  it("blocks the same label in the same status across different events", () => {
    expect(
      opposingLabelRuleConflict(base, {
        ...base,
        triggerKey: "issue.created",
        templateKey: "created_any",
        actionKey: "issue.remove_label",
      }),
    ).toBe(true);
  });

  it("allows the same label in another status or a different label", () => {
    expect(
      opposingLabelRuleConflict(base, {
        ...base,
        actionKey: "issue.remove_label",
        conditions: [{ field: "to_status", operator: "=", value: "5" }],
      }),
    ).toBe(false);
    expect(
      opposingLabelRuleConflict(base, {
        ...base,
        actionKey: "issue.remove_label",
        actionConfig: { label: "8" },
      }),
    ).toBe(false);
  });

  it("treats a rule without a status condition as applying to every status", () => {
    expect(
      opposingLabelRuleConflict(
        { ...base, conditions: [] },
        { ...base, actionKey: "issue.remove_label" },
      ),
    ).toBe(true);
  });
});

describe("labelActionConflict", () => {
  const base: RuleSignatureInput = {
    triggerKey: "issue.moved",
    templateKey: "moved_to",
    actionKey: "issue.add_label",
    actionConfig: { label: "7" },
    conditions: [{ field: "to_status", operator: "=", value: "4" }],
  };

  it("allows a different label in the same status (user's ruling: คนละป้ายได้)", () => {
    expect(labelActionConflict(base, { ...base, actionConfig: { label: "8" } })).toBe(false);
  });

  it("blocks repeating the SAME label in the same event and status", () => {
    expect(labelActionConflict(base, { ...base })).toBe(true);
  });

  it("allows repeating a label action in another status", () => {
    expect(
      labelActionConflict(base, {
        ...base,
        actionConfig: { label: "8" },
        conditions: [{ field: "to_status", operator: "=", value: "5" }],
      }),
    ).toBe(false);
  });

  it("allows label actions from different triggers even when one is global", () => {
    expect(
      labelActionConflict(base, {
        ...base,
        triggerKey: "ma.depleted",
        templateKey: "ma_depleted",
        conditions: [],
        actionConfig: { label: "8" },
      }),
    ).toBe(false);
  });

  it("allows a global label rule when its event or label differs", () => {
    expect(
      labelActionConflict(base, {
        ...base,
        conditions: [],
        actionConfig: { label: "8" },
      }),
    ).toBe(false);
    expect(
      labelActionConflict(base, {
        ...base,
        triggerKey: "ma.expired",
        templateKey: "ma_expired_any",
        conditions: [],
        actionConfig: { label: "8" },
      }),
    ).toBe(false);
  });

  it("still blocks the same label across a global and a status scope", () => {
    expect(
      labelActionConflict(base, {
        ...base,
        conditions: [],
      }),
    ).toBe(true);
  });
});
