import { darken, getLuminance } from "@mui/material/styles";
import type { Theme } from "@mui/material/styles";

/**
 * One mapping from a label's stored colour name to the colour actually drawn.
 * Shared by the Kanban/table/folder chips, the card detail popup, its label
 * picker and the master-data swatch so the same label looks the SAME colour
 * everywhere. New rows store a raw hex ("#f44336"); the name lookup is kept
 * only for legacy rows that still hold a palette key ("red", "pink" …). An
 * unknown value falls back to the raw string, then to a neutral disabled grey.
 */
export function labelColorValue(color: string | null | undefined, theme: Theme): string {
  const map = theme.custom.labelColors as Record<string, string>;
  // ค่าที่ไม่มีใน map จะ fallback เป็น raw string — แต่ MUI's getLuminance/darken
  // ยอมรับแค่ hex / rgb() / rgba() / hsl() / hsla() / color(); ค่าอื่น (เช่น
  // ชื่อสีที่พิมพ์ผิด หรือค่าที่ DB เก็บแบบแปลก ๆ) จะทำให้ทั้งหน้า master-data
  // พังด้วย "MUI: Unsupported `color`" → กันไว้ที่นี่ให้ได้สีเทากลางเสมอ
  const raw = (map[color ?? "default"] ?? color ?? theme.palette.grey[400]).trim();
  const supported =
    /^#(?:[0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(raw) ||
    /^rgba?\(.+\)$/i.test(raw) ||
    /^hsla?\(.+\)$/i.test(raw) ||
    /^color\(.+\)$/i.test(raw);
  return supported ? raw : theme.palette.grey[400];
}

/**
 * Text colour for a solid `labelColorValue()` chip, Trello-style: LIGHT fills
 * (green/yellow/orange/gray) get dark text of that SAME hue, while DARK or
 * saturated fills (red/blue/purple/pink) get white text — see the reference:
 * green "frontend" with dark letters, red "ma หมดอายุ" with white letters.
 *
 * The decision is made from the label's own colour via its luminance, so no
 * label name or hex is hardcoded and every surface (card, popup, picker)
 * agrees. Threshold 0.3 keeps theme green (~0.35) on the dark-text side and
 * theme red (~0.24) on the white-text side.
 */
export function labelChipInk(color: string | null | undefined, theme: Theme): string {
  const solid = labelColorValue(color, theme);
  return getLuminance(solid) >= 0.3 ? darken(solid, 0.5) : theme.palette.common.white;
}

/** Legible contrast colour for a solid label colour (kept for other uses). */
export function labelContrast(color: string | null | undefined, theme: Theme): string {
  return theme.palette.getContrastText(labelColorValue(color, theme));
}
