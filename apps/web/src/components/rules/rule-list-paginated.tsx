"use client";

import { useEffect, useRef, useState } from "react";
import { Box, Chip, IconButton, List, ListItem, ListItemIcon, MenuItem, Select, Switch, Tab, Tabs, TextField, Tooltip, Typography, useTheme } from "@mui/material";
import BoltIcon from "@mui/icons-material/Bolt";
import DeleteIcon from "@mui/icons-material/Delete";
import EditIcon from "@mui/icons-material/Edit";
import LockIcon from "@mui/icons-material/Lock";
import LockOpenIcon from "@mui/icons-material/LockOpen";
import { useTranslations } from "next-intl";
import type { RuleDto } from "@kanban/shared";
import { RULE_ACTIONS, RULE_TRIGGER_CATEGORIES, buildRuleSentence, getActionByKey } from "@kanban/shared";
import { Pagination } from "@/components/pagination";
import ConfirmDialog from "@/components/confirm-dialog";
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
  canUpdate?: boolean;
}

export default function RuleListPaginated({ rules, total, totalPages, page, counts, onQueryChange, onPageChange, onToggle, onDelete, onEdit, canUpdate = true }: Props) {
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

  return <Box>
    <Box sx={{ display: "flex", alignItems: "center", gap: 2, pb: 2, flexWrap: "wrap", position: "sticky", top: 0, zIndex: 2, bgcolor: "background.default" }}>
      <Tabs value={statusFilter} onChange={(_, value) => setStatusFilter(value)} sx={{ minWidth: 300 }}>
        <Tab value="all" label={`${t("tabAll")} (${counts.all})`} />
        <Tab value="active" label={`${t("tabActive")} (${counts.active})`} />
        <Tab value="inactive" label={`${t("tabInactive")} (${counts.inactive})`} />
      </Tabs>
      <TextField size="small" placeholder={t("searchPlaceholder")} value={search} onChange={(event) => setSearch(event.target.value)} sx={{ flex: 1, minWidth: 180 }} inputProps={{ autoComplete: "off", name: "rules-search" }} />
      <Select size="small" value={categoryFilter} onChange={(event) => setCategoryFilter(event.target.value)}><MenuItem value="all">{t("allCategories")}</MenuItem>{RULE_TRIGGER_CATEGORIES.map((item) => <MenuItem key={item.key} value={item.key}>{item.label.th}</MenuItem>)}</Select>
      <Select size="small" value={actionFilter} onChange={(event) => setActionFilter(event.target.value)}><MenuItem value="all">{t("allActions")}</MenuItem>{RULE_ACTIONS.map((item) => <MenuItem key={item.key} value={item.key}>{item.label.th}</MenuItem>)}</Select>
    </Box>
    {rules.length === 0 ? <Box sx={{ py: 8, textAlign: "center" }}><Typography variant="h6" fontWeight={700} sx={{ color: theme.palette.navy.main }}>{t("emptyTitle")}</Typography><Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>{t("emptyDescription")}</Typography></Box> : <List disablePadding>{rules.map((rule) => { const values = params(rule); const text = sentence(rule); return <ListItem key={rule.id} disableGutters sx={{ py: 0.5 }}><Box sx={{ display: "flex", alignItems: "center", gap: 2, width: "100%" }}><ListItemIcon sx={{ minWidth: 0, pl: 1 }}>{rule.actionKey === "issue.lock" ? <LockIcon fontSize="small" sx={{ color: theme.palette.primary.main }} /> : rule.actionKey === "issue.unlock" ? <LockOpenIcon fontSize="small" sx={{ color: theme.palette.primary.main }} /> : <BoltIcon fontSize="small" sx={{ color: theme.palette.primary.main }} />}</ListItemIcon><Box sx={{ flex: 1, minWidth: 0 }}><Typography variant="body2" fontWeight={600} noWrap sx={{ color: theme.palette.navy.main }}>{rule.name}</Typography><Typography variant="caption" color="text.secondary" noWrap sx={{ display: "block", mt: 0.25 }}>{text.th || text.en}</Typography></Box><Tooltip title={values.length ? chip(rule) : ""}><Chip label={chip(rule)} size="small" variant="outlined" sx={{ height: 22, fontSize: 11, maxWidth: 320, flexShrink: 0 }} /></Tooltip>{canUpdate && <><Tooltip title={rule.isActive ? t("enabled") : t("disabled")}><Switch checked={rule.isActive} onChange={(event) => onToggle(rule, event.target.checked)} size="small" /></Tooltip><IconButton size="small" onClick={() => onEdit(rule)} sx={{ color: theme.palette.primary.main }}><EditIcon fontSize="small" /></IconButton><IconButton size="small" onClick={() => setDeleteTarget(rule)} sx={{ color: theme.palette.error.main }}><DeleteIcon fontSize="small" /></IconButton></>}</Box></ListItem>; })}</List>}
    {rules.length > 0 && <Pagination page={page} totalPages={totalPages} total={total} limit={10} onPageChange={onPageChange} />}
    <ConfirmDialog open={deleteTarget != null} title={t("deleteTitle")} message={deleteTarget ? t("deleteMessage", { name: deleteTarget.name }) : ""} confirmLabel={t("deleteConfirm")} cancelLabel={t("cancel")} onConfirm={() => { if (deleteTarget) onDelete(deleteTarget.id); setDeleteTarget(null); }} onClose={() => setDeleteTarget(null)} />
  </Box>;
}
