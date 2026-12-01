import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-off wording fix: "เมื่อ MA ของสัญญาหมด" conflated two different things.
 * The rule fires when MA HOURS run out (so the remedy is buying hours), not
 * when a contract expires — that is a separate `ma.expired` rule/label now.
 *
 * Raw SQL on purpose: the migration runner has no `tsconfig-paths`, so
 * importing `@kanban/shared` from a migration would fail. New titles are
 * regenerated at read time from the registry anyway; this only refreshes the
 * snapshots already stored in `rules.name` and the audit JSON in
 * `activity_logs.detail`.
 *
 * Idempotent — after the replace no stored string matches the old wording.
 */
export class RefreshMaDepletedRuleTitles1854000000000 implements MigrationInterface {
  name = "RefreshMaDepletedRuleTitles1854000000000";

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      UPDATE rules
      SET name = REPLACE(name, 'เมื่อ MA ของสัญญาหมด', 'เมื่อชั่วโมง MA หมด')
      WHERE name LIKE '%เมื่อ MA ของสัญญาหมด%'
    `);
    await queryRunner.query(`
      UPDATE activity_logs
      SET detail = REPLACE(detail, 'เมื่อ MA ของสัญญาหมด', 'เมื่อชั่วโมง MA หมด')
      WHERE detail LIKE '%เมื่อ MA ของสัญญาหมด%'
    `);
  }

  public async down(): Promise<void> {
    // no-op — the old wording was a misnomer; restoring it by guessing would
    // be wrong for rows created after the registry change.
  }
}
