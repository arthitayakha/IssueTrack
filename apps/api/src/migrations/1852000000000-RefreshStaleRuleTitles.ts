import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-off data fix for the three rules whose generated title was frozen with
 * the old status name "Review" (status id 7, now "กรอกเวลาจริง"). Their
 * conditions already point at the id, so only the snapshot string in
 * `rules.name` needed refreshing.
 *
 * Raw SQL on purpose: the migration runner has no `tsconfig-paths`, so
 * importing `@kanban/shared` from a migration would fail. Going forward the
 * API regenerates titles on read and on rename of any referenced entity.
 *
 * Idempotent — after the replace no name matches the old word any more.
 */
export class RefreshStaleRuleTitles1852000000000 implements MigrationInterface {
  name = "RefreshStaleRuleTitles1852000000000";

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      UPDATE rules
      SET name = REPLACE(name, 'Review', 'กรอกเวลาจริง')
      WHERE name LIKE '%Review%'
    `);
  }

  public async down(): Promise<void> {
    // no-op — irreparable by guessing: the old snapshot cannot be rebuilt once
    // the status itself has been renamed (and the word may be reused elsewhere).
  }
}
