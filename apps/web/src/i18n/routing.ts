import { defineRouting } from "next-intl/routing";

export const routing = defineRouting({
  locales: ["th", "en"],
  defaultLocale: "th",
  // next-intl's locale cookie is session-only by default. Keep an explicit
  // choice (Thai or English) for a year so it survives browser restarts;
  // visitors who never choose still get Thai from the middleware fallback.
  localeCookie: { maxAge: 60 * 60 * 24 * 365 },
});

/**
 * A path segment that is not a configured locale must never reach the message
 * loader. The middleware matcher skips files (favicon.ico, images, …), so
 * Next.js can match such a request against `[locale]` and hand a value like
 * `favicon.ico` to generateMetadata — without this guard next-intl then throws
 * MISSING_MESSAGE while looking up the `Metadata` namespace.
 */
export function isLocale(value: string | undefined): value is (typeof routing.locales)[number] {
  return value !== undefined && routing.locales.includes(value as (typeof routing.locales)[number]);
}
