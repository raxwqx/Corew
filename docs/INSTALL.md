# Corew — Install & Import Guide / Kurulum ve İçe Aktarma

This guide covers installing the unsigned IPA — permanently with TrollStore, or with a free
Apple ID — and importing your own YouTube uploads. No Mac is required either way.

Bu rehber imzasız IPA'yı kurmayı — TrollStore ile kalıcı olarak veya ücretsiz Apple ID ile —
ve kendi YouTube yüklemelerini içe aktarmayı anlatır. İki yöntemde de Mac gerekmez.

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

## 2. Install / Kur

### Option A — TrollStore (recommended: permanent, no Apple ID)

TrollStore signs the app on the device itself, so the installation **never expires**:

- **no Apple ID**, no password, no 2FA;
- **no 7-day refresh** and no 3-app limit;
- the **unsigned** IPA is exactly what TrollStore expects — do not sign it beforehand;
- no developer certificate to trust in **Settings**.

TrollStore 2 supports iOS **14.0 – 16.6.1 and 17.0** (a few 14.x builds need a patcher);
see <https://github.com/opa334/TrollStore> for your device and iOS version.

1. Get `Corew-unsigned.ipa` onto the iPhone — direct link
   <https://github.com/raxwqx/Corew/releases/latest/download/Corew-unsigned.ipa>, AirDrop,
   iCloud Drive, Safari download, or a USB tool such as `afcclient` (any installed app with
   file sharing enabled works):

   ```bash
   idevicepair pair
   printf 'put Corew-unsigned.ipa Corew-unsigned.ipa\nexit\n' \
     | afcclient --documents <app-id-with-file-sharing>
   ```

2. Open **TrollStore → + → Install IPA File** and pick the file. Or long-press the IPA in
   **Files** and choose **Share → TrollStore**.
3. Tap **Install** (or **Install Permanently**); the icon appears on the home screen.
4. Launch Corew.

**Updating keeps your library.** Install the new IPA over the old app: the bundle identifier
stays `app.styx.corew`, so `Documents/` — music, artwork and `library.json` — is untouched.

**Türkçe:** TrollStore uygulamayı cihazda kendisi imzalar; Apple ID, 2FA ve 7 gün sınırı
yoktur. IPA'yı telefona at, **TrollStore → + → Install IPA File** ile seç, **Install**'a
bas. Güncellemede yeni IPA'yı eskisinin üzerine kur; `app.styx.corew` kimliği değişmediği
için müzikler ve `library.json` korunur.

### Option B — AltStore + AltServer-Linux

Without TrollStore, a free Apple ID limits you to **3 apps**, **10 App IDs per week** and a
signature valid for **7 days**.

TrollStore yoksa ücretsiz Apple ID sınırları geçerlidir: **3 uygulama**, haftada
**10 App ID**, imza **7 gün**.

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

### Option C — Sideloadly (Windows / macOS)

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

**Faster for a whole folder:** copy the files into **Files → On My iPhone → Corew →
Music** (or a subfolder) and reopen Corew. Since 0.2.1 the app picks up anything in that
folder that is not in the library yet — no sheet, no multi-select.

**Klasörün tamamı için daha hızlı:** dosyaları **Dosyalar → iPhone'um → Corew → Music**
(veya bir alt klasör) içine kopyala ve Corew'u yeniden aç. 0.2.1'den itibaren uygulama, o
klasördeki henüz kitaplıkta olmayan dosyaları kendisi ekler.

Metadata is read from the file. If a title, artist, album or artwork is missing, the
filename is used and a metallic placeholder is shown.

Metadata dosyadan okunur. Başlık, sanatçı, albüm veya kapak yoksa dosya adı kullanılır
ve metalik bir yer tutucu gösterilir.

---

## 5. Troubleshooting / Sorun giderme

| Problem | Fix |
| --- | --- |
| “Unable to Install” | Free Apple ID already has 3 apps; delete one in AltStore, or switch to TrollStore. |
| App stops opening after 7 days | Re-sign with AltStore/Sideloadly — or install once with TrollStore and it never expires. |
| TrollStore is not offered in the share sheet | TrollStore is not installed on that iOS version; see its repository. |
| TrollStore install fails | Make sure the file ends in `.ipa` and is the unsigned release file — TrollStore rejects IPAs already signed by another tool. |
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
