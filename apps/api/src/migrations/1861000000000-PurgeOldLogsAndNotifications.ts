import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-time backfill for the daily RetentionService sweep (apps/api/src/modules/
 * activity-logs/retention.service.ts): hard-delete activity rows older than
 * 180 days, notifications already read older than 180 days, and unread
 * notifications older than 365 days (a bell the user has not dealt with stays
 * longer). Irreversible — take a pg_dump before running. `down()` is a no-op.
 *
 * Also adds the two indexes the sweep needs — without one on `created_at`,
 * every DELETE sequential-scans a table that only ever grows.
 *
 * Raw SQL literals on purpose: the migration runner has no tsconfig-paths,
 * so nothing here may import from `@kanban/shared`.
 */
export class PurgeOldLogsAndNotifications1861000000000 implements MigrationInterface {
  name = "PurgeOldLogsAndNotifications1861000000000";

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "IDX_activity_logs_created_at" ON "activity_logs" ("created_at")`,
    );
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "IDX_notifications_read_created_at" ON "notifications" ("is_read", "created_at")`,
    );
    await queryRunner.query(
      `DELETE FROM "activity_logs" WHERE "created_at" < NOW() - INTERVAL '180 days'`,
    );
    await queryRunner.query(
      `DELETE FROM "notifications" WHERE "is_read" = true AND "created_at" < NOW() - INTERVAL '180 days'`,
    );
    await queryRunner.query(
      `DELETE FROM "notifications" WHERE "is_read" = false AND "created_at" < NOW() - INTERVAL '365 days'`,
    );
  }

  public async down(): Promise<void> {
    // Hard delete cannot be undone — keep the indexes (harmless, useful) and
    // leave the rows gone. Same contract as the earlier cleanup migration.
    return;
  }
}
