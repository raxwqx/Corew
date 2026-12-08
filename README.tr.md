# STYX-TONE

iPhone için yerel, reklamsız, siyah / gümüş metalik görünümlü müzik çalar.

STYX-TONE **kendi ses dosyalarını** çalar — YouTube'a yüklediğin şarkılar, satın aldığın
parçalar veya ücretsiz lisanslı müzikler. YouTube'dan akış yapmaz, reklam göstermez,
hesap istemez.

> **Çalışma adı.** STYX-TONE şu anki isim; yayından önce değiştirilebilir.

---

## Öne çıkanlar

- **Tasarımı gereği çevrimdışı** — dosyalar uygulamanın Belgeler klasörüne kopyalanır.
- **Reklam yok, takip yok, hesap yok** — hiçbir veri cihazdan çıkmaz.
- **Spotify benzeri düzen** — ana sayfa, arama, kitaplık, mini çalar ve tam ekran çalar.
- **Siyah / gümüş metalik tema** — cam paneller, metalik geçişler, koyu arayüz.
- **Arka plan sesi ve kilit ekranı kontrolleri** — çal, duraklat, ileri, geri, sarma.
- **Çalma listeleri ve favoriler** — oluştur, yeniden adlandır, sil, şarkı ekle/çıkar.
- **Yerel arama** — şarkı, sanatçı ve albüm.
- **Dosyalar'dan içe aktarma** — sistem dosya seçiciyle çoklu ses dosyası seçimi.

## Gereksinimler

| Öğe | Değer |
| --- | --- |
| Cihaz | iPhone 7 (veya iOS 15+ herhangi bir iPhone) |
| iOS | 15.0 – 15.8.8 desteklenir |
| Derleme makinesi | Xcode yüklü macOS **veya** GitHub Actions (Mac gerekmez) |
| İmzalama | AltStore / Sideloadly ile ücretsiz Apple ID |

Proje bilinçli olarak iOS 16+ API'lerinden kaçınır: `NavigationStack` yok, SwiftData yok,
`ContentUnavailableView` yok, `ShareLink` yok, `Grid` yok.

## Yasal not

STYX-TONE bir **çalardır**, indirici değildir.

- ✅ Kendi YouTube yüklemelerin (YouTube Studio'dan orijinal olarak indirilmiş)
- ✅ Satın aldığın ve sahip olduğun müzikler
- ✅ Creative Commons / kamu malı sesler
- ❌ YouTube Music, Spotify benzeri servislerden ticari akış ripleme
- ❌ Uygulama içinde telifli şarkı arayıp indirme

Uygulamada hiç ağ kodu yoktur. Sahibi olmadığın bir dosyayı içe aktarma.

## Derleme

Xcode projesi üretilir, depoya eklenmez.

```bash
brew install xcodegen
xcodegen generate
open STYXTONE.xcodeproj
```

Ya da GitHub Actions halletsin: `main` dalına her push'ta testler iOS simülatöründe
çalışır ve **imzasız IPA** iş akışı çıktısı olarak yüklenir.

```bash
xcodebuild \
  -project STYXTONE.xcodeproj \
  -scheme STYXTONE \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## iPhone'a kurulum (Mac gerekmez)

1. Son GitHub Actions çalışmasından `STYX-TONE-unsigned.ipa` dosyasını indir.
2. Bilgisayarına **AltStore** (AltServer-Linux) veya **Sideloadly** kur.
3. iPhone'u bağla, IPA'yı ücretsiz Apple ID'nle imzala.
4. iOS 15.8.8'de **Ayarlar → Genel → VPN ve Cihaz Yönetimi → Güven**.
5. Ücretsiz Apple ID sınırı yüzünden her 7 günde bir yeniden imzala.

Ayrıntılı adımlar: [`docs/INSTALL.md`](docs/INSTALL.md).

## Kendi yüklemelerini içe aktar

1. Tarayıcıda **YouTube Studio → İçerikler** sayfasını aç.
2. Kendi videolarından birini seç → **⋮ → İndir** ile orijinal dosyayı al.
3. Dosyayı **Files** veya **iCloud Drive**'a kaydet.
4. STYX-TONE'da **+ → Dosya seç** ile ses dosyasını seç.
5. Dosya uygulamaya kopyalanır ve sonsuza kadar çevrimdışı çalar.

Video dosyaları da kabul edilir: STYX-TONE ses parçasını küçük bir `.m4a` dosyasına
çıkarır, böylece indirilen video depolamayı boşa harcamaz.

Dosyada varsa başlık, sanatçı, albüm ve kapak görseli okunur; yoksa dosya adı kullanılır.

## Proje yapısı

```
STYXTONE/
  App/          Uygulama girişi ve kök gezinme
  Models/       Track, Playlist, AlbumGroup, snapshot
  Services/     Kitaplık deposu, içe aktarma, metadata, çalar motoru
  Theme/        Renkler, metalik geçişler, ortak stiller
  Views/        Ana sayfa, arama, kitaplık, çalar, içe aktarma, ayarlar
  Resources/    Info.plist, varlık kataloğu, uygulama simgesi
STYXTONETests/  Kitaplık deposu birim testleri
project.yml     XcodeGen tanımı
scripts/        Simge üretici
```

## Yol haritası

- [x] JSON kalıcılığıyla yerel kitaplık
- [x] Dosyalar'dan içe aktarma, metadata ve kapak çıkarma
- [x] Oynatma, kuyruk, karıştır, tekrarla, kilit ekranı kontrolleri
- [x] Çalma listeleri ve favoriler
- [ ] Kuyruğu sürükleyerek sıralama
- [ ] Uyku zamanlayıcısı ve ekolayzer
- [ ] Kayıpsız / FLAC kapak önbelleği iyileştirmeleri

## Lisans

MIT — bkz. [`LICENSE`](LICENSE).

---

🇬🇧 English documentation: [`README.md`](README.md)
