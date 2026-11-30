/**
 * Decimal digits are not always ASCII. A Thai keyboard/IME emits ๐–๙, a
 * full-width layout emits ０–９, and Arabic-Indic emits ٠–٩. A naive
 * `replace(/\D/g, "")` deletes all of them, so a numeric field typed into with
 * those layouts goes blank on every keystroke ("พิมพ์แล้วไม่เห็นตัวอักษร").
 *
 * Normalise every common decimal block to ASCII **before** filtering, so the
 * digits the user actually typed stay visible and reach `Number(...)` intact.
 */
const DECIMAL_BLOCKS: ReadonlyArray<readonly [number, number]> = [
  [0x0030, 0x0039], // ASCII 0-9
  [0x0660, 0x0669], // Arabic-Indic ٠-٩
  [0x06f0, 0x06f9], // Extended Arabic-Indic ۰-۹
  [0x0966, 0x096f], // Devanagari ०-९
  [0x0e50, 0x0e59], // Thai ๐-๙
  [0xff10, 0xff19], // Full-width ０-９
];

/**
 * Return only decimal digits, converted to ASCII. Anything else (letters,
 * separators, an in-progress IME composition string) is dropped — this is the
 * same digits-only contract the time fields had, minus the silent blanking of
 * non-ASCII digits.
 */
export function normalizeDigits(input: string): string {
  let out = "";
  for (const ch of input) {
    const code = ch.codePointAt(0);
    if (code === undefined) continue;
    for (const [from, to] of DECIMAL_BLOCKS) {
      if (code >= from && code <= to) {
        out += String(code - from);
        break;
      }
    }
  }
  return out;
}
