"use client";

import { useTranslations } from "next-intl";
import { Box, Button, Popover, Typography } from "@mui/material";
import { useTheme } from "@mui/material/styles";
import { useState } from "react";
import { LABEL_COLOR_KEYS, paletteHex, paletteKeyFor } from "@/lib/color-palette";
import { labelChipInk, labelColorValue } from "@/lib/label-color";

interface ColorPickerProps {
  value: string;
  onChange: (color: string) => void;
  /** Name shown on the solid-colour chip in the clickable field. */
  previewName?: string;
}

/**
 * Colour picker shared by the label and status dialogs. The preview chip and
 * the colour field are ONE clickable row: a swatch square plus a chip with
 * the label/status name on its solid colour. Clicking it opens a Popover
 * holding the 30-swatch grid (colour only — no captions or tooltips; the hex
 * is the aria-label) and the "ลบสี" button. Choosing a swatch saves its HEX —
 * old rows that still hold a palette name resolve via `labelColorValue` /
 * `paletteKeyFor`.
 */
export default function ColorPicker({ value, onChange, previewName }: ColorPickerProps) {
  const t = useTranslations("Settings");
  const theme = useTheme();
  const [anchorEl, setAnchorEl] = useState<HTMLElement | null>(null);

  const selectedKey = paletteKeyFor(value, theme);
  const displayColor = value?.trim() ? labelColorValue(value, theme) : theme.palette.grey[400];
  const shownName = previewName?.trim() || (selectedKey ? t(`colorNames.${selectedKey}`) : value || "—");

  return (
    <Box>
      <Typography variant="body2" color="text.secondary" sx={{ mb: 1 }}>
        {t("color")}
      </Typography>
      {/* One row: swatch square + named chip — the whole thing opens the picker. */}
      <Box
        onClick={(e) => setAnchorEl(e.currentTarget)}
        sx={{
          display: "flex",
          alignItems: "center",
          gap: 1,
          p: 1,
          border: "1px solid",
          borderColor: "divider",
          borderRadius: 1,
          cursor: "pointer",
          "&:hover": { borderColor: "primary.main" },
        }}
      >
        <Box
          sx={{
            width: 24,
            height: 24,
            borderRadius: 1,
            bgcolor: displayColor,
            border: "1px solid",
            borderColor: "divider",
            flexShrink: 0,
          }}
        />
        <Box
          component="span"
          sx={{
            maxWidth: "100%",
            overflow: "hidden",
            textOverflow: "ellipsis",
            whiteSpace: "nowrap",
            bgcolor: displayColor,
            color: labelChipInk(value, theme),
            px: 1.25,
            py: 0.5,
            borderRadius: "4px",
            fontSize: "0.8rem",
            fontWeight: 500,
            lineHeight: 1.4,
          }}
        >
          {shownName}
        </Box>
      </Box>

      <Popover
        open={Boolean(anchorEl)}
        anchorEl={anchorEl}
        onClose={() => setAnchorEl(null)}
        anchorOrigin={{ vertical: "bottom", horizontal: "left" }}
        transformOrigin={{ vertical: "top", horizontal: "left" }}
      >
        <Box sx={{ p: 2, width: 340 }}>
          <Typography variant="subtitle2" sx={{ mb: 1 }}>
            {t("chooseColor")}
          </Typography>
          <Box sx={{ display: "grid", gridTemplateColumns: "repeat(5, 1fr)", gap: 1 }}>
            {LABEL_COLOR_KEYS.map((key) => {
              const hex = paletteHex(key, theme);
              return (
                <Box
                  key={key}
                  component="button"
                  type="button"
                  aria-label={hex}
                  aria-pressed={selectedKey === key}
                  onClick={() => {
                    onChange(hex);
                    setAnchorEl(null);
                  }}
                  sx={{
                    p: 0.5,
                    border: "2px solid",
                    borderColor: selectedKey === key ? "primary.main" : "transparent",
                    borderRadius: 1,
                    bgcolor: selectedKey === key ? "action.selected" : "transparent",
                    cursor: "pointer",
                    "&:hover": { bgcolor: "action.hover" },
                  }}
                >
                  <Box
                    sx={{
                      height: 32,
                      borderRadius: 1,
                      bgcolor: hex,
                      border: "1px solid",
                      borderColor: "divider",
                    }}
                  />
                </Box>
              );
            })}
          </Box>
          <Button fullWidth onClick={() => { onChange(""); setAnchorEl(null); }} sx={{ mt: 2 }}>
            × {t("clearColor")}
          </Button>
        </Box>
      </Popover>
    </Box>
  );
}
