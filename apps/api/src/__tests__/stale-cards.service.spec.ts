import { StaleCardsService } from "../modules/rules/stale-cards.service";

/**
 * The 09:00 stale sweep — the only caller of `notifyStaleCard()`:
 *
 *   - rings **every day** until the card reaches เสร็จสิ้น: the query takes a
 *     card whose `stale_notified_at` is NULL (just moved in) or older than
 *     today, then stamps it right after the bell;
 *   - a rule pointed at the done column is skipped entirely;
 *   - the bell prints each card's REAL age from `status_changed_at` (matching
 *     the board chip), not the rule's threshold; an unreadable stamp falls
 *     back to that threshold;
 *   - never rings for a trashed card or a card that is not past the days;
 *   - no active rule (or an unreadable rules table) = the sweep does
 *     nothing at all (fail open, same contract as the app-expiry sweep);
 *   - a broken round is swallowed — the cron must never take the API down.
 *
 * Stubbed repositories only — safe to run while `npm run dev` is up.
 */

interface Stubs {
  issues: { find: jest.Mock; update: jest.Mock };
  rulesEngine: { staleRules: jest.Mock };
  notifications: { notifyStaleCard: jest.Mock };
}

function makeSweep(): Stubs & { service: StaleCardsService } {
  const issues = {
    find: jest.fn().mockResolvedValue([]),
    update: jest.fn().mockResolvedValue({ affected: 1 }),
  };
  const rulesEngine = { staleRules: jest.fn().mockResolvedValue([]) };
  const notifications = { notifyStaleCard: jest.fn().mockResolvedValue(undefined) };
  const service = new StaleCardsService(
    issues as never,
    rulesEngine as never,
    notifications as never,
  );
  return { service, issues, rulesEngine, notifications };
}

const OLD_STAMP = new Date(Date.now() - 10 * 86_400_000); // 10 days ago

describe("StaleCardsService.sweep — the daily stale bell", () => {
  it("does nothing at all when no rule is active (fail open)", async () => {
    const { service, issues, notifications } = makeSweep();

    await service.sweep();

    expect(issues.find).not.toHaveBeenCalled();
    expect(issues.update).not.toHaveBeenCalled();
    expect(notifications.notifyStaleCard).not.toHaveBeenCalled();
  });

  it("asks for cards that have not rung today, non-trashed and past the cutoff", async () => {
    const { service, issues, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 7 }]);
    const before = Date.now();

    await service.sweep();

    expect(issues.find).toHaveBeenCalledTimes(1);
    const { where, relations } = issues.find.mock.calls[0][0];
    expect(where.statusId).toBe(3);
    // Or(IsNull(), LessThan(today 00:00 Bangkok)) — yesterday's stamp rings again
    expect(where.staleNotifiedAt.type).toBe("or");
    expect(where.deletedAt).toEqual(expect.anything()); // IS NULL
    expect(where.statusChangedAt).toEqual(expect.anything()); // < cutoff
    // cutoff ≈ now − 7 days (a second of slack either way)
    const cutoff: Date = where.statusChangedAt.value;
    expect(Math.abs(cutoff.getTime() - (before - 7 * 86_400_000))).toBeLessThan(5_000);
    expect(relations).toContain("status");
  });

  it("skips a rule pointed at เสร็จสิ้น — the bell stops when the work is done", async () => {
    const { service, issues, notifications, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 4, days: 7 }]);

    await service.sweep();

    expect(issues.find).not.toHaveBeenCalled();
    expect(notifications.notifyStaleCard).not.toHaveBeenCalled();
  });

  it("notifies with the status + the card's REAL age, and stamps the card", async () => {
    const { service, issues, notifications, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 7 }]);
    issues.find.mockResolvedValue([
      { id: 42, title: "POS error", status: { name: "Review" }, statusChangedAt: OLD_STAMP },
    ]);

    await service.sweep();

    expect(notifications.notifyStaleCard).toHaveBeenCalledWith({
      issue: expect.objectContaining({ id: 42 }),
      statusName: "Review",
      // 10 days old in the database — NOT the rule's 7-day threshold
      days: 10,
    });
    // the stamp lands after the bell — a lost stamp only means a rare
    // second ring, a lost bell would be silent forever
    expect(issues.update).toHaveBeenCalledWith(42, {
      staleNotifiedAt: expect.any(Date),
    });
  });

  it("rings every card the rule covers, stamping each one", async () => {
    const { service, issues, notifications, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 3 }]);
    issues.find.mockResolvedValue([
      { id: 1, title: "a", status: { name: "Review" } },
      { id: 2, title: "b", status: { name: "Review" } },
    ]);

    await service.sweep();
    expect(notifications.notifyStaleCard).toHaveBeenCalledTimes(2);
    expect(issues.update).toHaveBeenCalledTimes(2);
    expect(issues.update).toHaveBeenNthCalledWith(1, 1, { staleNotifiedAt: expect.any(Date) });
    expect(issues.update).toHaveBeenNthCalledWith(2, 2, { staleNotifiedAt: expect.any(Date) });
  });

  it("each card shows its own age, not one shared rule number", async () => {
    const { service, issues, notifications, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 7 }]);
    issues.find.mockResolvedValue([
      {
        id: 1,
        title: "a",
        status: { name: "Review" },
        statusChangedAt: new Date(Date.now() - 14 * 86_400_000),
      },
      {
        id: 2,
        title: "b",
        status: { name: "Review" },
        statusChangedAt: new Date(Date.now() - 23 * 86_400_000),
      },
    ]);

    await service.sweep();

    expect(notifications.notifyStaleCard).toHaveBeenCalledTimes(2);
    expect(notifications.notifyStaleCard).toHaveBeenNthCalledWith(
      1,
      expect.objectContaining({ days: 14 }),
    );
    expect(notifications.notifyStaleCard).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ days: 23 }),
    );
  });

  it("falls back to the rule's days when a card's stamp is unreadable", async () => {
    const { service, issues, notifications, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 7 }]);
    issues.find.mockResolvedValue([
      { id: 1, title: "a", status: { name: "Review" }, statusChangedAt: "not-a-date" },
      { id: 2, title: "b", status: { name: "Review" }, statusChangedAt: null },
    ]);

    await service.sweep();

    expect(notifications.notifyStaleCard).toHaveBeenCalledTimes(2);
    for (const call of notifications.notifyStaleCard.mock.calls) {
      expect(call[0].days).toBe(7);
    }
  });

  it("one round per rule — several rules each get their own query", async () => {
    const { service, issues, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([
      { statusId: 3, days: 3 },
      { statusId: 7, days: 14 },
    ]);

    await service.sweep();

    expect(issues.find).toHaveBeenCalledTimes(2);
    expect(issues.find.mock.calls[0][0].where.statusId).toBe(3);
    expect(issues.find.mock.calls[1][0].where.statusId).toBe(7);
  });

  it("swallows a broken round — the cron must never take the API down", async () => {
    const { service, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockRejectedValue(new Error("connection lost"));

    await expect(service.sweep()).resolves.toBeUndefined();
  });

  it("a failed lookup mid-round stops that round without throwing", async () => {
    const { service, issues, rulesEngine } = makeSweep();
    rulesEngine.staleRules.mockResolvedValue([{ statusId: 3, days: 7 }]);
    issues.find.mockRejectedValue(new Error("connection refused"));

    await expect(service.sweep()).resolves.toBeUndefined();
    expect(issues.update).not.toHaveBeenCalled();
  });
});
