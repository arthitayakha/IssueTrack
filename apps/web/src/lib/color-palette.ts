import type { Theme } from "@mui/material/styles";

/**
 * The colour choices offered when creating/editing a label (and a status
 * column). 30 Trello-like swatches: light / base / dark variants of ten hues.
 * The hex lives in the theme (`theme.custom.labelColors`); this module owns
 * only the ORDER and the lookup, so no hex is duplicated here.
 *
 * New rows are saved as HEX — the keys below are used for the displayed name
 * (`Settings.colorNames.<key>`) and for resolving legacy rows that still
 * store a name in the DB.
 */
export const LABEL_COLOR_KEYS = [
  "greenLight", "green", "greenDark",
  "yellowLight", "yellow", "yellowDark",
  "orangeLight", "orange", "orangeDark",
  "redLight", "red", "redDark",
  "purpleLight", "purple", "purpleDark",
  "blueLight", "blue", "blueDark",
  "cyanLight", "cyan", "cyanDark",
  "pinkLight", "pink", "pinkDark",
  "limeLight", "lime", "limeDark",
  "grayLight", "gray", "grayDark",
] as const;

export type LabelColorKey = (typeof LABEL_COLOR_KEYS)[number];

/** Hex of a palette key, from the theme (never hardcoded here). */
export function paletteHex(key: LabelColorKey, theme: Theme): string {
  return theme.custom.labelColors[key] ?? theme.palette.grey[400];
}

/** The palette key whose hex matches `value`, or null for a custom hex. */
export function paletteKeyFor(value: string | null | undefined, theme: Theme): LabelColorKey | null {
  const raw = value?.trim().toLowerCase();
  if (!raw) return null;
  // Legacy rows store the key itself.
  if ((LABEL_COLOR_KEYS as readonly string[]).includes(raw)) return raw as LabelColorKey;
  return LABEL_COLOR_KEYS.find((key) => paletteHex(key, theme).toLowerCase() === raw) ?? null;
}
