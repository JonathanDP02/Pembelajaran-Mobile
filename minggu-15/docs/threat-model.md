# Threat Model — Aplikasi Monitoring Beta Minggu 14

## Batas sistem dan asumsi

Target adalah aplikasi Flutter lokal di `minggu-14`, demo Analytics/Crashlytics.
Firebase telemetry dinonaktifkan secara default dan hanya mengirim event uji
statis saat dikonfigurasi. Tidak ditemukan alur autentikasi, token, API backend
milik proyek, atau data pribadi yang dimasukkan pengguna. Penilaian awal
mencerminkan konfigurasi sebelum hardening Minggu 15; risiko residual mencatat
status setelah perubahan.

## Aset dan ancaman

| Aset | Nilai / klasifikasi | Ancaman dan jalur | Kontrol sebelum review | Risiko awal (kemungkinan × dampak) | Kontrol setelah hardening / residual |
|---|---|---|---|---|---|
| Integritas artefak aplikasi | Tinggi | Artefak release ditandatangani debug key; perubahan build tidak teridentifikasi | Release Gradle memakai konfigurasi debug | Sedang × Tinggi = Tinggi | Debug signing dihapus; distribusi masih menunggu signing key release aman |
| Komunikasi aplikasi | Menengah | Cleartext atau CA tak diinginkan pada konfigurasi jaringan | Tidak ada kebijakan jaringan eksplisit pada manifest | Rendah × Tinggi = Sedang | Cleartext ditolak, system CA saja; tidak ada endpoint aktual untuk uji dinamis |
| Data lokal aplikasi dan konfigurasi backup | Menengah | Backup/ekstraksi perangkat membaca data aplikasi | Tidak ada `allowBackup=false` eksplisit; belum ada data rahasia yang disimpan | Rendah × Sedang = Rendah | Backup Android dinonaktifkan; perilaku backup belum diuji pada perangkat |
| Token sesi (aset masa depan) | Sangat tinggi | Token tersimpan plaintext, bocor di log, tidak dihapus saat logout | Belum ada autentikasi/token di aplikasi | N/A saat ini; Tinggi jika fitur auth ditambahkan tanpa kontrol | Abstraksi secure store Keystore/Keychain disiapkan; belum ada sesi aktif maupun uji perangkat |
| Telemetry dan diagnostik | Menengah | Data pribadi masuk event, exception, atau log | Event uji statis; logging lokal belum punya policy eksplisit | Rendah × Sedang = Rendah | Log hanya enum event allow-list pada debug; event tidak memuat payload dinamis |
| Rantai pasok dependensi | Menengah | Paket usang/terkompromi atau dependency typo-squatting | Dependensi terkunci di `pubspec.lock`; belum ada bukti audit otomatis | Sedang × Tinggi = Tinggi | Lockfile dipertahankan; review dependency baru dan audit berkala masih diperlukan |

## Pelaku dan trust boundary

- Pengguna/penyerang dengan perangkat hilang atau akses fisik, termasuk
  perangkat rooted/jailbroken.
- Pihak pada jaringan publik atau CA yang tidak dipercaya.
- Pihak yang dapat mengubah dependency/build atau memperoleh signing key.
- SDK telemetry menerima event dari proses aplikasi; hanya event statis dan
  non-sensitif yang diizinkan.

Klien tidak menjadi otoritas: setiap otorisasi dan validasi data untuk fitur
backend mendatang harus dilakukan server. Tidak ada backend untuk dimodelkan
atau diuji pada target saat ini.

## Prioritas

1. Lindungi identitas build: jangan gunakan debug signing untuk release, dan
   kelola signing secret di luar repository.
2. Tolak cleartext dan backup yang tak dibutuhkan.
3. Pastikan token (jika autentikasi ditambah) masuk secure storage, dihapus
   saat logout, dan tidak pernah ditulis ke log.
4. Tinjau dependency dan konfigurasi Firebase sebelum mengaktifkan layanan.

OWASP Mobile Top 10 (2024) digunakan sebagai taksonomi. M1/M9 relevan untuk
token masa depan; M2 untuk dependency; M3/M4 untuk backend yang belum ada;
M5/M8 untuk konfigurasi Android; M6 untuk telemetry; M7 untuk proteksi rilis;
M10 untuk menghindari kriptografi buatan sendiri.
