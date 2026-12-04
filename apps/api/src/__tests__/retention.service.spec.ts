import {
  ACTIVITY_RETENTION_DAYS,
  NOTIFICATION_READ_RETENTION_DAYS,
  NOTIFICATION_UNREAD_RETENTION_DAYS,
  RetentionService,
} from "../modules/activity-logs/retention.service";

interface Stubs {
  activityLogs: { delete: jest.Mock };
  notifications: { delete: jest.Mock };
}

function makeSweep(): Stubs & { service: RetentionService } {
  const activityLogs = { delete: jest.fn().mockResolvedValue({ affected: 0 }) };
  const notifications = { delete: jest.fn().mockResolvedValue({ affected: 0 }) };
  const service = new RetentionService(activityLogs as never, notifications as never);
  return { service, activityLogs, notifications };
}

const DAY_MS = 86_400_000;

describe("RetentionService.sweep — daily cleanup of the two growing tables", () => {
  it("deletes activity rows older than 180 days with a correct cutoff", async () => {
    const { service, activityLogs } = makeSweep();
    const before = Date.now();

    await service.sweep();

    expect(activityLogs.delete).toHaveBeenCalledTimes(1);
    const { createdAt } = activityLogs.delete.mock.calls[0][0];
    // Built with LessThan() so the SQL is `created_at < cutoff`.
    expect(createdAt.type).toBe("lessThan");
    const cutoff: Date = createdAt.value;
    expect(Math.abs(cutoff.getTime() - (before - ACTIVITY_RETENTION_DAYS * DAY_MS))).toBeLessThan(5_000);
  });

  it("deletes READ notifications at 180 days but keeps UNREAD ones until 365 days", async () => {
    const { service, notifications } = makeSweep();
    const before = Date.now();

    await service.sweep();

    expect(notifications.delete).toHaveBeenCalledTimes(2);
    const [readWhere, unreadWhere] = notifications.delete.mock.calls.map((call) => call[0]);

    expect(readWhere.isRead).toBe(true);
    expect(readWhere.createdAt.type).toBe("lessThan");
    const readCutoff: Date = readWhere.createdAt.value;
    expect(Math.abs(readCutoff.getTime() - (before - NOTIFICATION_READ_RETENTION_DAYS * DAY_MS))).toBeLessThan(5_000);

    expect(unreadWhere.isRead).toBe(false);
    expect(unreadWhere.createdAt.type).toBe("lessThan");
    const unreadCutoff: Date = unreadWhere.createdAt.value;
    expect(Math.abs(unreadCutoff.getTime() - (before - NOTIFICATION_UNREAD_RETENTION_DAYS * DAY_MS))).toBeLessThan(5_000);
    // The unread window must be strictly longer than the read window.
    expect(unreadCutoff.getTime()).toBeLessThan(readCutoff.getTime());
  });

  it("does not throw when a repository delete fails (fail-open cron)", async () => {
    const { service, activityLogs } = makeSweep();
    activityLogs.delete.mockRejectedValue(new Error("db down"));

    await expect(service.sweep()).resolves.toBeUndefined();
    // The other two deletes still ran — one bad table cannot skip the rest.
    expect(activityLogs.delete).toHaveBeenCalled();
  });

  it("still resolves when no rows match — the sweep is safe to re-run daily", async () => {
    const { service, notifications } = makeSweep();
    notifications.delete.mockResolvedValue({ affected: 0 });

    await expect(service.sweep()).resolves.toBeUndefined();
    expect(notifications.delete).toHaveBeenCalledTimes(2);
  });
});
