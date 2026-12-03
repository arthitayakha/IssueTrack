import { theme } from "@/lib/theme";
import { alpha } from "@mui/material/styles";
import type {
  CustomTableLayout,
  TDocumentDefinitions,
  TableCell,
} from "pdfmake/interfaces";
import type { RuleActivityDto } from "@kanban/shared";
import { ensureFonts, FONT_FAMILY, getPdfMake } from "./report-pdf";

/**
 * PDF export for the automation run-history dialog.
 * Reuses the same pdfmake + Thai Sarabun font infrastructure as /reports.
 */

const PAGE_MARGIN: [number, number, number, number] = [24, 26, 24, 32];
const CONTENT_WIDTH = 841.89 - PAGE_MARGIN[0] - PAGE_MARGIN[2];

export interface RuleActivityPdfInput {
  rows: RuleActivityDto[];
  locale: string;
  title: string;
  generatedLine: string;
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

function tableLayout(): CustomTableLayout {
  return {
    hLineWidth: (i, node) =>
      i === 0 || i === 1 || i === node.table.body.length ? 0.8 : 0.5,
    vLineWidth: () => 0.5,
    hLineColor: (i) => (i <= 1 ? theme.palette.navy.main : theme.palette.divider),
    vLineColor: () => theme.palette.divider,
    paddingLeft: () => 5,
    paddingRight: () => 5,
    paddingTop: () => 4,
    paddingBottom: () => 4,
    fillColor: (rowIndex) => {
      if (rowIndex === 0) return theme.palette.navy.main;
      return rowIndex % 2 === 0 ? alpha(theme.palette.navy.main, 0.03) : null;
    },
  };
}

function buildDoc(input: RuleActivityPdfInput): TDocumentDefinitions {
  const widths = [120, 150, 140, "*"];
  const head: TableCell[] = [
    { text: input.labels.time, style: "head" },
    { text: input.labels.actor, style: "head" },
    { text: input.labels.action, style: "head" },
    { text: input.labels.rule, style: "head" },
  ];

  const body: TableCell[][] = input.rows.map((row) => {
    const time = new Date(row.createdAt).toLocaleString(input.locale, {
      dateStyle: "short",
      timeStyle: "medium",
    });
    const actor = [row.actorName ?? "—", row.actorRole ?? ""].filter(Boolean).join("\n");
    const rule = row.ruleName ?? (row.ruleId != null ? `#${row.ruleId}` : "—");
    return [
      { text: time, style: "cellWrap" },
      { text: actor, style: "cell" },
      { text: input.actionLabel(row.action), style: "cell" },
      { text: rule, style: "cell" },
    ];
  });

  return {
    pageSize: "A4",
    pageOrientation: "landscape",
    pageMargins: PAGE_MARGIN,
    defaultStyle: {
      font: FONT_FAMILY,
      fontSize: 9,
      color: theme.palette.text.primary,
    },
    info: { title: input.title },
    styles: {
      title: {
        fontSize: 13,
        bold: true,
        color: theme.palette.navy.main,
        margin: [0, 0, 0, 3],
      },
      meta: {
        fontSize: 7.5,
        color: theme.palette.text.secondary,
        margin: [0, 0, 0, 1],
      },
      head: { bold: true, color: theme.palette.common.white, fontSize: 9 },
      cell: { fontSize: 9, wordBreak: "break-all" },
      cellWrap: { fontSize: 9, wordBreak: "normal" },
    },
    content: [
      { text: input.title, style: "title" },
      ...input.filterLines.map((text) => ({ text, style: "meta" as const })),
      { text: input.generatedLine, style: "meta" },
      { text: input.labels.total, style: "meta" },
      {
        canvas: [
          {
            type: "line",
            x1: 0,
            y1: 0,
            x2: CONTENT_WIDTH,
            y2: 0,
            lineWidth: 1,
            lineColor: theme.palette.navy.main,
          },
        ],
        margin: [0, 5, 0, 8],
      },
      {
        table: {
          headerRows: 1,
          widths,
          body: [head, ...body],
        },
        layout: tableLayout(),
      },
    ],
    footer: (currentPage, pageCount) => ({
      text: `${currentPage} / ${pageCount}`,
      alignment: "right",
      fontSize: 7,
      color: theme.palette.text.secondary,
      margin: [PAGE_MARGIN[0], 0, PAGE_MARGIN[2], 0],
    }),
  };
}

export async function exportRuleActivityPdf(input: RuleActivityPdfInput): Promise<void> {
  const pdfMake = await getPdfMake();
  await ensureFonts(pdfMake);
  await pdfMake.createPdf(buildDoc(input)).download(input.filename);
}
