"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import {
  Badge,
  Box,
  Button,
  Chip,
  CircularProgress,
  IconButton,
  TextField,
  Tooltip,
  Typography,
} from "@mui/material";
import AddIcon from "@mui/icons-material/Add";
import AppsIcon from "@mui/icons-material/Apps";
import BusinessIcon from "@mui/icons-material/Business";
import FilterListIcon from "@mui/icons-material/FilterList";
import ScheduleIcon from "@mui/icons-material/Schedule";
import SearchIcon from "@mui/icons-material/Search";
import DashboardLayout from "@/components/dashboard/dashboard-layout";
import DataTable, {
  DataTableBody,
  DataTableCell,
  DataTableHead,
  DataTableRow,
} from "@/components/data-table";
import RequirePermission from "@/components/require-permission";
import ConfirmDialog from "@/components/confirm-dialog";
import { Pagination } from "@/components/pagination";
import {
  FilterPanel,
  type FilterOption,
  type FilterSectionData,
} from "@/components/filter-panel";
import { ApiError } from "@/lib/api";
import { useAuthStore } from "@/lib/auth-store";
import { usePermissions } from "@/lib/permissions";
import { useNotification } from "@/components/notification";
import AppActions from "@/components/app-actions";
import AppFormDialog, { type EditingRecord } from "@/components/app-form-dialog";
import RenewFormDialog, { type RenewingRecord } from "@/components/renew-form-dialog";
import BuyHoursDialog, { type BuyingRecord } from "@/components/buy-hours-dialog";
import SystemDetailDialog from "@/components/system-detail-dialog";
import ContactCustomerDialog, {
  type ContactTarget,
} from "@/components/notifications/contact-customer-dialog";
import ManageContactsDialog from "@/components/manage-contacts-dialog";
import {
  cancelAppContract,
  deleteAppPeriod,
  deleteAppRecord,
  fetchSystemsApps,
  restoreAppContract,
  type App,
  type AppCompanyLink,
  type Company,
  type SystemRow,
  type UsageCount,
} from "@/lib/apps-api";
import {
  daysLeftIso,
  expiryChipLabel,
  expiryColorForDays,
  formatDay,
  type ExpiryLabelKey,
  type ExpiryStatus,
} from "@/lib/app-expiry";
import { pairKey, periodUsedOf } from "@/lib/reports-api";
import { fetchHelpCenterContact } from "@/lib/help-center-api";

/* SystemRow imported from @/lib/apps-api (server-paginated row: app × latest link) */

/** ปัดเศษ 1 ตำแหน่ง — เหมือน `round1` ของ reports (วินาที → ชม. อาจมีเศษทศนิยม) */
function round1(n: number): number {
  return Math.round(n * 10) / 10;
}

/**
 * `recordId` ของ**ช่วงล่าสุดของทุกคู่** — รายการที่ต้องถาม "ใช้ไป" รายรอบ
 * (`GET /apps/usage-counts`) เพราะตารางโชว์เฉพาะช่วงล่าสุดอยู่แล้ว · กฎเดียวกับ
 * `rows` memo ด้านล่าง (คู่ = `pairKey(appId, companyId)`, ช่วงใหม่ = `recordId` มากสุด)
 */
function latestRecordIds(list: App[]): number[] {
  const latest = new Map<string, number>();
  for (const app of list) {
    for (const link of app.companies) {
      const key = pairKey(app.id, link.id);
      const prev = latest.get(key);
      if (prev === undefined || link.recordId > prev) latest.set(key, link.recordId);
    }
  }
  return [...latest.values()];
}

/** จำนวนแถวต่อหน้า — แถบ pagination ซ่อนตัวเองเมื่อไม่เกินนี้ (`totalPages <= 1`) */
const PAGE_SIZE = 10;

/**
 * ค่าของตัวกรอง "สถานะอายุ" — **`near` รวม `expiring_soon` + `critical`** เพราะ
 * chip ในตารางขึ้นข้อความ**ตามจำนวนวัน** สองสถานะนี้จึงโชว์ "เหลือ N วัน ใกล้หมดอายุ"
 * เหมือนกัน ผู้ใช้จึงต้องเห็นทั้งคู่เมื่อ tick "ใกล้หมดอายุ" (เลือกหลายค่า = OR)
 */
type ExpiryFilterValue = "normal" | "near" | "expired" | "none";

/** ตัวเลือกใน section (เรียงตามที่โชว์ใน popover) */
const EXPIRY_FILTERS: ExpiryFilterValue[] = ["normal", "near", "expired", "none"];

/** label ของแต่ละตัวกรอง — ยืม key ที่มีอยู่แล้วใน `Settings` (ไม่ต้องเพิ่ม key ใหม่) */
const EXPIRY_FILTER_LABEL: Record<ExpiryFilterValue, ExpiryLabelKey> = {
  normal: "expiryNormal",
  near: "expiryExpiringSoon",
  expired: "expiryExpired",
  none: "expiryNone",
};

/** สีไอคอนหน้าตัวเลือก — ไล่ตามความรุนแรงเหมือนชิปในตาราง */
const EXPIRY_FILTER_COLOR: Record<ExpiryFilterValue, string> = {
  normal: "success.main",
  near: "warning.main",
  expired: "error.main",
  none: "text.disabled",
};

/** แถวผ่านตัวกรองสถานะอายุหรือไม่ — เงื่อนไขเดียวที่ต้องแตก branch คือ `near` */
function matchesExpiryFilter(status: ExpiryStatus, filter: ExpiryFilterValue): boolean {
  if (filter === "near") return status === "expiring_soon" || status === "critical";
  return status === filter;
}

/**
 * หน้า **ข้อมูลระบบ** — ตารางรายการข้อมูล (**1 แถวต่อ 1 ช่วงเวลา** ของคู่
 * แอป×บริษัท: บริษัท / วันที่เริ่มใช้งาน / วันที่หมดอายุ / ชั่วโมง MA /
 * **คงเหลือ** / สถานะอายุ) + ฟอร์มเพิ่ม/แก้ไข/ลบ **เฉพาะรายการนั้น**
 * (คอลัมน์ "การใช้งาน" กับสวิตช์เปิด/ปิด ถูกเอาออกแล้ว — การเปิด/ปิดแอปทำที่แท็บแอปใน `/master-data`)
 *
 * แยกจากแท็บ "แอป" ใน `/master-data` คนละเรื่องกัน — แท็บแอป = ชื่อ + สถานะ
 * (ข้อมูลหลัก) · หน้านี้ = ข้อมูลที่ผูกคู่ แอป×บริษัท แอปที่ยังไม่มีรายการ
 * จึง**ไม่มีแถว**ที่นี่ · หน้ากันด้วย `system.view`
 */
export default function SystemsPage() {
  const t = useTranslations("Settings");
  /** ข้อความ chrome ของ popover ตัวกรอง (หัวเรื่อง / ปุ่มล้าง) — namespace แชร์ */
  const tf = useTranslations("Filters");
  const locale = useLocale();
  const { can, roleName } = usePermissions();
  const token = useAuthStore((s) => s.token);
  /** โปรไฟล์ของตัวเอง — `companyId` ใช้บอกลูกค้าที่ยังไม่ผูกบริษัท (ดู `emptyLabel`) */
  const user = useAuthStore((s) => s.user);
  const { notify } = useNotification();

  /** Current page rows from server (10 rows/page, like board table view). */
  const [pageRows, setPageRows] = useState<SystemRow[]>([]);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [tableLoading, setTableLoading] = useState(false);
  /** All apps for AppFormDialog duplicate check (separate from paged rows). */
  const [allApps, setAllApps] = useState<App[]>([]);
  const [companies, setCompanies] = useState<Company[]>([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [mounted, setMounted] = useState(false);
  const seqRef = useRef(0);
  const inFlightRef = useRef<string | null>(null);
  /** Prevent the same request from being issued twice by React StrictMode. */
  const loadedRowsRef = useRef(new Set<string>());
  /** `undefined` means the URL has not been inspected yet; `null` means no deep link. */
  const deepLinkFocusRef = useRef<
    { focusAppId: number; focusCompanyId: number } | null | undefined
  >(undefined);
  const [refreshVersion, setRefreshVersion] = useState(0);

  /**
   * ตัวกรอง 3 ตัว — ส่งไป server ทุกครั้งที่เปลี่ยน (server-side pagination)
   * เลือกหลายค่าใน section เดียวกัน = OR, ข้าม section = AND · array ว่าง = ไม่กรอง
   */
  const [search, setSearch] = useState("");
  const [appIds, setAppIds] = useState<number[]>([]);
  /** ค่าคือ `company_id` (ฟิลด์ `link.id`) */
  const [companyIds, setCompanyIds] = useState<number[]>([]);
  const [expiryFilters, setExpiryFilters] = useState<ExpiryFilterValue[]>([]);
  /** anchor ของ popover ตัวกรอง */
  const [filterAnchor, setFilterAnchor] = useState<HTMLElement | null>(null);

  /**
   * ตัวเลข "ใช้ไป" **รายรอบ** (ชม.) คีย์ด้วย `recordId` — ดึงผ่าน
   * `GET /apps/usage-counts` (`periodUsedHours`) สำหรับแถวในหน้าปัจจุบัน
   *
   * `error` ต้องแยกจาก `ready` เพราะถ้าดึงไม่ได้แล้วปล่อยให้เหลือ 0
   * ตัวเลข "คงเหลือ" จะเท่ากับ MA ทั้งก้อนซึ่ง**ผิด** → โชว์ `—`
   */
  const [usedByRecord, setUsedByRecord] = useState<Map<number, UsageCount>>(new Map());
  const [usageStatus, setUsageStatus] = useState<"loading" | "ready" | "error">("loading");

  useEffect(() => {
    setMounted(true);
  }, []);

  const [appDialogOpen, setAppDialogOpen] = useState(false);
  /** แถวกำลังแก้ไข (null = เพิ่มข้อมูลใหม่) — ส่งเข้า `AppFormDialog` ตรง ๆ */
  const [editingRecord, setEditingRecord] = useState<EditingRecord | null>(null);

  /**
   * แถวกำลังลบ — **ลบทั้งคู่** (ทุกช่วง/ทุกการซื้อของ แอป×บริษัท) ไม่ใช่แค่
   * แถวล่าสุด · ตัวแอปไม่หาย (อยู่ที่แท็บแอปใน `/master-data`) · `count` =
   * จำนวนแถวของคู่นั้น ใช้ในข้อความยืนยัน ("พร้อมประวัติทั้งหมด {n} รายการ")
   */
  const [deleteTarget, setDeleteTarget] = useState<{
    appId: number;
    recordId: number;
    label: string;
    count: number;
  } | null>(null);

  /**
   * ช่วงที่กำลัง**ย้อนกลับ** (null = ปิดกล่อง) — ต่างจาก `deleteTarget` ตรงที่
   * ลบ**แถวนั้นแถบเดียว** (ช่วงใหม่สุดของคู่) ไม่ใช่ทั้งคู่ · `n` = ลำดับ "รายการ
   * ที่ N" ของแถวนั้น เอาไว้โชว์ในข้อความยืนยันให้รู้ว่ากำลังย้อนรายการไหน
   */
  const [undoTarget, setUndoTarget] = useState<{
    appId: number;
    recordId: number;
    label: string;
    n: number;
  } | null>(null);

  /**
   * กล่องยืนยัน**ยกเลิกสัญญา** (ทั้งคู่ แอป×บริษัท) — `restore` ไม่ผ่านกล่องนี้
   * (กดปุ่ม "เปิดสัญญาอีกครั้ง" = ย้อนทันทีเหมือนปุ่มใน toast หลังยกเลิก)
   */
  const [contractTarget, setContractTarget] = useState<{
    appId: number;
    recordId: number;
    label: string;
    mode: "cancel" | "restore";
  } | null>(null);

  /** แถวกำลัง**ต่ออายุ** (null = ปิดฟอร์ม) — ปุ่มขึ้นเฉพาะช่วงที่หมดอายุแล้ว (ดู `canRenew()`) */
  const [renewingRecord, setRenewingRecord] = useState<RenewingRecord | null>(null);
  /**
   * แถวกำลัง**ซื้อชั่วโมง** (null = ปิดฟอร์ม) — ปุ่มขึ้นเฉพาะแถวที่คงเหลือ ≤ 0
   * (ดู `canBuyHours()`) · ต่างจากต่ออายุตรงที่กรอกมาแค่จำนวนชม. วันที่คงเดิม
   */
  const [buyingRecord, setBuyingRecord] = useState<BuyingRecord | null>(null);
  /**
   * แถวที่เปิดป๊อปอัพรายละเอียดอยู่ — เก็บเป็น **key (appId + companyId)**
   * ไม่ใช่ snapshot ของแถว: หลังต่ออายุ/แก้ไข `loadApps()` ดึง `apps` ใหม่ ถ้า
   * เก็บ snapshot อยู่ ป๊อปอัพจะค้างข้อมูลเก่า (ไม่เห็นช่วงใหม่ในประวัติ)
   * จึง derive ออกจาก `apps` ทุกครั้งที่โหลด — ดู `detailRow` ด้านล่าง
   */
  const [detailKey, setDetailKey] = useState<{ appId: number; companyId: number } | null>(null);
  /**
   * กัน deep-link จากแจ้งเตือน (`/systems?app=..&company=..`) ให้เปิดป๊อปอัพ
   * **ครั้งเดียวต่อการ mount** — ถ้าไม่มี ref การปิดป๊อปอัพแล้ว `loadApps()`
   * รอบต่อไป (หรือ re-render) จะตั้ง `detailKey` ใหม่ → เด้งเปิดทันที
   */

  /**
   * ป๊อปอัพ "ติดต่อแอดมิน" — ทางออกของลูกค้าหลังกดแจ้งเตือนสัญญาหมดอายุ
   * (ที่นี่แก้/ต่ออายุ/ซื้อชม. ไม่ได้ → ต้องติดต่อแอดมิน) · โชว์การ์ดโปรแกรมเมอร์
   * ที่แอดมินเลือก (`GET /help-center/contact`) หรือข้อมูลติดต่อกลางถ้าไม่มีใครเลือก
   * **เฉพาะ role `customer`** — แอดมิน/สตาฟฟ์ที่เข้าหน้านี้ไม่เห็นปุ่มติดต่อแอดมิน
   */
  const [contactTarget, setContactTarget] = useState<ContactTarget | null>(null);
  /** dialog "จัดการผู้ติดต่อ" — แอดมินเลือกโปรแกรมเมอร์ที่ลูกค้าจะเห็น */
  const [manageContactsOpen, setManageContactsOpen] = useState(false);

  const canUpdate = can("system.update");
  const canDelete = can("system.delete");

  /**
   * ข้อความตารางว่าง — **คนละกรณีกัน 3 แบบ** เพราะลูกค้าถูกเซิร์ฟเวอร์จำกัดให้
   * เห็นเฉพาะแถวของบริษัทตัวเอง (`apps/viewer-scope.ts`) ดังนั้น "ว่าง" ของลูกค้า
   * กับ "ว่าง" ของแอดมินไม่ใช่เรื่องเดียวกัน:
   *
   * - ลูกค้า**ไม่มี**บริษัท → บอกตรง ๆ ว่าบัญชียังไม่ได้ผูก (ไม่งั้นดูเหมือนบั๊ก)
   * - ลูกค้ามีบริษัทแต่ยังไม่มีแถว → "ของบริษัทของคุณ"
   * - ไม่ใช่ลูกค้า → ข้อความเดิม `noRows`
   *
   * **เป็นการแสดงผลเท่านั้น** — การจำกัดข้อมูลทำที่เซิร์ฟเวอร์ทั้งหมด ตรงนี้
   * แค่เลือกคำให้ตรงกับสิ่งที่เซิร์ฟเวอร์ส่งกลับมา
   */
  const ownCompanyId = user?.companyId ?? null;
  const hasActiveFilters =
    search.trim().length > 0 || appIds.length > 0 || companyIds.length > 0 || expiryFilters.length > 0;
  const emptyLabel = useMemo(() => {
    if (hasActiveFilters) return t("noMatch");
    if (roleName !== "customer") return t("noRows");
    return ownCompanyId == null ? t("noCompany") : t("noRowsOwn");
  }, [hasActiveFilters, roleName, ownCompanyId, t]);

  const queryKey = useMemo(
    () => JSON.stringify({ search: search.trim(), appIds, companyIds, expiryFilters, refreshVersion, token }),
    [search, appIds, companyIds, expiryFilters, refreshVersion, token],
  );

  const loadRows = useCallback(
    async (targetPage: number) => {
      if (deepLinkFocusRef.current === undefined) {
        let focus: { focusAppId: number; focusCompanyId: number } | null = null;
        if (typeof window !== "undefined") {
          const params = new URLSearchParams(window.location.search);
          const appId = Number(params.get("app"));
          const companyId = Number(params.get("company"));
          if (appId > 0 && companyId > 0 && Number.isInteger(appId) && Number.isInteger(companyId)) {
            focus = { focusAppId: appId, focusCompanyId: companyId };
            window.history.replaceState(null, "", window.location.pathname);
          }
        }
        deepLinkFocusRef.current = focus;
      }
      const focus: { focusAppId?: number; focusCompanyId?: number } =
        deepLinkFocusRef.current ?? {};

      const requestKey = `${queryKey}|${targetPage}|${focus.focusAppId ?? ""}|${focus.focusCompanyId ?? ""}`;
      if (inFlightRef.current === requestKey || loadedRowsRef.current.has(requestKey)) return;
      inFlightRef.current = requestKey;
      const seq = ++seqRef.current;
      setTableLoading(true);
      try {
        const res = await fetchSystemsApps(targetPage, PAGE_SIZE, {
          search: search.trim(),
          appIds,
          companyIds,
          expiry: expiryFilters,
          ...focus,
        });
        if (seqRef.current !== seq) return;
        loadedRowsRef.current.add(requestKey);
        setPageRows(res.data);
        setTotal(res.total);
        setTotalPages(res.totalPages);
        setAllApps(res.support.apps);
        setCompanies(res.support.companies);
        setUsedByRecord(new Map(res.support.usageCounts.map((item) => [item.recordId, item])));
        setUsageStatus("ready");
        if (res.page !== targetPage) setPage(res.page);

        if (focus.focusAppId && focus.focusCompanyId) {
          const match = res.data.find(
            (row) => row.app.id === focus.focusAppId && row.link.id === focus.focusCompanyId,
          );
          if (match) setDetailKey({ appId: match.app.id, companyId: match.link.id });
        }
      } catch {
        loadedRowsRef.current.delete(requestKey);
        // Keep existing rows on screen; avoid clearing on transient failure.
      } finally {
        if (seqRef.current === seq) {
          setTableLoading(false);
          setLoading(false);
          inFlightRef.current = null;
        }
      }
    },
    [queryKey, search, appIds, companyIds, expiryFilters],
  );

  useEffect(() => {
    void loadRows(page);
  }, [loadRows, page]);

  // Deleting/filtering the last row on the final page must not strand an empty page.
  useEffect(() => {
    if (page > totalPages) setPage(totalPages);
  }, [page, totalPages]);

  function retryUsage() {
    setUsageStatus("ready");
  }

  /** Reload current page (after mutations). */
  const reloadRows = useCallback(() => {
    setRefreshVersion((v) => v + 1);
  }, []);

  function openAddApp() {
    setEditingRecord(null);
    setAppDialogOpen(true);
  }

  /** แก้ไข **แถวนั้น** — ส่งทั้งแอป (ให้ dropdown) และรายการ (ให้ prefill) */
  function openEditRecord(row: SystemRow) {
    setEditingRecord(row);
    setAppDialogOpen(true);
  }

  /**
   * เปิดฟอร์ม**ต่ออายุ**ของแถวนั้น — ฟอร์มล็อกคู่ แอป×บริษัท ไว้แล้ว
   * (เหลือแค่วันที่ 2 + จำนวน MA) ไม่มีช่องหมายเหตุ
   */
  function openRenewRecord(row: SystemRow) {
    setRenewingRecord({ app: row.app, link: row.link });
  }

  /** เปิดฟอร์ม**ซื้อชั่วโมง**ของแถวนั้น — ล็อกคู่ แอป×บริษัท ไว้แล้วเหมือนต่ออายุ */
  function openBuyRecord(row: SystemRow) {
    setBuyingRecord({ app: row.app, link: row.link });
  }

  /**
   * เปิดป๊อปอัพรายละเอียดของแถวที่กด — เก็บ key ไว้แล้วค่อยหาแถวจริงจาก
   * `apps` (derive) เพื่อให้ข้อมูลในป๊อปอัพตามหลัง `loadApps()` เสมอ
   */
  function openDetailRecord(row: SystemRow) {
    setDetailKey({ appId: row.app.id, companyId: row.link.id });
  }

  /**
   * ปุ่ม "ต่ออายุ" โชว์**เฉพาะช่วงที่หมดอายุแล้ว** — แถวยังไม่หมดอายุ
   * (ปกติ/ใกล้หมดอายุ ≤30 วัน) ไม่ขึ้นปุ่มเลย (ข้อสรุปจากผู้ใช้: "ถ้ามันยังไม่
   * หมดอายุ จะขึ้นทำไม") · สองเงื่อนไขนี้ต้อง OR กัน: `expired` = สถานะที่
   * เซิร์ฟเวอร์เก็บ (วันที่ผ่านไปแล้ว) และ `daysLeft <= 0` = ตรงกับ**ชิป**ที่ขึ้น
   * "หมดอายุแล้ว" ตั้งแต่วันหมดอายุพอดี — ไม่งั้นจะมีวันที่ชิปบอกหมดอายุ
   * แต่ปุ่มยังไม่โผล่ · บวกต้องมีสิทธิ์แก้ข้อมูลระบบด้วย
   */
  function canRenew(row: SystemRow): boolean {
    if (!canUpdate || row.link.cancelledAt) return false;
    const daysLeft = daysLeftIso(row.link.expiresAt ?? "");
    return row.link.expiryStatus === "expired" || (daysLeft !== null && daysLeft <= 0);
  }

  /** เช็กว่า MA ของรอบสัญญานี้ถูกใช้หมดแล้วหรือยัง */
  function isMaExhausted(row: SystemRow): boolean {
    if (usageStatus !== "ready") return false;
    const ma = row.link.maHours;
    if (ma == null) return false;
    // **ใช้ไปรายรอบของแถวนั้น** — แถวที่เพิ่งซื้อ (ยังไม่ได้ใช้) = 0 → คงเหลือเต็ม
    // จำนวนที่ซื้อ → ปุ่มหายเองหลังซื้อ · entry หาย = ไม่รู้ → ถือว่าไม่หมด (fail-open)
    const used = periodUsedOf(usedByRecord, row.link.recordId) ?? 0;
    return ma - used <= 0;
  }

  /**
   * ปุ่ม "ซื้อชั่วโมง" โชว์**เฉพาะแถวที่คงเหลือ ≤ 0** (MA ใช้หมดพอดี/เกิน) —
   * ยังไม่หมดไม่ต้องซื้อ · เงื่อนไขเหมือนคอลัมน์ "คงเหลือ":
   *
   * - **แถว "หมดอายุแล้ว" ไม่ซื้อ** — สัญญาจบแล้ว ต้อง "ต่ออายุ" แทน
   *   (ปุ่มต่ออายุขึ้นอยู่แล้วตาม `canRenew()`); การซื้อชม. บนสัญญาที่หมด
   *   โดยไม่ต่ออายุ = ชั่วโมงลอยอยู่ในช่วงที่ปิดไปแล้ว
   * - คู่ที่ยกเลิกสัญญาแล้ว (ดู `isMaExhausted()`)
   * - ต้องมี `system.update` (เหมือนปุ่มต่ออายุ)
   *
   * ซื้อแล้ว `maHours` มากขึ้น → คงเหลือ > 0 → ปุ่มหายเองในโหลดถัดไป
   */
  function canBuyHours(row: SystemRow): boolean {
    if (!canUpdate || row.link.cancelledAt) return false;
    /**
     * ใช้เงื่อนไขเดียวกับชิป "หมดอายุแล้ว" / `canRenew()` — เช็คทั้งสถานะที่
     * เซิร์ฟเวอร์เก็บ **และวันที่จริง** · เดิมเช็คแค่ `expiryStatus === "expired"`
     * จึงยังโชว์ปุ่ม "ซื้อชั่วโมง" บนแถวที่ชิปบอกหมดอายุแล้ว (วันที่ผ่านแล้วแต่
     * `expiryStatus` ใน DB ยังเป็น `critical`/เก่าอยู่) — ซื้อชม. บนสัญญาที่จบ
     * แล้ว = ชั่วโมงลอยอยู่ในช่วงที่ปิดไป ต้องบังคับ "ต่ออายุ" แทน
     */
    if (row.link.expiryStatus === "expired") return false;
    const daysLeft = daysLeftIso(row.link.expiresAt ?? "");
    if (daysLeft !== null && daysLeft <= 0) return false;
    return isMaExhausted(row);
  }

  /**
   * เปิดกล่องยืนยันเพื่อ **ลบทั้งคู่** (ทุกช่วงของ แอป×บริษัท — `count` = จำนวน
   * แถวนั้น) — ไม่ใช่ลบแอป (การลบแอปเป็นหน้าที่แท็บแอปใน `/master-data`)
   * `label` โชว์ "แอป — บริษัท" กันลบผิดแถว
   */
  function handleDeleteRecord(row: SystemRow) {
    setDeleteTarget({
      appId: row.app.id,
      recordId: row.link.recordId,
      label: `${row.app.name} — ${row.link.name}`,
      count: row.app.companies.filter((c) => c.id === row.link.id).length,
    });
  }

  async function confirmDelete() {
    if (!deleteTarget) return;
    try {
      await deleteAppRecord(deleteTarget.appId, deleteTarget.recordId);
      notify(t("dataDeleted"));
      setDeleteTarget(null);
      // แถวสุดท้ายของแอปถูกลบ → แอปนั้นจะหายจากตารางเองหลังดึงใหม่
      reloadRows();
    } catch (err) {
      notify(err instanceof ApiError ? err.message : t("genericError"), "error");
    }
  }

  /**
   * เปิดกล่องยืนยันเพื่อ **ยกเลิกรายการนั้น** — ปุ่ม "ยกเลิกรายการ" ในแท็บ
   * "ประวัติการต่ออายุ" ส่ง `recordId` ของแถวนั้นมา (ปุ่มขึ้นเฉพาะแถวล่าสุด
   * อยู่แล้ว ดูใน `SystemDetailDialog`) · `n` = ลำดับ "รายการที่ N" ของแถวนั้น
   * (แถวล่าสุด = จำนวนแถวของคู่) เอาไว้โชว์ในข้อความให้รู้ว่ารายการไหน
   *
   * ต่างจากถังขยะ (`handleDeleteRecord`) ที่ลบทั้งคู่ — อันนี้ลบแถวนั้นแถบเดียว
   */
  function handleUndoRecord(recordId: number) {
    if (!detailRow) return;
    const pairRows = detailRow.app.companies.filter((c) => c.id === detailRow.link.id);
    setUndoTarget({
      appId: detailRow.app.id,
      recordId,
      label: `${detailRow.app.name} — ${detailRow.link.name}`,
      n: pairRows.length,
    });
  }

  async function confirmUndo() {
    if (!undoTarget) return;
    try {
      await deleteAppPeriod(undoTarget.appId, undoTarget.recordId);
      notify(t("undoSuccess"));
      setUndoTarget(null);
      // ดึงหน้าใหม่ — ช่วงก่อนหน้ากลับเป็น latest เอง (คอลัมน์/ชิป/ปุ่มตาม)
      reloadRows();
    } catch (err) {
      notify(err instanceof ApiError ? err.message : t("genericError"), "error");
    }
  }

  /**
   * **ยกเลิกสัญญา** — ทั้งคู่ แอป×บริษัท (`recordId` เป็นแค่ตัวชี้) · แอดมิน
   * (`system.update`) กดแทนลูกค้า · เปิดกล่องยืนยันก่อน (ต่างจากปุ่มใน toast
   * ที่เป็นการย้อนสิ่งที่เพิ่งทำเมื่อกี้ → กดได้เลย)
   */
  function handleCancelContract(row: SystemRow) {
    if (!canUpdate) return;
    setContractTarget({
      appId: row.app.id,
      recordId: row.link.recordId,
      label: `${row.app.name} — ${row.link.name}`,
      mode: "cancel",
    });
  }

  /** **เปิดสัญญาอีกครั้ง** — ย้อนทันที ไม่ยืนยัน (กลับสภาพเดิมเป๊ะ รวม latch เดิม) */
  async function restoreContract(appId: number, recordId: number) {
    try {
      await restoreAppContract(appId, recordId);
      notify(t("restoreContractSuccess"));
      reloadRows();
    } catch (err) {
      notify(err instanceof ApiError ? err.message : t("genericError"), "error");
    }
  }

  function handleRestoreContract(row: SystemRow) {
    if (!canUpdate) return;
    void restoreContract(row.app.id, row.link.recordId);
  }

  async function confirmContract() {
    const target = contractTarget;
    if (!target) return;
    try {
      await cancelAppContract(target.appId, target.recordId);
      setContractTarget(null);
      // ปุ่ม "เปิดสัญญาอีกครั้ง" แนบใน toast 8 วิ (ทางอื่น = ปุ่มถาวรใน
      // ป๊อปอัพรายละเอียด) · แถวแจ้งเตือนที่ส่งไปแล้วปล่อยไว้ — หยุดเฉพาะอันใหม่
      notify(t("cancelContractSuccess"), "success", {
        label: t("restoreContract"),
        onClick: () => {
          void restoreContract(target.appId, target.recordId);
        },
      });
      reloadRows();
    } catch (err) {
      notify(err instanceof ApiError ? err.message : t("genericError"), "error");
    }
  }

  /**
   * แถวปัจจุบันของป๊อปอัพรายละเอียด — derive จาก pageRows ที่โหลดจาก server
   * หลัง mutation เรา reloadRows() จึงได้ข้อมูลใหม่ (ประวัติ/สถานะ/MA) ทันที
   */
  const detailRow = useMemo<SystemRow | null>(() => {
    if (!detailKey) return null;
    return (
      pageRows.find((r) => r.app.id === detailKey.appId && r.link.id === detailKey.companyId) ?? null
    );
  }, [pageRows, detailKey]);

  /**
   * เปิดกล่องติดต่อแอดมิน — มีทางเข้าเดียวคือปุ่มท้ายป๊อปอัพสัญญา
   */
  function openContactAdmin() {
    if (roleName !== "customer") return;
    setDetailKey(null);
    const label = {
      appName: detailRow?.app.name ?? "",
      companyName: detailRow?.link.name ?? "",
    };
    void fetchHelpCenterContact(detailRow?.app.id)
      .then((info) => setContactTarget({ ...label, contacts: info.contacts }))
      .catch(() => setContactTarget({ ...label, contacts: [] }));
  }

  /**
   * ตัวเลือกบริษัทใน filter — ใช้รายชื่อบริษัททั้งหมด (stable ข้ามหน้า)
   * โหมด server-pagination รอบแรกไม่แสดง count ต่อ option
   */
  const companyList = useMemo(
    () => [...companies].map((c) => ({ id: c.id, name: c.name })).sort((a, b) => a.name.localeCompare(b.name)),
    [companies],
  );

  const appList = useMemo(
    () => [...allApps].map((app) => ({ id: app.id, name: app.name })).sort((a, b) => a.name.localeCompare(b.name)),
    [allApps],
  );

  const totalSelected = appIds.length + companyIds.length + expiryFilters.length + (search.trim() ? 1 : 0);
  function toggleApp(id: number) {
    setAppIds((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]));
    setPage(1);
  }
  /** กด tick = กรองทันที (ตารางกรองใน memory อยู่แล้ว) */
  function toggleCompany(id: number) {
    setCompanyIds((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]));
    setPage(1);
  }

  function toggleExpiry(value: ExpiryFilterValue) {
    setExpiryFilters((prev) =>
      prev.includes(value) ? prev.filter((x) => x !== value) : [...prev, value],
    );
    setPage(1);
  }

  function clearSystemFilters() {
    setSearch("");
    setAppIds([]);
    setCompanyIds([]);
    setExpiryFilters([]);
    setPage(1);
  }

  /** ตัวเลือกของทั้ง 2 section — `checked` มาจาก state ที่ apply แล้ว */
  const companyFilterOptions: FilterOption[] = companyList.map((company) => ({
    id: company.id,
    label: company.name,
    checked: companyIds.includes(company.id),
    onToggle: () => toggleCompany(company.id),
    start: <BusinessIcon sx={{ fontSize: 16, flexShrink: 0, color: "warning.main" }} />,
  }));

  const appFilterOptions: FilterOption[] = appList.map((app) => ({
    id: app.id,
    label: app.name,
    checked: appIds.includes(app.id),
    onToggle: () => toggleApp(app.id),
  }));

  const expiryFilterOptions: FilterOption[] = EXPIRY_FILTERS.map((value) => ({
    id: value,
    label: t(EXPIRY_FILTER_LABEL[value]),
    checked: expiryFilters.includes(value),
    onToggle: () => toggleExpiry(value),
    start: (
      <ScheduleIcon sx={{ fontSize: 16, flexShrink: 0, color: EXPIRY_FILTER_COLOR[value] }} />
    ),
  }));

  /**
   * section ที่ส่งเข้า popover — เรียง "แอป", "บริษัท", "สถานะอายุ"
   *
   * `initialOpen`: section แรกเปิดค้างไว้เหมือนบอร์ด · แต่ถ้ามี filter ค้างอยู่
   * แล้วให้เปิด**เฉพาะ** section ที่มีการเลือก (กัน panel ยาวฟรี)
   */
  const filterSections: FilterSectionData[] = [
    {
      key: "app",
      title: t("columnApp"),
      icon: <AppsIcon sx={{ fontSize: 18 }} />,
      count: appIds.length,
      options: appFilterOptions,
      initialOpen: totalSelected > 0 ? appIds.length > 0 : true,
    },
    {
      key: "company",
      title: t("columnCompany"),
      icon: <BusinessIcon sx={{ fontSize: 18 }} />,
      count: companyIds.length,
      options: companyFilterOptions,
      initialOpen: totalSelected > 0 ? companyIds.length > 0 : true,
    },
    {
      key: "expiry",
      title: t("columnExpiryStatus"),
      icon: <ScheduleIcon sx={{ fontSize: 18 }} />,
      count: expiryFilters.length,
      options: expiryFilterOptions,
      initialOpen: totalSelected > 0 ? expiryFilters.length > 0 : false,
    },
  ];

  // render nothing on the server: DashboardLayout reads the auth store, which
  // only the client can fill — matching it later would break hydration
  // (the pattern used by the labels / users / master-data pages).
  if (!mounted) return null;

  if (loading) {
    return (
      <DashboardLayout>
        <Box sx={{ display: "flex", justifyContent: "center", mt: 8 }}>
          <CircularProgress />
        </Box>
      </DashboardLayout>
    );
  }

  /**
   * label ของ chip "สถานะอายุ" — กฎทั้งหมดอยู่ที่ `expiryChipLabel()` ใน
   * `lib/app-expiry.ts` (ใช้ร่วมกับ `AppFormDialog`) ที่นี่มีหน้าที่แปลเป็น
   * ข้อความเท่านั้น สีชิปยังเป็นตัวบอกความรุนแรง
   */
  function expiryChipText(status: ExpiryStatus, expiresAt: string | null) {
    const chip = expiryChipLabel(status, daysLeftIso(expiresAt ?? ""));
    return t(chip.key, { n: chip.n ?? 0 });
  }

  /**
   * คอลัมน์ **"คงเหลือ"** = `MA ของแถวนั้น − ใช้ไป**ของรอบนั้น**`
   *
   * แยก 4 กรณีให้ชัด เพราะข้อความต้องไม่ปนกัน:
   * - ยังดึง "ใช้ไป" ไม่สำเร็จ → spinner ระหว่างโหลด / `—` ตอนผิดพลาด
   *   (**ไม่ใช่** "ยังไม่กรอก" เพราะ MA อาจกรอกไปแล้ว)
   * - ยังไม่กรอก MA → "ยังไม่กรอก" (key เดิม)
   * - อย่างอื่น → ตัวเลขปัด 1 ตำแหน่ง
   *
   * (`MA_DEDUCTION_PAUSED = false` → "ใช้ไป" มาจริง; ถ้าปิดกลับเป็น `true`
   * จะเหลือ MA เต็มก้อน — สองกรณีแรกยังแยกไว้เผื่อปิดหักกลับ)
   * ("ใช้ไป" นับเฉพาะ type `ma` — bug/requirement/NULL ไม่หัก)
   *
   * **รายรอบ ไม่ใช่ระดับคู่** (ข้อสรุปจากผู้ใช้: "ยังไม่ได้ใช้เลยทำไมมีใช้ไป") —
   * อ่านจาก `periodUsedOf(usedByRecord, recordId)` ซึ่งผูกงานเข้ารอบด้วย
   * `pickPeriodId()`: งานที่กรอก*ก่อน*รอบนั้นจะถูกสร้าง = ของรอบก่อนหน้า →
   * แถวที่เพิ่งซื้อชั่วโม์ (ยังไม่ได้ใช้) ใช้ไป 0 · ยังไม่มี entry (ดึงไม่ได้ /
   * ไม่รู้จักแถวนั้น) → `null` → โชว์ `—` **ห้ามเดา 0**
   */
  function remainingCell(row: SystemRow) {
    const caption = (text: string) => (
      <Typography variant="caption" color="text.disabled">
        {text}
      </Typography>
    );

    if (usageStatus === "loading") return <CircularProgress size={16} />;
    if (usageStatus === "error") return caption("—");

    const ma = row.link.maHours;
    if (ma == null) return caption(t("notSetYet"));
    const used = periodUsedOf(usedByRecord, row.link.recordId);
    if (used === null) return caption("—");
    return round1(ma - used);
  }

  function remainingHours(row: SystemRow): number | null {
    if (usageStatus !== "ready" || row.link.maHours == null) return null;
    const used = periodUsedOf(usedByRecord, row.link.recordId);
    if (used === null) return null;
    return round1(row.link.maHours - used);
  }

  /**
   * "ใช้ไป" รายรอบที่ **ฟอร์มต่ออายุ/ฟอร์มซื้อชั่วโม์** ต้องใช้ — `used` ของ
   * **แถวนั้น** (แถวต้นทางของฟอร์ม) ไม่ใช่ยอดรวมคู่ · entry หาย (ดึงไม่ได้ /
   * ไม่รู้จักแถวนั้น) → ส่ง `status: "error"` ให้ฟอร์ม**ไม่ทบชั่วโม์มั่ว** แล้ว
   * บอกเหตุผลใต้ช่อง MA เอง (ฟอร์มต่ออายุ disable ตอน `loading` เหมือนเดิม)
   */
  const formUsage = (recordId: number | undefined) => {
    const used = recordId == null ? null : periodUsedOf(usedByRecord, recordId);
    return {
      used: used ?? undefined,
      status: usageStatus === "ready" && used === null ? ("error" as const) : usageStatus,
    };
  };
  const renewUsage = formUsage(renewingRecord?.link.recordId);
  const buyUsage = formUsage(buyingRecord?.link.recordId);

  return (
    <RequirePermission permission="system.view">
      <DashboardLayout>
        <Box>
          {/* แถว toolbar รูปแบบเดียวกับหน้าบอร์ด: ช่องค้นหาชิดซ้าย (กว้างสุด 480)
              แล้วตัวกรองอยู่ข้างช่องค้นหา — ปุ่มเพิ่มข้อมูลชิดขวา (ml: auto) */}
          <Box
            sx={{
              display: "flex",
              alignItems: "center",
              justifyContent: "space-between",
              gap: 1.5,
              mb: 2,
              flexWrap: "wrap",
            }}
          >
            {/* ช่องค้นหาอยู่ซ้ายสุดและกว้างสุด — เท่ากับ toolbar ของหน้าบอร์ด */}
            <TextField
              size="small"
              placeholder={t("searchPlaceholder")}
              value={search}
              onChange={(e) => {
                setSearch(e.target.value);
                setPage(1);
              }}
              sx={{ flexGrow: 1, maxWidth: 480, minWidth: 200 }}
              inputProps={{
                "aria-label": t("searchPlaceholder"),
                // กัน password manager เทอีเมลลงช่องค้นหา (เหมือนหน้าบอร์ด)
                autoComplete: "off",
                name: "systems-search",
              }}
              InputProps={{
                startAdornment: (
                  <SearchIcon sx={{ fontSize: 18, color: "text.secondary", mr: 1 }} />
                ),
              }}
            />

            {/* ตัวกรองอยู่ข้างช่องค้นหา — รวมคำถาม "จะเห็นแถวไหน" ไว้ด้านซ้าย
                เหมือนหน้าบอร์ด (ฝั่งขวาเหลือแค่ปุ่มเพิ่มข้อมูล); ปุ่ม trigger แบบเดียวกับบอร์ด —
                ปกติโปร่งใส เติมสีเมื่อมี filter ค้าง */}
            <Tooltip title={tf("title")}>
              <Badge
                badgeContent={totalSelected}
                max={99}
                overlap="circular"
                sx={{
                  "& .MuiBadge-badge": {
                    minWidth: 16,
                    height: 16,
                    px: 0.4,
                    fontSize: 10,
                    fontWeight: 700,
                    lineHeight: 1,
                    bgcolor: "primary.contrastText",
                    color: "primary.main",
                    top: 4,
                    right: 4,
                  },
                }}
              >
                <IconButton
                  size="small"
                  onClick={(event) => setFilterAnchor(event.currentTarget)}
                  aria-haspopup="dialog"
                  aria-expanded={Boolean(filterAnchor)}
                  aria-label={tf("title")}
                  sx={{
                    width: 36,
                    height: 36,
                    color: totalSelected > 0 ? "primary.contrastText" : "text.secondary",
                    bgcolor: totalSelected > 0 ? "primary.main" : "transparent",
                    "&:hover": {
                      bgcolor: totalSelected > 0 ? "primary.dark" : "action.hover",
                    },
                  }}
                >
                  <FilterListIcon sx={{ fontSize: 20 }} />
                </IconButton>
              </Badge>
            </Tooltip>

            {/* ปุ่มเพิ่มข้อมูลชิดขวา (ml: auto) */}
            <Box sx={{ display: "flex", alignItems: "center", gap: 1, ml: "auto" }}>
              {/* แอดมินเลือกโปรแกรมเมอร์ที่ลูกค้าจะเห็นในป๊อปอัพสัญญา */}
              {canUpdate && (
                <Button variant="outlined" onClick={() => setManageContactsOpen(true)}>
                  {t("manageContacts")}
                </Button>
              )}
              {can("system.create") && (
                <Button variant="contained" startIcon={<AddIcon />} onClick={openAddApp}>
                  {t("addData")}
                </Button>
              )}
            </Box>
          </Box>

          {/* popover ตัวกรอง — chrome แชร์กับบอร์ดและ /reports (components/filter-panel.tsx) */}
          <FilterPanel
            open={Boolean(filterAnchor)}
            anchorEl={filterAnchor}
            onClose={() => setFilterAnchor(null)}
            sections={filterSections}
            onClearAll={clearSystemFilters}
          />

          <DataTable>
            <DataTableHead>
              <DataTableRow>
                <DataTableCell>{t("columnName")}</DataTableCell>
                <DataTableCell>{t("columnCompany")}</DataTableCell>
                <DataTableCell>{t("columnStartedAt")}</DataTableCell>
                <DataTableCell>{t("columnExpiresAt")}</DataTableCell>
                <DataTableCell align="center">{t("columnMaHours")}</DataTableCell>
                <DataTableCell align="center">{t("columnRemaining")}</DataTableCell>
                <DataTableCell align="center">{t("columnExpiryStatus")}</DataTableCell>
                <DataTableCell align="right">{t("columnActions")}</DataTableCell>
              </DataTableRow>
            </DataTableHead>
            <DataTableBody>
              {/* 1 แถวต่อ 1 คู่ — โชว์เฉพาะ**ช่วงล่าสุด** ของคู่นั้น (ช่วงก่อนหน้า
                  อยู่ในป๊อปอัพประวัติ) โชว์เฉพาะ `pageRows` = หน้าปัจจุบันหลัง
                  กรองแล้ว (ไม่ใช่ทุกแถว) */}
              {pageRows.map((row) => {
                const { app, link } = row;
                const daysLeft = daysLeftIso(link.expiresAt ?? "");
                const remaining = remainingHours(row);
                const contractExpired =
                  link.expiryStatus === "expired" || (daysLeft !== null && daysLeft <= 0);
                const maDepleted = remaining !== null && remaining <= 0;
                const empty = (text: string) => (
                  <Typography variant="caption" color="text.disabled">
                    {text}
                  </Typography>
                );
                // ทั้งแถวคือตัวเปิดป๊อปอัพรายละเอียด (ลูกค้า + แอดมิน) —
                // ไม่ต้องมีปุ่มไอคอนนาฬิกาในคอลัมน์ "การจัดการ" อีก
                return (
                  <DataTableRow
                    key={link.recordId}
                    onClick={() => openDetailRecord(row)}
                    sx={{ cursor: "pointer" }}
                  >
                    <DataTableCell>{app.name}</DataTableCell>
                    {/* คอลัมน์บริษัท = ชื่อเดียว (แถว = 1 คู่ ช่วงล่าสุด) */}
                    <DataTableCell>
                      <Typography variant="body2" sx={{ overflowWrap: "anywhere" }}>
                        {link.name}
                      </Typography>
                    </DataTableCell>
                    <DataTableCell>
                      {link.startedAt ? formatDay(link.startedAt, locale) : empty(t("notSetYet"))}
                    </DataTableCell>
                    <DataTableCell>
                      {link.expiresAt ? formatDay(link.expiresAt, locale) : empty(t("expiryNone"))}
                    </DataTableCell>
                    {/* ชั่วโมง MA ของช่วงนี้ — ตัวเลขล้วน หัวตารางมีหน่วย "ชม." อยู่แล้ว */}
                    <DataTableCell align="center">
                      {link.maHours != null ? link.maHours : empty(t("notSetYet"))}
                    </DataTableCell>
                    {/* คงเหลือ = MA ของแถวนั้น − ใช้ไป — กฎทั้งหมดอยู่ที่ `remainingCell()` */}
                    <DataTableCell align="center">{remainingCell(row)}</DataTableCell>
                    {/* สถานะอายุของ **แถวนั้น** (เก็บไว้รายช่วงเวลา) */}
                    <DataTableCell align="center">
                      <Chip
                        label={
                          link.cancelledAt
                            ? t("contractCancelled")
                            : contractExpired
                              ? expiryChipText(link.expiryStatus, link.expiresAt)
                              : maDepleted
                                ? t("maDepleted")
                                : expiryChipText(link.expiryStatus, link.expiresAt)
                        }
                        color={
                          link.cancelledAt
                            ? "default"
                            : contractExpired
                              ? "error"
                              : maDepleted
                                ? "warning"
                                : expiryColorForDays(link.expiryStatus, daysLeft)
                        }
                        size="small"
                        variant="outlined"
                      />
                    </DataTableCell>
                    <DataTableCell align="right">
                      {/* กันปุ่มในเซลล์นี้ไม่ให้ฟองขึ้นไปเปิด detail จาก row onClick */}
                      <Box
                        component="span"
                        onClick={(e) => e.stopPropagation()}
                        sx={{ display: "inline-flex", alignItems: "center", justifyContent: "flex-end" }}
                      >
                        {/* ปุ่มซื้อชั่วโมง — **เฉพาะแถวคงเหลือ ≤ 0** + `system.update`
                            (ดู `canBuyHours()`) · ซื้อแล้วคงเหลือ > 0 ปุ่มหายเอง */}
                        {canBuyHours(row) && (
                          <Button
                            size="small"
                            variant="outlined"
                            color="primary"
                            onClick={() => openBuyRecord(row)}
                            sx={{ mr: 1, textTransform: "none", whiteSpace: "nowrap" }}
                          >
                            {t("buyHours")}
                          </Button>
                        )}
                        {/* ปุ่มต่ออายุ — **เฉพาะช่วงที่หมดอายุแล้ว** และต้องมี
                            `system.update` (ดู `canRenew()`) */}
                        {canRenew(row) && (
                          <Button
                            size="small"
                            variant="outlined"
                            color="error"
                            onClick={() => openRenewRecord(row)}
                            sx={{ mr: 1, textTransform: "none", whiteSpace: "nowrap" }}
                          >
                            {t("renew")}
                          </Button>
                        )}
                        {/* ยกเลิก/เปิดสัญญา **ไม่มีปุ่มในตาราง** — ย้ายเข้า
                            ป๊อปอัพรายละเอียดแล้ว (ปุ่มยกเลิกโชว์เฉพาะตอน MA หมด)
                            ดู `canCancel` ที่ส่งให้ `SystemDetailDialog` */}
                        {/* ปุ่มแก้/ลบ = **ของช่วงล่าสุด** (แถวที่โชว์อยู่) — ไม่ส่ง `onToggle` → ไม่มีสวิตช์ (เปิด/ปิดแอปที่แท็บแอปใน /master-data) */}
                        <AppActions
                          app={app}
                          canUpdate={canUpdate}
                          canDelete={canDelete}
                          onEdit={() => openEditRecord(row)}
                          onDelete={() => handleDeleteRecord(row)}
                        />
                      </Box>
                    </DataTableCell>
                  </DataTableRow>
                );
              })}
              {/* ว่าง 2 กรณี — ไม่มีข้อมูลเลย vs กรอง/ค้นจนไม่เหลือ (คนละข้อความ);
                  กรณีแรกมี 3 คำตาม `emptyLabel` ด้านบน */}
              {pageRows.length === 0 && (
                <DataTableRow>
                  <DataTableCell colSpan={8}>
                    <Typography variant="caption" color="text.disabled">
                      {emptyLabel}
                    </Typography>
                  </DataTableCell>
                </DataTableRow>
              )}
            </DataTableBody>
          </DataTable>

          {/* ดึง "ใช้ไป" ไม่สำเร็จ → บอกใต้ตาราง (ไม่ใช่ Alert ไม่บังตาราง) */}
          {usageStatus === "error" && (
            <Box sx={{ display: "flex", alignItems: "center", gap: 1, mt: 1.5 }}>
              <Typography variant="caption" color="text.disabled">
                {t("usageError")}
              </Typography>
              <Button
                size="small"
                onClick={retryUsage}
                sx={{ textTransform: "none", fontSize: "0.75rem", minHeight: 24, py: 0 }}
              >
                {t("retry")}
              </Button>
            </Box>
          )}

          {/* ข้อมูลไม่เกิน 1 หน้า (≤ 10 แถวหลังกรอง) → component คืน `null` เอง
              จึงไม่มีแถบ pagination ให้เห็น — แบบเดียวกับหน้า /labels */}
          <Pagination
            page={page}
            totalPages={totalPages}
            total={total}
            limit={PAGE_SIZE}
            onPageChange={setPage}
          />
        </Box>

        <AppFormDialog
          open={appDialogOpen}
          record={editingRecord}
          companies={companies}
          existingApps={allApps}
          onClose={() => setAppDialogOpen(false)}
          onSaved={reloadRows}
        />

        {/* ป๊อปอัพรายละเอียด — การ์ดใบเดียวครอบทั้ง 2 แท็บ (หัว + เนื้อหา + ปุ่มต่ออายุ)
            ข้อมูล derive จาก `apps` จึงอัปเดตเองหลังต่ออายุ/แก้ไข
            **mount อยู่หน้า AppFormDialog แต่หลัง RenewFormDialog** — ดูที่ข้อความ
            ใต้ `RenewFormDialog` เรื่อง z-index */}
        <SystemDetailDialog
          open={Boolean(detailRow)}
          record={detailRow}
          usageCounts={Array.from(usedByRecord.values())}
          canRenew={detailRow ? canRenew(detailRow) : false}
          onRenew={() => {
            // **ไม่ปิด** ป๊อปอัพรายละเอียด — เปิดฟอร์มต่ออายุทับไว้ พอบันทึกเสร็จ
            // `loadApps()` จะดึงช่วงใหม่เข้ามาแล้วป๊อปอัพนี้แสดงประวัติทันที
            if (detailRow) {
              setRenewingRecord({ app: detailRow.app, link: detailRow.link });
            }
          }}
          canBuyHours={detailRow ? canBuyHours(detailRow) : false}
          onBuyHours={() => {
            // เหมือนฟอร์มต่ออายุ — **ไม่ปิด** ป๊อปอัพ detail (ฟอร์ม mount ทีหลัง
            // จึงอยู่บนสุด) พอบันทึกเสร็จ `loadApps()` ทำให้คงเหลือ > 0 → ปุ่มหายเอง
            if (detailRow) {
              openBuyRecord(detailRow);
            }
          }}
          canUndo={canUpdate || canDelete}
          onUndo={handleUndoRecord}
          canCancel={Boolean(
            detailRow && canUpdate && (detailRow.link.cancelledAt || canRenew(detailRow)),
          )}
          onCancel={() => {
            if (detailRow) handleCancelContract(detailRow);
          }}
          onRestore={() => {
            if (detailRow) handleRestoreContract(detailRow);
          }}
          onContactAdmin={roleName === "customer" ? openContactAdmin : undefined}
          onClose={() => setDetailKey(null)}
        />

        {/* กล่องติดต่อแอดมิน — เปิดจากปุ่มท้ายป๊อปอัพสัญญาเท่านั้น
            (ป๊อปอัพสัญญาถูกปิดก่อน จึงไม่มีป๊อปอัพซ้อน) */}
        <ContactCustomerDialog
          open={Boolean(contactTarget)}
          target={contactTarget}
          onClose={() => setContactTarget(null)}
        />

        {/* จัดการผู้ติดต่อ — กดแก้ไขรายบริษัท → กดเสร็จ = เซฟทันที (ไม่มีปุ่มบันทึกแยก) */}
        <ManageContactsDialog
          open={manageContactsOpen}
          onClose={() => setManageContactsOpen(false)}
        />

        {/* ฟอร์มต่ออายุ — คู่แอป×บริษัทล็อกจากแถวที่กด บันทึกแล้ว append ช่วงใหม่
            **mount ท้ายสุด = อยู่บนสุด** — MUI Dialog ทุกตัวมี zIndex เท่ากัน
            (1300) ตัวที่ mount ทีหลังจะถูกวาดทับ ถ้าสลับลำดับ ฟอร์มต่ออายุจะถูก
            ป๊อปอัพรายละเอียดทับจนกดไม่ได้ · `used`/`usageStatus` = "ใช้ไป"
            **รายรอบของแถวนั้น** (`periodUsedOf`) ให้ฟอร์มโชว์/ทบชั่วโมงที่เหลือ
            ตรงกับคอลัมน์ "คงเหลือ" (และรอโหลดเสร็จก่อนเปิดปุ่มบันทึก) */}
        <RenewFormDialog
          open={Boolean(renewingRecord)}
          record={renewingRecord}
          used={renewUsage.used}
          usageStatus={renewUsage.status}
          onClose={() => setRenewingRecord(null)}
          onSaved={reloadRows}
        />

        {/* ฟอร์มซื้อชั่วโมง — **mount ท้ายสุด = อยู่บนสุด** (เหตุผล z-index เดียวกับ
            ฟอร์มต่ออายุด้านบน) · บันทึกแล้ว `loadApps()` ดึงช่วงใหม่ → แถวนั้นเห็น
            MA ใหม่ทันที และปุ่ม "ซื้อชั่วโมง" หายเองเพราะคงเหลือ > 0 · `used`/
            `usageStatus` = "ใช้ไป" **รายรอบของแถวนั้น** ให้กล่องสรุป/preview ในฟอร์ม
            ตรงกับที่เห็นข้างนอก */}
        <BuyHoursDialog
          open={Boolean(buyingRecord)}
          record={buyingRecord}
          used={buyUsage.used}
          usageStatus={buyUsage.status}
          onClose={() => setBuyingRecord(null)}
          onSaved={reloadRows}
        />

        {/* ยืนยันการ **ลบทั้งคู่** (ทุกช่วงของ แอป×บริษัท) — ข้อความคนละ key กับ
            master-data เพราะต้องบอกจำนวนแถวด้วย · ไม่ต้องเช็ก "งานค้าง" แล้ว
            เพราะไม่ได้ลบแอป */}
        <ConfirmDialog
          open={!!deleteTarget}
          title={t("deleteConfirmTitle")}
          message={t("deleteRecordConfirmMessage", {
            type: t("data"),
            name: deleteTarget?.label ?? "",
            n: deleteTarget?.count ?? 0,
          })}
          confirmLabel={t("delete")}
          cancelLabel={t("cancel")}
          onConfirm={confirmDelete}
          onClose={() => setDeleteTarget(null)}
        />

        {/* ยืนยันการ **ยกเลิกรายการ** — ลบช่วงเดียว (แถวล่าสุดของคู่) ไม่ใช่ทั้งคู่ ·
            ปุ่ม "ยกเลิกรายการ" ในแท็บ "ประวัติการต่ออายุ" เปิดกล่องนี้ — ต่างจากปุ่ม
            ใน toast หลังบันทึกต่ออายุ/ซื้อชั่วโมงที่กดได้ทันทีไม่ยืนยัน (อันนั้นเป็น
            การแก้สิ่งที่เพิ่งทำเมื่อกี้) ส่วนถังขยะที่ตารางหลักยังลบทั้งคู่เหมือนเดิม */}
        <ConfirmDialog
          open={!!undoTarget}
          title={t("undoConfirmTitle")}
          message={t("undoConfirmMessage", {
            name: undoTarget?.label ?? "",
            n: undoTarget?.n ?? 0,
          })}
          confirmLabel={t("undo")}
          cancelLabel={t("cancel")}
          onConfirm={confirmUndo}
          onClose={() => setUndoTarget(null)}
        />

        {/* ยืนยัน **ยกเลิกสัญญา** — ไม่ลบข้อมูล/ประวัติ แค่หยุดแจ้งเตือนของคู่
            กดเปิดกลับได้จาก toast หลังยกเลิกหรือปุ่มถาวรในตาราง/ป๊อปอัพ */}
        <ConfirmDialog
          open={contractTarget?.mode === "cancel"}
          title={t("cancelContractConfirmTitle")}
          message={t("cancelContractConfirmMessage", { name: contractTarget?.label ?? "" })}
          confirmLabel={t("cancelContract")}
          cancelLabel={t("cancel")}
          onConfirm={confirmContract}
          onClose={() => setContractTarget(null)}
        />

      </DashboardLayout>
    </RequirePermission>
  );
}
