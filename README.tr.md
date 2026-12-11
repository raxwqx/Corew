<p align="center">
  <img src="docs/assets/banner.png" alt="Corew — yerel müzik çalar" width="100%">
</p>

<h3 align="center">Müziğin senin. Çevrimdışı. Yanında.</h3>

<p align="center">
  Kendi dosyalarını çalan, siyah–gümüş, Spotify benzeri bir iPhone müzik çaları —
  reklamsız, hesapsız, takipsiz ve ağ kodu olmadan.
</p>

<p align="center">
  <a href="#ekran-görüntüleri">Ekran görüntüleri</a> ·
  <a href="#özellikler">Özellikler</a> ·
  <a href="#tasarım-dili">Tasarım</a> ·
  <a href="#hızlı-başlangıç">Hızlı başlangıç</a> ·
  <a href="#trollstore-ile-kurulum">Kurulum</a> ·
  <a href="#kendi-müziğini-içe-aktar">İçe aktarma</a> ·
  <a href="README.md">English</a>
</p>

<p align="center">
  <a href="https://github.com/raxwqx/Corew/actions/workflows/ios.yml">
    <img src="https://img.shields.io/badge/build-Actions-C9CDD4?style=flat-square&labelColor=111114&logo=github&logoColor=050506" alt="GitHub Actions derlemesi">
  </a>
  <a href="https://github.com/raxwqx/Corew/actions/workflows/screenshot.yml">
    <img src="https://img.shields.io/badge/ekran%20g%C3%B6r%C3%BCnt%C3%BCs%C3%BC-otomatik-AEB4BD?style=flat-square&labelColor=111114&logo=github&logoColor=050506" alt="Otomatik ekran görüntüleri">
  </a>
  <img src="https://img.shields.io/badge/iOS-15.0%2B-F2F4F7?style=flat-square&labelColor=111114&logo=apple&logoColor=050506" alt="iOS 15+">
  <img src="https://img.shields.io/badge/TrollStore-haz%C4%B1r-AEB4BD?style=flat-square&labelColor=111114" alt="TrollStore ile kurulabilir">
  <img src="https://img.shields.io/badge/Apple%20ID-gerekmez-C9CDD4?style=flat-square&labelColor=111114" alt="TrollStore ile Apple ID gerekmez">
  <img src="https://img.shields.io/badge/Swift-5.0-C9CDD4?style=flat-square&labelColor=111114&logo=swift&logoColor=050506" alt="Swift 5">
  <img src="https://img.shields.io/badge/UI-SwiftUI-AEB4BD?style=flat-square&labelColor=111114&logo=swift&logoColor=050506" alt="SwiftUI">
  <img src="https://img.shields.io/badge/lisans-MIT-C9CDD4?style=flat-square&labelColor=111114" alt="MIT">
</p>

---

Corew, iPhone 7 ve iOS 15 veya üstünü çalıştıran tüm iPhone'lar için **yerel öncelikli bir
müzik çalar**. Sahip olduğun ses dosyalarını — kendi YouTube yüklemelerini, satın aldığın
parçaları veya Creative Commons müzikleri — içe aktarır ve hızlı, dokunmatik, Spotify'dan
ilham alan bir arayüzle çevrimdışı çalar.

Katalog yok, giriş ekranı yok, öneri motoru yok, analiz yok. Uygulamada **hiç ağ kodu
bulunmaz**. Kitaplığın uygulamanın Belgeler klasöründeki bir JSON dosyasında yaşar ve
cihazdan hiç ayrılmaz.

> **Durum:** `0.2.1` — günlük çevrimdışı dinleme için hazır; artık ayarlar sekmesi,
> üç dilli arayüz (Türkçe · English · Русский), uyku zamanlayıcısı, kuyruk görünümü,
> sık çalınanlar rafı ve uygulama klasörüne atılan müziklerin otomatik alınması var. Her
> push'ta derleniyor ve test ediliyor.
> **[TrollStore ile kalıcı olarak kurulur](#trollstore-ile-kurulum)** — Apple ID yok, 2FA
> yok, 7 gün sınırı yok. Ücretsiz Apple ID ile AltStore/Sideloadly üzerinden de kurulabilir;
> o yöntemde imza **7 günde bir** yenilenmelidir.

## 0.2.1'de yeni neler var?

- **Klasörden alma** — ses dosyalarını **Dosyalar → iPhone'um → Corew → Music** (veya bir
  alt klasöre) kopyala; uygulama bir sonraki açılışta onları kitaplığa ekler. İçe aktarma
  ekranını kullanmana gerek yok.
- **Tek kayıt** — bulunan şarkıların tamamı `library.json`'a tek seferde yazılır; 60
  şarkılık bir klasör diski yormaz.

## 0.2.0'da yeni neler var?

- **Ayarlar sekmesi** — dil, uyku zamanlayıcısı, kitaplık istatistikleri, içe aktarma
  rehberi, gizlilik ve kitaplık sıfırlama tek yerde.
- **Türkçe · English · Русский** — arayüzün tamamı yerelleştirildi; İngilizce ve Rusça
  çoğul biçimler doğru. *Sistem* iPhone dilini takip eder, dil uygulama içinden anında
  değişir.
- **Uyku zamanlayıcısı** — 15, 30, 45 veya 60 dakika sonra ya da şarkı bitince çalmayı
  durdurur. Hem çalar menüsünden hem Ayarlar'dan kullanılabilir.
- **Kuyruk görünümü** — sıradaki şarkıları gör, herhangi birine dokunup ona geç.
- **Sık çalınanlar** — Corew artık çalma sayılarını kaydeder ve Ana Sayfa'da bir
  *Sık çalınanlar* rafı gösterir.
- **Yağ gibi geçişler** — kayan metalik sekme hapı, eşleşen geometri filtre vurgusu;
  sekmeler, arama durumları ve kitaplık filtreleri arasında yumuşak geçişler.

## İçindekiler

- [0.2.1'de yeni neler var?](#021de-yeni-neler-var)
- [0.2.0'da yeni neler var?](#020da-yeni-neler-var)
- [Neden Corew?](#neden-corew)
- [Ekran görüntüleri](#ekran-görüntüleri)
- [Özellikler](#özellikler)
- [Diller](#diller)
- [Tasarım dili](#tasarım-dili)
- [Nasıl çalışır?](#nasıl-çalışır)
- [Gereksinimler](#gereksinimler)
- [Hızlı başlangıç](#hızlı-başlangıç)
- [Derleme ve test](#derleme-ve-test)
- [CI/CD ve imzasız IPA](#cicd-ve-imzasız-ipa)
- [TrollStore ile kurulum](#trollstore-ile-kurulum)
- [Ücretsiz Apple ID ile kurulum](#ücretsiz-apple-id-ile-kurulum)
- [Kendi müziğini içe aktar](#kendi-müziğini-içe-aktar)
- [Desteklenen dosyalar](#desteklenen-dosyalar)
- [Veriler ve gizlilik](#veriler-ve-gizlilik)
- [Proje yapısı](#proje-yapısı)
- [Testler](#testler)
- [Yol haritası](#yol-haritası)
- [SSS](#sss)
- [Yasal not](#yasal-not)
- [Katkı](#katkı)
- [Lisans](#lisans)

## Neden Corew?

Çoğu müzik uygulaması, çalar kılığına girmiş birer akış servisidir. Corew tam tersini
yapar: **kitaplık senin, çalar yerel, hiçbir şey kiralık değil**.

- **Dosyalar senin.** Bir albümü bir kez içe aktar; uçakta, tünelde veya SIM kartı
  çıkarılmışken çalsın.
- **Bilgiler senin.** Başlık, sanatçı, albüm ve kapak sunucudan değil, doğrudan dosyanın
  içinden okunur.
- **Deneyim senin.** Şarkı arasında reklam yok, otomatik yükseltme yok, hesap silinme
  riski yok, "bu şarkı artık kullanılamıyor" yok.
- **Gizlilik senin.** Analiz SDK'sı, çökme raporlayıcı, hesap veya ağ izni yok.

Corew bilinçli olarak küçüktür. Uygulamanın tamamı birkaç SwiftUI ekranı, tek bir JSON
deposu, tek bir AVPlayer sarmalayıcısı ve tek bir içe aktarma hattından oluşur.

## Ekran görüntüleri

> iPhone SE (3. nesil) simülatöründe yakalandı — iPhone 7 ile aynı 750 × 1334 tuvali —
> Corew'un yerleşik demo modu kullanılarak.

| Ana Sayfa | Arama | Şimdi Çalıyor |
| :---: | :---: | :---: |
| <img src="docs/screenshots/tr/home.png" width="230" alt="Ana sayfa"> | <img src="docs/screenshots/tr/search.png" width="230" alt="Arama ekranı"> | <img src="docs/screenshots/tr/player.png" width="230" alt="Şimdi çalıyor ekranı"> |
| Selamlama, hızlı erişim, son eklenenler, sık çalınanlar, çalma listeleri ve albümler. | Yerel arama ve kitaplığa açılan kısayollar. | Bulanık kapak ışıması, metalik kontroller ve sarma. |

| Kitaplık | İçe Aktarma | Arama Sonuçları |
| :---: | :---: | :---: |
| <img src="docs/screenshots/tr/library.png" width="230" alt="Kitaplık ekranı"> | <img src="docs/screenshots/tr/import.png" width="230" alt="İçe aktarma ekranı"> | <img src="docs/screenshots/tr/results.png" width="230" alt="Arama sonuçları"> |
| Şarkılar, albümler, sanatçılar ve çalma listeleri tek ekranda. | YouTube Studio'dan cihaza üç adımlı rehber. | Başlık, sanatçı veya albüme göre anında sonuç. |

<p align="center">
  <img src="docs/screenshots/tr/settings.png" width="230" alt="Dil seçici içeren Ayarlar ekranı">
  <br/>
  <sub><b>Ayarlar</b> — dil, uyku zamanlayıcısı, kitaplık istatistikleri ve gizlilik bir arada.</sub>
</p>

## Özellikler

### Dinleme

- **AVPlayer tabanlı motor** — gerçek kuyruk, ileri/geri, sarma, karıştır ve tekrar
  (kapalı / tümü / tek şarkı).
- **Arka plan sesi** — uygulama arka plana alınsa da ekran kilitlense de çalmaya devam eder.
- **Kilit ekranı ve Kontrol Merkezi** — kapak, başlık, sanatçı, süre ve uzaktan komutlar
  `MPNowPlayingInfoCenter` üzerinden yayınlanır.
- **Mini çalar** — her sekmede seninle gelir; dokununca tam ekran çalara açılır.
- **Kuyruk görünümü** — sıradaki şarkıları gör ve herhangi birine atla.
- **Uyku zamanlayıcısı** — 15/30/45/60 dakika sonra veya şarkı bitince duraklat.
- **Sarma** — canlı gümüş topuz ve eş aralıklı (monospaced) süre etiketleri.
- **Videoyu tanıyan oynatma** — indirilen MP4/MOV dosyasının sesi içe aktarma sırasında
  `.m4a` olarak çıkarılır ve çalınır.

### Kitaplık

- **Dosyalar'dan içe aktarma** — sistem dosya seçiciyle çoklu seçim.
- **Klasörden alma** — **Dosyalar → iPhone'um → Corew → Music** (veya alt klasör) içine
  kopyalanan ses dosyaları bir sonraki açılışta kitaplıkta görünür; böylece klasörün
  tamamını tek seferde atabilirsin.
- **Metadata ve kapak çıkarma** — AVFoundation ile ID3/iTunes etiketlerinden.
- **Zarif yedek plan** — eksik etiketler dosya adına, eksik kapak metalik yer tutucuya
  dönüşür.
- **Şarkılar, albümler, sanatçılar ve çalma listeleri** otomatik gruplanır.
- **Favoriler** — uygulama kapanıp açılsa da kalıcı.
- **Çalma listeleri** — oluştur, yeniden adlandır, sil, şarkı ekle ve çıkar.
- **Sık çalınanlar** — çalma sayıları ve kendi dinleme geçmişinden Ana Sayfa rafı.
- **Yerel arama** — başlık, sanatçı ve albümde büyük/küçük harf duyarsız.
- **Ayarlar sekmesi** — dil, uyku zamanlayıcısı, şarkı/liste sayısı, toplam süre, disk
  kullanımı, içe aktarma rehberi, gizlilik notları ve kitaplık sıfırlama.
- **Kitaplığı sıfırla** — kopyalanan dosyaları, kapakları ve JSON anlık görüntüsünü siler.

### Mühendislik

- **Tasarımı gereği iOS 15 uyumlu** — `NavigationStack` yok, SwiftData yok,
  `ContentUnavailableView` yok, `ShareLink` yok, `Grid` yok.
- **XcodeGen** — `.xcodeproj` dosyası `project.yml`'den üretilir; birleştirmelerde
  `project.pbxproj` kavgası yaşanmaz.
- **GitHub Actions CI** — her push'ta bir iPhone simülatöründe testler ve imzasız IPA.
- **Ekran görüntüsü otomasyonu** — demo modu kurgusal şarkılar ekler ve Mac olmadan
  ekranları yakalar.
- **18 birim testi** — kalıcılık, arama, albümler, favoriler, çalma listeleri, dinleme
  geçmişi, klasör tarama ve biçimlendirme.
- **Üçüncü taraf bağımlılık yok** — yalnızca SwiftUI, AVFoundation, MediaPlayer ve UIKit.

## Diller

Arayüz üç dilde gelir ve iPhone'u otomatik takip edebilir:

| Dil | Kod | Notlar |
| --- | :---: | --- |
| Türkçe | `tr` | Varsayılan geliştirme dili; sayılardan sonra çoğul eki yok |
| English | `en` | Tekil/çoğul biçimler (“1 song”, “12 songs”) |
| Русский | `ru` | Tam Rusça çoğul kuralları (трек · трека · треков) |
| Sistem | — | iPhone dilini takip eder, bulunamazsa İngilizceye düşer |

**Ayarlar → Dil / Language** bölümünden değiştir. Değişiklik anında uygulanır — yeniden
başlatma, yeniden yükleme veya oynatmanın kesilmesi yok.

## Tasarım dili

<img src="docs/assets/icon.png" align="right" width="150" alt="Corew uygulama simgesi">

**Siyah metal, gümüş ışık.** Corew'un arayüzü katmanlı siyaha yakın yüzeyler, fırçalanmış
gümüş geçişler, ince çizgiler ve tek bir parlak vurgudan oluşur: müziğin kendisi.

Uygulama simgesi, fırçalanmış metalden kesilmiş gümüş bir **C**; plak benzeri halkalar ve
ince çapraz bir damarla çevrili. [`scripts/make_icon.py`](scripts/make_icon.py) tarafından
kodla üretilir, böylece 1024 × 1024 ana dosya her zaman yeniden oluşturulabilir.

| Belirteç | Hex | Görev |
| --- | --- | --- |
| `background` | `#050506` | Uygulama tuvali, derin siyah |
| `surface` | `#111114` | Kartlar, haplar, mini çalar |
| `surfaceElevated` | `#1A1A1F` | Aktif satırlar ve menüler |
| `silver` | `#C9CDD4` | Varsayılan simge ve kontrol tonu |
| `silverBright` | `#F2F4F7` | Aktif durum, vurgular |
| `silverDim` | `#7A7F88` | İkincil metin, pasif kontroller |
| `stroke` | `#FFFFFF14` | 1 px cam kenarlıklar |
| `danger` | `#FF5A5A` | Yalnızca yıkıcı işlemler |

**Tipografi.** Arayüz Apple'ın sistem yazı tipini (SF Pro) kullanır; her iPhone'da yerel
hisseder. Büyük başlıklar kalın ve sıkı, metadata küçük ve sakin, tüm süreler eş aralıklı
rakamlarla yazılır — böylece oynatma sırasında sayılar titremez. `ŞİMDİ ÇALIYOR` gibi
büyük harfli mikro etiketler hassas bir cihaz hissi için geniş harf aralığı kullanır.

**Hareket.** Düğmeler basıldığında `0.96` ölçeğine küçülür ve hafifçe solar, taşıma
kontrollerine hafif dokunsal geri bildirim eşlik eder, kapak görseli tam ekran çalarda
arkasına renk uyumlu bulanık bir ışıma bırakır. Sekmeler ve kitaplık filtreleri seçimler
arasında kayan eşleşen geometrili metalik bir hap kullanır; sayfa, arama ve filtre
geçişleri hafif bir ölçekle birlikte yumuşakça çapraz solar. Metalik geçiş dört gümüş
duraktan katmanlanır; asla düz gri değildir.

## Nasıl çalışır?

```mermaid
flowchart LR
    A[Dosyalar / iCloud Drive] --> B[ImportService]
    B --> C{Video parçası var mı?}
    C -- evet --> D[AVAssetExportSession<br/>yalnızca ses .m4a]
    C -- hayır --> E[Ses dosyasını kopyala]
    D --> F[MetadataReader<br/>başlık · sanatçı · albüm · kapak]
    E --> F
    F --> G[LibraryStore<br/>library.json]
    G --> H[SwiftUI ekranları]
    H --> I[PlayerEngine<br/>AVPlayer + kuyruk]
    I --> J[Kilit ekranı<br/>Kontrol Merkezi]
```

| Katman | Sorumluluk |
| --- | --- |
| `ImportService` | Güvenlik kapsamlı dosya erişimi, video → ses çıkarma, kopyalama, hata raporu |
| `MetadataReader` | Eşzamansız AVAsset metadata ve gömülü kapak yükleme |
| `LibraryStore` | Bellekteki kitaplık, arama, gruplama, çalma listeleri, JSON kalıcılığı |
| `PlayerEngine` | Kuyruk, oynatma durumu, karıştır/tekrarla, uzaktan komutlar, şimdi çalıyor bilgisi |
| `ArtworkCache` | Satırlar, kartlar ve çalar arasında paylaşılan çözülmüş kapak önbelleği |
| `Theme` | Renkler, metalik geçişler, düğme stili, süre biçimlendirme |

Kitaplık anlık görüntüsü ISO-8601 tarihli ve sıralı anahtarlı düz JSON'dur; incelemesi,
yedeklemesi ve taşınması kolaydır.

## Gereksinimler

| Öğe | Değer |
| --- | --- |
| Cihaz | iPhone 7 veya herhangi bir iPhone |
| iOS | **15.0 – 15.8.8** desteklenir (daha yeni iOS da çalışır) |
| Derleme makinesi | Xcode yüklü macOS **veya** GitHub Actions (Mac gerekmez) |
| Proje üretici | [XcodeGen](https://github.com/yonaskolb/XcodeGen) |
| Dil | Swift 5 / SwiftUI |
| Kurulum | **TrollStore** — kalıcı, Apple ID yok, süre sınırı yok (iOS 14.0–16.6.1 / 17.0) |
| Kurulum (alternatif) | AltStore veya Sideloadly ile ücretsiz Apple ID — 7 günlük imza |
| Bağımlılıklar | Yok |

## Hızlı başlangıç

```bash
git clone https://github.com/raxwqx/Corew.git
cd Corew

brew install xcodegen
xcodegen generate

open Corew.xcodeproj
```

Xcode'da **Corew** şemasını seç, bir iPhone simülatörü belirle ve **Run**'a bas.

> Üretilen `Corew.xcodeproj` bilinçli olarak git'e eklenmez. `project.yml` değiştikten veya
> yeni dosya eklendikten sonra `xcodegen generate` çalıştır.

## Derleme ve test

```bash
# Projeyi üret
xcodegen generate

# Birim testlerini simülatörde çalıştır
# (`xcodebuild -showdestinations` ile kurulu bir iPhone simülatörü seç)
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test

# Gerçek cihaz için derle (imzasız)
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
```

## CI/CD ve imzasız IPA

İki GitHub Actions iş akışı, yerel Mac olmadan projeyi sağlıklı tutar:

| İş akışı | Tetikleyici | Çıktı |
| --- | --- | --- |
| [`ios.yml`](.github/workflows/ios.yml) | push, pull request, manuel | kullanılabilir bir iPhone simülatöründe 18 test, imzasız IPA derlemesi, `Corew-unsigned-ipa` yüklemesi |
| [`screenshot.yml`](.github/workflows/screenshot.yml) | manuel | Uygulamayı derler, demo kitaplığını açar ve ekranları `corew-screenshots` olarak yakalar |

Son IPA'yı indirmek için:

1. **Actions → iOS → son çalışma** sayfasını aç.
2. **Artifacts** bölümüne in ve **Corew-unsigned-ipa** dosyasını indir.
3. Arşivi aç; `Corew-unsigned.ipa` hazır.

Artifact bilinçli olarak imzasızdır: TrollStore dosyayı olduğu gibi kurar, Apple ID
kullanan yöntemler ise imzalamayı kendi bilgisayarında yapar. Depoda sertifika, sağlama
profili veya gizli anahtar tutulmaz.

## TrollStore ile kurulum

**Apple ID yok, 2FA yok, 7 gün sınırı yok.** TrollStore uygulamayı cihazın kendisinde
kalıcı bir sertifikayla imzalar; Corew sen silene kadar çalışır.

TrollStore 2, iOS **14.0 – 16.6.1 ve 17.0** sürümlerini destekler (birkaç 14.x sürümü
yama gerektirir). Kendi iOS sürümün için <https://github.com/opa334/TrollStore> sayfasına bak.

1. [En son sürümden](https://github.com/raxwqx/Corew/releases/latest)
   `Corew-unsigned.ipa` dosyasını indir; ya da doğrudan bağlantıyı telefonda aç:
   <https://github.com/raxwqx/Corew/releases/latest/download/Corew-unsigned.ipa>
2. **TrollStore**'u aç, sağ üstteki **+** (*Install IPA File*) düğmesine bas ve indirdiğin
   dosyayı seç. Ya da: **Dosyalar → iPhone'um → İndirilenler → `Corew-unsigned.ipa` →
   Paylaş → TrollStore**.
3. **Install** / **Install Permanently** → **Install**. Uygulama ana ekranda görünür.
4. Corew'u aç ve dosyalarını içe aktar.

Notlar:

- **IPA'yı önce imzalama.** TrollStore imzasız dosyayı olduğu gibi kurar ve kendi
  yetkilerini uygular; **Ayarlar**'da güvenilmesi gereken bir geliştirici sertifikası yoktur.
- **Güncelleme kitaplığını korur.** Yeni IPA'yı eski uygulamanın üzerine kur; paket
  kimliği `app.styx.corew` olarak kaldığı için Belgeler klasörü silinmez.
- Paylaş menüsünde TrollStore görünmüyorsa o cihazda TrollStore kurulu değildir; önce onu
  kur (desteklenen açıklar için kendi deposuna bak).

## Ücretsiz Apple ID ile kurulum

Linux, Windows veya macOS bilgisayar, USB kablosu ve ücretsiz bir Apple ID gerekir.
AltServer-Linux ve Sideloadly dahil ayrıntılı adımlar
[`docs/INSTALL.md`](docs/INSTALL.md) içinde.

**Kısa yol:**

1. [En son sürümden](https://github.com/raxwqx/Corew/releases/latest)
   `Corew-unsigned.ipa` dosyasını indir.
2. Bilgisayarına **AltStore** (AltServer-Linux ile) veya **Sideloadly** kur.
3. iPhone'u bağla, bilgisayara güven, IPA'yı Apple ID'nle imzala.
4. iPhone'da **Ayarlar → Genel → VPN ve Cihaz Yönetimi** bölümünden geliştirici
   sertifikasına güven.
5. Corew'u aç ve dosyalarını içe aktar.
6. Her **7 günde bir** yeniden imzala — bu uygulamanın değil, ücretsiz Apple ID'nin sınırı.
   Bu sınırı hiç yaşamamak için TrollStore ile kur.

Her iki yöntemde de uygulama **Dosyalar → iPhone'umda → Corew** altında görünür; müzikleri
içe aktarma ekranını kullanmadan doğrudan bu klasöre de atabilirsin.

## Kendi müziğini içe aktar

Corew hiçbir şey indirmez. Kendi yüklemelerini YouTube Studio'dan dışa aktar, ardından
orijinal dosyayı içe aktar.

1. <https://studio.youtube.com> adresini aç ve giriş yap.
2. **İçerikler** sayfasına git.
3. **Kendi** yüklemelerinden birinin üzerine gel → **⋮ → İndir**.
4. Orijinal kaliteyi seç ve dosyayı **Dosyalar** veya **iCloud Drive**'a kaydet
   (AirDrop, iCloud, USB veya tarayıcı indirmesi hepsi çalışır).
5. Corew'da **+** (veya **Müzik ekle**) → **Dosya seç**.
6. Bir veya birden fazla dosya seç ve ilerleme çubuğunu bekle.
7. Şarkı **Kitaplık → Şarkılar** altında görünür ve hemen çevrimdışı çalar.

İndirme seçeneği yoksa **Google Takeout → YouTube ve YouTube Music** ile veri talep et;
kendi yüklemelerin arşive dahil edilir.

Yalnızca **kendi yüklediğin veya sahip olduğun** içeriği aktar. Bkz.
[Yasal not](#yasal-not).

## Desteklenen dosyalar

| Tür | Biçimler | Corew ne yapar? |
| --- | --- | --- |
| Ses | MP3, M4A/AAC, ALAC, WAV, AIFF, FLAC, CAF | Dosyayı uygulamaya kopyalar ve AVPlayer ile çalar |
| Video | MP4, MOV, M4V | Ses parçasını küçük bir `.m4a` dosyasına çıkarır; başarısız olursa orijinali kopyalar |
| Desteklenmez | WebM/Opus, OGG/Vorbis, DRM korumalı dosyalar | İçe aktarmadan önce M4A veya MP3'e dönüştür |

Gömülü metadata varsa okunur. Dosyada başlık, sanatçı, albüm veya kapak yoksa Corew dosya
adına ve metalik bir yer tutucuya geri döner.

## Veriler ve gizlilik

Her şey cihazda kalır:

```
Documents/
  Music/           kopyalanan ses dosyaları
  Artwork/         çıkarılan kapak görselleri
  library.json     şarkılar, çalma listeleri, favoriler, tarihler
```

- **Ağ kodu yok** — uygulama hiçbir URL oturumu oluşturmaz.
- **Analiz, reklam, hesap veya üçüncü taraf SDK yok.**
- **Bulut eşitlemesi yok** — yedekleme Finder, iCloud Yedekleme veya Dosyalar uygulaması
  aracılığıyla senin tercihine bağlı.
- **Bir şarkıyı silmek** kopyalanan ses dosyasını, kapağını ve çalma listesi bağlantılarını
  kaldırır.
- **Kitaplığı sıfırlamak** yukarıdakilerin tümünü ve JSON anlık görüntüsünü siler.

`UIFileSharingEnabled` açık olduğu için klasörü Finder veya Dosyalar uygulamasından
inceleyip yedekleyebilirsin.

## Proje yapısı

```
Corew/
  App/            Giriş noktası, kök sekmeler, yönlendirici, mini çalar
  Models/         Track, Playlist, AlbumGroup, ArtistGroup, anlık görüntü
  Services/       LibraryStore, ImportService, MetadataReader, PlayerEngine,
                  ArtworkCache, LibraryPaths, LocalizationManager, DemoMode
  Theme/          Renkler, metalik geçişler, hareket, ortak düğme stili, biçimlendirme
  Views/          Ana sayfa, arama, kitaplık, koleksiyon ve detay ekranları,
                  çalar, kuyruk, içe aktarma sayfası, ayarlar
  Resources/      Info.plist, varlık kataloğu, uygulama simgesi,
                  tr/en/ru Localizable.strings
CorewTests/       Kitaplık deposu için XCTest paketi
docs/
  INSTALL.md      TrollStore, yükleme ve YouTube dışa aktarma için adım adım rehber
  assets/         README banner'ı ve simge görseli
  screenshots/    README'de kullanılan demo ekran görüntüleri
scripts/
  make_icon.py    1024 × 1024 uygulama simgesini üretir
  make_banner.py  README banner'ını üretir
.github/
  workflows/      Derleme, test, IPA ve ekran görüntüsü otomasyonu
project.yml       XcodeGen proje tanımı
```

## Testler

`CorewTests/` her push'ta çalışan 18 test içerir:

- şarkı ekleme, kalıcılaştırma ve yeniden yükleme;
- favori açma/kapatma ve sıralama;
- çalma listesi oluşturma, doğrulama, yinelenen engelleme, yeniden adlandırma, silme ve çıkarma;
- albüm gruplama;
- başlık, sanatçı ve albümde büyük/küçük harf duyarsız arama;
- şarkı silmenin çalma listesi bağlantılarını temizlemesi;
- sık çalınanlar sıralaması ve dinleme geçmişi zaman damgaları;
- çalma geçmişi olmayan 0.1.0 anlık görüntüsünün yükseltilmesi;
- boş kitaplık davranışı ve yerelleştirilmiş süre biçimlendirme;
- klasör tarama: alt klasörler, desteklenen uzantılar ve zaten aktarılmış dosyalar;
- şarkıları tek anlık görüntü yazımıyla toplu ekleme.

```bash
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## Yol haritası

| Durum | Öğe |
| :---: | --- |
| ✅ | JSON kalıcılığıyla yerel kitaplık |
| ✅ | Dosyalar'dan içe aktarma, metadata ve kapak çıkarma |
| ✅ | Oynatma kuyruğu, karıştır, tekrarla, arka plan sesi, kilit ekranı kontrolleri |
| ✅ | Çalma listeleri, favoriler, albümler, sanatçılar ve yerel arama |
| ✅ | Türkçe / English / Русский arayüz ve anında dil değişimi |
| ✅ | Uyku zamanlayıcısı ve kitaplık paneliyle ayarlar sekmesi |
| ✅ | Kuyruk görünümü ve sık çalınanlar rafı |
| ✅ | Demo modu ve otomatik ekran görüntüsü yakalama |
| ✅ | GitHub Actions testleri ve imzasız IPA |
| 🔜 | Kuyruğu sürükleyerek sıralama |
| 🔜 | Ekolayzer ve oynatma hızı |
| ✅ | Corew klasörüne atılan dosyaların otomatik alınması |
| 💡 | Kayıpsız kapak önbelleği ve daha akıllı derleme gruplama |

## SSS

<details>
<summary><strong>Corew bir YouTube Music istemcisi mi?</strong></summary>

Hayır. Corew'un YouTube entegrasyonu ve ağ kodu yoktur. Yalnızca YouTube Studio'dan kendin
dışa aktardığın veya zaten sahip olduğun dosyaları çalar.
</details>

<details>
<summary><strong>Spotify veya Apple Music indirmelerini içe aktarabilir miyim?</strong></summary>

Hayır. Bu dosyalar DRM korumalıdır ve kendi uygulamaları dışında çalınamaz. Corew sahip
olduğun DRM'siz dosyaları destekler.
</details>

<details>
<summary><strong>Corew'u TrollStore ile kurabilir miyim?</strong></summary>

Evet, iOS sürümün destekleniyorsa en iyi yöntem bu. En son sürümden
`Corew-unsigned.ipa` dosyasını indir, TrollStore ile aç ve **Install**'a bas. TrollStore
uygulamayı cihazda kalıcı olarak imzalar: **Apple ID yok, 2FA yok, 7 günde bir yenileme
yok, 3 uygulama sınırı yok**. İmzasız IPA tam olarak TrollStore'un beklediği dosyadır —
önceden imzalamana gerek yok.
</details>

<details>
<summary><strong>Uygulama neden 7 gün sonra açılmıyor?</strong></summary>

Yalnızca ücretsiz Apple ID ile yapılan kurulumlar süresi dolduğu için kapanır: Apple bu
uygulamaları 7 gün imzalar, AltStore veya Sideloadly ile yeniden imzalarsın ve kitaplığın
olduğu gibi kalır. **TrollStore** ile yapılan kurulum hiçbir zaman süresi dolmaz.
</details>

<details>
<summary><strong>İnternet olmadan çalışır mı?</strong></summary>

Evet, kalıcı olarak. İçe aktarma sonrasında hiçbir ağ bağlantısı gerekmez.
</details>

<details>
<summary><strong>Dosyalarım nerede saklanıyor?</strong></summary>

Uygulamanın Belgeler klasöründe (`Music/`, `Artwork/`, `library.json`). **Dosyalar →
iPhone'umda → Corew** altından görebilirsin.
</details>

<details>
<summary><strong>FLAC destekliyor mu?</strong></summary>

Evet, iOS 11+ üzerinde AVFoundation aracılığıyla. OGG/Vorbis ve WebM/Opus desteklenmez;
önce M4A veya MP3'e dönüştür.
</details>

<details>
<summary><strong>Uygulama dilini değiştirebilir miyim?</strong></summary>

Evet. **Ayarlar → Dil / Language** bölümünden *Sistem*, *Türkçe*, *English* veya *Русский*
seç. *Sistem* iPhone dilini takip eder; açık seçimler uygulamayı yeniden başlatmadan ve
oynatmayı kesmeden anında uygulanır.
</details>

<details>
<summary><strong>Uyku zamanlayıcısı arka planda çalışır mı?</strong></summary>

Evet. Uygulama arka plandayken veya ekran kilitliyken hem oynatma hem zamanlayıcı çalışmaya
devam eder; süre bitince oynatma duraklar.
</details>

<details>
<summary><strong>iOS 16, 17 veya 18'de kullanabilir miyim?</strong></summary>

Evet. Hedef iOS 15'tir; daha yeni sürümler aynı uygulamayı çalıştırır.
</details>

## Yasal not

Corew bir **çalardır**, indirici veya akış ripleyici değildir.

- ✅ Kendi YouTube yüklemelerin, YouTube Studio'dan dışa aktarılmış.
- ✅ Satın aldığın ve sahip olduğun müzikler.
- ✅ Creative Commons, kamu malı veya lisanslı sesler.
- ❌ YouTube Music, Spotify benzeri servislerden ticari akış ripleme.
- ❌ Uygulama içinde telifli şarkı arayıp indirme.
- ❌ DRM atlatma.

Uygulamada ağ kodu yoktur. Sahibi olmadığın bir dosyayı içe aktarma. Eklediğin içerikten
sen sorumlusun.

## Katkı

Hata bildirimleri ve pull request'ler memnuniyetle karşılanır. Lütfen projeyi şu kurallarla
koru:

- **iOS 15 uyumlu** — yeni API kullanmadan önce kullanılabilirliği kontrol et.
- **Bağımlılıksız** — yalnızca standart Apple çatıları.
- **Yerel öncelikli** — ağ, analiz veya hesap özelliği ekleme.
- **Testli** — PR açmadan önce XCTest paketini çalıştır.
- **Tutarlı** — mevcut SwiftUI yapısını, adlandırmayı ve metalik temayı izle.

Görsel değişikliklerde **Screenshot** iş akışını çalıştır ve yakalanan tüm ekranları
karşılaştır.

## Lisans

MIT — bkz. [`LICENSE`](LICENSE).

---

<p align="center">
  <sub>Müziğini hâlâ kendi elinde tutanlar için.</sub><br/>
  <sub>🇬🇧 English documentation: <a href="README.md">README.md</a></sub>
</p>
