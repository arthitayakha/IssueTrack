import type { Theme } from "@mui/material/styles";

/**
 * One mapping from a label's stored colour name to the colour actually drawn.
 * Shared by the Kanban/table/folder chips, the card detail popup, its label
 * picker and the master-data swatch so the same label looks the SAME colour
 * everywhere. `label.color` is a theme key ("red", "pink" …); unknown values
 * fall back to the raw string, then to a neutral disabled grey.
 */
export function labelColorValue(color: string | null | undefined, theme: Theme): string {
  const map = theme.custom.labelColors as Record<string, string>;
  return map[color ?? "default"] ?? color ?? theme.palette.grey[400];
}

/** Legible text colour to overlay on a solid `labelColorValue()` chip. */
export function labelContrast(color: string | null | undefined, theme: Theme): string {
  return theme.palette.getContrastText(labelColorValue(color, theme));
}
