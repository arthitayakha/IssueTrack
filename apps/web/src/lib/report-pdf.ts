import { theme } from "@/lib/theme";
import type { ReportView } from "@/lib/reports-api";
import type {
  CustomTableLayout,
  TDocumentDefinitions,
  TableCell,
} from "pdfmake/interfaces";

/**
 * PDF export for the reports page — pdfmake renders the whole report into a
 * downloadable A4 **landscape** file with an embedded Thai font (Sarabun),
 * replacing the old `window.print()` path that could not control orientation,
 * only printed the current page, and hid its layout in @media print CSS.
 *
 * The TTFs live in `public/fonts/` and are fetched → base64 → registered once
 * per session, so they stay out of the Next bundle; pdfmake itself arrives as
 * a lazy chunk that loads only when the user clicks Export PDF.
 */

export const FONT_FAMILY = "Sarabun";
const FONT_FILES = {
  regular: "/fonts/Sarabun-Regular.ttf",
  bold: "/fonts/Sarabun-Bold.ttf",
};
/** vfs keys — pdfmake addresses fonts by these names, not by URL. */
const VFS_REGULAR = "Sarabun-Regular.ttf";
const VFS_BOLD = "Sarabun-Bold.ttf";

/**
 * Columns whose values are built from short space-separated tokens (dates
 * "28/10/69 13:15", durations "0 ชั่วโมง 2 นาที") break at those spaces —
 * `break-all` would split inside the clock or inside "นาที". Every other
 * column keeps break-all: Thai runs carry no spaces and must not overflow
 * their fixed-width cell.
 */
/**
 * A4 landscape is 841.89 × 595.28 pt. pdfmake margins are
 * [top, right, bottom, left] — symmetric left/right keeps the table centred
 * with an even white gutter on both sides (matching the on-screen report).
 */
export const REPORT_PAGE_MARGIN: [number, number, number, number] = [24, 28, 24, 28];
/** The printable width is the page width minus the actual left/right margins. */
export const REPORT_CONTENT_WIDTH = 841.89 - REPORT_PAGE_MARGIN[0] - REPORT_PAGE_MARGIN[2];
/**
 * Keep the table inside the report frame used by the reference PDF. The
 * inset is shared by every exporter so long detail columns cannot run into
 * the page edge.
 */
export const REPORT_TABLE_INSET = 12;
export const REPORT_TABLE_WIDTH = REPORT_CONTENT_WIDTH - REPORT_TABLE_INSET * 2;
export const REPORT_TITLE_FONT_SIZE = 13;
export const REPORT_META_FONT_SIZE = 7.5;
export const REPORT_BODY_FONT_SIZE = 9.5;
export const REPORT_FOOTER_FONT_SIZE = 7;

/** Keep text density consistent across every PDF exporter. */
export function reportFontSize(columnCount: number): number {
  // Keep every PDF readable and visually consistent. The table width is
  // fixed independently; long values wrap inside their cells.
  void columnCount;
  return REPORT_BODY_FONT_SIZE;
}

/**
 * Fixed table width (pt) per column key, per view. Keys without an entry
 * receive a default width during normalization below; keeping every final
 * width numeric prevents pdfmake star columns from expanding past the page.
 *
 * The assignee view carries the task-detail columns (same registry the
 * show/hide menu drives) when the export splices each person's tasks under
 * their summary row, so `index` / `status` / `category` need a preset here too
 * — `title` deliberately stays free-text.
 */
const COLUMN_WIDTHS: Record<ReportView, Record<string, number>> = {
  issues: {
    index: 20,
    // wide enough for "#30926-0007" (11 chars) to stay on one line at 6.5pt
    issueNumber: 48,
    receivedAt: 42,
    assignee: 48,
    reporter: 48,
    workStarted: 42,
    workEnded: 42,
    duration: 36,
    enteredTime: 36,
    operators: 50,
    status: 42,
    category: 44,
    app: 40,
    // บริษัทของผู้แจ้งงาน — ชื่อเดียวต่อแถว (อาจยาวจึงให้ตัดบรรทัดได้)
    company: 70,
    priority: 34,
  },
  assignee: {
    issueCount: 44,
    openCount: 44,
    // "365 ชั่วโมง 6 นาที" — ฟอร์แมตเดียวกับจอ ต้องกว้างพออยู่บรรทัดเดียว
    hoursActual: 90,
    hoursEntered: 90,
    lastAt: 52,
    // task-detail columns riding under each summary row
    index: 20,
    status: 42,
    category: 44,
  },
  app: {
    issueCount: 44,
    openCount: 44,
    // "365 ชั่วโมง 6 นาที" — ฟอร์แมตเดียวกับจอ ต้องกว้างพออยู่บรรทัดเดียว
    // (ชั่วโมงของ view นี้เป็นผลรวมแล้ว — คีย์ต้องตรงกับคีย์ในไฟล์ export)
    hoursActual: 90,
    hoursEntered: 90,
    topAssignee: 90,
    lastAt: 52,
  },
  // view ตามบริษัท — 7 คอลัมน์บน A4 landscape มีที่ว่างพอให้ชื่อบริษัท/แอป กว้าง
  company: {
    company: 90,
    app: 70,
    startedAt: 46,
    expiresAt: 46,
    maHours: 34,
    usedHours: 40,
    remaining: 36,
    /**
     * 6 คอลัมน์ของแถวรายละเอียด "รายการที่ตัด" (splice ใต้แถวสัญญา) —
     * คง `kind` / `deductedCount` ไว้เป็น star เหมือนเดิม จึงเหลือที่ให้
     * `deductionTitle` พอประมาณ (star ที่เหลือ 2 ตัวแบ่งส่วนที่ว่าง)
     */
    deductionIssueNo: 48,
    deductionTitle: 90,
    deductionType: 44,
    deductionHours: 34,
    deductionAt: 42,
    deductionAssignee: 60,
  },
};

/**
 * Fixed print template for the issue report. This intentionally does not
 * mirror the screen's hide/reorder preferences: the PDF must stay consistent
 * with the approved report format.
 */
const ISSUE_PDF_COLUMN_WIDTHS: Record<string, number> = {
  index: 22,
  receivedAt: 48,
  reporter: 50,
  assignee: 50,
  title: 60,
  app: 42,
  description: 58,
  analysis: 58,
  resolution: 58,
  operators: 52,
  workStarted: 50,
  workEnded: 50,
  duration: 42,
  enteredTime: 42,
  status: 48,
  company: 55,
};

/**
 * Keep every report table inside the printable A4 landscape content box and
 * within the shared reference frame.
 */
const DEFAULT_REPORT_COLUMN_WIDTH = 60;
const REPORT_CELL_HORIZONTAL_PADDING = 6;

export function fitReportWidths(widths: Array<number | string>): number[] {
  const numericWidths = widths.map((width) =>
    typeof width === "number" ? width : DEFAULT_REPORT_COLUMN_WIDTH,
  );
  const numericTotal = numericWidths.reduce((sum, width) => sum + width, 0);
  // pdfmake adds cell padding outside the declared column widths. Reserve
  // that space up front or the table grows past the right frame edge.
  const availableWidth = Math.max(
    1,
    REPORT_TABLE_WIDTH - numericWidths.length * REPORT_CELL_HORIZONTAL_PADDING,
  );
  const scale = availableWidth / numericTotal;
  const fitted = numericWidths.map((width) => Math.max(1, Math.round(width * scale * 100) / 100));
  const roundingDifference = availableWidth - fitted.reduce((sum, width) => sum + width, 0);

  // Put the rounding remainder on the final column so the content widths
  // land exactly inside the frame after padding is added.
  if (fitted.length > 0) fitted[fitted.length - 1] += roundingDifference;
  return fitted;
}

/**
 * Aggregate-row fill in the table layout — theme token, never a hardcoded hex.
 */
// pdfmake does not reliably render CSS rgba() strings in table fills.
const SUMMARY_FILL = "#eef1f7";

/**
 * Navy header row + alternating stripe, hairline borders in the table token —
 * the screen's look, applied through callbacks because pdfmake styles rows,
 * not elements. Colors come from the MUI theme (never hardcoded).
 *
 * `isSummary` receives the data-row index (header excluded): those rows are
 * the aggregates and keep a light navy tint + bold text so they still read as
 * one line among the task rows spliced underneath them.
 */
export function createReportTableLayout(
  isSummary: (dataRow: number) => boolean = () => false,
): CustomTableLayout {
  return {
    hLineWidth: (row, node) =>
      row === 0 || row === node.table.body.length ? 1 : 0.4,
    vLineWidth: () => 0.4,
    hLineColor: () => theme.custom.tableBorder,
    vLineColor: () => theme.custom.tableBorder,
    fillColor: (row) => {
      if (row === 0) return theme.palette.navy.main;
      if (row > 0 && isSummary(row - 1)) return SUMMARY_FILL;
      // pdfmake/PDF viewers can render an unfilled cell as black when the
      // document is viewed with a dark canvas. Use an explicit white fill so
      // every normal report row remains readable.
      return row % 2 === 0 ? theme.custom.tableStripe : theme.palette.common.white;
    },
    paddingLeft: () => 3,
    paddingRight: () => 3,
    paddingTop: () => 3,
    paddingBottom: () => 3,
  };
}

export interface ReportPdfInput {
  /** Picks the column-width preset — same vocabulary as the view dropdown. */
  view: ReportView;
  /** Visible column keys in the user's display order (matches headers/data). */
  keys: string[];
  headers: string[];
  data: Array<Array<string | number>>;
  /**
   * Data-row indices of the aggregates (assignee view splices each person's
   * task rows under their summary row). They get the tint + bold weight so a
   * total line stays readable among the detail rows. Omitted = every row is
   * its own record (issues / app views, or a detail-less assignee export).
   */
  summaryRows?: number[];
  title: string;
  viewLabel: string;
  /** Already-translated header lines, e.g. "ช่วงวันที่: …" / "สร้างเมื่อ: …". */
  rangeLine: string;
  generatedLine: string;
  filename: string;
}

export interface StandardReportPdfInput {
  title: string;
  /** Metadata lines rendered between the title and the separator. */
  metaLines: string[];
  keys: string[];
  headers: string[];
  data: Array<Array<string | number>>;
  widths: Array<number | string>;
  summaryRows?: number[];
  fontSize?: number;
}

/**
 * pdfmake can widen a column when a cell contains one long unbroken token
 * (email addresses, URLs, IDs, or Thai text without spaces). Add invisible
 * break opportunities so the declared table width remains authoritative.
 */
function addSoftBreaks(value: string): string {
  const SOFT_BREAK = "\u200b";
  return value.replace(/([^\s]{12})(?=[^\s])/g, `$1${SOFT_BREAK}`);
}

/**
 * Single PDF layout contract used by every report exporter. Report-specific
 * code supplies only its columns and values; all visual decisions stay here.
 */
export function buildStandardReportPdfDoc(
  input: StandardReportPdfInput,
): TDocumentDefinitions {
  const numeric = input.keys.map((_, col) => {
    const filled = input.data.map((row) => row[col]).filter((v) => v !== "");
    return filled.length > 0 && filled.every((v) => typeof v === "number");
  });
  const fontSize = input.fontSize ?? REPORT_BODY_FONT_SIZE;
  const summary = new Set(input.summaryRows ?? []);
  const wrapKeys = new Set([
    "receivedAt",
    "workStarted",
    "workEnded",
    "duration",
    "enteredTime",
    "lastAt",
    "time",
    "detail",
  ]);
  const cellStyle = (col: number, strong: boolean): string => {
    const wrap = wrapKeys.has(input.keys[col]);
    if (strong) return wrap ? "cellWrapStrong" : "cellStrong";
    return wrap ? "cellWrap" : "cell";
  };
  const head: TableCell[] = input.headers.map((text, col) => ({
    text: addSoftBreaks(text),
    style: "head",
    alignment: numeric[col] ? "right" : "left",
  }));
  const body: TableCell[][] = input.data.map((row, rowIndex) =>
    row.map((value, col) => ({
      text: addSoftBreaks(String(value)),
      style: cellStyle(col, summary.has(rowIndex)),
      alignment: numeric[col] ? "right" : "left",
    })),
  );

  return {
    pageSize: "A4",
    pageOrientation: "landscape",
    pageMargins: REPORT_PAGE_MARGIN,
    defaultStyle: {
      font: FONT_FAMILY,
      fontSize,
      color: theme.palette.text.primary,
    },
    info: { title: input.title },
    styles: {
      title: {
        fontSize: REPORT_TITLE_FONT_SIZE,
        bold: true,
        color: theme.palette.navy.main,
        margin: [0, 0, 0, 3],
      },
      meta: {
        fontSize: REPORT_META_FONT_SIZE,
        color: theme.palette.text.secondary,
        margin: [0, 0, 0, 1],
      },
      head: { bold: true, color: theme.palette.common.white, fontSize },
      cell: { fontSize, wordBreak: "break-all" },
      cellWrap: { fontSize, wordBreak: "normal" },
      cellStrong: { fontSize, bold: true, wordBreak: "break-all" },
      cellWrapStrong: { fontSize, bold: true, wordBreak: "normal" },
    },
    content: [
      { text: input.title, style: "title" },
      ...input.metaLines.map((text) => ({ text, style: "meta" as const })),
      {
        canvas: [
          {
            type: "line",
            x1: 0,
            y1: 0,
            x2: REPORT_CONTENT_WIDTH,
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
          widths: fitReportWidths(input.widths),
          body: [head, ...body],
          dontBreakRows: true,
          keepWithHeaderRows: 1,
        },
        layout: createReportTableLayout((row) => summary.has(row)),
        margin: [REPORT_TABLE_INSET, 0, REPORT_TABLE_INSET, 0],
      },
    ],
    footer: (currentPage, pageCount) => ({
      text: `${currentPage} / ${pageCount}`,
      alignment: "right",
      fontSize: REPORT_FOOTER_FONT_SIZE,
      color: theme.palette.text.secondary,
      margin: [REPORT_PAGE_MARGIN[0], 0, REPORT_PAGE_MARGIN[2], 0],
    }),
  };
}

/**
 * The document definition on its own — pure, so it can be smoke-tested
 * outside the browser (fonts and the pdfmake chunk are wired separately).
 */
export function buildReportPdfDoc(input: ReportPdfInput): TDocumentDefinitions {
  return buildStandardReportPdfDoc({
    title: `${input.title} — ${input.viewLabel}`,
    metaLines: [input.rangeLine, input.generatedLine],
    keys: input.keys,
    headers: input.headers,
    data: input.data,
    widths:
      input.view === "issues"
        ? input.keys.map((key) => ISSUE_PDF_COLUMN_WIDTHS[key] ?? DEFAULT_REPORT_COLUMN_WIDTH)
        : input.keys.map((key) => COLUMN_WIDTHS[input.view][key] ?? "*"),
    summaryRows: input.summaryRows,
    fontSize: reportFontSize(input.keys.length),
  });
}

type PdfMakeModule = typeof import("pdfmake");

/**
 * pdfmake resolves through webpack's `browser` field to the UMD build, whose
 * API lives on the prototype — `default ?? mod` covers both the CJS interop
 * default and a namespace that already carries the methods.
 */
let pdfMakePromise: Promise<PdfMakeModule> | null = null;
export async function getPdfMake(): Promise<PdfMakeModule> {
  pdfMakePromise ??= (async () => {
    const mod = (await import("pdfmake")) as PdfMakeModule & {
      default?: PdfMakeModule;
    };
    return mod.default ?? mod;
  })();
  return pdfMakePromise;
}

function blobToBase64(blob: Blob): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const result = String(reader.result);
      // "data:font/ttf;base64,XXXX" → "XXXX" (pdfmake's vfs wants raw base64)
      resolve(result.slice(result.indexOf(",") + 1));
    };
    reader.onerror = () => reject(reader.error ?? new Error("font read failed"));
    reader.readAsDataURL(blob);
  });
}

async function fetchFont(url: string): Promise<string> {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Failed to load font: ${url}`);
  return blobToBase64(await res.blob());
}

/** Register Sarabun once per session (retries after a failed first attempt). */
let fontsPromise: Promise<void> | null = null;
export function ensureFonts(pdfMake: PdfMakeModule): Promise<void> {
  fontsPromise ??= (async () => {
    const [regular, bold] = await Promise.all([
      fetchFont(FONT_FILES.regular),
      fetchFont(FONT_FILES.bold),
    ]);
    pdfMake.addFontContainer({
      vfs: { [VFS_REGULAR]: regular, [VFS_BOLD]: bold },
      fonts: {
        [FONT_FAMILY]: {
          normal: VFS_REGULAR,
          bold: VFS_BOLD,
          italics: VFS_REGULAR,
          bolditalics: VFS_BOLD,
        },
      },
    });
  })().catch((err) => {
    fontsPromise = null;
    throw err;
  });
  return fontsPromise;
}

/** Build the document and trigger the browser download (no print dialog). */
export async function exportReportPdf(input: ReportPdfInput): Promise<void> {
  const pdfMake = await getPdfMake();
  await ensureFonts(pdfMake);
  await pdfMake.createPdf(buildReportPdfDoc(input)).download(input.filename);
}
