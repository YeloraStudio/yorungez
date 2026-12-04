# Brand discovery and store consistency — K-067

Owner request: 4 December 2026. Make Yorungez recognizable as an astronomy brand, including its Turkish spelling, and diagnose Google correcting a brand search to the ordinary word “yörünge”. This extends K-057 and FR-03/04/09/11 without changing astronomy, privacy or account contracts.

## Identity and availability

- English public name: **Yorungez**. Turkish public name: **Yörüngez**. The Turkish introduction also connects the spellings as “Yörüngez (Yorungez)”. Keep the existing logo masters, technical identifiers and `yorungez.com` domain.
- One global `WebSite` identity uses `name: Yorungez` and `alternateName: [Yörüngez, yorungez.com]` on both language home pages. Localization is not a separate site identity. The apex continues its existing language redirect; no crawler-specific content or redirect is added.
- iPhone/iPad is available at the verified [App Store listing](https://apps.apple.com/app/id6831956323). Android public production access was still unavailable in Play Console on 4 December. Do not advertise an invitation-only test link as a public download.

## Verified diagnosis — 4 December 2026

The existing Search Console Domain property was inspected directly in the owner's signed-in browser:

- `https://yorungez.com/tr`: **URL is on Google / page is indexed**. The declared canonical is `/tr`; Google's selected canonical is the inspected URL. Last indexed crawl: 26 November 2026, 22:38:11 as displayed by Search Console. Smartphone Googlebot, successful fetch, crawling and indexing allowed.
- The property overview reported 25 indexed and 10 unindexed pages. That does not establish the reason for each unindexed URL; an older Soft 404 report is not evidence that this indexed home page is currently a Soft 404.
- Web search, last 28 days, Türkiye: one click and 73 impressions in the displayed period **5 November–2 December 2026**. An exact-query comparison of `yörüngez` and `yorungez` reported zero recorded clicks/impressions for each. Search Console can omit low-volume/anonymized queries; this is a reporting baseline, not proof that nobody searched either name.
- Direct public HTTP checks returned 200 for both language home pages, the Turkish mobile page and sitemap. The apex redirected to `/en` without a language cookie. Both home-page self-canonicals were present.
- Before this change, Web descriptions/navigation/about/mobile/`llms.txt` still said both native platforms were unpublished. The interactive home also replaced the server-rendered SEO title after hydration with a short lowercase title.

No claim is made that Google's spelling correction has been disabled. Site-name markup, indexing, query interpretation and rankings are distinct systems.

## Web change

- Shared language-aware identity and home titles: `Yörüngez | Canlı Gökyüzü Haritası` and `Yorungez | Live Sky Map`. Client hydration and language changes use the same titles.
- A compact visible home heading, localized image alternatives, Turkish public-page titles and an explanation in the menu/about/mobile pages connect the brand to astronomy. The full-screen sky and approved logo assets remain.
- Organization/WebSite/application markup connects both spellings. The mobile page describes the real iOS application with its App Store installation link and free offer; it does not invent ratings, reviews or Android publication.
- The mobile page includes an App Store action, browser alternative, truthful Android-coming-soon message, real feature descriptions and pointing/visibility/offline limits. It has localized metadata, reciprocal canonicals/hreflang and Apple's Smart App Banner metadata.
- Public navigation, project page, README and optional `llms.txt` use current availability. There is no web `meta keywords` tag, artificial keyword page or paid advertising dependency.
- The sitemap records the actual 4 December copy revision for the home/about/mobile pages in both languages. It retains scientific guide review dates and never invents freshness from the build clock.
- The existing built-HTML gate now checks the actual home headings/titles/identity graph and mobile download/banner/schema alongside canonical/hreflang/sitemap/private-path protections.
- The first production build surfaced a Next.js security advisory for the existing 16.4.3 dependency. The official November security release and npm audit confirmed the affected range. Next.js and its lockfile were patched to **16.4.6**, retaining the same minor release series; the production dependency audit then reported zero known vulnerabilities. This is a dependency audit result, not a blanket security certification.

## App Store Connect work — draft, not a released update

The owner signed in and the existing application was verified by its Apple ID **6831956323** and bundle **com.yelorastudio.yorungez**. The live version was labeled “Yorungez V.1.0.2”. Apple locked name/subtitle/category changes until a new version existed, so **1.0.3** was created in **Prepare for Submission**.

Saved and read back in the draft:

| Field | English (U.S.) | Turkish |
| --- | --- | --- |
| App name | Yorungez | Yörüngez |
| Subtitle | Live Sky Map & Stargazing | Canlı Gökyüzü Haritası |
| Primary category | Education | Education (shared) |
| Marketing URL | `https://yorungez.com/en/mobile` | `https://yorungez.com/tr/mobile` |

The old English localization contained Turkish astronomy copy and travel keywords. Both localizations now have their own astronomy description, promotional text, relevant App Store keyword field and release note. The descriptions distinguish calculated positions, device accuracy, illustrative imagery, public offline data and internet-dependent account/weather services. English remains the primary language. Existing screenshots, distribution, review access and compliance answers were not part of these metadata edits.

This version has **no selected build** and was **not submitted for Apple review**. A new signed iOS build with the matching marketing version, normal release verification and Apple review are still required before these changes appear publicly. Do not confuse saved metadata with published metadata. Do not reuse an already-released build or create a placeholder release to bypass review.

## Follow-through and measurement

Local acceptance on 4 December: **81 Web tests**, TypeScript, optimized production build, all **28** public EN/TR built-HTML discovery checks and offline-pack generation passed. The production dependency audit reported zero known vulnerabilities after the patch. Desktop 1440×900 and phone 390×844 layouts were inspected in Brave. Both home pages reached a ready sky frame and retained the exact localized title after hydration; the Turkish mobile page had no horizontal overflow and linked to the verified App Store ID. The sidebar's iPhone/iPad action and unchanged Sky/Tonight/Calendar/My Notebook order were confirmed. This browser viewport check is not a new physical-device acceptance claim.

After the Web passes verification and is deployed, inspect the live title/canonical/schema, submit an ordinary recrawl request for the updated home and mobile pages through Search Console, and retain the actual provider result. Google's Indexing API is not a general-purpose indexing submission API. Existing sitemap submission and consent-gated analytics remain.

Compare the two exact brand queries using the same country/date/search-type filters after Google has recrawled. Track recorded impressions, clicks, click-through rate and brand recognition rather than promising a spelling or ranking change. Verify public store changes after Apple approval. Keep CNone Studio's product page and future public Play listing consistent with this identity when edited.

## Primary guidance

- [Google site names](https://developers.google.com/search/docs/appearance/site-names)
- [URL Inspection](https://support.google.com/webmasters/answer/9012289)
- [Search performance report](https://support.google.com/webmasters/answer/7576553)
- [Google-supported meta tags](https://developers.google.com/search/docs/crawling-indexing/special-tags)
- [Apple product-page guidance](https://developer.apple.com/app-store/product-page/)
- [Apple category guidance](https://developer.apple.com/app-store/categories/)
- [Next.js November security release](https://nextjs.org/blog/november-2026-security-release)
