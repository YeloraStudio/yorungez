import type {Metadata} from 'next';
import {brand} from './brand';
import {appStoreUrl,siteName,type SiteLanguage} from './site-identity.ts';
export type {SiteLanguage} from './site-identity.ts';
export const siteUrl='https://yorungez.com';
export const repositoryUrl='https://github.com/YeloraStudio/yorungez';
export const siteDescription={
 en:'Explore the sky with Yorungez: find the Moon, planets and stars, and plan your observations. Free, ad-free and open source. Available on the Web and App Store.',
 tr:'Yörüngez ile Ay’ı, gezegenleri ve yıldızları bul; gözlemini planla. Ücretsiz, reklamsız ve açık kaynak gökyüzü haritası. Web’de ve App Store’da.'
};
export function pageMetadata(lang:SiteLanguage,path:string,title:string,description:string):Metadata{
 const url=`${siteUrl}/${lang}${path}`;
 return {title,description,alternates:{canonical:url,languages:{en:`${siteUrl}/en${path}`,tr:`${siteUrl}/tr${path}`,'x-default':`${siteUrl}/en${path}`}},
  openGraph:{type:'website',url,title,description,siteName:siteName[lang],locale:lang==='tr'?'tr_TR':'en_US',alternateLocale:[lang==='tr'?'en_US':'tr_TR'],images:[{url:`${siteUrl}/discovery/yorungez-social.png`,width:1200,height:630,alt:lang==='tr'?'Yörüngez — Gökyüzün. Keşiflerin.':'Yorungez — Your sky. Your discoveries.'}]},
  twitter:{card:'summary_large_image',title,description,images:[`${siteUrl}/discovery/yorungez-social.png`]}};
}
export function jsonLd(value:unknown){return JSON.stringify(value).replace(/</g,'\\u003c');}
export function siteSchema(lang:SiteLanguage){return {'@context':'https://schema.org','@graph':[
 {'@type':'Organization','@id':`${siteUrl}/#project`,name:'Yorungez',alternateName:'Yörüngez',url:siteUrl,logo:`${siteUrl}${brand.app512.src}`,sameAs:[repositoryUrl,appStoreUrl],description:'A free, ad-free, not-for-profit open-source astronomy project.'},
 {'@type':'WebSite','@id':`${siteUrl}/#website`,name:'Yorungez',alternateName:['Yörüngez','yorungez.com'],url:siteUrl,inLanguage:['en','tr'],publisher:{'@id':`${siteUrl}/#project`}},
 {'@type':'WebApplication','@id':`${siteUrl}/#web-app`,name:siteName[lang],alternateName:siteName[lang==='tr'?'en':'tr'],url:`${siteUrl}/${lang}`,applicationCategory:'EducationalApplication',operatingSystem:'Web',browserRequirements:'JavaScript and a modern browser; public offline pack available on supported browsers.',inLanguage:['en','tr'],isAccessibleForFree:true,description:siteDescription[lang],publisher:{'@id':`${siteUrl}/#project`}}
 ]};}
export function mobileSchema(lang:SiteLanguage){return {'@context':'https://schema.org','@type':'MobileApplication','@id':`${siteUrl}/#ios-app`,name:siteName[lang],alternateName:siteName[lang==='tr'?'en':'tr'],url:`${siteUrl}/${lang}/mobile`,installUrl:appStoreUrl,sameAs:appStoreUrl,applicationCategory:'EducationalApplication',operatingSystem:'iOS',inLanguage:['en','tr'],isAccessibleForFree:true,offers:{'@type':'Offer',price:'0',priceCurrency:'USD'},description:siteDescription[lang],publisher:{'@id':`${siteUrl}/#project`}};}
