# Documentation map

[Project overview (English)](../README.md) · [Türkçe](../README.tr.md)

Detailed product/delivery records are currently mostly Turkish. Newer decisions take precedence over historical package records. This index separates current scope, implementation evidence and pending acceptance.

## Product and delivery

- [2 November audit: full plan, remaining Web acceptance and the same-backend mobile goal](web-tamamlama-ve-ortak-backend-mobil-hedef.md)

- [Requirements / product vision](urun-gereksinimleri.md)
- [Roadmap](yol-haritasi.md) and [traceability](teslimat-izlenebilirligi.md)
- [Current local work order / deployment deferred by owner](yayin-oncesi-yerel-plan.md)
- [Decisions / open questions](kararlar.md)
- [Domain vocabulary](alan-sozlugu.md), [user tasks](kullanici-gorevleri.md), [UX flows](ux-akislari.md)
- [Historical project status](project-status-history.md)
- [Original requirements](arsiv/OpenSky_Proje_Gereksinimleri_UX_v1.md), preserved byte-for-byte

## Current implementation

- [Brand identity, Google indexing diagnosis, iOS availability and localized App Store metadata](brand-discovery.md)

- [Mobile cosmic launcher restoration and native startup artwork](mobile-launcher-splash-polish.md)

- [Native Tonight/Calendar, local time plus UTC, server email reminders and future push boundary](mobile-night-calendar-reminders.md)
- [Existing-brand native icons and English Google Play showcase/capture provenance](../data/store/google-play/en-US/README.md)

- [Native accounts, shared preferences, notebook, device defaults and working object navigation](mobile-account-integration.md)

- [Mobile open-source licensing and authorized source/API/Web publication](mobile-open-source-publication.md)

- [Mobile screen-awake, one-second discovery and visual polish](mobile-screen-awake-and-polish.md)

- [Immersive mobile discovery contract](mobile-immersive-discovery-plan.md) and [current implementation/evidence](mobile-immersive-discovery-evidence.md)

- [Mobile sky-first end-to-end plan](mobile-sky-first-plan.md) and [native implementation/evidence/open gates](mobile-sky-first-evidence.md)

- [Flutter Android/iOS foundation, reproducible setup and remaining gates](mobile-foundation.md)

- [Phone pointing, optional rear camera and physical acceptance](phone-sky-tracking.md)

- [Account language preference for Web/PWA and the shared mobile API](account-language-preference.md)

- [Collapsible object, location and time panels](collapsible-map-panels.md)

- [API structured logging, privacy and Portainer diagnostics](api-logging.md)

- [Native 4K panorama / bounded GPU fallback / source and 8K limits](yerel-4k-panorama.md)

- [Mobile card surface / Milky Way search / browser compass access and owner device report](mobil-kart-samanyolu-ve-pusula-erisim.md)

- [Sourced object photographs / card UX / domain-free S23 local preview](gok-cismi-gorselleri-ve-yerel-telefon-testi.md)

- [Deepen the shared glossary: bilingual search, stable term links and offline pages](sozluk-ve-terim-baglantilari.md)

- [Account spacing / live scientific calculations / current API inventory](canli-hesap-ve-veri-guncelligi.md)

- [Bilingual keyboard / account / date control audit, first package](iki-dil-klavye-denetimi.md)

- [Local PostgreSQL / key-ring recovery drill](yerel-yedek-geri-yukleme.md)

- [Brand integration / evidence](marka-logolari.md), [brand originals / exports / prompt](../data/branding/README.md)

- [Backend / identity](altyapi-ve-kimlik.md), [frontend setup](../src/Yorungez.Web/README.md)
- [Map / location / time](tam-ekran-harita-gelistirmesi.md), [natural rendering / compass](dogal-gorunum-ve-pusula.md)
- [Tonight / calendar / place names](gozlem-cizelgesi-ve-takvim.md)
- [Shared controls / sensor-free guidance](ortak-bilesenler-ve-sensorsuz-gozlem.md)
- [Accounts / server notebook](hesap-ve-sunucu-defteri.md)
- [Observations / saved places](gozlem-kayitlari-ve-kayitli-konumlar.md)
- [Account menu / public offline sky](hesap-menusu-ve-cevrimdisi-gokyuzu.md)
- [Email / default language](eposta-ve-varsayilan-dil.md), [localisation / terms](yerellestirme-ve-terimler.md)

## Scientific evidence and data

- [Scientific strategy](bilimsel-veri-stratejisi.md), [JPL comparison method](astronomi-denemesi.md)
- [Map / catalogue comparisons](harita-ve-katalog-denemesi.md)
- [Reference data / refresh instructions](../tests/ReferenceData/README.md)
- [Catalogue provenance](../data/catalog/README.md), [events](../data/events/README.md), [places](../data/places/README.md)
- [Physical GPS / compass acceptance protocol (pending)](cihaz-konum-pusula-dogrulamasi.md)

## Research

- [Flutter Android/iOS research library: architecture, stack, native sensors/camera, rendering, scientific data, offline/API, UX and distribution](research/mobile/README.md) — K-048 confirmed product direction, ten English catalogues, source register, 28-package metadata snapshot and unrun validation experiments.
- [4 November 2026: Stellarium Mobile / SkyView Lite comparison, sensors, privacy and Yorungez recommendations](arastirma-stellarium-skyview-2026-11-04.md) — source research; competitor physical testing and product decisions remain separate.

## Architecture decisions

- [0001: first technical foundation](adr/0001-teknik-temel-ve-ilk-dikey-akis.md)
- [0002: modular foundation, CQRS, licences](adr/0002-moduler-temel-cqrs-ve-lisanslar.md)
- [0004: initial map / bright catalogue](adr/0004-ilk-harita-ve-parlak-katalog.md)
- [0010: account-required server notebook](adr/0010-hesap-zorunlu-defter-ve-sunucu-kayitlari.md)
- [0011: observations / saved places](adr/0011-gozlem-kaydi-ve-kayitli-konumlar.md)
- [0012: account menu / names](adr/0012-hesap-menusu-ve-ad-soyad.md)
- [0013: public PWA package](adr/0013-genel-gokyuzu-pwa-ve-cevrimdisi-paket.md)
- [0014: Apache-2.0 / public publication](adr/0014-acik-kaynak-yayin-ve-apache-2.md)

- [Responsive / sensor / PWA acceptance preparation](responsive-cihaz-ve-pwa-kabulu.md) and [phone session card](telefon-kabul-oturumu.md)
- [0015: responsive / sensor / PWA acceptance](adr/0015-responsive-sensor-ve-pwa-kabulu.md)

## Publication

- [Publication review / limits](open-source-publication.md)
- [Contribution guide](../CONTRIBUTING.md), [security reporting](../SECURITY.md)
- [Code licence](../LICENSE), [NOTICE](../NOTICE), [third-party licences](../THIRD_PARTY_NOTICES.md)

- [Ubuntu/Portainer + Traefik: API and Web deployment preparation](../deploy/README.md)
