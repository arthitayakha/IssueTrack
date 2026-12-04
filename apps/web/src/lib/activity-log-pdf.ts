import { theme } from "@/lib/theme";
import { alpha } from "@mui/material/styles";
import type { CustomTableLayout, TableCell, TDocumentDefinitions } from "pdfmake/interfaces";
import type { ActivityLogDto } from "@kanban/shared";
import { ensureFonts, FONT_FAMILY, getPdfMake } from "./report-pdf";

const PAGE_MARGIN: [number, number, number, number] = [24, 26, 24, 32];
const CONTENT_WIDTH = 841.89 - PAGE_MARGIN[0] - PAGE_MARGIN[2];

export interface ActivityLogPdfInput {
  rows: ActivityLogDto[];
  locale: string;
  title: string;
  generatedLine: string;
  filterLines: string[];
  totalLine: string;
  filename: string;
  labels: { time: string; actor: string; role: string; type: string; action: string; detail: string };
  typeLabel: (type: ActivityLogDto["type"]) => string;
  actionLabel: (action: string) => string;
  detailLabel: (row: ActivityLogDto) => string;
}

function tableLayout(): CustomTableLayout {
  return {
    hLineWidth: (i, node) => (i === 0 || i === 1 || i === node.table.body.length ? 0.8 : 0.5),
    vLineWidth: () => 0.5,
    hLineColor: (i) => (i <= 1 ? theme.palette.navy.main : theme.palette.divider),
    vLineColor: () => theme.palette.divider,
    paddingLeft: () => 5,
    paddingRight: () => 5,
    paddingTop: () => 4,
    paddingBottom: () => 4,
    fillColor: (rowIndex) => rowIndex === 0 ? theme.palette.navy.main : rowIndex % 2 === 0 ? alpha(theme.palette.navy.main, 0.03) : null,
  };
}

function buildDoc(input: ActivityLogPdfInput): TDocumentDefinitions {
  const widths = [100, 125, 90, 105, 120, "*"];
  const head: TableCell[] = [
    { text: input.labels.time, style: "head" }, { text: input.labels.actor, style: "head" },
    { text: input.labels.role, style: "head" }, { text: input.labels.type, style: "head" },
    { text: input.labels.action, style: "head" }, { text: input.labels.detail, style: "head" },
  ];
  const body: TableCell[][] = input.rows.map((row) => [
    { text: new Date(row.createdAt).toLocaleString(input.locale, { dateStyle: "short", timeStyle: "medium" }), style: "cellWrap" },
    { text: row.actorName ?? "—", style: "cell" }, { text: row.actorRole ?? "—", style: "cell" },
    { text: input.typeLabel(row.type), style: "cell" }, { text: input.actionLabel(row.action), style: "cell" },
    { text: input.detailLabel(row) || "—", style: "cellWrap" },
  ]);
  return {
    pageSize: "A4", pageOrientation: "landscape", pageMargins: PAGE_MARGIN,
    defaultStyle: { font: FONT_FAMILY, fontSize: 8.5, color: theme.palette.text.primary },
    info: { title: input.title },
    styles: {
      title: { fontSize: 13, bold: true, color: theme.palette.navy.main, margin: [0, 0, 0, 3] },
      meta: { fontSize: 7.5, color: theme.palette.text.secondary, margin: [0, 0, 0, 1] },
      head: { bold: true, color: theme.palette.common.white, fontSize: 8.5 },
      cell: { fontSize: 8.5, wordBreak: "break-all" }, cellWrap: { fontSize: 8.5, wordBreak: "normal" },
    },
    content: [
      { text: input.title, style: "title" }, ...input.filterLines.map((text) => ({ text, style: "meta" as const })),
      { text: input.generatedLine, style: "meta" }, { text: input.totalLine, style: "meta" },
      { canvas: [{ type: "line", x1: 0, y1: 0, x2: CONTENT_WIDTH, y2: 0, lineWidth: 1, lineColor: theme.palette.navy.main }], margin: [0, 5, 0, 8] },
      { table: { headerRows: 1, widths, body: [head, ...body] }, layout: tableLayout() },
    ],
    footer: (currentPage, pageCount) => ({ text: `${currentPage} / ${pageCount}`, alignment: "right", fontSize: 7, color: theme.palette.text.secondary, margin: [PAGE_MARGIN[0], 0, PAGE_MARGIN[2], 0] }),
  };
}

export async function exportActivityLogPdf(input: ActivityLogPdfInput): Promise<void> {
  const pdfMake = await getPdfMake();
  await ensureFonts(pdfMake);
  await pdfMake.createPdf(buildDoc(input)).download(input.filename);
}
