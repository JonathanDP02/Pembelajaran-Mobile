# Laporan Rilis Beta — Minggu 14

## Identitas kandidat

| Item | Catatan |
|---|---|
| Versi / build | `1.0.1+2` (`pubspec.yaml`) |
| Commit dasar sebelum pekerjaan Minggu 14 | `a0fee89aa06e657859a7107e0702a39a9a7fdb98` |
| Commit kandidat Minggu 14 | Belum ada. Perubahan pekerjaan ini belum dikomit; SHA di atas hanya commit dasar, bukan identitas kode kandidat. |
| Status source tree | Belum dikomit; `git status --short` menunjukkan folder `minggu-14` belum dilacak. Jangan promosikan build dari working tree ini. |
| AAB | `build/app/outputs/bundle/release/app-release.aab` — 46,758,479 byte |
| SHA-256 AAB | `9C09BA1BF727F1D48BF1BB4BE0CE439022BA9E70AB56EFA17FFCC8262A3C7AF2` |
| Signing | Konfigurasi scaffold masih memakai debug signing. AAB lokal bukan untuk diunggah ke Play Console. |
| Catatan rilis | Kandidat latihan telemetry beta; Firebase dan distribusi eksternal menunggu konfigurasi/akses. |

## Hasil pemeriksaan kandidat

Pemeriksaan berikut dijalankan dari folder `minggu-14`. Jangan menggunakan
hasil dari proyek Minggu 13 sebagai bukti untuk kandidat ini.

| Pemeriksaan | Hasil |
|---|---|
| `flutter pub get` | Lulus |
| `dart format --output=none --set-exit-if-changed .` | Lulus; 0 file berubah |
| `flutter analyze --fatal-infos` | Lulus; tidak ada issue |
| `flutter test` | Lulus; 1 widget test |
| `flutter build appbundle --release` | Lulus; AAB 46,758,479 byte |
| SHA-256 AAB | `9C09BA1BF727F1D48BF1BB4BE0CE439022BA9E70AB56EFA17FFCC8262A3C7AF2` |

## Distribusi dan pengujian

- **Layanan/track:** belum dilakukan. Belum ada bukti unggah Play Internal testing
  atau Firebase App Distribution dalam lingkungan pengerjaan ini.
- **Tester/perangkat/OS:** belum ada data uji perangkat yang diklaim.
- **Bukti instalasi:** belum tersedia.
- **Batasan:** butuh akun/akses layanan, tester undangan, Android device, serta
  key rilis yang aman. AAB debug-signed lokal bukan pengganti build terdistribusi.
- **Alternatif bila akses layanan tidak tersedia:** demonstrasikan langkah dan
  alur menggunakan build lokal pada perangkat uji yang disetujui, rekam versi,
  jenis perangkat/OS dan hasilnya, serta tandai jelas bahwa distribusi privat
  dan telemetry dashboard tidak diverifikasi. Jangan membuat screenshot atau
  bukti dashboard palsu.

## Telemetry, temuan, dan keputusan

- Implementasi Analytics mengirim `beta_feedback_sent` dengan satu parameter
  statis, `screen_name=home`; tidak mengirim isi feedback atau identitas.
- Implementasi Crashlytics menyertakan error non-fatal buatan untuk verifikasi
  serta handler global error Flutter/platform setelah Firebase siap.
- Firebase belum dikonfigurasi pada proyek ini. Tidak ada event/dashboard,
  error, versi, atau crash-free metric yang diklaim telah diterima.
- **Temuan aktual:** belum ada temuan layanan/perangkat karena pengujian itu
  belum dilakukan.
- **Temuan build:** build AAB lokal berhasil. Output tersebut berasal dari
  working tree Minggu 14 yang belum dikomit dan ditandatangani dengan debug
  key bawaan; ia bukan kandidat yang dapat ditelusuri sebagai commit rilis dan
  bukan bukti distribusi.
- **Keputusan:** jangan memperluas atau menyebut rilis beta telah terdistribusi.
  Selesaikan commit yang bersih, konfigurasi Firebase, signing release,
  distribusi privat, dan uji perangkat/dashboard terlebih dahulu.
- **Tindak lanjut/penanggung jawab:** pemilik proyek mengatur akses Firebase,
  Play Console/Firebase App Distribution, tester, perangkat, dan signing; lalu
  memperbarui tabel dengan bukti aktual sebelum mengambil keputusan rilis.

## Penggunaan AI dan sanitasi log

AI digunakan untuk membantu menyusun kode telemetri, test widget, dan checklist
berdasarkan jobsheet. Tidak ada log layanan aktual atau data tester yang
diberikan ke AI. Karena belum ada log Firebase dari pengujian, tidak ada konteks
log aktual yang dianalisis.

Sebelum meminta analisis log nanti, hapus token, email, ID pengguna, URL privat,
payload, dan jalur lokal yang mengidentifikasi. Konteks yang aman cukup memuat
versi aplikasi, OS/perangkat generik, kelas error, frame stack yang relevan
setelah disanitasi, serta langkah reproduksi. Contoh format redaksi berikut
hanya panduan, **bukan log atau bukti aktual**:

```text
version=<versi>; device=<jenis/OS generik>
error=<kelas>; code=[DIHAPUS]; message=[DIHAPUS]
stack=<frame relevan yang sudah disanitasi>; reproduction=<langkah minimal>
```

Saran AI harus diperlakukan sebagai hipotesis: periksa kode dan test,
reproduksi pada perangkat uji, lalu cocokkan stack trace/event/version pada
dashboard. Jangan mengirim log mentah ke AI.
