import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * Ships the hidden "customer may edit title/description" switch as a rule row:
 * the status comes from step ①'s `to_status` condition (รอรับเรื่อง = id 1), and
 * `RulesEngineService.customerEditStatuses()` reads it before every edit.
 *
 * The action is `unsupported` in the shared registry so the wizard never
 * offers it as a create/edit action — the row stays a silent switch in the DB,
 * just like the delete switch before it was exposed. Idempotent — a hand-made
 * rule with this action key skips the seed.
 */
export class SeedCustomerEditStatusRule1860000000000 implements MigrationInterface {
  name = "SeedCustomerEditStatusRule1860000000000";

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `INSERT INTO rules (name, trigger_key, template_key, category, action_key, action_config, conditions, is_active, stop_on_error, created_by)
       SELECT 'กำหนดสถานะที่ลูกค้าแก้หัวข้อ/คำอธิบายได้', 'issue.moved', 'moved_to', 'card_move', 'issue.customer_edit_status', '{}'::jsonb,
              '[{"field":"to_status","operator":"=","value":"1"}]'::jsonb, true, false, NULL
       WHERE NOT EXISTS (SELECT 1 FROM rules WHERE action_key = 'issue.customer_edit_status')`,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    // only the seeded row — a rule an admin renamed keeps its own name check
    await queryRunner.query(
      `DELETE FROM rules WHERE action_key = 'issue.customer_edit_status' AND name = 'กำหนดสถานะที่ลูกค้าแก้หัวข้อ/คำอธิบายได้'`,
    );
  }
}
