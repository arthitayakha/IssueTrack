import { RuleNameRefreshService } from "../modules/rules/rule-name-refresh.service";

/**
 * Rule titles are generated snapshots. Renaming a referenced entity must
 * rewrite only the rules that actually point at it, and a broken lookup must
 * never break the rename that triggered the refresh (fail-open).
 */

type RepoStub = { find: jest.Mock; save: jest.Mock };

function repoStub(rows: Record<string, unknown>[] = []): RepoStub {
  return {
    find: jest.fn().mockResolvedValue(rows),
    save: jest.fn(async (value: unknown) => value),
  };
}

function makeService(ruleRows: Record<string, unknown>[]) {
  const rules = repoStub(ruleRows);
  const statuses = repoStub([{ id: 7, name: "กรอกเวลาจริง" }]);
  const others = () => repoStub();
  type Args = ConstructorParameters<typeof RuleNameRefreshService>;
  const service = new RuleNameRefreshService(
    ...([rules, statuses, others(), others(), others(), others(), others()] as unknown as Args),
  );
  return { service, rules, statuses };
}

const staleRule = (overrides: Record<string, unknown> = {}) => ({
  id: 235,
  name: "การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน",
  triggerKey: "board.policy",
  templateKey: "stale_in_status",
  actionKey: "issue.notify_stale",
  actionConfig: {},
  conditions: [
    { field: "status", operator: "=", value: "7", position: 0 },
    { field: "days", operator: "=", value: "7", position: 1 },
  ],
  ...overrides,
});

describe("RuleNameRefreshService", () => {
  it("rewrites only rules whose conditions name the renamed status", async () => {
    const unrelated = staleRule({
      id: 99,
      conditions: [{ field: "status", operator: "=", value: "4", position: 0 }],
    });
    const { service, rules } = makeService([staleRule(), unrelated]);

    const changed = await service.refresh("status", 7);

    expect(changed).toBe(1);
    expect(rules.save).toHaveBeenCalledTimes(1);
    const saved = rules.save.mock.calls[0][0] as Array<{ name: string }>;
    expect(saved[0].name).toContain("กรอกเวลาจริง");
    expect(saved[0].name).not.toContain("Review");
    expect(unrelated.name).toContain("Review");
  });

  it("saves nothing when the generated name is already current", async () => {
    const current = staleRule({
      name: "การ์ดในสถานะ กรอกเวลาจริง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง",
    });
    const { service, rules } = makeService([current]);

    await expect(service.refresh("status", 7)).resolves.toBe(0);
    expect(rules.save).not.toHaveBeenCalled();
  });

  it("fails open when a lookup breaks", async () => {
    const { service, rules } = makeService([staleRule()]);
    rules.find.mockRejectedValue(new Error("db down"));

    await expect(service.refresh("status", 7)).resolves.toBe(0);
    expect(rules.save).not.toHaveBeenCalled();
  });
});
