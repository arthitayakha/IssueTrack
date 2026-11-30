import { MigrationInterface, QueryRunner } from "typeorm";

/**
 * One-off data fix: label/status colours used to be stored as palette names
 * ("pink", "red"…) and resolved to hex in the web theme. The picker now saves
 * the HEX directly, so rewrite the old name rows to the SAME hex the theme
 * used — no visible colour changes. Idempotent (`NOT LIKE '#%'`), and any
 * unknown/empty value falls back to the neutral grey.
 */
const NAME_TO_HEX = `CASE lower(trim(color))
  WHEN 'greenlight' THEN '#a5d6a7'
  WHEN 'green' THEN '#4caf50'
  WHEN 'greendark' THEN '#2e7d32'
  WHEN 'yellowlight' THEN '#fff59d'
  WHEN 'yellow' THEN '#ffeb3b'
  WHEN 'yellowdark' THEN '#f9a825'
  WHEN 'orangelight' THEN '#ffcc80'
  WHEN 'orange' THEN '#ff9800'
  WHEN 'orangedark' THEN '#ef6c00'
  WHEN 'redlight' THEN '#ef9a9a'
  WHEN 'red' THEN '#f44336'
  WHEN 'reddark' THEN '#c62828'
  WHEN 'purplelight' THEN '#ce93d8'
  WHEN 'purple' THEN '#9c27b0'
  WHEN 'purpledark' THEN '#6a1b9a'
  WHEN 'bluelight' THEN '#90caf9'
  WHEN 'blue' THEN '#2196f3'
  WHEN 'bluedark' THEN '#1565c0'
  WHEN 'cyanlight' THEN '#80deea'
  WHEN 'cyan' THEN '#00bcd4'
  WHEN 'cyandark' THEN '#00838f'
  WHEN 'pinklight' THEN '#f48fb1'
  WHEN 'pink' THEN '#e91e63'
  WHEN 'pinkdark' THEN '#ad1457'
  WHEN 'limelight' THEN '#dce775'
  WHEN 'lime' THEN '#9ccc65'
  WHEN 'limedark' THEN '#558b2f'
  WHEN 'graylight' THEN '#e0e0e0'
  WHEN 'gray' THEN '#9e9e9e'
  WHEN 'graydark' THEN '#616161'
  WHEN 'default' THEN '#9e9e9e'
  ELSE '#9e9e9e'
END`;

export class ColorNamesToHex1853000000000 implements MigrationInterface {
  name = "ColorNamesToHex1853000000000";

  async up(queryRunner: QueryRunner): Promise<void> {
    for (const table of ["labels", "issue_statuses"]) {
      await queryRunner.query(`
        UPDATE ${table}
        SET color = ${NAME_TO_HEX}
        WHERE color IS NOT NULL AND color NOT LIKE '#%'
      `);
    }
  }

  // Irreversible: the original names are not kept anywhere after the rewrite.
  async down(): Promise<void> {}
}
