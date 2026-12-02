# Minggu 14 — Rilis Beta, Telemetry, dan Monitoring

Proyek Flutter ini menyiapkan contoh rilis beta versi `1.0.1+2` dari pekerjaan
CI Minggu 13. Aplikasi menyediakan satu event Analytics yang tidak sensitif,
pengiriman error Crashlytics non-fatal buatan untuk pengujian, dan pencatatan
error fatal global. Telemetry **nonaktif secara default**; aplikasi tidak
mengirim data sebelum Firebase dikonfigurasi dan diaktifkan secara eksplisit.

Laporan bukti, status distribusi, temuan, keputusan rilis, penggunaan AI, dan
langkah yang masih membutuhkan akses ada di [docs/release-report.md](docs/release-report.md).

## Status tugas

| Tugas jobsheet | Status |
|---|---|
| Versi/build number dan kandidat AAB | Versi `1.0.1+2`, pemeriksaan lokal, dan AAB lokal berhasil dibuat serta dicatat di laporan. Working tree belum dikomit dan AAB memakai debug signing; bukan artefak untuk Play Console. |
| Distribusi privat dan uji perangkat | Belum dilakukan: belum tersedia bukti akses Play Console/Firebase App Distribution maupun hasil instalasi pada perangkat. Prosedur dan alternatif tercatat di bawah dan laporan. |
| Crashlytics dan event Analytics | Implementasi tersedia dan dinonaktifkan aman sampai proyek Firebase Android terkonfigurasi. Belum ada dashboard atau penerimaan event yang diklaim. |
| Laporan rilis | [docs/release-report.md](docs/release-report.md) |
| Refleksi dan penggunaan AI | Dicatat di laporan ini dan laporan rilis. Tidak ada log layanan aktual yang diberikan kepada AI. |

## Pemeriksaan dan build lokal

Jalankan dari folder ini:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
```

Versi Android dibaca dari `pubspec.yaml`. AAB lokal berada di
`build/app/outputs/bundle/release/app-release.aab`. Android Gradle saat ini
menggunakan debug signing untuk build release lokal, sehingga AAB tersebut
hanya untuk pemeriksaan lokal dan **tidak boleh diunggah sebagai rilis internal
Play**. Sebelum distribusi, siapkan signing release sesuai panduan Flutter,
simpan keystore dan password di penyimpanan rahasia lokal/CI, lalu bangun ulang
dari commit yang bersih dan tercatat.

## Menyiapkan Firebase

1. Buat/pilih proyek Firebase uji dan daftarkan aplikasi Android dengan
   `applicationId` yang unik. Nilai scaffold saat ini
   `com.example.minggu_14`; ganti sebelum pendaftaran jika perlu.
2. Ikuti panduan resmi FlutterFire untuk memasang FlutterFire CLI dan jalankan
   `flutterfire configure` dari folder proyek. Selesaikan konfigurasi Android
   yang dihasilkan CLI; jangan membuat atau menebak nilai Firebase.
3. Pastikan Crashlytics dan Analytics aktif pada proyek Firebase. Dependensi
   `firebase_core`, `firebase_crashlytics`, dan `firebase_analytics` sudah ada
   di `pubspec.yaml`.
4. Jalankan pada build/perangkat uji:

   ```powershell
   flutter run --dart-define=ENABLE_FIREBASE_TELEMETRY=true
   ```

5. Tekan **Uji event Analytics (beta_feedback_sent)** untuk mengirim
   `beta_feedback_sent` dengan `screen_name=home`, lalu tekan **Kirim error
   non-fatal uji**. Tunggu pemrosesan dan cocokkan versi, perangkat, event, dan
   stack trace di dashboard Firebase. Kedua tombol nonaktif pada build default.
6. Untuk fatal crash, ikuti hanya instruksi uji resmi Firebase di perangkat
   khusus uji; tidak ada tombol crash fatal di aplikasi ini.

Kode memasang `FlutterError.onError` dan `PlatformDispatcher.instance.onError`
setelah `Firebase.initializeApp()` berhasil. Error konfigurasi Firebase tidak
ditutupi; aktifkan telemetry hanya setelah konfigurasi selesai. Event tidak
membawa isi formulir, email, token, ID pengguna, atau payload.

## Distribusi beta dan triage

- **Play Console tersedia:** gunakan track Internal testing, unggah AAB release
  yang ditandatangani dengan key rilis, batasi tester pada daftar undangan,
  bagikan tautan opt-in secara privat, dan simpan bukti versi/build serta status
  rilis.
- **Play Console tidak tersedia:** gunakan Firebase App Distribution atau
  metode privat yang disetujui pengajar. Catat layanan, tester yang diundang,
  build, bukti instalasi, perangkat/OS, serta keterbatasan. Jangan mengklaim
  distribusi jika belum benar-benar terjadi.
- Untuk laporan bug catat langkah reproduksi, hasil harapan/aktual, versi,
  perangkat dan OS, serta bukti yang sudah disamarkan. Jangan minta kredensial
  atau data pribadi.
- Bandingkan crash-free users/sessions, issue baru, jumlah pengguna terdampak,
  versi, stack trace, dan laporan tester. Reproduksi sebelum menyimpulkan akar
  masalah. Tahan perluasan distribusi jika alur utama terdampak atau ada risiko
  pengguna; catat alasan, bukti, penanggung jawab, dan versi perbaikan.

## AI, privasi, dan refleksi

AI digunakan untuk membantu menyiapkan struktur implementasi dan merangkum
langkah jobsheet. Tidak ada log Firebase, data tester, kredensial, email,
token, URL privat, atau payload pribadi yang diberikan. Sebelum menganalisis
log nyata, hapus nilai sensitif dan gunakan hanya kelas error, bagian stack
trace yang relevan, versi, dan jenis OS/perangkat yang tidak mengidentifikasi
tester. Perlakukan keluaran AI sebagai hipotesis, lalu verifikasi dengan kode,
test, reproduksi di perangkat, dan dashboard.

- **Bukti sebelum memperluas beta:** pemeriksaan CI pada commit yang tepat,
  AAB release yang ditandatangani dengan benar, bukti instalasi/uji perangkat,
  tidak ada crash regresi yang belum ditangani, dan laporan risiko/keputusan
  yang ditinjau.
- **Kapan menahan rilis:** crash atau bug yang mengganggu alur utama,
  keselamatan/privasi, atau berdampak pada banyak tester; tahan distribusi,
  reproduksi, perbaiki, dan verifikasi sebelum memperluas.
- **Data yang tidak perlu dikirim:** isi formulir/feedback, email, token,
  kredensial, ID pribadi, URL privat, dan payload pengguna. Untuk contoh ini
  cukup nama event dan nama layar statis.
