"use client";

import { useRef, useState } from "react";
import { useTheme } from "@mui/material";
import { Box, Checkbox, Chip, FormControlLabel, MenuItem, Tab, Tabs, TextField, Tooltip, Typography } from "@mui/material";
import BoltIcon from "@mui/icons-material/Bolt";
import LockIcon from "@mui/icons-material/Lock";
import { useTranslations } from "next-intl";
import {
  RULE_ACTION_CATEGORIES,
  getActionByKey,
  getMessageTokens,
  getPickerActions,
  type RuleFieldType,
} from "@kanban/shared";
import type { ReferenceData } from "./reference-data";
import { getParamLabel } from "./param-labels";

interface ActionPickerProps {
  triggerKey: string | null;
  templateKey: string | null;
  actionKey: string | null;
  actionConfig: Record<string, string>;
  refs: ReferenceData;
  onActionChange: (key: string) => void;
  onConfigChange: (key: string, value: string) => void;
  onNeedReference: (type: RuleFieldType) => void;
  blockedActionKeys?: ReadonlySet<string>;
  blockedLabelIds?: ReadonlySet<string>;
  /** Keep a legacy selected action visible while editing an existing rule. */
  preserveSelectedAction?: boolean;
}

type ParamSchema = { type: string; required?: boolean; maxLength?: number };

export default function ActionPicker({
  triggerKey,
  templateKey,
  actionKey,
  actionConfig,
  refs,
  onActionChange,
  onConfigChange,
  onNeedReference,
  blockedActionKeys = new Set<string>(),
  blockedLabelIds = new Set<string>(),
  preserveSelectedAction = false,
}: ActionPickerProps) {
  const t = useTranslations("Automation.wizard");
  const theme = useTheme();

  function hasAvailableConfigOptions(action: ReturnType<typeof getActionByKey>): boolean {
    if (!action?.configSchema) return true;
    const labelConfig = Object.entries(action.configSchema).find(
      ([key, schema]) => key === "label" && schema.type === "label",
    );
    if (!labelConfig || refs.labels.length === 0) return true;
    if (preserveSelectedAction && action.key === actionKey && actionConfig.label) return true;
    return refs.labels.some((label) => !blockedLabelIds.has(String(label.id)));
  }

  function isActionAvailable(action: { key: string; configSchema?: Record<string, ParamSchema> }): boolean {
    return hasAvailableConfigOptions(action as ReturnType<typeof getActionByKey>);
  }

  // a category is only offered when at least one action works for this trigger
  // (e.g. the time tab disappears while its actions are still parked)
  const categories = RULE_ACTION_CATEGORIES.filter(
    (cat) =>
      getPickerActions(triggerKey, cat.key, templateKey).some(
        (action) =>
          isActionAvailable(action) &&
          (!blockedActionKeys.has(action.key) || action.key === actionKey),
      ) ||
      (preserveSelectedAction && getActionByKey(actionKey ?? "")?.category === cat.key),
  );

  // reopening step ② must land on the tab holding the picked action, not tab 1
  const [category, setCategory] = useState<string>(() => {
    const selected = actionKey ? getActionByKey(actionKey) : undefined;
    if (selected && categories.some((cat) => cat.key === selected.category)) {
      return selected.category;
    }
    // nothing picked (or its tab is hidden) → start on the first usable tab
    return categories[0]?.key ?? RULE_ACTION_CATEGORIES[0].key;
  });

  // guard: the stored tab can go stale if its category stops offering actions
  const activeCategory = categories.some((cat) => cat.key === category)
    ? category
    : (categories[0]?.key ?? "");
  // only what the engine can actually run for this trigger; sensible ones first
  const actions = getPickerActions(triggerKey, activeCategory, templateKey).filter(
    (action) =>
      isActionAvailable(action) &&
      (!blockedActionKeys.has(action.key) || action.key === actionKey),
  );
  const selectedLegacyAction = preserveSelectedAction ? getActionByKey(actionKey ?? "") : undefined;
  if (
    selectedLegacyAction &&
    selectedLegacyAction.category === activeCategory &&
    !actions.some((action) => action.key === selectedLegacyAction.key)
  ) {
    actions.push(selectedLegacyAction);
  }

  function iconFor(key: string) {
    const color = theme.palette.primary.main;
    switch (key) {
      case "issue.lock":
        return <LockIcon fontSize="small" sx={{ color }} />;
      default:
        return <BoltIcon fontSize="small" sx={{ color }} />;
    }
  }

  /**
   * Action card title — reads as "default status" only for the
   * new-card → move-to-status pair; other triggers keep the generic name.
   */
  function actionTitle(key: string, fallback: string): string {
    const isDefaultStatusPair =
      triggerKey === "issue.created" && templateKey === "created_any" && key === "issue.move_status";
    return isDefaultStatusPair ? t("defaultStatusActionLabel") : fallback;
  }

  const textRef = useRef<HTMLTextAreaElement | null>(null);

  /** Insert a message token at the caret of the text field being edited. */
  function insertToken(key: string, token: string) {
    const current = actionConfig[key] ?? "";
    const el = textRef.current;
    const start = el?.selectionStart ?? current.length;
    const end = el?.selectionEnd ?? start;
    onConfigChange(key, current.slice(0, start) + token + current.slice(end));
    if (el) {
      const caret = start + token.length;
      requestAnimationFrame(() => {
        el.focus();
        el.setSelectionRange(caret, caret);
      });
    }
  }

  function renderParamControl(key: string, schema: ParamSchema, isSelected: boolean) {
    const required = schema.required ?? false;
    const label = `${getParamLabel(t, key)}${required ? " *" : ""}`;
    /**
     * One shared `actionConfig` feeds every card in the tab, so a value picked
     * for "เพิ่มป้ายกำกับ" would otherwise also appear on "ลบป้ายกำกับ" (both
     * use the `label` param). Unselected cards show a blank dropdown instead;
     * clicking it still selects that action, which clears the shared config.
     */
    const value = isSelected ? (actionConfig[key] ?? "") : "";
    const onChange = (next: string) => onConfigChange(key, next);

    // label and dropdown share one line, like the sentence rows in step ①
    const selectRow = (options: Array<{ value: string; label: string }>) => (
      <Box sx={{ display: "flex", alignItems: "center", gap: 1, flexWrap: "wrap" }}>
        <Typography
          component="span"
          variant="body2"
          sx={{ color: theme.palette.navy.main, whiteSpace: "nowrap" }}
        >
          {label}
        </Typography>
        <TextField
          select
          size="small"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          SelectProps={{ onOpen: () => onNeedReference(schema.type as RuleFieldType) }}
          sx={{ minWidth: 180 }}
        >
          <MenuItem value="">{t("selectOption")}</MenuItem>
          {options.map((opt) => (
            <MenuItem key={opt.value} value={opt.value}>
              {opt.label}
            </MenuItem>
          ))}
        </TextField>
      </Box>
    );

    switch (schema.type) {
      case "boolean":
        return (
          <FormControlLabel
            control={
              <Checkbox
                size="small"
                checked={isSelected && value === "true"}
                onChange={(event) => onChange(event.target.checked ? "true" : "")}
              />
            }
            label={label}
            sx={{ mr: 0 }}
          />
        );
      case "status":
        return selectRow(refs.statuses.map((s) => ({ value: String(s.id), label: s.name })));
      case "user":
        return selectRow(refs.users.map((u) => ({ value: String(u.id), label: u.name })));
      case "position":
        return selectRow(refs.positions.map((p) => ({ value: String(p.id), label: p.name })));
      case "priority":
        return selectRow(refs.priorities.map((p) => ({ value: String(p.id), label: p.name })));
      case "category":
        return selectRow(refs.categories.map((c) => ({ value: String(c.id), label: c.name })));
      case "label":
        return selectRow(
          refs.labels
            .filter((l) => !blockedLabelIds.has(String(l.id)))
            .map((l) => ({ value: String(l.id), label: l.name })),
        );
      case "number":
        return (
          <TextField
            size="small"
            type="number"
            label={label}
            required={required}
            value={value}
            onChange={(e) => onChange(e.target.value)}
            sx={{ maxWidth: 200 }}
            inputProps={{ min: 1 }}
          />
        );
      case "text": {
        const tokens = getMessageTokens(triggerKey);
        return (
          <Box sx={{ display: "flex", flexDirection: "column", maxWidth: 480 }}>
            <TextField
              size="small"
              label={label}
              required={required}
              value={value}
              onChange={(e) => onChange(e.target.value)}
              multiline
              minRows={2}
              placeholder={key === "message" ? t("messagePlaceholder") : undefined}
              inputProps={{ maxLength: schema.maxLength }}
              inputRef={textRef}
            />
            {tokens.length > 0 && (
              <Box sx={{ display: "flex", alignItems: "center", gap: 0.75, flexWrap: "wrap", mt: 0.75 }}>
                <Typography variant="caption" color="text.secondary">
                  {t("insertToken")}
                </Typography>
                {tokens.map((tk) => (
                  <Tooltip key={tk.token} title={tk.label.th}>
                    <Chip
                      size="small"
                      variant="outlined"
                      label={tk.token}
                      onClick={() => insertToken(key, tk.token)}
                      sx={{ cursor: "pointer" }}
                    />
                  </Tooltip>
                ))}
              </Box>
            )}
          </Box>
        );
      }
      default:
        return (
          <TextField
            size="small"
            label={label}
            required={required}
            value={value}
            onChange={(e) => onChange(e.target.value)}
            placeholder={key === "reason" ? t("reasonPlaceholder") : undefined}
            inputProps={{ maxLength: schema.maxLength }}
            sx={{ maxWidth: 480 }}
          />
        );
    }
  }

  return (
    // ยืดเต็มกล่องเนื้อหา (flex column ใน rule-wizard) — เหมือน TriggerPicker:
    // รายการด้านล่าง flex:1 กินพื้นที่ที่เหลือแล้วเลื่อนเอง ไม่มีที่ว่างตาย,
    // แท็บ + คำอธิบายค้างบนจอตลอดตอนเลื่อน
    <Box sx={{ display: "flex", flexDirection: "column", flex: 1, minHeight: 0 }}>
      <Typography variant="body2" color="text.secondary" sx={{ mb: 1.5 }}>
        {t("step2Intro")}
      </Typography>

      {/* a tab with no working action for this trigger is not offered */}
      <Tabs value={activeCategory} onChange={(_e, v) => setCategory(v as string)}>
        {categories.map((cat) => (
          <Tab key={cat.key} value={cat.key} label={cat.label.th} />
        ))}
      </Tabs>

      {/* full-width rows — title line + description line
          flex:1 = ยืดกินพื้นที่ที่เหลือ (ไม่จำกัดที่ 4 ใบเหมือนก่อน) — การ์ดที่เลือก
          แล้วกางฟอร์มพารามิเตอร์ก็เลื่อนในรายการนี้; overflow โผล่เฉพาะตอนเกินจริง */}
      <Box
        sx={{
          display: "flex",
          flexDirection: "column",
          gap: 1,
          mt: 1.5,
          flex: 1,
          minHeight: 0,
          overflowY: "auto",
          // เลื่อนได้เหมือนเดิม แต่ไม่โชว์แถบสกอร์บาร์
          scrollbarWidth: "none",
          msOverflowStyle: "none",
          "&::-webkit-scrollbar": { display: "none" },
          pr: 0.5,
        }}
      >
        {actions.map((action) => {
          const isSelected = action.key === actionKey;
          return (
            <Box
              key={action.key}
              onClick={() => onActionChange(action.key)}
              sx={{
                p: 1.5,
                borderRadius: 1.5,
                cursor: "pointer",
                border: "1px solid",
                borderColor: isSelected ? "primary.main" : "divider",
                // selected = white card + blue border (no tint), like the trigger rows
                bgcolor: "background.paper",
                "&:hover": { bgcolor: isSelected ? "background.paper" : "action.hover" },
              }}
            >
              {/* แถวเดียวแบบประโยคใน step ① — ไอคอน + ชื่อ + param control
                  (ไม่โชว์คำอธิบาย ยกเว้นกรณีที่ยังงง: ดูด้านล่าง) */}
              <Box sx={{ display: "flex", alignItems: "center", gap: 1, flexWrap: "wrap" }}>
                {iconFor(action.key)}
                <Typography variant="body2" fontWeight={600} sx={{ color: theme.palette.navy.main }}>
                  {actionTitle(action.key, action.label.th)}
                </Typography>
                {/* โชว์ param ทุกการ์ดตั้งแต่ยังไม่เลือก (แบบแถว trigger ใน step ①) —
                    กด dropdown = เลือกการ์ดนั้นทันที แล้วกันไม่ให้ card handler มากดทับ */}
                {action.configSchema &&
                  Object.entries(action.configSchema).map(([key, schema]) => (
                    <Box
                      key={key}
                      sx={{ display: "contents" }}
                      onMouseDown={() => onActionChange(action.key)}
                      onClick={(e) => {
                        e.stopPropagation();
                        onActionChange(action.key);
                      }}
                    >
                      {renderParamControl(key, schema, isSelected)}
                    </Box>
                  ))}
              </Box>

              {/* คำอธิบายคงไว้เฉพาะกรณี "สร้างการ์ดใหม่ → ย้ายไปสถานะ" ซึ่งชื่ออย่างเดียวอาจงง */}
              {triggerKey === "issue.created" &&
                templateKey === "created_any" &&
                action.key === "issue.move_status" && (
                  <Typography variant="caption" color="text.secondary" sx={{ display: "block", mt: 0.5 }}>
                    {t("defaultStatusHint")}
                  </Typography>
                )}
            </Box>
          );
        })}
      </Box>
    </Box>
  );
}
