import {notFound} from 'next/navigation';
import DiscoveryShell from '../../../components/DiscoveryShell';
import {jsonLd,mobileSchema,pageMetadata,repositoryUrl} from '../../../lib/seo';
import {appStoreId,appStoreUrl,siteName} from '../../../lib/site-identity';
import {brand} from '../../../lib/brand';

export const dynamic='force-static';
export function generateStaticParams(){return [{lang:'en'},{lang:'tr'}];}
export async function generateMetadata({params}:{params:Promise<{lang:string}>}){
 const {lang}=await params;
 if(lang!=='en'&&lang!=='tr')notFound();
 return {...pageMetadata(lang,'/mobile',lang==='tr'?'Yörüngez | iPhone ve iPad için Gökyüzü Haritası':'Yorungez | Sky Map for iPhone & iPad',lang==='tr'?'Yörüngez’i App Store’dan indir. Ay’ı, gezegenleri ve yıldızları keşfet; gözlemini planla. Ücretsiz, reklamsız ve açık kaynak. Android yakında.':'Download Yorungez on the App Store. Find the Moon, planets and stars, and plan your observations. Free, ad-free and open source. Android coming soon.'),itunes:{appId:appStoreId}};
}
export default async function Page({params}:{params:Promise<{lang:string}>}){
 const {lang}=await params;
 if(lang!=='en'&&lang!=='tr')notFound();
 const tr=lang==='tr';
 const features=tr?[
  ['Telefonunu gökyüzüne çevir','Desteklenen cihazlarda sensörlerle baktığın yöndeki hesaplanan gökyüzünü keşfet. Ay, gezegenler, yıldızlar ve takımyıldızları seni bekliyor.'],
  ['Gözlem geceni planla','Bu Gece, olay takvimi ve 30 günlük gözlem planı bir arada. Hava tahmini mevcut olduğunda son 48 saatte bulut koşullarını da değerlendir.'],
  ['Keşiflerini yanında taşı','Web ve mobilde aynı doğrulanmış hesapla defterine ve e-posta hatırlatıcılarına eriş. Kişisel kayıtlar sunucuda tutulur; internet bağlantısı gerektirir.'],
  ['Çevrimdışı gökyüzü','Genel katalog ve gökyüzü hesaplamaları çevrimdışı çalışır. Hava durumu, güncel uydu verileri ve hesap hizmetleri bağlantı gerektirir.']
 ]:[
  ['Point your phone at the sky','On supported devices, sensors follow the calculated sky in the direction you are facing. Discover the Moon, planets, stars and constellations.'],
  ['Plan your observing night','Tonight, the event calendar and a 30-day observing plan work together. When forecasts are available, assess cloud conditions in the final 48 hours too.'],
  ['Keep your discoveries together','Use the same verified account on mobile and the Web to access your notebook and email reminders. Personal records stay on the server and need a connection.'],
  ['Explore the sky offline','The public catalogue and sky calculations work offline. Weather, updated satellite data and account services need a connection.']
 ];
 return <DiscoveryShell language={lang} path="/mobile">
  <script type="application/ld+json" dangerouslySetInnerHTML={{__html:jsonLd(mobileSchema(lang))}}/>
  <div className="discovery-mobile-hero">
   <img src={brand.app512.src} alt={siteName[lang]} width="128" height="128"/>
   <p className="discovery-eyebrow">{tr?'iPhone ve iPad · App Store’da':'iPhone & iPad · Available on the App Store'}</p>
   <h1>{tr?'Yörüngez ile gökyüzü yanında.':'Take your sky with Yorungez.'}</h1>
   <p className="discovery-lead">{tr?'Yörüngez (Yorungez), Ay’ı ve gezegenleri bulmanı, yıldızları tanımanı ve gözlemlerini planlamanı sağlayan astronomi uygulaması. Ücretsiz, reklamsız ve açık kaynak.':'Yorungez helps you find the Moon and planets, identify stars and plan your observations. Free, ad-free and open source.'}</p>
   <div className="discovery-download-actions">
    <a className="discovery-cta" href={appStoreUrl}>{tr?'App Store’dan indir':'Download on the App Store'} ↗</a>
    <a className="discovery-web-link" href={`/${lang}`}>{tr?'Tarayıcıda keşfet':'Explore in your browser'} ↗</a>
   </div>
   <p className="discovery-platform-status">{tr?'Android · Google Play’de yakında. Şimdilik tarayıcıdan ücretsiz kullanabilirsin.':'Android · Coming soon on Google Play. Explore for free in your browser today.'}</p>
  </div>
  <div className="discovery-grid">{features.map(([title,text])=><section className="discovery-card" key={title}><h2>{title}</h2><p>{text}</p></section>)}</div>
  <p>{tr?'Yön doğruluğu cihaz sensörlerine ve kalibrasyona bağlıdır. Hesaplanan konum, hava koşulları veya çıplak gözle görünürlük garantisi değildir.':'Pointing accuracy depends on device sensors and calibration. A calculated position is not a guarantee of clear weather or naked-eye visibility.'}</p>
  <p><a href={`/${lang}/about`}>{tr?'Bilimsel yaklaşımımız':'Our scientific approach'}</a> · <a href={repositoryUrl}>{tr?'Kaynak kodu ve katkı':'Source code & contributions'} ↗</a></p>
 </DiscoveryShell>;
}
