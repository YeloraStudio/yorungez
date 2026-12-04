export type SiteLanguage = 'en' | 'tr';

// One project identity, with the Turkish spelling visible in the Turkish UI.
export const siteName = {en: 'Yorungez', tr: 'Yörüngez'} as const;
export const homeTitle = {
 en: 'Yorungez | Live Sky Map',
 tr: 'Yörüngez | Canlı Gökyüzü Haritası'
} as const;
export const appStoreId = '6831956323';
export const appStoreUrl = `https://apps.apple.com/app/id${appStoreId}`;
