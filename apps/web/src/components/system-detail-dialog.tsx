"use client";

import { Fragment, useEffect, useMemo, useState, type ReactNode } from "react";
import { useLocale, useTranslations } from "next-intl";
import {
  Box,
  Button,
  Chip,
  Dialog,
  DialogContent,
  DialogTitle,
  Divider,
  Pagination,
  Tab,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Tabs,
  Typography,
} from "@mui/material";
import { fetchSystemHistory, type App, type AppCompanyLink, type UsageCount } from "@/lib/apps-api";
import { periodUsedOf } from "@/lib/reports-api";
import SystemDeductionsView, { type DeductionTarget } from "./system-deductions-view";
import ArrowBackIcon from "@mui/icons-material/ArrowBack";
import {
  daysLeftIso,
  expiryChipLabel,
  expiryColor,
  formatDay,
} from "@/lib/app-expiry";

/** แถวที่เปิดป๊อปอัพอยู่ — 1 คู่ แอป×บริษัท (ช่วงล่าสุดที่โชว์ในตาราง) */
export interface DetailRecord {
  app: App;
  link: AppCompanyLink;
}

/**
 * ป๊อปอัพ **รายละเอียดระบบ** — แทนหน้ารายละเอียดเต็มหน้า (ตามข้อตกลง:
 * "หน้ารายละเอียดคือเป็นป๊อปอัพ") เปิดจากปุ่ม 🕐 ในคอลัมน์การจัดการ
 *
 * **layout เป็น "การ์ด" ใบเดียวครอบทั้ง 2 แท็บ** (ตามรูปตัวอย่าง) เพื่อให้
 * ข้อมูลทั่วไปกับประวัติการต่ออายุ**เท่ากัน**:
 *
 * ```
 * ┌ การ์ด (กรอบ) ────────────────────────────┐
 * │ POS                         [หมดอายุ]     │  ← หัวการ์ด: ชื่อแอป + ชื่อบริษัท
 * │ บริษัท ครัวบ้านสวน จำกัด                  │     + ชิปสถานะชิดขวา
 * │ ─────────────────────────────────────── │
 * │  (เนื้อหาต่อแท็บ — ต่างกันแค่ตรงนี้)       │
 * │ ─────────────────────────────────────── │
 * │ [           ต่ออายุ MA            ]      │  ← ปุ่มเต็มความกว้าง ท้ายการ์ด
 * └─────────────────────────────────────────┘
 * ```
 *
 * เนื้อหาแต่ละแท็บ:
 * - **ข้อมูลทั่วไป** — วันที่ 2 ช่อง (มีเส้นตั้งคั่น) แล้วแถว label/value
 *   (ชั่วโม์ MA ทั้งหมด / ใช้ไป / คงเหลือ) คั่นด้วยเส้นแนวนอน
 * - **ประวัติการต่ออายุ** — ทุกช่วงของคู่เดียวกัน เรียงใหม่สุดก่อน
 *   คอลัมน์: **รอบที่** / ประเภท / เริ่มใช้งาน / หมดอายุ / ชั่วโม์ MA / ใช้ไป /
 *   คงเหลือ / **รายการที่ตัด** (ปุ่มสลับ **มุมมองรายการในป๊อปอัพเดิม** — ไม่มี
 *   ป๊อปอัพซ้อน ไม่มีหน้าแยก · ประวัติการแก้: แท็บที่ 3 → dropdown (ทัก "ใหญ่ไป
 *   ไม่สวย") → Autocomplete → ป๊อปอัพแยกใบ (ทัก "จะมีป๊อปอัพขึ้นมาอีกทำไม") →
 *   หน้า `/systems/deductions` (ทัก "ไม่เอาคนละหน้า") → **สรุปสุดท้าย: เปลี่ยน
 *   แค่ "คำ" + เนื้อหาในใบเดิม**) / **ยกเลิกรายการ** (ปุ่มมีเฉพาะ**แถวล่าสุด**และคู่
 *   ที่มี ≥ 2 ช่วง — กดแล้วยืนยันอีกชั้นที่หน้า `/systems`) · **ไม่มีหมายเหตุ** (ตัดออกตามข้อตกลง) ·
 *   ตาราง scroll ในตัว (sticky header)
 *
 * **ไม่มีแท็บที่ 3 แล้ว** — กดลิงก์ "N รายการ" ในคอลัมน์ "รายการที่ตัด" →
 * `deductionsTarget` ทำให้ป๊อปอัพ**เปลี่ยนเป็นมุมมองรายการ** (state เดิม):
 * `DialogTitle` = breadcrumb `← ประวัติการต่ออายุ / รายการที่ N` (ปุ่มแรก =
 * ย้อนกลับ), `<Tabs>` + หัวการ์ด + ปุ่มต่ออายุถูกซ่อน, เนื้อหา = 
 * `SystemDeductionsView` · ข้อมูล 2 แท็บแรกมาจาก payload ที่หน้าโหลดไว้แล้ว
 * (`GET /systems`) + **"ใช้ไป" รายรอบ** ที่อ่านจาก
 * `GET /apps/usage-counts` — ยิง**ครั้งเดียวตอนเปิดป๊อปอัพ** แล้วใช้ร่วมกันทั้ง
 * "รายการที่ตัด" และ "ใช้ไป/คงเหลือ" ของทุกรอบ (ไม่ยิงเพิ่ม)
 *
 * ขนาด **ฟิกคงที่ทุกแท็บ** (`PaperProps` ด้านล่าง) — เดิมใช้ `maxWidth="md"
 * fullWidth` ทำให้กล่องหด/ขยายตามเนื้อหา สลับแท็บแล้วขยับ
 */
export default function SystemDetailDialog({
  open,
  record,
  usageCounts,
  /** false = แถวไม่เข้าเกณฑ์ต่ออายุ/ไม่มีสิทธิ์ → ซ่อนปุ่มท้ายการ์ด */
  canRenew,
  /** เปิดฟอร์มต่ออายุของคู่นี้ */
  onRenew,
  /** false = แถวไม่เข้าเกณฑ์ซื้อชั่วโมง/ไม่มีสิทธิ์ → ซ่อนปุ่มท้ายการ์ด */
  canBuyHours,
  /** เปิดฟอร์มซื้อชั่วโมงของคู่นี้ */
  onBuyHours,
  /**
   * **มีสิทธิ์ยกเลิกรายการ** (`system.update` | `system.delete`) — ปุ่ม "ยกเลิกรายการ"
   * ของแถวล่าสุดในแท็บประวัติขึ้นเฉพาะเมื่อ `true` **และ**คู่มี ≥ 2 ช่วง
   * (เงื่อนไขจำนวนแถวเช็กในตารางด้านล่างเอง)
   */
  canUndo,
  /** ย้อนกลับช่วง `recordId` ที่กด — ผู้เรียก (`/systems`) เปิดกล่องยืนยันเอง */
  onUndo,
  /**
   * โชว์ปุ่มยกเลิก/เปิดสัญญาทั้งคู่ — ผู้เรียกส่ง `true` ก็ต่อเมื่อมี `system.update`
   * และ **MA หมด** (หรือคู่นี้ยกเลิกแล้ว → โชว์ปุ่มเปิดกลับเสมอ ต้องมีทางกู้คืน)
   * ปุ่มยกเลิกถูกย้ายออกจากตาราง `/systems` มาไว้ในป๊อปอัพนี้เท่านั้น
   */
  canCancel,
  /** ยกเลิกสัญญาทั้งคู่ — ผู้เรียก (`/systems`) เปิดกล่องยืนยันเอง */
  onCancel,
  /** เปิดสัญญาอีกครั้ง (ไม่ต้องยืนยัน — กลับสภาพเดิมเป๊ะ) */
  onRestore,
  /**
   * เปิดกล่อง "ติดต่อแอดมิน" — ทางออกของลูกค้าหลังกดแจ้งเตือนสัญญาหมดอายุ
   * **เฉพาะ role `customer`** ที่ผู้เรียกส่งเข้ามา (ไม่ส่ง = ไม่โชว์ปุ่ม —
   * แอดมิน/สตาฟฟ์จึงไม่เห็น) · ผู้เรียกปิดป๊อปอัพนี้ก่อนแล้วค่อยเปิดกล่องติดต่อ
   */
  onContactAdmin,
  onClose,
}: {
  open: boolean;
  /** null = ยังไม่ได้เลือกแถว ( Dialog ปิดอยู่ ) */
  record: DetailRecord | null;
  usageCounts: UsageCount[];
  canRenew: boolean;
  onRenew: () => void;
  canBuyHours: boolean;
  onBuyHours: () => void;
  canUndo: boolean;
  onUndo: (recordId: number) => void;
  canCancel: boolean;
  onCancel: () => void;
  onRestore: () => void;
  onContactAdmin?: () => void;
  onClose: () => void;
}) {
  const t = useTranslations("Settings");
  const tn = useTranslations("Notifications");
  const locale = useLocale();
  const [tab, setTab] = useState(0);
  const [historyPage, setHistoryPage] = useState(1);
  const [historyRows, setHistoryRows] = useState<AppCompanyLink[]>([]);
  const [historyTotal, setHistoryTotal] = useState(0);
  const [historyTotalPages, setHistoryTotalPages] = useState(0);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [historyUsage, setHistoryUsage] = useState<UsageCount[]>([]);

  /**
   * **มุมมอง "รายการงานที่ถูกตัด" ภายในป๊อปอัพนี้** — `null` = ดูตามแท็บปกติ ·
   * ตั้งค่าโดยลิงก์ "N รายการ" ในคอลัมน์ "รายการที่ตัด" ของแท็บประวัติ
   *
   * ตอนมีค่า = **เปลี่ยนเฉพาะ "คำ" + เนื้อหาในป๊อปอัพเดิม** (ไม่มีป๊อปอัพซ้อน
   * ไม่มีหน้าแยก ไม่มีแท็บ — ข้อสรุปจากผู้ใช้: "จะมีป๊อปอัพขึ้นมาอีกทำไม …
   * มันก็อยู่ในรายละเอียดระบบ" + ตามภาพอ้างอิง): หัว `DialogTitle` เปลี่ยนเป็น
   * breadcrumb `← ประวัติการต่ออายุ / รายการที่ N` (ปุ่มแรก = **ย้อนกลับ** →
   * `null` กลับแท็บเดิม), `<Tabs>` ถูกซ่อน, การ์ดเปลี่ยนเนื้อหาเป็น
   * `SystemDeductionsView` (หัวการ์ด/ปุ่มต่ออายุถูกซ่อนระหว่างเปิด)
   */
  const [deductionsTarget, setDeductionsTarget] = useState<DeductionTarget | null>(null);

  /** จำนวนรายการที่ถูกตัดของทุกรอบในคู่นี้ — ยิงครั้งเดียวตอนเปิดป๊อปอัพ */
  const counts = useMemo(
    () => new Map([...usageCounts, ...historyUsage].map((item) => [item.recordId, item])),
    [usageCounts, historyUsage],
  );

  /**
   * เปิดแถวใหม่ = กลับไปแท็บแรกเสมอ — ไม่งั้นปิดแถวที่ดูประวัติอยู่ แล้วเปิด
   * อีกแถว จะโผล่แท็บประวัติของคนละคู่ (component ไม่ unmount เพราะผู้เรียก
   * ส่ง `record=null` แทนการถอดออกจาก tree)
   */
  useEffect(() => {
    if (open) {
      setTab(0);
      setDeductionsTarget(null);
      setHistoryPage(1);
      setHistoryRows([]);
      setHistoryTotal(0);
      setHistoryTotalPages(0);
      setHistoryUsage([]);
    }
  }, [open, record?.link.recordId]);

  useEffect(() => {
    if (!open || !record || tab !== 1) return;
    let cancelled = false;
    setHistoryLoading(true);
    void fetchSystemHistory(record.app.id, record.link.id, historyPage, 5)
      .then((result) => {
        if (cancelled) return;
        setHistoryRows(result.data);
        setHistoryTotal(result.total);
        setHistoryTotalPages(result.totalPages);
        setHistoryUsage(result.usageCounts);
      })
      .finally(() => {
        if (!cancelled) setHistoryLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [open, record?.app.id, record?.link.id, historyPage, tab]);

  /**
   * `countKey` = recordIds ของทุกแถวในคู่นี้ — **primitive** จึงใช้เป็น dep ได้
   * โดยไม่ต้องพึ่ง object `record` ที่เปลี่ยน identity ทุก render (ไม่งั้นจะยิง
   * `GET /apps/usage-counts` ซ้ำไม่หยุด) · เปลี่ยนเมื่อคู่มีแถวใหม่/แถวถูกลบเท่านั้น
   */
  /**
   * ค่าที่คำนวณจากแถวที่เลือก — `null` = ยังไม่มีแถว (เนื้อหาจะไม่ถูกอ่าน) ·
   * `onShowDeductions` = สลับป๊อปอัพเดิมเป็นมุมมอง `SystemDeductionsView`
   * ของรอบที่กด (state ชุดเดียวกับ `deductionsTarget`)
   */
  const view = record
    ? buildView(record, {
        t,
        locale,
        counts,
        historyRows,
        historyTotal,
        historyTotalPages,
        historyPage,
        historyLoading,
        onHistoryPageChange: setHistoryPage,
        onShowDeductions: setDeductionsTarget,
        canUndo,
        onUndo,
      })
    : null;

  /** สัญญาที่ยกเลิกแล้ว — chip "ยกเลิกแล้ว" แทน chip วันหมดอายุทุกกรณี */
  const contractCancelled = Boolean(record?.link.cancelledAt);

  return (
    <Dialog
      open={open}
      onClose={onClose}
      maxWidth={false}
      /**
       * **ขนาดฟิกคงที่ทุกแท็บ** — ความกว้าง 1000px (หัก `calc` ที่จอ `xs`) ·
       * **ความสูงฟิก** เพื่อให้ 2 แท็บ**เท่ากันเป๊ะ**ตามที่ขอ · `maxHeight: 85vh`
       * กันล้นจอสั้น · **`overflow: hidden` ที่นี่** เพื่อให้ scrollbar โผล่ที่
       * กล่องเนื้อหาตรงกลางจุดเดียว (ไม่ใช่ทั้งใบ — ไม่งั้นหัวการ์ดกับปุ่ม
       * "ต่ออายุ MA" จะเลื่อนหายไปตอนข้อมูลเยอะ)
       *
       * ความสูงต้องฟิก**ทุกขนาดจอ** (ไม่ใช่ `auto` ที่ `xs`) — ถ้าเป็น `auto`
       * flex layout ข้างในจะยืดตามเนื้อหา แล้ว `overflow: hidden` จะ**ตัดทิ้ง**
       * ส่วนที่เกินแทนที่จะให้เลื่อน
       */
      PaperProps={{
        sx: {
          width: { xs: "calc(100% - 32px)", sm: 1000 },
          maxWidth: "100%",
          height: { xs: 560, sm: 600 },
          maxHeight: "85vh",
          display: "flex",
          flexDirection: "column",
          overflow: "hidden",
        },
      }}
    >
      <DialogTitle sx={{ display: "flex", alignItems: "center", gap: 1, pb: 1 }}>
        {deductionsTarget ? (
          /**
           * **มุมมองรายการ = เปลี่ยนเฉพาะ "คำ" ในหัวป๊อปอัพเดิม** (ตามภาพ
           * อ้างอิง: `← ประวัติการต่ออายุ / รายการที่ N`) — ปุ่มแรกเป็น
           * **ย้อนกลับ** กลับไปแท็บประวัติ (`null` → การ์ดกลับเป็นแท็บปกติ)
           */
          <>
            <Button
              onClick={() => setDeductionsTarget(null)}
              size="small"
              startIcon={<ArrowBackIcon />}
              sx={{
                textTransform: "none",
                color: "text.secondary",
                "&:hover": { color: "text.primary", bgcolor: "action.hover" },
              }}
            >
              {t("tabRenewHistory")}
            </Button>
            <Typography variant="body2" color="text.secondary">
              /
            </Typography>
            <Typography variant="body2" fontWeight={600}>
              {deductionsTarget.expired
                ? t("afterExpiry")
                : t("historyRoundValue", { n: deductionsTarget.round })}
            </Typography>
            <Box sx={{ flexGrow: 1 }} />
          </>
        ) : (
          <Box sx={{ flexGrow: 1 }}>{t("detailTitle")}</Box>
        )}
        <Button onClick={onClose} size="small" sx={{ minWidth: 32, px: 1 }}>
          ✕
        </Button>
      </DialogTitle>

      {/* **ซ่อนแถบแท็บระหว่างดูรายการ** — "ไม่ต้องมีแท็บอะไรเลยเพราะเป็น
          รายการที่กดลิ้งเข้ามา" · กลับไปแท็บเดิม = ปุ่ม ← ในหัว */}
      {!deductionsTarget && (
        <Tabs
          value={tab}
          onChange={(_, v) => setTab(v)}
          sx={{ px: 3, borderBottom: 1, borderColor: "divider", flexShrink: 0 }}
        >
          <Tab label={t("tabGeneral")} />
          <Tab label={t("tabRenewHistory")} />
        </Tabs>
      )}

      {/**
       * `DialogContent` เป็น **แค่ padding box** (`overflow: hidden`) — ไม่ใช่
       * ตัวเลื่อน จุดเลื่อนจริงอยู่ที่กล่องเนื้อหาตรงกลางด้านล่าง เพราะถ้า
       * กล่องนี้เลื่อน "ทั้งใบ" หัวการ์ดกับปุ่มต่ออายุจะหายไปพร้อมกัน
       */}
      <DialogContent
        sx={{
          flex: 1,
          minHeight: 0,
          overflow: "hidden",
          p: 3,
          display: "flex",
          flexDirection: "column",
        }}
      >
        {record && view && (
          /**
           * **การ์ดใบเดียว** ครอบหัว + เนื้อหา + ปุ่ม — สองแท็บเห็นกรอบ/หัว/ปุ่ม
           * เดียวกันเป๊ะ ต่างกันแค่กล่องเนื้อหาตรงกลาง (`flex: 1` ยืดเต็ม
           * ความสูงที่ฟิกไว้ จึงไม่มีช่องว่างลอย ๆ)
           */
          <Box
            sx={{
              border: 1,
              borderColor: "divider",
              borderRadius: 2,
              p: 2.5,
              display: "flex",
              flexDirection: "column",
              // **ฟิกเต็มความสูง** (ไม่ใช่ `minHeight: 100%`) — การ์ดต้องกิน
              // ความสูงที่เหลือทั้งหมด ไม่งั้นกล่องเนื้อหาด้านล่างจะไม่มี
              // ขอบบน/ล่างให้ scroll แล้วเนื้อหาจะล้นออกนอกการ์ด
              height: "100%",
              minHeight: 0,
              overflow: "hidden",
            }}
          >
            {/* ---- หัวการ์ด: ชื่อแอป + ชื่อบริษัท (ซ้าย) / ชิปสถานะ (ขวา) ----
                 **ซ่อนระหว่างดูรายการงานที่ถูกตัด** — ตามภาพอ้างอิงเนื้อหา
                 โชว์แค่หัวข้อรายการ + ตาราง (หัวข้อ/บริษัทอยู่ที่ breadcrumb
                 ในหัวป๊อปอัพแล้ว) */}
            {!deductionsTarget && (
              <>
                <Box sx={{ display: "flex", alignItems: "flex-start", gap: 1.5 }}>
                  <Box sx={{ flexGrow: 1, minWidth: 0 }}>
                    {/* ฟอนต์ปกติ — `h6` default = 500 (medium) ยังดูหนา ฟิก 400 */}
                    <Typography variant="h6" sx={{ fontWeight: 400, lineHeight: 1.3 }}>
                      {view.appName}
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      {view.companyName}
                    </Typography>
                  </Box>
                  <Chip
                    label={contractCancelled ? t("contractCancelled") : view?.chipLabel ?? ""}
                    color={contractCancelled ? "default" : view?.chipColor ?? "default"}
                    size="small"
                    variant="outlined"
                    sx={{ flexShrink: 0 }}
                  />
                </Box>

                {/* หัวการ์ด — `my: 1` (จาก 1.5) เผื่อที่ให้กล่องเนื้อหาด้านล่าง */}
                <Divider sx={{ my: 1 }} />
              </>
            )}

            {/**
             * **กล่องเนื้อหา = ตัว scroll จุดเดียวของป๊อปอัพ** (ทั้ง 2 แท็บ) —
             * ข้อมูลเยอะ (ประวัติต่ออายุหลายรอบ / กริดยาว) ก็เลื่อนในกล่องนี้
             * โดย**หัวการ์ดกับปุ่ม "ต่ออายุ MA" ค้างอยู่ที่เดิม** ไม่เลื่อนหาย
             *
             * `minHeight: 0` จำเป็น — ใน flex column ค่า default ของ `min-height`
             * คือ `auto` ทำให้ลูกยืดเกิน container แล้ว `overflow` ไม่มีผล
             * (เนื้อหาถูก `overflow: hidden` ของ Paper ตัดทิ้งเงียบ ๆ)
             */}
            <Box
              sx={{
                flex: 1,
                minHeight: 0,
                overflowY: "auto",
                overflowX: "hidden",
                display: "flex",
                flexDirection: "column",
              }}
            >
              {deductionsTarget ? (
                /**
                 * **มุมมอง "รายการงานที่ถูกตัด" ในกล่อง scroll เดิม** — ไม่มี
                 * หัวการ์ด/ปุ่มท้าย ตามภาพอ้างอิง (หัวข้อ + ตารางล้วน) · ข้อมูล
                 * ดึงเองจาก `GET /apps/:id/companies/:recordId/usage`
                 */
                <SystemDeductionsView target={deductionsTarget} />
              ) : (
                (tab === 0 ? view.general : view.history)
              )}
            </Box>

            {/* ---- ปุ่มท้ายการ์ด: "ซื้อชั่วโมง" / "ต่ออายุ" (คนมีสิทธิ์) + "ติดต่อแอดมิน" ----
                เดิมปุ่ม ติดต่อลูกค้า / แจ้งลูกค้า ถูกถอดออก (ฝั่งแอดมิน) —
                ส่วน **ติดต่อแอดมิน** เพิ่มใหม่ตามคำสั่งล่าสุด: ลูกค้ากดแจ้งเตือน
                สัญญาหมดอายุมาที่นี่แล้วต้องมีช่องทางติดต่อโดยไม่ต้องปิดป๊อปอัพ
                ไปหาศูนย์ช่วยเหลือเอง · **ซื้อชั่วโมง** อยู่ในป๊อปอัพด้วยตามคำสั่ง
                ล่าสุด (แถวคงเหลือ ≤ 0 เหมือนปุ่มในตาราง) · ซื้อกับต่ออายุไม่มีทาง
                โผล่พร้อมกัน (เงื่อนไข expiry ตรงข้ามกัน) · ซ่อนระหว่างดู "รายการที่ตัด" ·
                **ปุ่มหลักวางแถวเดียวกัน ขนาดเท่ากัน** (ซื้อ/ต่ออายุซ้าย → ยกเลิกขวา)
                ส่วนติดต่อแอดมินเป็นปุ่มรองอยู่คนละแถว ---- */}
            {!deductionsTarget && (canBuyHours || canRenew || canCancel || onContactAdmin) && (
              <>
                {/* `my: 1` (จาก 1.5) — เผื่อที่ให้กล่องเนื้อหาด้านบนเลื่อนได้เต็มที่ */}
                <Divider sx={{ my: 1 }} />
                <Box sx={{ display: "flex", flexWrap: "wrap", gap: 1 }}>
                  {canBuyHours && (
                    <Button variant="outlined" sx={{ flex: 1, minWidth: 120 }} onClick={onBuyHours}>
                      {t("buyHours")}
                    </Button>
                  )}
                  {canRenew && (
                    <Button
                      variant="outlined"
                      color="primary"
                      sx={{ flex: 1, minWidth: 120 }}
                      onClick={onRenew}
                    >
                      {t("renewAction")}
                    </Button>
                  )}
                  {/* **ยกเลิกสัญญา / เปิดสัญญาอีกครั้ง** — ปุ่มของแอดมินเฉพาะใน
                      ป๊อปอัพนี้ (ไม่มีในตาราง) · `canCancel` จากผู้เรียก true
                      เฉพาะตอน MA หมด หรือคู่ที่ยกเลิกแล้ว (ปุ่มเปิดกลับ) ·
                      อีกทางกู้คืนคือ toast หลังกดยกเลิก · ไม่ลบข้อมูล */}
                  {canCancel &&
                    (contractCancelled ? (
                      <Button
                        variant="outlined"
                        sx={{ flex: 1, minWidth: 120 }}
                        onClick={onRestore}
                      >
                        {t("restoreContract")}
                      </Button>
                    ) : (
                      <Button
                        variant="outlined"
                        color="error"
                        sx={{ flex: 1, minWidth: 120 }}
                        onClick={onCancel}
                      >
                        {t("cancelContract")}
                      </Button>
                    ))}
                  {/* เฉพาะแท็บ "ข้อมูลทั่วไป" (วันที่หมดอายุ + MA) — ไม่โชว์
                      ในแท็บประวัติ · ไม่ใส่ไอคอนตามคำสั่ง · ปุ่มรองจึงขึ้น
                      คนละแถวด้านล่าง (`flexBasis: "100%"`) */}
                  {onContactAdmin && tab === 0 && (
                    <Button
                      variant="text"
                      sx={{ flexBasis: "100%" }}
                      onClick={onContactAdmin}
                    >
                      {tn("contactAdmin")}
                    </Button>
                  )}
                </Box>
              </>
            )}
          </Box>
        )}
      </DialogContent>
    </Dialog>
  );
}

/** ทุกค่าที่ JSX ต้องใช้ คำนวณครั้งเดียวจากแถวที่เลือก */
interface DetailView {
  appName: string;
  companyName: string;
  chipLabel: string;
  chipColor: ReturnType<typeof expiryColor>;
  /** แท็บ "ข้อมูลทั่วไป" */
  general: ReactNode;
  /** แท็บ "ประวัติการต่ออายุ" */
  history: ReactNode;
}

function buildView(
  record: DetailRecord,
  opts: {
    t: ReturnType<typeof useTranslations>;
    locale: string;
    /**
     * **"ใช้ไป" + "รายการที่ตัด" ของทุกรอบในคู่นี้** (`GET /apps/usage-counts`,
     * คีย์ = `recordId`) — `null` = ยังโหลดอยู่ (โชว์ `…`) · Map ที่ไม่มีคีย์นั้น
     * = ดึงไม่ได้/ไม่รู้จักแถวนั้น (โชว์ `—`) · **ใช้เป็นแหล่งของ "ใช้ไป" รายรอบ**
     * ด้วย จึงไม่ต้องส่ง `used` ระดับคู่เข้ามาอีก (ดู `usedOf`)
     */
    counts: Map<number, UsageCount> | null;
    historyRows: AppCompanyLink[];
    historyTotal: number;
    historyTotalPages: number;
    historyPage: number;
    historyLoading: boolean;
    onHistoryPageChange: (page: number) => void;
    /** สลับป๊อปอัพเป็นมุมมอง `SystemDeductionsView` "รายการงานที่ถูกตัด" ของรอบที่กด */
    onShowDeductions: (target: DeductionTarget) => void;
    /** มีสิทธิ์ย้อนกลับ (`system.update` | `system.delete`) — ปุ่มในคอลัมน์สุดท้าย */
    canUndo: boolean;
    /** ย้อนกลับช่วง `recordId` ที่กด — ผู้เรียกเปิดกล่องยืนยันเอง */
    onUndo: (recordId: number) => void;
  },
): DetailView {
  const { app, link } = record;
  const {
    t,
    locale,
    counts,
    historyRows,
    historyTotal,
    historyTotalPages,
    historyPage,
    historyLoading,
    onHistoryPageChange,
    onShowDeductions,
    canUndo,
    onUndo,
  } = opts;

  const caption = (text: string) => (
    <Typography variant="caption" color="text.disabled">
      {text}
    </Typography>
  );

  /** ปัดเศษ 1 ตำแหน่ง — เหมือน `round1` ของตารางหลัก */
  const round1 = (n: number) => Math.round(n * 10) / 10;

  /**
   * **"ใช้ไป" ของ "รอบนั้น"** — อ่านจาก `usage-counts` ที่ยิงตอนเปิดป๊อปอัพ
   * (คีย์เดียวกับคอลัมน์ "รายการที่ตัด") · **รายรอบ ไม่ใช่ยอดรวมคู่**
   * (ข้อสรุปจากผู้ใช้: "ยังไม่ได้ใช้เลยทำไมมีใช้ไป") — งานที่กรอก*ก่อน*รอบนั้น
   * จะถูกสร้าง = ของรอบก่อนหน้า (`pickPeriodId()`) → แถวที่เพิ่งซื้อใช้ไป 0 ·
   * `null` = ยังโหลด (`…`) หรือดึงไม่ได้ (`—`) — **ห้ามเดา 0**
   */
  const usedOf = (row: AppCompanyLink): number | null =>
    periodUsedOf(counts, row.recordId);
  /** ยังโหลดอยู่ — แยกจาก "ดึงไม่ได้" เพื่อไม่ให้ `…` กับ `—` ปนกัน */
  const usageLoading = counts === null;

  /** คงเหลือของแถวนั้น = MA ของแถวนั้น − **ใช้ไปของรอบนั้น** (สูตรเดียวกับตาราง) */
  const remainingOf = (row: AppCompanyLink): number | null => {
    const used = usedOf(row);
    if (used === null || row.maHours == null) return null;
    return round1(row.maHours - used);
  };

  /** "ใช้ไป" ของ**แถวที่เปิดอยู่** (แถว = 1 รอบ) — ใช้ในแท็บ "ข้อมูลทั่วไป" */
  const usedHours = usedOf(link);

  const chip = expiryChipLabel(link.expiryStatus, daysLeftIso(link.expiresAt ?? ""));

  /** ทุกช่วงเวลาของ **คู่เดียวกัน** (`company_id` เท่ากัน) เรียงใหม่สุดก่อน */
  const history = historyRows;

  /**
   * **"รายการช่วงหมดอายุ"** — แถวจำลองที่สร้างตอนแสดงผล (ไม่มีแถวใน DB, ไม่ต้อง
   * migration) · โชว์**ทุกสัญญาที่หมดอายุแล้ว** แม้ยังไม่มีงานแจ้งหลังวันนั้นก็ตาม
   * (0 รายการก็โชว์ — "รายการที่ 2" ต้องเห็นทันทีตามที่ผู้ใช้ขอ) · ตัวเลขมาจาก
   * `usage-counts.afterExpiryCount` (คำนวณจาก `actual_fix_at` เหมือนการผูก MA
   * ทุกประการ แต่ไม่ตัดชั่วโมง) จึงไม่กระทบ "ใช้ไป/คงเหลือ"
   */
  const afterExpiryCount = counts?.get(link.recordId)?.afterExpiryCount ?? 0;
  const daysLeft = daysLeftIso(link.expiresAt ?? "");
  const contractExpired =
    link.expiryStatus === "expired" || (daysLeft !== null && daysLeft <= 0);

  /* ---------------- แท็บ 1: ข้อมูลทั่วไป ---------------- */

  /**
   * แถว label ซ้าย / value ขวา — คั่นด้วยเส้นแนวนอน (แบบในรูป)
   *
   * **กระชับกว่าเดิม** (`py: 0.75` + label `caption` + value `body2`) — ผังข้อมูล
   * ทั่วไปมี 5–6 แถวหลังเพิ่มส่วนประกอบของ `maHours` ทำให้ล้นความสูงฟิกของ
   * ป๊อปอัพแล้วโผล่ scrollbar · **ใช้เฉพาะแท็บนี้** (แท็บอื่นเป็น `<Table>`)
   * จึงไม่กระทบแท็บอื่น · ปิดท้าย `strong()` ใช้ `body2` ด้วยไม่งั้นแถวรวม
   * จะสูงกว่าแถวอื่น
   */
  const infoRow = (label: string, value: ReactNode, key: string) => (
    <Fragment key={key}>
      <Box
        sx={{
          display: "flex",
          alignItems: "baseline",
          justifyContent: "space-between",
          gap: 2,
          py: 0.75,
        }}
      >
        <Typography variant="caption" color="text.secondary">
          {label}
        </Typography>
        <Typography variant="body2">{value}</Typography>
      </Box>
      <Divider />
    </Fragment>
  );

  /** ต่อท้ายหน่วย "ชั่วโม์" — แบบช่องในรูป (`40 ชั่วโม์`) */
  const withUnit = (value: number | null, fallback: string): ReactNode =>
    value === null ? caption(fallback) : `${value} ${t("hoursUnit")}`;

  /**
   * **ชั่วโมงที่ "ซื้อเพิ่ม" ของแถวนี้** — แถว `buy` เก็บ `ma_hours = ที่ซื้อ + ทบ`
   * (`carried_hours` = สิทธิ์คงเหลือของแถวก่อน) จึง **ที่ซื้อ = ma − ทบ** · แถว
   * `renew` → `0` (ไม่ได้ซื้อ) · แถว `buy` ที่ยังไม่มี `maHours` → `null` ให้โชว์
   * `—` **ไม่เดา** · แถวเก่าที่สร้างก่อนสูตรทบ (migration `1825`) ไม่มี
   * `carriedHours` → ทบ 0 → ที่ซื้อ = ma ✅ (ตรงกับความจริงของแถวนั้น)
   */
  const purchasedOf = (row: AppCompanyLink): number | null => {
    if (row.kind !== "buy") return 0;
    if (row.maHours == null) return null;
    return round1(Math.max(0, row.maHours - (row.carriedHours ?? 0)));
  };

  /**
   * **ส่วนประกอบของ `maHours`** — ผัง "ต่ออายุ + ซื้อชั่วโมง (+ ทบมา) = ชั่วโมง
   * MA ทั้งหมด" ที่ผู้ใช้ขอ · **ไม่แตะตัวเลขหลัก**: `maHours` / ใช้ไป / คงเหลือ
   * ยังมาจากค่าเดิมทุกประการ · บรรทัดแรกเป็น *residual* (`ma − ซื้อ − ทบ`)
   * จึง**บวกกันได้พอดีเสมอ** — ต้องเป็นอย่างนั้นเพราะ `maHours` ที่ฟอร์มบันทึก
   * บางครั้งรวม "ใช้ไป" ของช่วงก่อนเข้าไปด้วย (ดูสูตร `newMa` ในฟอร์มต่ออายุ)
   * จึงแยกเป็น "จำนวนที่พิมพ์" ล้วน ๆ ไม่ได้ · **แถว `buy`**: residual จะเป็น 0
   * เสมอ (`ma = ที่ซื้อ + ทบ` และ `ซื้อ = ma − ทบ`) จึงไม่ถูกโชว์ — ดู comment ของ
   * "ส่วนประกอบ" ด้านล่าง
   */
  const carried = link.carriedHours ?? 0;
  const purchased = purchasedOf(link);
  const base =
    link.maHours == null || purchased === null
      ? null
      : Math.max(0, round1(link.maHours - purchased - carried));

  /** ปิดท้ายด้วยตัวหนา — ให้ "ผลรวม" ของผังข้างบนอ่านออกเป็นบรรทัดเดียวกัน */
  const strong = (text: string) => (
    <Typography variant="body2" fontWeight={700}>
      {text}
    </Typography>
  );

  const general = (
    <Box sx={{ display: "flex", flexDirection: "column" }}>
      {/* วันที่ 2 ช่อง — label บน / value ล่าง มีเส้นตั้งคั่นกลาง */}
      <Box sx={{ display: "grid", gridTemplateColumns: "1fr 1fr" }}>
        <Box sx={{ pr: 2.5, borderRight: 1, borderColor: "divider", pb: 1 }}>
          <Typography variant="caption" color="text.secondary">
            {t("columnStartedAt")}
          </Typography>
          <Typography variant="body2">
            {link.startedAt
              ? formatDay(link.startedAt, locale)
              : caption(t("notSetYet"))}
          </Typography>
        </Box>
        <Box sx={{ pl: 2.5, pb: 1 }}>
          <Typography variant="caption" color="text.secondary">
            {t("columnExpiresAt")}
          </Typography>
          <Typography variant="body2">
            {link.expiresAt ? formatDay(link.expiresAt, locale) : caption(t("expiryNone"))}
          </Typography>
        </Box>
      </Box>
      <Divider />

      {/* ---- ส่วนประกอบ (บวกกันได้พอดีกับ "ชั่วโมง MA ทั้งหมด" ด้านล่าง) ----
           แถว `buy` **ไม่โชว์บรรทัด "ต่ออายุ"** — residual = `ma − ที่ซื้อ − ทบ` = 0
           เสมอ (`ma = ที่ซื้อ + ทบ`, `ที่ซื้อ = ma − ทบ`) จึงเหลือ "ซื้อชั่วโมง"
           (+ "ทบมาจากช่วงแรก" ถ้ามี) ซึ่งบวกกันได้พอดีกับ MA ทั้งหมด (ตามที่ขอ) */}
      {link.kind !== "buy" &&
        infoRow(
          t("renew"),
          base === null ? caption("—") : withUnit(base, ""),
          "base",
        )}
      {infoRow(
        t("kindBuy"),
        purchased === null ? caption("—") : withUnit(purchased, ""),
        "bought",
      )}
      {/* ทบมาจากช่วงแรก — แสดงเฉพาะแถวที่ทบจริง (รอบ 2+/แถว buy ไม่มีค่า → หายไป) */}
      {carried > 0 && infoRow(t("maHoursCarried"), withUnit(carried, ""), "carried")}

      {/* ---- ผลรวม ---- */}
      {infoRow(
        t("maHoursTotal"),
        link.maHours == null ? caption(t("notSetYet")) : strong(`${link.maHours} ${t("hoursUnit")}`),
        "ma",
      )}
      {infoRow(
        t("usedLabel"),
        usedHours === null ? caption(usageLoading ? "…" : "—") : withUnit(usedHours, ""),
        "used",
      )}
      {infoRow(
        t("columnRemaining"),
        remainingOf(link) === null ? caption("—") : withUnit(remainingOf(link), ""),
        "remaining",
      )}
    </Box>
  );

  /* ---------------- แท็บ 2: ประวัติการต่ออายุ ---------------- */

  const historyTable = (
    /**
     * **ไม่มี scroll ของตัวเอง** — ปล่อยให้ตารางยืดแล้วให้ "กล่องเนื้อหา
     * ตรงกลาง" เป็นตัวเลื่อนจุดเดียว (ถ้ามี 2 ชั้น จะมี scrollbar คู่กันดูรก
     * และกล่องในกล่อง scroll ไม่ลื่น)
     *
     * `stickyHeader` **ยังทำงานอยู่** — `position: sticky` อ้าง scrollport ของ
     * ancestor ที่ใกล้ที่สุด ซึ่งตอนนี้คือกล่องเนื้อหาตรงกลาง → หัวคอลัมน์
     * 9 ตัวยังค้างบนสุดตอนเลื่อนลงไปดูรอบเก่า ๆ
     */
    <TableContainer
      sx={{
        border: 1,
        borderColor: "divider",
        borderRadius: 1,
        overflowX: "hidden",
      }}
    >
      <Table
        size="small"
        stickyHeader
        sx={{
          width: "100%",
          tableLayout: "fixed",
          "& .MuiTableCell-root": {
            whiteSpace: "normal !important",
            overflowWrap: "anywhere",
            wordBreak: "break-word",
            px: 0.75,
          },
        }}
      >
        <TableHead>
          {/**
           * `whiteSpace: "nowrap"` — หัวคอลัมน์ทั้ง 9 **ต้องอยู่บรรทัดเดียว**
           * (ป๊อปอัพกว้าง 1000px มีที่พอ) ไม่งั้นข้อความไทยยาวอย่าง
           * "วันที่เริ่มใช้งาน" / "รายการที่ตัด" จะตัดบรรทัดแล้วแถวสูงไม่เท่ากัน
           */}
          <TableRow>
            <TableCell sx={{ whiteSpace: "nowrap" }}>{t("historyRound")}</TableCell>
            {/* ประเภทแถว — `kind` (migration 1820): แยกแถบที่ "ซื้อชั่วโมง"
                (วันที่เท่าเดิม แต่ MA มากขึ้น) ออกจากรอบต่ออายุปกติ */}
            <TableCell sx={{ whiteSpace: "nowrap" }}>{t("historyKind")}</TableCell>
            <TableCell sx={{ whiteSpace: "nowrap" }}>{t("columnStartedAt")}</TableCell>
            <TableCell sx={{ whiteSpace: "nowrap" }}>{t("columnExpiresAt")}</TableCell>
            <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
              {t("columnMaHours")}
            </TableCell>
            <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
              {t("usedLabel")}
            </TableCell>
            <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
              {t("columnRemaining")}
            </TableCell>
            {/* **รายการที่ตัด** ของรอบนั้น — ปุ่มสลับเป็นมุมมองรายการในป๊อปอัพเดิม */}
            <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
              {t("historyDeducted")}
            </TableCell>
            {/* **ยกเลิกรายการ** — ปุ่มมีเฉพาะแถวล่าสุด (ดูใต้) หัวคอลัมน์จึงว่าง
                ไว้เกือบทุกแถว แต่ชื่อคอลัมน์ต้องมีไม่งั้นตารางไม่มีความหมาย */}
            <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
              {t("columnActions")}
            </TableCell>
          </TableRow>
        </TableHead>
        <TableBody>
          {contractExpired && (
            <TableRow key="after-expiry" sx={{ bgcolor: "action.hover" }}>
              <TableCell>{t("historyRoundValue", { n: historyTotal + 1 })}</TableCell>
              <TableCell>
                <Chip
                  label={t("afterExpiry")}
                  color="warning"
                  size="small"
                  variant="outlined"
                />
              </TableCell>
              {/**
               * ไม่มีสัญญาใหม่ → 5 คอลัมน์นี้ **เว้นว่างจริง ๆ** (ผู้ใช้สั่งห้าม
               * โชว์ "ยังไม่ระบุ" / "ไม่กำหนด" / "—" เพราะแถวนี้ไม่ใช่สัญญา)
               */}
              <TableCell />
              <TableCell />
              <TableCell align="center" />
              <TableCell align="center" />
              <TableCell align="center" />
              <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
                <Button
                  size="small"
                  color="inherit"
                  onClick={() =>
                    onShowDeductions({
                      appId: app.id,
                      recordId: link.recordId,
                      round: historyTotal + 1,
                      expired: true,
                    })
                  }
                  sx={{
                    minWidth: 0,
                    px: 0.5,
                    py: 0.25,
                    fontSize: "inherit",
                    color: "text.primary",
                    textDecoration: "none",
                    border: 1,
                    borderColor: "transparent",
                    borderRadius: 1,
                    "&:hover": {
                      textDecoration: "none",
                      borderColor: "divider",
                      bgcolor: "transparent",
                    },
                  }}
                >
                  {t("deductionsCount", { n: afterExpiryCount })}
                </Button>
              </TableCell>
              {/* แถวจำลอง → ไม่มีปุ่ม "ยกเลิกรายการ" (ลบอะไรไม่ได้) */}
              <TableCell align="center" />
            </TableRow>
          )}
          {history.map((row, index) => {
            /**
             * **"รอบที่ N"** — นับจากช่วงแรก (เก่าสุด = รอบที่ 1) ไล่ขึ้นมาหา
             * ช่วงล่าสุด · `history` เรียงใหม่สุดก่อนอยู่แล้ว จึงลบ index จาก
             * ความยาวรวม
             */
            const round = historyTotal - (historyPage - 1) * 5 - index;
            /** **ใช้ไปของรอบนั้น** (รายรอบ — แถวเพิ่งซื้อ = 0) + คงเหลือของรอบนั้น */
            const used = usedOf(row);
            const remaining = remainingOf(row);
            /** จำนวนรายการที่ถูกตัดของรอบนี้ — ดูจาก `usage-counts` ที่ยิงตอนเปิด */
            const entry = counts?.get(row.recordId);
            return (
              <TableRow key={row.recordId}>
                <TableCell>{t("historyRoundValue", { n: round })}</TableCell>
                {/* ซื้อชั่วโมง = info · ต่ออายุ/เพิ่มรายการปกติ = default — ดู `kind` */}
                <TableCell>
                  <Chip
                    label={row.kind === "buy" ? t("kindBuy") : t("renew")}
                    color={row.kind === "buy" ? "info" : "default"}
                    size="small"
                    variant="outlined"
                  />
                </TableCell>
                <TableCell>
                  {row.startedAt
                    ? formatDay(row.startedAt, locale)
                    : caption(t("notSetYet"))}
                </TableCell>
                <TableCell>
                  {row.expiresAt ? formatDay(row.expiresAt, locale) : caption(t("expiryNone"))}
                </TableCell>
                <TableCell align="center">
                  {row.maHours != null ? row.maHours : caption(t("notSetYet"))}
                </TableCell>
                {/* ใช้ไป = **ของรอบนั้น** — คนละค่ากันทุกแถว (รายรอบ ไม่ใช่ยอดรวมคู่)
                    `…` = ยังโหลด, `—` = ดึงไม่ได้ (fail-open ห้ามเดา 0) */}
                <TableCell align="center">
                  {used === null ? caption(usageLoading ? "…" : "—") : used}
                </TableCell>
                <TableCell align="center">
                  {remaining === null ? caption(usageLoading ? "…" : "—") : remaining}
                </TableCell>
                {/* ปุ่ม**สลับเป็นมุมมอง "รายการงานที่ถูกตัด" ในป๊อปอัพเดิม**
                    **ของรอบนี้** — `counts === null` = ยังโหลด (`…`), Map ไม่มีคีย์
                    = ดึงไม่ได้ (`—`, fail-open) · ส่งรอบ (`recordId` + ลำดับ) ให้
                    breadcrumb ในหัวป๊อปอัพ · **ไม่ navigate ไปหน้าอื่น ไม่มี
                    ป๊อปอัพซ้อน** (ข้อสรุป: "มันก็อยู่ในรายละเอียดระบบ") */}
                <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
                  {/**
                   * **สีดำ + hover ขึ้นกรอบเส้นบางล้อมรอบ** (ข้อสรุปจากผู้ใช้: "มัน
                   * ต้องเป็นสีดำดิ … เวลาที่เม้าไปโดน ก็ขึ้นกรอบแบบนี้" = ภาพ 4) ·
                   * **ไม่ใช่ tooltip ตารางลอย** — ที่ลองทำไปผู้ใช้ปฏิเสธ ("แล้วจะให้
                   * ขึ้นงี้ทำไม") · คลิกยังเปิดมุมมองเต็มในป๊อปอัพ (breadcrumb +
                   * ปุ่มย้อนกลับ = ภาพ 2)
                   */}
                  <Button
                    size="small"
                    color="inherit"
                    onClick={() =>
                      onShowDeductions({
                        appId: app.id,
                        recordId: row.recordId,
                        round,
                      })
                    }
                    sx={{
                      minWidth: 0,
                      px: 0.5,
                      py: 0.25,
                      fontSize: "inherit",
                      // **สีดำ ไม่ขีดเส้น** — ไม่ใช่ลิงก์สีฟ้าแบบเดิม (ตามที่ขอ)
                      color: "text.primary",
                      textDecoration: "none",
                      // **กรอบใส่ไว้เสมอ** แค่เปลี่ยนสีตอน hover → ไม่กระเด้ง layout
                      border: 1,
                      borderColor: "transparent",
                      borderRadius: 1,
                      "&:hover": {
                        textDecoration: "none",
                        borderColor: "divider",
                        bgcolor: "transparent",
                      },
                    }}
                  >
                    {entry && entry.listedCount != null
                      ? t("deductionsCount", { n: entry.listedCount })
                      : caption(counts === null ? "…" : "—")}
                  </Button>
                </TableCell>
                {/**
                 * **ยกเลิกรายการ** — ปุ่มขึ้นเฉพาะ **แถวล่าสุด** (`index === 0`,
                 * `history` เรียงใหม่สุดก่อน) **และ**คู่มี ≥ 2 ช่วง **และยังไม่คิด MA**:
                 * - แถวก่อนหน้า = ไม่ใช่สิ่งที่เพิ่งทำ → เซิร์ฟเวอร์ก็ reject
                 *   400 อยู่แล้ว (LIFO) การซ่อนจึงบอกเงื่อนไขตรง ๆ ดีกว่าให้กดแล้วพัง
                 * - เหลือช่วงเดียว = นั่นคือ "ลบทั้งคู่" ซึ่งมีถังขยะที่ตารางหลักอยู่แล้ว
                 * - **`ใช้ไป > 0`** = ช่วงนั้น "คิด MA" แล้ว → ไม่ใช่ปุ่ม แต่**โชว์เหตุผล**
                 *   `"ใช้ MA แล้ว"` ในช่องเดิมให้รู้ว่ากดไม่ได้เพราะอะไร (ข้อสรุปจาก
                 *   ผู้ใช้: "จะขึ้นแล้วจะหายตอนคิด ma เล้ว") · เซิร์ฟเวอร์เช็กซ้ำด้วย
                 *   (`removePeriod` → 400) ให้สองฝั่งตรงกัน
                 * - `used === null` (ยังโหลด / ดึงไม่ได้) = **ไม่รู้ → ห้ามเดา 0** → ช่องว่าง
                 *   (fail-closed กับการกระทำที่ลบข้อมูล)
                 *
                 * กดแล้วยัง**ยืนยันอีกชั้น**ที่หน้า `/systems` (คนละกล่องกับถังขยะ)
                 */}
                <TableCell align="center" sx={{ whiteSpace: "nowrap" }}>
                  {canUndo && historyTotal >= 2 && historyPage === 1 && index === 0 && (
                    <>
                      {used === 0 ? (
                        <Button
                          size="small"
                          color="inherit"
                          onClick={() => onUndo(row.recordId)}
                          sx={{
                            minWidth: 0,
                            px: 0.75,
                            py: 0.25,
                            fontSize: "0.8125rem",
                            color: "text.secondary",
                            border: 1,
                            borderColor: "divider",
                            borderRadius: 1,
                            textTransform: "none",
                            "&:hover": { borderColor: "text.secondary", bgcolor: "action.hover" },
                          }}
                        >
                          {t("undo")}
                        </Button>
                      ) : used !== null ? (
                        <Typography variant="caption" color="text.disabled">
                          {t("undoUsed")}
                        </Typography>
                      ) : null}
                    </>
                  )}
                </TableCell>
              </TableRow>
            );
          })}
        </TableBody>
      </Table>
      <Box sx={{ display: "flex", justifyContent: "center", py: 1, minHeight: 42 }}>
        {historyLoading ? (
          <Typography variant="caption" color="text.secondary">…</Typography>
        ) : historyTotalPages > 1 ? (
          <Pagination
            count={historyTotalPages}
            page={historyPage}
            size="small"
            onChange={(_, page) => onHistoryPageChange(page)}
            showFirstButton
            showLastButton
          />
        ) : null}
      </Box>
    </TableContainer>
  );

  return {
    appName: app.name,
    companyName: link.name,
    chipLabel: t(chip.key, { n: chip.n ?? 0 }),
    chipColor: expiryColor(link.expiryStatus),
    general,
    history: historyTable,
  };
}
