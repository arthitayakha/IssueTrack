import type { RuleActivityDto } from "@kanban/shared";
import {
  buildStandardReportPdfDoc,
  ensureFonts,
  getPdfMake,
} from "./report-pdf";

/**
 * PDF export for the automation run-history dialog.
 * Reuses the same pdfmake + Thai Sarabun font infrastructure as /reports.
 */

export interface RuleActivityPdfInput {
  rows: RuleActivityDto[];
  locale: string;
  title: string;
  generatedLine: string;
  creatorLine?: string;
  filterLines: string[];
  total: number;
  filename: string;
  labels: {
    time: string;
    actor: string;
    action: string;
    rule: string;
    total: string;
  };
  actionLabel: (action: string) => string;
}

function buildDoc(input: RuleActivityPdfInput) {
  return buildStandardReportPdfDoc({
    title: input.title,
    metaLines: [...input.filterLines, input.generatedLine, ...(input.creatorLine ? [input.creatorLine] : []), input.labels.total],
    keys: ["time", "actor", "action", "rule"],
    headers: [input.labels.time, input.labels.actor, input.labels.action, input.labels.rule],
    widths: [120, 150, 140, "*"],
    data: input.rows.map((row) => [
      new Date(row.createdAt).toLocaleString(input.locale, { dateStyle: "short", timeStyle: "medium" }),
      [row.actorName ?? "—", row.actorRole ?? ""].filter(Boolean).join("\n"),
      input.actionLabel(row.action),
      row.ruleName ?? (row.ruleId != null ? `#${row.ruleId}` : "—"),
    ]),
  });
}

export async function exportRuleActivityPdf(input: RuleActivityPdfInput): Promise<void> {
  const pdfMake = await getPdfMake();
  await ensureFonts(pdfMake);
  await pdfMake.createPdf(buildDoc(input)).download(input.filename);
}
