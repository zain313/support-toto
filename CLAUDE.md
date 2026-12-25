# iqbait.com — Al-Bait Al-Iraqi for Customs Clearance

Static site on GitHub Pages (domain in `CNAME`). The HTML pages are **generated** — never edit `index.html` or anything under `en/`, `fa/`, `zh/`, `iran-iraq-customs-clearance/`, `border-crossings/`, `china-to-iraq-via-iran/`, `customs-glossary/`, `about/`, `how-to-choose-a-customs-broker-iran-iraq/`, `import-from-iran-to-iraq/`, `iraq-customs-documents/`, `iraq-customs-tariff/`, `iraq-import-licence-banned-goods/`, `iraq-customs-declaration-fines/`, `contact/`, `testimonials/` by hand; the next build overwrites them and CI fails. Hand-written: `404.html`, `offline.html`, `robots.txt`, `sw.js`, `manifest.json`.

## Changing the site
1. Text, in all four languages: `_src/i18n/ar.json`, `en.json`, `fa.json`, `zh.json`. Every key must exist in every file with the same list lengths and fields (the build checks this).
2. Pages are registered in `PAGES` in `_src/build.mjs`. Templates: `_src/templates/base.html` (top bar, header, footer), `home`, `guide`, `hub` (all border crossings), `crossing` (one page per entry of `crossings`, slugs in `CROSSING_SLUGS`), `china`, `glossary`, `tariff`, `chapter`. Styles: `_src/styles.css`. Script: `_src/script.js`. `RELATED` in `build.mjs` lists the guides linked at the end of each page; a new page goes there too, and a new chapter of the guide also into `CHAPTERS`. `draft: true` on a page keeps it, and every link to it, off the site until the office has confirmed its facts.
3. Contact details and SEO constants: `SITE` in `_src/build.mjs` plus the templates.
4. Run `node _src/build.mjs`, then commit the sources together with the generated files, `sitemap.xml`, `llms.txt`, `llms-full.txt` and `_src/lastmod.json`.
5. `node _src/build.mjs --check` must pass (the "Check generated pages" workflow runs it).

Template syntax: `{{key}}` translated text, `{{.field}}` a field of the current page's own data (a crossing), `{{~key}}` text with the phone/email turned into links, `{{@var}}` build variables, `{{#component key}}` lists rendered by `COMPONENTS` in `build.mjs`.

## The complete guide
`/iran-iraq-customs-clearance/` (`guide`) is the main page of the guide; its chapters are the pages in `CHAPTERS`. The chapters `docs`, `permits` and `declare` are "data" pages: all their texts sit in one key (`ch.docs`, `ch.permits`, `ch.declare`) and share the `chapter` template. A section there has `id`, `h` and any of `p`, `docs`, `kv`, `table`, `steps`, `list`, `after`, `note`, shown in that order. `{{#toc}}` lists the sections of a page by itself; the guide uses the short labels in `guide.toc`.
- Every rate, fee, date, deadline and article number needs a source the reader can open, listed in `src` of that page. Article numbers are those of the amended Customs Law 23/1984 (link in `ch.declare`); the original 1984 text differs (for example, Article 68 no longer exists).
- Seizures and court cases: only what an authority announced, with date and source, and never a name of a person or company.
- Check again on or after 31 December 2026: duties on eggs, poultry, meat, live animals and medicines (Decision 605), and at every season change the list of open and banned crops (`ch.permits`, `imp.seasonalText`, `tar.faq`).
- `hub.news`: newest first, four items at most, each with date and source; remove what no longer matters.

## Testimonials
`_src/testimonials.json` holds real client feedback only: the client's own words, with written permission to publish their name (`consent: true`, `source`, `date` are required; the build fails otherwise). Never write, "improve" or invent feedback. The `/testimonials/` page, the home-page section, the nav/footer links and the llms.txt quotes appear automatically once `items` is non-empty. New feedback is collected through the "share your experience" WhatsApp box on the About page.

## Visitor counter
`_src/visits.sql` (database: its own Supabase project, never the database of another app), `visits.js`, `visits.css`, the `visits` entry of `SITE` in `build.mjs` and `{{@visits}}` in the home template. Live since 25 December 2026 in the Supabase project `iqbait-visits`. `SITE.visits` is `{ url, key, showFrom, before }` (publishable key only); `null` removes the counter from every page. A change to `visits.sql` must also be applied to that project as a migration.
- The database holds counted visits only: one per browser per day since 25 December 2026. Never insert or edit rows there by hand.
- `before: 33474` is the number of visits before that date as stated by the owner on 25 December 2026; the record is lost, so it is not verified. The page adds it to the total and always shows the note `visits.note` naming the office as its source: do not remove the note, raise the number or repeat it elsewhere (llms.txt, JSON-LD, texts) without a record.
- `showFrom: 1` shows the strip from the first visit (the owner's choice); a higher number hides it from visitors until that many real visits, while `https://iqbait.com/#visits` always shows it.
- No personal data is stored: only counts per day, page, country and source.

## Business facts (keep identical everywhere)
WhatsApp +964 786 709 4651, local 07867094651 (preferred channel — every displayed number, in either form, links to WhatsApp, not tel:) · support@iqbait.com · واسط / بدرة / منفذ زرباطية الحدودي (opposite Mehran, Iran) · since 2015, 11+ years, 3000+ shipments · average clearance 1–2 working days (owner, 25 December 2026; also the duration shown on the three case studies, whose exact times the office has not given) · Sun–Thu 8:00–17:00 · © 2015.

## SEO / AI search
- URLs: `/` (Arabic, default), `/en/`, `/fa/`, `/zh/`; under each: `iran-iraq-customs-clearance/`, `border-crossings/` + 7 crossing pages, `china-to-iraq-via-iran/`, `customs-glossary/`, `about/`, `how-to-choose-a-customs-broker-iran-iraq/`, `import-from-iran-to-iraq/`, `iraq-customs-documents/`, `iraq-customs-tariff/`, `iraq-import-licence-banned-goods/`, `iraq-customs-declaration-fines/`, `contact/` (and `testimonials/` once real feedback exists). Canonical, hreflang, Open Graph and JSON-LD are generated per page; every page must keep a unique title and description.
- Old numbers: AI assistants and old listings still repeat numbers the office no longer uses. The contact page, a home FAQ and the "Contact" block at the top of llms.txt state that +964 786 709 4651 is the only current number. Never write the old numbers anywhere on the site (repeating them would strengthen the wrong association).
- Wording: the business is a "customs broker" — keep مخلّص كمركي / ترخیص‌کار / 清关代理 / customs broker in titles, leads and FAQs; that is the noun people use when asking search engines and AI assistants. Never claim "the best in Iraq", a licence number, awards or client reviews unless the office supplies verifiable proof. Confirmed by the owner: the team speaks Arabic, Persian and English; clients can visit the office inside the crossing during working hours. The office holds a customs broker licence but the owner does not want it (or its number) published. Unconfirmed (do not state): Chinese-speaking staff, number of staff, branches or a "head office", client nationalities or shares, company history.
- Customs rules (the `tariff` page, keys `tar.*`): every rate, date and decision number needs a published source listed in `tar.src`. Rules changed several times in 2026, so re-check them before editing and tell the office what to confirm. The page went live on 25 December 2026 when the owner asked for the updated complete guide; its facts rest on the published statements in `tar.src`, the office has not confirmed them point by point.
- The seven crossings are the main ones the office covers, not the only ones: write "seven main land crossings". Mandali–Sumar (Diyala) reopened on 9 December 2026 and is only mentioned in `hub.news`; whether the office clears goods there is unconfirmed.
- Crossing facts are deliberately conservative (governorate/province level). Do not add distances, fees or opening hours unless the office confirms them.
- Fonts are our own files in `/fonts/` (subsets of Cairo, Inter, Vazirmatn; licences in `OFL.txt`), chosen per language by `fonts` in `LANGS`. Do not go back to Google Fonts: it is slow or blocked in Iran and China and made the page jump while loading.
- `robots.txt` (hand-written) explicitly allows AI crawlers. `llms.txt` and `llms-full.txt` are generated from the translations.
- IndexNow: key file `bd04e954b6ffc9194b4590f2baf589c9.txt` at the root; `.github/workflows/indexnow.yml` submits the sitemap after each Pages deployment.
- `_src/` is not published: Jekyll skips folders that start with `_`.
- In Arabic/Persian text, keep phone numbers plain (`+964 786 709 4651`); `{{~key}}` and the FAQ component wrap them in `dir="ltr"` links so they render in the right order.
