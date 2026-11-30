import { getRequestConfig } from "next-intl/server";
import { isLocale, routing } from "./routing";

export default getRequestConfig(async ({ locale, requestLocale }) => {
  // next-intl v4 passes the [locale] segment via `requestLocale` (a Promise).
  // `locale` is only set for explicit getTranslations({locale}) calls.
  const raw = (await requestLocale) ?? locale;
  // A non-locale segment (e.g. a favicon request that slipped past the
  // middleware matcher) must not be used to load a messages file.
  const resolved = isLocale(raw) ? raw : routing.defaultLocale;
  return {
    locale: resolved,
    messages: (await import(`../messages/${resolved}.json`)).default,
  };
});
