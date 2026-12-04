import { Injectable, Logger } from "@nestjs/common";
import { Cron } from "@nestjs/schedule";
import { InjectRepository } from "@nestjs/typeorm";
import { LessThan, Repository } from "typeorm";
import { ActivityLog } from "./entities/activity-log.entity";
import { Notification } from "../notifications/entities/notification.entity";

/** Days of history we keep. Exported so the unit test can assert the cutoffs. */
export const ACTIVITY_RETENTION_DAYS = 180;
export const NOTIFICATION_READ_RETENTION_DAYS = 180;
/** Unread rows stay longer — a bell the user has not dealt with must not vanish. */
export const NOTIFICATION_UNREAD_RETENTION_DAYS = 365;

const DAY_MS = 86_400_000;

/**
 * Daily housekeeping for the two ever-growing tables: the global
 * `ActivityLogInterceptor` writes a row for every successful mutation, and
 * notifications fan out on every card move/assignment. Neither has a delete
 * path beyond per-entity cleanup, so without this sweep the /logs page and
 * the bell inbox grow without bound.
 *
 * Runs at 09:00 Asia/Bangkok like the other four sweeps in the app, with the
 * same fail-open contract: a DB error is logged as a warning, never thrown
 * into the scheduler (and never breaks any request).
 */
@Injectable()
export class RetentionService {
  private readonly logger = new Logger(RetentionService.name);

  constructor(
    @InjectRepository(ActivityLog)
    private readonly activityLogs: Repository<ActivityLog>,
    @InjectRepository(Notification)
    private readonly notifications: Repository<Notification>,
  ) {}

  /** ทุกเช้า 09:00 — ลบประวัติเก่า + แจ้งเตือนที่อ่านแล้วเก่า + unread ที่เก่ามาก */
  @Cron("0 9 * * *", { name: "retention-sweep", timeZone: "Asia/Bangkok" })
  async sweep(): Promise<void> {
    const now = Date.now();
    const logsCutoff = new Date(now - ACTIVITY_RETENTION_DAYS * DAY_MS);
    const readCutoff = new Date(now - NOTIFICATION_READ_RETENTION_DAYS * DAY_MS);
    const unreadCutoff = new Date(now - NOTIFICATION_UNREAD_RETENTION_DAYS * DAY_MS);

    // Each delete is independently fail-open: a broken table cannot skip the
    // other two cleanups, and no error ever escapes into the scheduler.
    const logs = await this.remove("activity_logs", () =>
      this.activityLogs.delete({ createdAt: LessThan(logsCutoff) }),
    );
    const read = await this.remove("notifications (read)", () =>
      this.notifications.delete({ isRead: true, createdAt: LessThan(readCutoff) }),
    );
    const unread = await this.remove("notifications (unread)", () =>
      this.notifications.delete({ isRead: false, createdAt: LessThan(unreadCutoff) }),
    );

    this.logger.log(
      `retention sweep done: activity_logs=${logs}, notifications(read)=${read}, notifications(unread)=${unread}`,
    );
  }

  /** Returns the number of rows removed (0 on error), never throws. */
  private async remove(label: string, deleteFn: () => Promise<{ affected?: number | null }>): Promise<number> {
    try {
      const result = await deleteFn();
      const affected = result.affected ?? 0;
      if (affected > 0) this.logger.log(`retention: removed ${affected} row(s) from ${label}`);
      return affected;
    } catch (error) {
      this.logger.warn(`retention cleanup failed for ${label}: ${(error as Error).message}`);
      return 0;
    }
  }
}
