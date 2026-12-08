"use client";

import { useEffect, useState } from "react";
import { useTheme } from "@mui/material";
import {
  Alert,
  Box,
  Button,
  Chip,
  CircularProgress,
  Dialog,
  DialogContent,
  DialogTitle,
  IconButton,
  MenuItem,
  Select,
  Tooltip,
  Typography,
} from "@mui/material";
import CloseIcon from "@mui/icons-material/Close";
import CheckIcon from "@mui/icons-material/Check";
import { ExportButton } from "@/components/export-button";
import { DateRangeIconButton, type DateRangeValue } from "@/components/date-range-select";
import HistoryIcon from "@mui/icons-material/History";
import { useLocale, useTranslations } from "next-intl";
import { fetchRuleActivity, fetchRuleActivityActors } from "@/lib/rules-api";
import type { PaginatedActivity, RuleActivityActor } from "@/lib/rules-api";
import { exportRuleActivityPdf } from "@/lib/rule-activity-pdf";
import { errorMessage } from "@/lib/api";
import { useAuthStore } from "@/lib/auth-store";
import { Pagination } from "@/components/pagination";
import DataTable, {
  DataTableHead,
  DataTableBody,
  DataTableRow,
  DataTableCell,
} from "@/components/data-table";
import type { RuleActivityDto } from "@kanban/shared";
import { timeAgo } from "@/lib/time-ago";

const PAGE_SIZE = 10;

/**
 * ฟิลเตอร์กฎใน toolbar = pill (mirror `PILL_*` ใน `rule-list.tsx` +
 * `reports-toolbar.tsx` — แก้ที่ไหนต้องแก้ทั้งชุด) — **พื้นขาว** + ขอบ
 * `divider` เห็นตลอด → hover `grey.50` + ขอบเข้มขึ้น → focus น้ำเงิน
 *
 * ⚠️ **2 ช่องบนแดชบอร์ด** (`[locale]/page.tsx` + `workload-card.tsx`) ขาว
 * เหมือนกันแล้ว — ต่าง**แค่ไซส์**: เล็ก (13 / py 0.75) ตามคำสั่ง
 *
 * เวอร์ชัน**ใหญ่** (fontSize 14 / py 1) ตามคำสั่ง: ทุกหน้ายกเว้นแดชบอร์ด
 * ใช้ไซส์นี้
 */
const PILL_SELECT_SX = {
  minWidth: 240,
  fontSize: 14,
  bgcolor: "common.white",
  borderRadius: "10px",
  transition: "background-color 150ms ease",
  "&:hover": { bgcolor: "grey.50" },
  // divider line at rest (white-on-white would otherwise vanish) →
  // grey.400 on hover → primary on focus (keyboard ring stays visible)
  "& .MuiOutlinedInput-notchedOutline": { border: "1px solid", borderColor: "divider" },
  "&:hover .MuiOutlinedInput-notchedOutline": { borderColor: "grey.400" },
  "&.Mui-focused .MuiOutlinedInput-notchedOutline": { borderColor: "primary.main" },
  "& .MuiSelect-select": { py: 1, pr: "30px !important" },
} as const;

/** แถวเมนู — 13px เท่ากับ pill บนแดชบอร์ด (เม뉴ไม่ใช่ส่วนที่ต้องใหญ่). */
const PILL_ITEM_SX = {
  borderRadius: "8px",
  fontSize: 13,
  py: 0.75,
  px: 1.25,
  gap: 1,
  "&.Mui-selected": { bgcolor: "action.selected", fontWeight: 600 },
  "&.Mui-selected:hover": { bgcolor: "action.selected" },
} as const;

const PILL_ROW_TEXT_SX = {
  fontSize: 13,
  overflow: "hidden",
  textOverflow: "ellipsis",
  whiteSpace: "nowrap",
} as const;

/** ข้อความในกล่องปิด — ตัวหนา 14px + ตัดด้วย … */
const PILL_VALUE_SX = { ...PILL_ROW_TEXT_SX, fontSize: 14, fontWeight: 600 } as const;

/** Audit actions written by RulesService → label key + chip colour. */
const ACTION_STYLE: Record<
  string,
  { key: "actionCreated" | "actionUpdated" | "actionDeleted"; color: "success" | "info" | "error" }
> = {
  "rule.created": { key: "actionCreated", color: "success" },
  "rule.updated": { key: "actionUpdated", color: "info" },
  "rule.deleted": { key: "actionDeleted", color: "error" },
};

interface RunHistoryDialogProps {
  /** ปิดป๊อปอัพ (กด ✕ / Esc) — host (RulesPanel) เป็นคนถือ state */
  onClose: () => void;
}

/**
 * ป๊อปอัพ "ประวัติการทำงาน" — เนื้อหาทั้งหมดย้ายมาจากหน้าเต็ม `/automation/runs`
 * ซึ่งตอนนี้ถูกถอดเป็น 307 redirect ไปแท็บระบบอัตโนมัติของ `/master-data` แล้ว
 * (ตรงกับ create/edit: bookmark เก่าไม่ 404 และ **ไม่ auto-open** ป๊อปอัพ)
 * — mount ใหม่ทุกครั้งที่เปิด (host ตั้ง state = null เมื่อปิด) เพื่อให้ดึง
 * รายการ + กฎสำหรับ dropdown กรอง ใหม่ทุกครั้ง
 * — ผัง flex เหมือน RuleWizardDialog: ความสูงฟิก 680px, toolbar กรอง/รีเฟรชตรึงบน,
 * ตารางเลื่อนกลาง (flex:1 + overflowY), pagination ตรึงขอบล่างไม่จมหาย
 */
export default function RunHistoryDialog({ onClose }: RunHistoryDialogProps) {
  const t = useTranslations("Automation");
  const tRuns = useTranslations("Automation.runs");
  const theme = useTheme();
  const locale = useLocale();
  const userEmail = useAuthStore((s) => s.user?.email ?? "");

  /** เมนูของฟิลเตอร์ pill — มุมมน + เงา เหมือนฝั่งแดชบอร์ด. */
  const pillMenuProps = {
    slotProps: {
      paper: {
        sx: {
          borderRadius: "14px",
          mt: 1,
          p: 0.75,
          border: "1px solid",
          borderColor: "divider",
          boxShadow: theme.custom.cardShadow,
          maxWidth: 320,
        },
      },
    },
  };

  const [activity, setActivity] = useState<PaginatedActivity | null>(null);
  const [actors, setActors] = useState<RuleActivityActor[]>([]);
  const [actionFilter, setActionFilter] = useState<string>("all");
  const [actorFilter, setActorFilter] = useState<string>("all");
  const [dateRange, setDateRange] = useState<DateRangeValue>({ from: "", to: "" });
  const [page, setPage] = useState(1);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [exporting, setExporting] = useState(false);
  const [exportError, setExportError] = useState<string | null>(null);

  // distinct performers for actor filter — fail-open like the rule dropdown
  useEffect(() => {
    let cancelled = false;
    fetchRuleActivityActors()
      .then((data) => {
        if (!cancelled) setActors(data);
      })
      .catch(() => undefined);
    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    let cancelled = false;
    async function load() {
      setLoading(true);
      setError(null);
      try {
        const data = await fetchRuleActivity({
          page,
          limit: PAGE_SIZE,
          ...(actionFilter === "all" ? {} : { action: actionFilter }),
          ...(actorFilter === "all" ? {} : { actorId: Number(actorFilter) }),
          ...(dateRange.from ? { createdFrom: dateRange.from } : {}),
          ...(dateRange.to ? { createdTo: dateRange.to } : {}),
        });
        if (!cancelled) setActivity(data);
      } catch (err) {
        if (!cancelled) setError(errorMessage(err, tRuns("loadError")));
      } finally {
        if (!cancelled) setLoading(false);
      }
    }
    load();
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [actionFilter, actorFilter, dateRange.from, dateRange.to, page, reloadKey]);

  async function loadAllActivity(): Promise<RuleActivityDto[]> {
    const base = {
      ...(actionFilter === "all" ? {} : { action: actionFilter }),
      ...(actorFilter === "all" ? {} : { actorId: Number(actorFilter) }),
      ...(dateRange.from ? { createdFrom: dateRange.from } : {}),
      ...(dateRange.to ? { createdTo: dateRange.to } : {}),
    };
    const first = await fetchRuleActivity({ ...base, page: 1, limit: 100 });
    const rows: RuleActivityDto[] = [...first.data];
    for (let p = 2; p <= first.totalPages; p += 1) {
      const next = await fetchRuleActivity({ ...base, page: p, limit: 100 });
      rows.push(...next.data);
    }
    return rows;
  }

  function actionLabel(action: string): string {
    const style = ACTION_STYLE[action];
    return style ? tRuns(style.key) : action;
  }

  async function handleExportPdf() {
    setExporting(true);
    setExportError(null);
    try {
      const rows = await loadAllActivity();
      const actionLabelText =
        actionFilter === "all"
          ? tRuns("filterAllActions")
          : actionLabel(actionFilter);
      const actorLabel =
        actorFilter === "all"
          ? tRuns("filterAllActors")
          : (actors.find((a) => String(a.id) === actorFilter)?.name ?? tRuns("filterAllActors"));
      const dateLabel =
        dateRange.from || dateRange.to
          ? `${dateRange.from || "…"} – ${dateRange.to || "…"}`
          : tRuns("filterAllDates");
      const stamp = new Date().toISOString().slice(0, 10);
      await exportRuleActivityPdf({
        rows,
        locale,
        title: tRuns("title"),
        generatedLine: tRuns("exportedAt", {
          date: new Date().toLocaleString(locale, { dateStyle: "short", timeStyle: "short" }),
        }),
        creatorLine: `${locale === "th" ? "สร้างโดย" : "Created by"}: ${userEmail || "—"}`,
        filterLines: [
          `${tRuns("filterAction")}: ${actionLabelText}`,
          `${tRuns("filterActor")}: ${actorLabel}`,
          `${tRuns("filterDate")}: ${dateLabel}`,
        ],
        total: rows.length,
        filename: `automation-runs-${stamp}.pdf`,
        labels: {
          time: tRuns("columnTime"),
          actor: tRuns("columnActor"),
          action: tRuns("columnAction"),
          rule: tRuns("columnRule"),
          total: tRuns("total", { count: rows.length }),
        },
        actionLabel,
      });
    } catch (err) {
      setExportError(errorMessage(err, tRuns("exportFailed")));
    } finally {
      setExporting(false);
    }
  }

  return (
    <Dialog
      open
      onClose={onClose}
      maxWidth="md"
      fullWidth
      scroll="paper"
      /**
       * ความสูงฟิก 680px (กันจอล้นด้วย 88vh) + flex column + overflow hidden เหมือน
       * RuleWizardDialog — เนื้อหาส่วนที่เกินให้ "กล่องตาราง" เลื่อนเอง ปุ่ม ✕ กับ
       * pagination จึงไม่เคยจมหายตอนมีหลายหน้า
       */
      PaperProps={{
        sx: {
          height: { xs: "calc(100% - 32px)", sm: 680 },
          maxHeight: "88vh",
          display: "flex",
          flexDirection: "column",
          overflow: "hidden",
        },
      }}
      aria-labelledby="run-history-dialog-title"
    >
      <DialogTitle sx={{ px: 2.5, py: 2, borderBottom: "1px solid", borderColor: "divider" }}>
        <Box sx={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 1 }}>
          <Typography sx={{ fontSize: 16, fontWeight: 700 }} id="run-history-dialog-title">
            {tRuns("title")}
          </Typography>
          <IconButton
            onClick={onClose}
            aria-label={t("cancel")}
            size="small"
            sx={{ mt: -0.5, mr: -0.5 }}
          >
            <CloseIcon fontSize="small" />
          </IconButton>
        </Box>
      </DialogTitle>

      {/*
        ⚠️ อย่าใส่ `pt` เพื่อเว้นจาก DialogTitle — MUI บังคับ padding-top: 0 ให้
        DialogContent ที่อยู่ติด DialogTitle (เฉพาะตอนไม่ได้ใช้ dividers) ด้วย
        selector สองชั้น .MuiDialogTitle-root + .MuiDialogContent-root (specificity
        2 class) ซึ่งชนะ sx (1 class) เสมอ → ช่องว่างใต้หัวป๊อปอัพจึงใส่เป็น
        **margin-top ของ toolbar** (คนละ property ไม่ชน specificity — เหมือน
        <Stepper mt: 4> ใน rule-wizard.tsx) เท่ากับ padding ด้านข้าง (16/20px)
        — padding ที่เหลือ: ซ้าย/ขวา/ล่าง 20/16px ตามเดิม
      */}
      <DialogContent
        sx={{
          flex: 1,
          minHeight: 0,
          display: "flex",
          flexDirection: "column",
          overflow: "hidden",
          p: { xs: 2, sm: 2.5 },
        }}
      >
        {/* toolbar ตรึงบน — ฟิลเตอร์มีผลทั้งตารางและ PDF export */}
        <Box sx={{ display: "flex", alignItems: "center", gap: 1.5, mt: { xs: 2, sm: 2.5 }, mb: 2, flexWrap: "wrap" }}>
          <Select
            size="small"
            value={actionFilter}
            onChange={(e) => {
              setActionFilter(e.target.value);
              setPage(1);
            }}
            aria-label={tRuns("filterAction")}
            renderValue={(raw) => {
              const value = typeof raw === "string" ? raw : "all";
              const label =
                value === "all" ? tRuns("filterAllActions") : actionLabel(value);
              return <Typography sx={PILL_VALUE_SX}>{label}</Typography>;
            }}
            MenuProps={pillMenuProps}
            sx={PILL_SELECT_SX}
          >
            {[
              { key: "all", label: tRuns("filterAllActions") },
              { key: "rule.created", label: tRuns("actionCreated") },
              { key: "rule.updated", label: tRuns("actionUpdated") },
              { key: "rule.deleted", label: tRuns("actionDeleted") },
            ].map((o) => (
              <MenuItem key={o.key} value={o.key} sx={PILL_ITEM_SX}>
                <Box sx={{ display: "flex", alignItems: "center", gap: 1, minWidth: 0, flex: 1 }}>
                  <Typography sx={PILL_ROW_TEXT_SX}>{o.label}</Typography>
                  {actionFilter === o.key && (
                    <CheckIcon sx={{ fontSize: 16, ml: "auto", flexShrink: 0, color: "primary.main" }} />
                  )}
                </Box>
              </MenuItem>
            ))}
          </Select>

          <Select
            size="small"
            value={actorFilter}
            onChange={(e) => {
              setActorFilter(e.target.value);
              setPage(1);
            }}
            aria-label={tRuns("filterActor")}
            renderValue={(raw) => {
              const value = typeof raw === "string" ? raw : "all";
              const label =
                value === "all"
                  ? tRuns("filterAllActors")
                  : (actors.find((a) => String(a.id) === value)?.name ?? tRuns("filterAllActors"));
              return <Typography sx={PILL_VALUE_SX}>{label}</Typography>;
            }}
            MenuProps={pillMenuProps}
            sx={PILL_SELECT_SX}
          >
            {[
              { key: "all", label: tRuns("filterAllActors") },
              ...actors.map((a) => ({ key: String(a.id), label: a.name })),
            ].map((o) => (
              <MenuItem key={o.key} value={o.key} sx={PILL_ITEM_SX}>
                <Box sx={{ display: "flex", alignItems: "center", gap: 1, minWidth: 0, flex: 1 }}>
                  <Typography sx={PILL_ROW_TEXT_SX}>{o.label}</Typography>
                  {actorFilter === o.key && (
                    <CheckIcon sx={{ fontSize: 16, ml: "auto", flexShrink: 0, color: "primary.main" }} />
                  )}
                </Box>
              </MenuItem>
            ))}
          </Select>

          <DateRangeIconButton
            value={dateRange}
            onChange={(next) => {
              setDateRange(next);
              setPage(1);
            }}
          />

          <Box sx={{ ml: "auto", display: "flex", alignItems: "center", gap: 1.5, flexWrap: "wrap" }}>
            {activity && (
              <Typography variant="body2" color="text.secondary">
                {tRuns("total", { count: activity.total })}
              </Typography>
            )}
            <ExportButton
              label={tRuns("exportPdf")}
              actions={[{ key: "pdf", label: tRuns("exportPdf"), onClick: handleExportPdf }]}
              loading={exporting}
              loadingLabel={tRuns("exporting")}
              disabled={!activity || activity.total === 0}
            />
          </Box>
        </Box>

        {exportError && (
          <Alert severity="error" sx={{ mb: 2 }} onClose={() => setExportError(null)}>
            {exportError}
          </Alert>
        )}

        {/* กล่องตารางเลื่อนกลาง (flex:1 + minHeight:0 + overflowY) — โหลด/พัง/ว่าง/ตาราง
            อยู่ในกลองนี้ทั้งหมด ให้ pagination ด้านล่างเป็นคนตรึงขอบป๊อปอัพ */}
        {/* เลื่อนได้เหมือนเดิม แต่ไม่โชว์แถบสกอร์บาร์ (สูตรเดียวกับถังขยะ/ตำแหน่งงาน) */}
        <Box
          sx={{
            flex: 1,
            minHeight: 0,
            overflowY: "auto",
            scrollbarWidth: "none",
            msOverflowStyle: "none",
            "&::-webkit-scrollbar": { display: "none" },
          }}
        >
          {loading ? (
            <Box sx={{ display: "flex", justifyContent: "center", py: 8 }}>
              <CircularProgress />
            </Box>
          ) : error ? (
            <Alert
              severity="error"
              action={
                <Button color="inherit" size="small" onClick={() => setReloadKey((k) => k + 1)}>
                  {t("retry")}
                </Button>
              }
            >
              <Typography>{error}</Typography>
            </Alert>
          ) : !activity || activity.data.length === 0 ? (
            <Box sx={{ py: 8, textAlign: "center" }}>
              <HistoryIcon sx={{ fontSize: 48, color: "text.disabled" }} />
              <Typography
                variant="h6"
                fontWeight={700}
                sx={{ color: theme.palette.navy.main, mt: 1 }}
              >
                {tRuns("emptyTitle")}
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
                {tRuns("emptyDescription")}
              </Typography>
            </Box>
          ) : (
            <DataTable>
              <DataTableHead>
                <DataTableRow>
                  <DataTableCell>{tRuns("columnTime")}</DataTableCell>
                  <DataTableCell>{tRuns("columnActor")}</DataTableCell>
                  <DataTableCell>{tRuns("columnAction")}</DataTableCell>
                  <DataTableCell>{tRuns("columnRule")}</DataTableCell>
                </DataTableRow>
              </DataTableHead>
              <DataTableBody>
                {activity.data.map((row: RuleActivityDto) => {
                  const style = ACTION_STYLE[row.action];
                  return (
                    <DataTableRow key={row.id}>
                      <DataTableCell sx={{ whiteSpace: "nowrap" }}>
                        <Tooltip
                          title={new Date(row.createdAt).toLocaleString(locale)}
                          placement="top"
                        >
                          <span>{timeAgo(row.createdAt, locale)}</span>
                        </Tooltip>
                      </DataTableCell>
                      <DataTableCell>
                        <Typography variant="body2" fontWeight={600}>
                          {row.actorName ?? "—"}
                        </Typography>
                        {row.actorRole && (
                          <Typography variant="caption" color="text.secondary">
                            {row.actorRole}
                          </Typography>
                        )}
                      </DataTableCell>
                      <DataTableCell>
                        <Chip
                          size="small"
                          variant="outlined"
                          color={style?.color ?? "default"}
                          label={actionLabel(row.action)}
                          sx={{ fontWeight: 600 }}
                        />
                      </DataTableCell>
                      <DataTableCell>
                        {row.ruleName ?? (row.ruleId != null ? `#${row.ruleId}` : "—")}
                      </DataTableCell>
                    </DataTableRow>
                  );
                })}
              </DataTableBody>
            </DataTable>
          )}
        </Box>

        {/* pagination ตรึงขอบล่าง — Pagination คืน null เมื่อมีหน้าเดียว
            (ไม่ render กรอบเปล่า ๆ ไว้รอ) */}
        {activity && activity.totalPages > 1 && (
          <Box sx={{ borderTop: "1px solid", borderColor: "divider", mt: 1 }}>
            <Pagination
              page={page}
              totalPages={activity.totalPages}
              total={activity.total}
              limit={PAGE_SIZE}
              onPageChange={setPage}
            />
          </Box>
        )}
      </DialogContent>
    </Dialog>
  );
}
