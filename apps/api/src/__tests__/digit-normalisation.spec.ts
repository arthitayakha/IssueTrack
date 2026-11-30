import { normalizeDigits } from "@kanban/shared";

/**
 * The board's "เวลาที่แก้จริง" fields are digits-only, but a Thai/IME keyboard
 * emits non-ASCII numerals. Before the fix, `replace(/\D/g, "")` deleted them
 * on every keystroke and the field looked empty. The shared helper must keep
 * the digits the user actually typed while preserving the old digits-only
 * contract (so `draftActualSeconds()`/the API still receive a plain number).
 */
describe("normalizeDigits", () => {
  it("keeps ASCII digits unchanged", () => {
    expect(normalizeDigits("123")).toBe("123");
  });

  it("converts Thai, full-width, Arabic-Indic and Devanagari digits", () => {
    expect(normalizeDigits("๑๒๓")).toBe("123");
    expect(normalizeDigits("１２３")).toBe("123");
    expect(normalizeDigits("١٢٣")).toBe("123");
    expect(normalizeDigits("१२३")).toBe("123");
  });

  it("accepts a mix of scripts in one keystroke", () => {
    expect(normalizeDigits("0๑２٣")).toBe("0123");
  });

  it("drops non-digits (letters, separators, IME composition text)", () => {
    expect(normalizeDigits("a1:2b")).toBe("12");
    expect(normalizeDigits("กำลังพิมพ์")).toBe("");
  });

  it("returns an empty string for an empty input", () => {
    expect(normalizeDigits("")).toBe("");
  });
});
