"use client";

import { useEffect, useRef, useState } from "react";
import { Box, Button, Chip, IconButton, MenuItem, Select, Switch, Tab, Tabs, TextField, Tooltip, Typography, useTheme } from "@mui/material";
import type { SxProps, Theme } from "@mui/material/styles";
import AddIcon from "@mui/icons-material/Add";
import BoltIcon from "@mui/icons-material/Bolt";
import CheckIcon from "@mui/icons-material/Check";
import DeleteIcon from "@mui/icons-material/Delete";
import EditIcon from "@mui/icons-material/Edit";
import LockIcon from "@mui/icons-material/Lock";
import { useTranslations } from "next-intl";
import type { RuleDto } from "@kanban/shared";
import { RULE_ACTIONS, RULE_TRIGGER_CATEGORIES, buildRuleSentence, getActionByKey } from "@kanban/shared";
import { Pagination } from "@/components/pagination";
import ConfirmDialog from "@/components/confirm-dialog";
import DataTable, { DataTableBody, DataTableCell, DataTableHead, DataTableRow } from "@/components/data-table";
import { getParamLabel } from "./param-labels";

type StatusFilter = "all" | "active" | "inactive";
type RuleQuery = { page: number; isActive?: boolean; search: string; category: string; actionKey: string };

interface Props {
  rules: RuleDto[];
  total: number;
  totalPages: number;
  page: number;
  counts: { all: number; active: number; inactive: number };
  onQueryChange: (query: RuleQuery) => void;
  onPageChange: (page: number) => void;
  onToggle: (rule: RuleDto, isActive: boolean) => void;
  onDelete: (id: number) => void;
  onEdit: (rule: RuleDto) => void;
  /** เปิดป๊อปอัพสร้างกฎ (RuleWizardDialog ที่ RulesPanel ถืออยู่) */
  onCreate?: () => void;
  canUpdate?: boolean;
}

/**
 * Pill Select — same look as the "รายการปัญหา" view pill in Reports: white
 * rounded box with a divider, bold label, and a rounded shadowed menu with a
 * checkmark on the selected row. Kept local so changing it here cannot alter
 * any other page's pill.
 */
const PILL_SELECT_SX = {
  minWidth: 150,
  fontSize: 14,
  bgcolor: "common.white",
  borderRadius: "10px",
  transition: "background-color 150ms ease",
  "&:hover": { bgcolor: "grey.50" },
  "& .MuiOutlinedInput-notchedOutline": { border: "1px solid", borderColor: "divider" },
  "&:hover .MuiOutlinedInput-notchedOutline": { borderColor: "grey.400" },
  "&.Mui-focused .MuiOutlinedInput-notchedOutline": { borderColor: "primary.main" },
  "& .MuiSelect-select": { py: 1, pr: "30px !important" },
} as const;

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

const PILL_VALUE_SX = { ...PILL_ROW_TEXT_SX, fontSize: 14, fontWeight: 600 } as const;

export default function RuleListPaginated({ rules, total, totalPages, page, counts, onQueryChange, onPageChange, onToggle, onDelete, onEdit, onCreate, canUpdate = true }: Props) {
  const t = useTranslations("Automation");
  const tWizard = useTranslations("Automation.wizard");
  const theme = useTheme();
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<StatusFilter>("all");
  const [categoryFilter, setCategoryFilter] = useState("all");
  const [actionFilter, setActionFilter] = useState("all");
  const [deleteTarget, setDeleteTarget] = useState<RuleDto | null>(null);
  const firstQuery = useRef(true);

  useEffect(() => {
    if (firstQuery.current) {
      firstQuery.current = false;
      return;
    }
    const timer = window.setTimeout(() => onQueryChange({ page: 1, isActive: statusFilter === "all" ? undefined : statusFilter === "active", search, category: categoryFilter, actionKey: actionFilter }), 250);
    return () => window.clearTimeout(timer);
  }, [search, statusFilter, categoryFilter, actionFilter, onQueryChange]);

  const pillMenuProps: { slotProps: { paper: { sx: SxProps<Theme> } } } = {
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

  /**
   * เฉพาะ dropdown "ทุกการกระทำ" — มี ~25 รายการ ยาวเกินจอ จึงจำกัดให้เห็น
   * ราว 8 แถวแล้วให้แถวล่างสุดค่อย ๆ เฟดจาง (mask) แทนแถบเลื่อน; เลื่อน
   * เมาส์/สัมผัสยังถึงรายการที่เหลือได้ครบ (overflowY: auto)
   *
   * ความสูง: MenuItem 1 แถว ≈ 13px font + py 0.75 (6+6) = ~34px, บวก padding
   * ของ paper (p: 0.75 = 6px ด้านบน/ล่าง) → 8 แถว ≈ 8 × 34 + 12 = 284px
   * (ใช้ min() กันจอเตี้ยเหมือน pattern เดิมใน rule-list.tsx)
   */
  const actionMenuProps: typeof pillMenuProps = {
    slotProps: {
      paper: {
        sx: {
          ...(pillMenuProps.slotProps.paper.sx as object),
          maxHeight: "min(284px, 60vh)",
          overflowY: "auto",
          scrollbarWidth: "none",
          "&::-webkit-scrollbar": { display: "none" },
          // เฟดด้านล่าง: ด้านบนทึบ → 16px ล่างสุดโปร่งใส
          maskImage: "linear-gradient(to bottom, #000 calc(100% - 16px), transparent 100%)",
          WebkitMaskImage: "linear-gradient(to bottom, #000 calc(100% - 16px), transparent 100%)",
        },
      },
    },
  };

  function sentence(rule: RuleDto) {
    return buildRuleSentence(rule.triggerKey, rule.templateKey, rule.conditions, (field, value) => {
      const condition = rule.conditions.find((item) => item.field === field && String(item.value) === String(value));
      return condition?.displayValue ?? String(value ?? "");
    });
  }

  function params(rule: RuleDto) {
    const action = getActionByKey(rule.actionKey);
    if (!action?.configSchema) return [];
    return Object.keys(action.configSchema).map((key) => ({ label: getParamLabel(tWizard, key), value: rule.actionConfigDisplay?.[key] ?? String(rule.actionConfig?.[key] ?? "") })).filter((item) => item.value.trim());
  }

  function chip(rule: RuleDto) {
    const base = getActionByKey(rule.actionKey)?.label.th ?? rule.actionKey;
    const values = params(rule);
    return values.length === 0 ? base : `${base} → ${values.length === 1 ? values[0].value : values.map((item) => `${item.label}: ${item.value}`).join(", ")}`;
  }

  function pillSelect(
    value: string,
    onChange: (v: string) => void,
    allLabel: string,
    options: Array<{ key: string; label: string }>,
    ariaLabel: string,
    menuProps: { slotProps: { paper: { sx: SxProps<Theme> } } } = pillMenuProps,
  ) {
    return (
      <Select
        size="small"
        value={value}
        onChange={(event) => onChange(event.target.value)}
        renderValue={(v) => <Typography sx={PILL_VALUE_SX}>{v === "all" ? allLabel : options.find((o) => o.key === v)?.label ?? v}</Typography>}
        MenuProps={menuProps}
        sx={PILL_SELECT_SX}
        inputProps={{ "aria-label": ariaLabel }}
      >
        <MenuItem value="all" sx={PILL_ITEM_SX}>
          <Box sx={{ display: "flex", alignItems: "center", gap: 1, minWidth: 0, flex: 1 }}>
            <Typography sx={PILL_ROW_TEXT_SX}>{allLabel}</Typography>
            {value === "all" && <CheckIcon sx={{ fontSize: 16, ml: "auto", flexShrink: 0, color: "primary.main" }} />}
          </Box>
        </MenuItem>
        {options.map((item) => (
          <MenuItem key={item.key} value={item.key} sx={PILL_ITEM_SX}>
            <Box sx={{ display: "flex", alignItems: "center", gap: 1, minWidth: 0, flex: 1 }}>
              <Typography sx={PILL_ROW_TEXT_SX}>{item.label}</Typography>
              {value === item.key && <CheckIcon sx={{ fontSize: 16, ml: "auto", flexShrink: 0, color: "primary.main" }} />}
            </Box>
          </MenuItem>
        ))}
      </Select>
    );
  }

  /**
   * แถบควบคุม = sticky อันเดียวในกล่อง scroll ของแท็บ master-data:
   * ปุ่ม "สร้างกฎ" อยู่ร่วมกับแท็บ/ค้นหา/ตัวกรองที่นี่ (เดิม RulesPanel แยก
   * sticky `top: 0` อีกชั้น → แถบนี้เลื่อนไปทับปุ่มจนดูเหมือนปุ่มหาย)
   * มีเพียงรายการด้านล่างเท่านั้นที่เลื่อนผ่านใต้แถบนี้
   */
  return <Box>
    <Box sx={{ display: "flex", alignItems: "center", gap: 2, pb: 2, flexWrap: "wrap", position: "sticky", top: 0, zIndex: 2, bgcolor: "background.default" }}>
      <Tabs value={statusFilter} onChange={(_, value) => setStatusFilter(value)} sx={{ minWidth: 300 }}>
        <Tab value="all" label={`${t("tabAll")} (${counts.all})`} />
        <Tab value="active" label={`${t("tabActive")} (${counts.active})`} />
        <Tab value="inactive" label={`${t("tabInactive")} (${counts.inactive})`} />
      </Tabs>
      <TextField size="small" placeholder={t("searchPlaceholder")} value={search} onChange={(event) => setSearch(event.target.value)} sx={{ flex: 1, minWidth: 180 }} inputProps={{ autoComplete: "off", name: "rules-search" }} />
      {pillSelect(categoryFilter, setCategoryFilter, t("allCategories"), RULE_TRIGGER_CATEGORIES.map((item) => ({ key: item.key, label: item.label.th })), t("filterCategory"))}
      {pillSelect(actionFilter, setActionFilter, t("allActions"), RULE_ACTIONS.map((item) => ({ key: item.key, label: item.label.th })), t("filterAction"), actionMenuProps)}
      {canUpdate && onCreate && (
        <Button variant="contained" startIcon={<AddIcon />} onClick={onCreate} sx={{ ml: "auto", flexShrink: 0 }}>
          {t("create")}
        </Button>
      )}
    </Box>
    {rules.length === 0 ? (
      <Box sx={{ py: 8, textAlign: "center" }}>
        <Typography variant="h6" fontWeight={700} sx={{ color: theme.palette.navy.main }}>{t("emptyTitle")}</Typography>
        <Typography variant="body2" color="text.secondary">{t("emptyDescription")}</Typography>
      </Box>
    ) : (
      <DataTable>
        <DataTableHead>
          <DataTableRow>
            <DataTableCell>{t("columnRule")}</DataTableCell>
            <DataTableCell>{t("columnAction")}</DataTableCell>
            {canUpdate && <DataTableCell align="center">{t("columnEnabled")}</DataTableCell>}
            {canUpdate && <DataTableCell align="right">{t("columnActions")}</DataTableCell>}
          </DataTableRow>
        </DataTableHead>
        <DataTableBody>
          {rules.map((rule) => {
            const values = params(rule);
            const text = sentence(rule);
            return (
              <DataTableRow key={rule.id}>
                <DataTableCell>
                  <Box sx={{ display: "flex", alignItems: "center", gap: 1.5, minWidth: 0 }}>
                    {rule.actionKey === "issue.lock"
                      ? <LockIcon fontSize="small" sx={{ color: theme.palette.primary.main, flexShrink: 0 }} />
                      : <BoltIcon fontSize="small" sx={{ color: theme.palette.primary.main, flexShrink: 0 }} />}
                    <Box sx={{ minWidth: 0 }}>
                      <Typography variant="body2" fontWeight={600} noWrap sx={{ color: theme.palette.navy.main }}>{rule.name}</Typography>
                      <Typography variant="caption" color="text.secondary" noWrap sx={{ display: "block", mt: 0.25 }}>{text.th || text.en}</Typography>
                    </Box>
                  </Box>
                </DataTableCell>
                <DataTableCell>
                  <Tooltip title={values.length ? chip(rule) : ""}>
                    <Chip label={chip(rule)} size="small" variant="outlined" sx={{ height: 22, fontSize: 11, maxWidth: 320 }} />
                  </Tooltip>
                </DataTableCell>
                {canUpdate && (
                  <DataTableCell align="center">
                    <Tooltip title={rule.isActive ? t("enabled") : t("disabled")}>
                      <Switch checked={rule.isActive} onChange={(event) => onToggle(rule, event.target.checked)} size="small" />
                    </Tooltip>
                  </DataTableCell>
                )}
                {canUpdate && (
                  <DataTableCell align="right">
                    <Tooltip title={t("edit")}>
                      <IconButton size="small" onClick={() => onEdit(rule)} sx={{ color: theme.palette.primary.main }}><EditIcon fontSize="small" /></IconButton>
                    </Tooltip>
                    <Tooltip title={t("deleteTitle")}>
                      <IconButton size="small" onClick={() => setDeleteTarget(rule)} sx={{ color: theme.palette.error.main }}><DeleteIcon fontSize="small" /></IconButton>
                    </Tooltip>
                  </DataTableCell>
                )}
              </DataTableRow>
            );
          })}
        </DataTableBody>
      </DataTable>
    )}
    {rules.length > 0 && <Pagination page={page} totalPages={totalPages} total={total} limit={10} onPageChange={onPageChange} />}
    <ConfirmDialog open={deleteTarget != null} title={t("deleteTitle")} message={deleteTarget ? t("deleteMessage", { name: deleteTarget.name }) : ""} confirmLabel={t("deleteConfirm")} cancelLabel={t("cancel")} onConfirm={() => { if (deleteTarget) onDelete(deleteTarget.id); setDeleteTarget(null); }} onClose={() => setDeleteTarget(null)} />
  </Box>;
}
