# Corew — Install & Import Guide / Kurulum ve İçe Aktarma

This guide covers building the unsigned IPA, signing it with a free Apple ID, and
importing your own YouTube uploads. No Mac is required if you use GitHub Actions.

Bu rehber imzasız IPA'yı üretmeyi, ücretsiz Apple ID ile imzalamayı ve kendi YouTube
yüklemelerini içe aktarmayı anlatır. GitHub Actions kullanırsan Mac gerekmez.

---

## 1. Build the IPA / IPA'yı üret

### GitHub Actions (recommended / önerilen)

1. Push the project to GitHub.
2. Open **Actions → iOS → Run workflow**.
3. Wait for the green check.
4. Download the **Corew-unsigned-ipa** artifact and unzip it.

Already built? Grab `Corew-unsigned.ipa` from the
[latest release](https://github.com/raxwqx/Corew/releases/latest) instead.

Zaten derlenmiş mi? Doğrudan
[en son sürümden](https://github.com/raxwqx/Corew/releases/latest)
`Corew-unsigned.ipa` dosyasını indirebilirsin.

### Local macOS / Yerel macOS

```bash
brew install xcodegen
xcodegen generate
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/Corew.app Payload/
zip -qry Corew-unsigned.ipa Payload
```

---

## 2. Sign & install / İmzala ve kur

Free Apple ID limits: **3 apps**, **10 App IDs per week**, signature valid **7 days**.

Ücretsiz Apple ID sınırları: **3 uygulama**, haftada **10 App ID**, imza **7 gün** geçerli.

### Option A — AltStore + AltServer-Linux

1. Install dependencies:

   ```bash
   sudo apt install usbmuxd libimobiledevice6 libimobiledevice-utils
   ```

2. Download **AltServer-Linux** from <https://altstore.io> and run it:

   ```bash
   chmod +x AltServer
   ./AltServer
   ```

3. Connect the iPhone by USB, tap **Trust**, then confirm the pairing:

   ```bash
   idevicepair pair
   idevice_id -l
   ```

4. Use AltServer to install **AltStore** on the device (select the device, sign in with
   your Apple ID when asked).
5. On the iPhone: **Settings → General → VPN & Device Management → Developer App →
   Trust**.
6. Open **AltStore → My Apps → +**, choose `Corew-unsigned.ipa`.
7. Keep AltServer running on the same Wi-Fi so AltStore can refresh the signature
   before it expires.

### Option B — Sideloadly (Windows / macOS)

1. Install **Sideloadly** and iTunes (Windows) from <https://sideloadly.io>.
2. Connect the iPhone, tap **Trust**.
3. Drag `Corew-unsigned.ipa` into Sideloadly.
4. Enter your Apple ID, press **Start**, wait for the progress to finish.
5. Trust the developer certificate on the device as described above.

### After installation / Kurulumdan sonra

- The app appears as **Corew** on the home screen.
- Corew also appears in **Files → On My iPhone**, so you can copy music directly
  into its folder if you prefer.

---

## 3. Export your own uploads / Kendi yüklemelerini indir

Only export content **you uploaded or own**. Corew does not download anything.

Yalnızca **kendi yüklediğin veya sahip olduğun** içeriği indir. Corew hiçbir şey
indirmez.

1. Open <https://studio.youtube.com> and sign in.
2. Go to **Content / İçerikler**.
3. Hover a video of yours → **⋮ (More) → Download / İndir**.
4. Choose the original quality and save the file.
5. Move the file to **Files** or **iCloud Drive** (AirDrop, iCloud, or a USB cable).
6. If the Download option is missing, request your data with **Google Takeout →
   YouTube and YouTube Music**; your own uploads are included.

Video files are fine: the app extracts the audio track to `.m4a` during import.

Video dosyaları sorun değil: uygulama içe aktarma sırasında ses parçasını `.m4a` olarak
çıkarır.

---

## 4. Import into Corew / Uygulamaya aktar

1. Open Corew → tap **+** (top right) or **Müzik ekle**.
2. Tap **Dosya seç / Choose files**.
3. Select one or more files (audio or video).
4. Wait for the progress bar; the song appears in **Kitaplık → Şarkılar**.
5. Play it with the mini player or open the full-screen player.

Metadata is read from the file. If a title, artist, album or artwork is missing, the
filename is used and a metallic placeholder is shown.

Metadata dosyadan okunur. Başlık, sanatçı, albüm veya kapak yoksa dosya adı kullanılır
ve metalik bir yer tutucu gösterilir.

---

## 5. Troubleshooting / Sorun giderme

| Problem | Fix |
| --- | --- |
| “Unable to Install” | Free Apple ID already has 3 apps; delete one in AltStore. |
| App stops opening after 7 days | Re-sign with AltStore/Sideloadly. |
| File picker shows the file greyed out | Make sure it is an audio/video file, not a playlist or document. |
| Song imports but does not play | The codec may be unsupported (e.g. Opus/WebM). Convert to M4A/MP3 first. |
| Cover art missing | The file has no embedded artwork; add it with a tag editor. |
| Lock-screen controls missing | Play something first; iOS shows controls after playback starts. |

---

## 6. Privacy / Gizlilik

Corew has no networking code, no analytics, no account and no ads. Your files and
library stay inside the app's Documents directory on the device.

Corew'de ağ kodu, analiz, hesap ve reklam yoktur. Dosyaların ve kitaplığın cihazdaki
uygulama Belgeler klasöründe kalır.
