import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-off data fix: a card that has reached เสร็จสิ้น (status id 4, the single
 * DONE_STATUS_ID) must NOT carry any MA label. Previously the board merely
 * hid the chip while `issue_labels` kept the row, so a finished card still
 * showed "MA หมดอายุ" in its detail popup.
 *
 * The label ids come from EVERY `ma.depleted` / `ma.expired` rule — including
 * paused ones — so a label attached before its rule was paused is cleaned too.
 * No name or id is hardcoded. Only live cards in the done column are touched;
 * `issue_labels` rows and a dangling `issues.label_id` are removed, nothing
 * else changes. The rule engine now enforces the same contract on every move
 * and every bulk sync, so this is a one-time cleanup only.
 *
 * Raw SQL on purpose (same as 1852 / 1855): no `tsconfig-paths` in the runner.
 * Idempotent — re-running deletes nothing once those rows are gone.
 */
export class DetachMaLabelsOnDoneCards1856000000000 implements MigrationInterface {
  name = "DetachMaLabelsOnDoneCards1856000000000";

  private static readonly targets = `
    WITH ma_label AS (
      SELECT DISTINCT (action_config ->> 'label')::int AS id
      FROM rules
      WHERE trigger_key IN ('ma.depleted', 'ma.expired')
        AND action_key = 'issue.add_label'
        AND action_config ->> 'label' ~ '^[0-9]+$'
    ),
    done_issues AS (
      SELECT id FROM issues
      WHERE status_id = 4 AND deleted_at IS NULL
    )
  `;

  public async up(queryRunner: QueryRunner): Promise<void> {
    const cte = DetachMaLabelsOnDoneCards1856000000000.targets;
    await queryRunner.query(`
      ${cte}
      DELETE FROM issue_labels il
      USING done_issues di, ma_label ml
      WHERE il.issue_id = di.id AND il.label_id = ml.id
    `);
    await queryRunner.query(`
      ${cte}
      UPDATE issues i
      SET label_id = NULL
      FROM done_issues di, ma_label ml
      WHERE i.id = di.id AND i.label_id = ml.id
    `);
  }

  public async down(): Promise<void> {
    // no-op — the removed join rows are intentionally gone: a finished card
    // must stay clean even after a rule is re-enabled or a contract renewed.
  }
}
