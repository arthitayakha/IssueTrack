import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-off data fix: a card whose contract has reached its due date must carry
 * ONLY the "MA หมดอายุ" label — the "ชั่วโมง MA หมด" label is retired because
 * buying hours is no longer possible on an expired contract (renew / cancel
 * instead). Before the precedence fix the two syncs ran independently, so a
 * pair that was both latched depleted AND expired (e.g. CRM × คร้าบสวน) ended
 * up with both labels on the same card.
 *
 * The label id is read from the active `ma.depleted → issue.add_label` rule —
 * no id or name is hardcoded. Only live cards of an EXPIRED pair whose
 * reporter belongs to that company are touched; `issue_labels` rows and a
 * dangling `issues.label_id` are removed, nothing else is changed.
 *
 * Raw SQL on purpose (same as 1852): the migration runner has no
 * `tsconfig-paths`, so `@kanban/shared` cannot be imported here. The rule
 * engine now enforces the same precedence from code on every future sync.
 *
 * Idempotent — re-running deletes nothing once those rows are gone.
 */
export class DropDepletedLabelOnExpiredPairs1855000000000 implements MigrationInterface {
  name = "DropDepletedLabelOnExpiredPairs1855000000000";

  /** Reused verbatim by both statements so they can never disagree. */
  private static readonly targets = `
    WITH depleted_label AS (
      SELECT DISTINCT (action_config ->> 'label')::int AS id
      FROM rules
      WHERE trigger_key = 'ma.depleted'
        AND action_key = 'issue.add_label'
        AND is_active = true
        AND action_config ->> 'label' ~ '^[0-9]+$'
    ),
    latest_pair AS (
      SELECT DISTINCT ON (app_id, company_id) app_id, company_id, expires_at
      FROM app_companies
      WHERE cancelled_at IS NULL
      ORDER BY app_id, company_id, id DESC
    ),
    expired_pair AS (
      SELECT app_id, company_id
      FROM latest_pair
      WHERE expires_at IS NOT NULL AND expires_at::date <= CURRENT_DATE
    ),
    target_issues AS (
      SELECT i.id
      FROM issues i
      JOIN expired_pair ep ON ep.app_id = i.app_id
      JOIN users u ON u.id = i.customer_id AND u.company_id = ep.company_id
      WHERE i.deleted_at IS NULL
    )
  `;

  public async up(queryRunner: QueryRunner): Promise<void> {
    const cte = DropDepletedLabelOnExpiredPairs1855000000000.targets;
    await queryRunner.query(`
      ${cte}
      DELETE FROM issue_labels il
      USING target_issues ti, depleted_label dl
      WHERE il.issue_id = ti.id AND il.label_id = dl.id
    `);
    await queryRunner.query(`
      ${cte}
      UPDATE issues i
      SET label_id = NULL
      FROM target_issues ti, depleted_label dl
      WHERE i.id = ti.id AND i.label_id = dl.id
    `);
  }

  public async down(): Promise<void> {
    // no-op — the removed join rows cannot be reconstructed: after a renewal
    // the same card legitimately gets the label back from the live rule.
  }
}
