import type { ActivityLogDto } from "@kanban/shared";
import {
  buildStandardReportPdfDoc,
  ensureFonts,
  getPdfMake,
} from "./report-pdf";

export interface ActivityLogPdfInput {
  rows: ActivityLogDto[];
  locale: string;
  title: string;
  generatedLine: string;
  creatorLine?: string;
  filterLines: string[];
  totalLine: string;
  filename: string;
  labels: { time: string; actor: string; role: string; type: string; action: string; detail: string };
  typeLabel: (type: ActivityLogDto["type"]) => string;
  actionLabel: (action: string) => string;
  detailLabel: (row: ActivityLogDto) => string;
}

function buildDoc(input: ActivityLogPdfInput) {
  return buildStandardReportPdfDoc({
    title: input.title,
    metaLines: [...input.filterLines, input.generatedLine, ...(input.creatorLine ? [input.creatorLine] : []), input.totalLine],
    keys: ["time", "actor", "role", "type", "action", "detail"],
    headers: [input.labels.time, input.labels.actor, input.labels.role, input.labels.type, input.labels.action, input.labels.detail],
    // Keep the metadata columns compact and give the reclaimed width to the
    // detail column, which is the long-form content of the activity report.
    widths: [78, 88, 72, 82, 88, 250],
    data: input.rows.map((row) => [
      new Date(row.createdAt).toLocaleString(input.locale, { dateStyle: "short", timeStyle: "medium" }),
      row.actorName ?? "—",
      row.actorRole ?? "—",
      input.typeLabel(row.type),
      input.actionLabel(row.action),
      input.detailLabel(row) || "—",
    ]),
  });
}

export async function exportActivityLogPdf(input: ActivityLogPdfInput): Promise<void> {
  const pdfMake = await getPdfMake();
  await ensureFonts(pdfMake);
  await pdfMake.createPdf(buildDoc(input)).download(input.filename);
}
