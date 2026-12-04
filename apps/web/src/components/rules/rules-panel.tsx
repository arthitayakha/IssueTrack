"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { Alert, Box, Button, CircularProgress, Typography } from "@mui/material";
import AddIcon from "@mui/icons-material/Add";
import { useTranslations } from "next-intl";
import { useAuthStore } from "@/lib/auth-store";
import { useNotification } from "@/components/notification";
import { fetchRulePage, deleteRule, toggleRule, type ListRulesOptions, type PaginatedRules } from "@/lib/rules-api";
import { isApiError, errorMessage } from "@/lib/api";
import type { RuleDto } from "@kanban/shared";
import RuleList from "@/components/rules/rule-list-paginated";
import RuleWizardDialog from "@/components/rules/rule-wizard-dialog";

interface RulesPanelProps {
  /**
   * `false` = view-only seat: rows render read-only (no switch / edit / delete)
   * and the "สร้างกฎ" button stays hidden — the host tab passes
   * `can("automation.update")`; the list itself only needs `automation.view`,
   * which is what gates the host page/tab.
   */
  canUpdate: boolean;
}

/**
 * The rules list **body** (fetch + loading/error + `RuleList`) + ปุ่มหัวแท็บ
 * ("สร้างกฎ") + ป๊อปอัพสร้าง/แก้ไขกฎ (`RuleWizardDialog`) — หน้า `/automation`
 * (list), `/automation/new`, `/automation/[id]` และ `/automation/runs` (ประวัติ)
 * ถูกถอดออกเป็น 307 redirect ไปแท็บนี้ทั้งหมด เหลือ host เดียวคือแท็บ
 * "ระบบอัตโนมัติ" ใน `/master-data` ซึ่งตอนนี้ส่งมาแค่ `canUpdate` — ปุ่มเปิด
 * ป๊อปอัพจึงอยู่ใน component นี้เพราะ state ของป๊อปอัพกับการรีเฟรชรายการ
 * ต้องอยู่ที่เดียวกัน แถบแท็บ/ตัวกรองกับข้อความว่างอยู่ใน `RuleList` เสมอ
 * (แม้ไม่มีกฎในสถานะที่เลือก) เพื่อให้เปลี่ยนสถานะได้โดยไม่หายแถบควบคุม
 */
export default function RulesPanel({ canUpdate }: RulesPanelProps) {
  const t = useTranslations("Automation");
  const token = useAuthStore((s) => s.token);
  const { notify } = useNotification();

  const [rules, setRules] = useState<RuleDto[]>([]);
  const [pageData, setPageData] = useState<PaginatedRules>({ data: [], total: 0, page: 1, limit: 10, totalPages: 1, counts: { all: 0, active: 0, inactive: 0 } });
  const [listQuery, setListQuery] = useState<ListRulesOptions>({
    page: 1,
    limit: 10,
    search: "",
    category: "all",
    actionKey: "all",
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const hasLoadedRef = useRef(false);
  /**
   * ป๊อปอัพสร้าง/แก้ไขกฎ — `null` = ปิด, `{}` = สร้างใหม่, `{ rule }` = แก้ไขกฎนั้น
   * ตั้งเป็น null ตอนปิดเพื่อให้ `RuleWizardDialog` unmount → เปิดครั้งหน้าได้
   * state ใหม่ (โหลด reference + duplicate list ใหม่) ไม่ใช่ค่าค้างจากครั้งก่อน
   */
  const [wizard, setWizard] = useState<null | { rule?: RuleDto }>(null);
  useEffect(() => {
    let cancelled = false;
    async function load() {
      if (!hasLoadedRef.current) setLoading(true);
      setError(null);
      try {
        const data = await fetchRulePage(listQuery);
        if (!cancelled) {
          setPageData(data);
          setRules(data.data);
          hasLoadedRef.current = true;
        }
      } catch (err) {
        if (cancelled) return;
        setError(errorMessage(err, t("loadError")));
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }
    load();
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [token, reloadKey, listQuery]);

  const handleQueryChange = useCallback((next: { page: number; isActive?: boolean; search: string; category: string; actionKey: string }) => {
    setListQuery((previous) => {
      const updated = {
        page: next.page,
        limit: 10,
        isActive: next.isActive,
        search: next.search,
        category: next.category,
        actionKey: next.actionKey,
      };
      const unchanged =
        previous.page === updated.page &&
        previous.limit === updated.limit &&
        previous.isActive === updated.isActive &&
        previous.search === updated.search &&
        previous.category === updated.category &&
        previous.actionKey === updated.actionKey;
      return unchanged ? previous : updated;
    });
  }, []);

  const handlePageChange = useCallback((page: number) => {
    setListQuery((previous) => ({ ...previous, page }));
  }, []);

  /**
   * A 404 means the rule is already gone from the DB (deleted from another
   * tab / session). Drop the stale row by refetching instead of leaving a
   * ghost that keeps failing every action.
   */
  function handleRuleGone(err: unknown): boolean {
    if (!isApiError(err, 404)) return false;
    notify(t("ruleGone"), "warning");
    setReloadKey((k) => k + 1);
    return true;
  }

  async function handleToggle(rule: RuleDto, isActive: boolean) {
    try {
      const updated = await toggleRule(rule.id, isActive);
      setRules((prev) => prev.map((r) => (r.id === updated.id ? updated : r)));
      setReloadKey((key) => key + 1);
    } catch (err) {
      if (handleRuleGone(err)) return;
      notify(errorMessage(err, t("genericError")), "error");
    }
  }

  async function handleDelete(id: number) {
    try {
      await deleteRule(id);
      setReloadKey((key) => key + 1);
      notify(t("deleted"), "success");
    } catch (err) {
      if (handleRuleGone(err)) return;
      notify(errorMessage(err, t("genericError")), "error");
    }
  }

  /**
   * แถวปุ่มหัวแท็บ — ย้ายมาจาก `/master-data` (เดิมเป็น chrome ของ host) เพราะ
   * ปุ่ม "สร้างกฎ" เปิดป๊อปอัพที่ component นี้ถือ state อยู่
   * — ปุ่ม "ดูประวัติการทำงาน" ถูกเอาออกตามคำสั่งผู้ใช้ (key i18n
   * `Automation.history` เก็บไว้ตามกติกา keep-unused-keys)
   */
  const header = (
    <Box
      sx={{
        display: "flex",
        justifyContent: "flex-end",
        alignItems: "center",
        mb: 3,
        // sticky ที่ขอบบนของ scroll box ใน master-data/page.tsx —
        // เลื่อนรายการแล้วปุ่มยังอยู่ในจอ (พื้นขาวกันเนื้อหาลอดผ่าน)
        position: "sticky",
        top: 0,
        zIndex: 2,
        bgcolor: "common.white",
      }}
    >
      <Box sx={{ display: "flex", alignItems: "center", gap: 1 }}>
        {canUpdate && (
          <Button variant="contained" startIcon={<AddIcon />} onClick={() => setWizard({})}>
            {t("create")}
          </Button>
        )}
      </Box>
    </Box>
  );

  /**
   * ป๊อปอัพถูก mount เฉพาะตอนเปิด (`wizard !== null`) — สถานะโหลด/ผิด/ว่าง
   * ข้างล่างเป็นแค่ "body" ใต้ header เดียวกัน เพื่อให้ปุ่ม "สร้างกฎ"
   * ใช้ได้ทุกสถานะ รวมตอนที่ยังไม่มีกฎเลย
   */
  return (
    <Box>
      {header}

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
      ) : (
        <RuleList
          rules={rules}
          total={pageData.total}
          totalPages={pageData.totalPages}
          page={pageData.page}
          counts={pageData.counts}
          onQueryChange={handleQueryChange}
          onPageChange={handlePageChange}
          onToggle={handleToggle}
          onDelete={handleDelete}
          onEdit={(rule) => setWizard({ rule })}
          canUpdate={canUpdate}
        />
      )}

      {wizard && (
        <RuleWizardDialog
          rule={wizard.rule}
          onClose={() => setWizard(null)}
          onSaved={() => setReloadKey((k) => k + 1)}
        />
      )}
    </Box>
  );
}
