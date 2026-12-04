import type {MetadataRoute} from 'next';
import {guides,reviewed} from '../lib/knowledge';
import {siteUrl} from '../lib/seo';
export default function sitemap():MetadataRoute.Sitemap{
 const paths=['','/library','/terms','/about','/mobile','/privacy',...guides.map(g=>`/library/${g.slug}`)];
 // Real public-copy changes have their own date; scientific guide review dates stay intact.
 const pageModified:Record<string,string>={'':'2026-12-04','/about':'2026-12-04','/mobile':'2026-12-04'};
 return paths.flatMap(path=>(['en','tr'] as const).map(lang=>({url:`${siteUrl}/${lang}${path}`,lastModified:pageModified[path]??reviewed,alternates:{languages:{en:`${siteUrl}/en${path}`,tr:`${siteUrl}/tr${path}`,'x-default':`${siteUrl}/en${path}`}}})));
}
