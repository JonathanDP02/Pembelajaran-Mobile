# Security Review — Minggu 15

## Metode dan bukti

Review statis pada source/config aplikasi `minggu-14`: Dart `lib/`, test,
`pubspec.yaml`/lockfile, Android manifest, Gradle release, dan ignore files.
Pemeriksaan otomatis: `dart format`, `flutter analyze --fatal-infos`,
`flutter test`, dan Android release AAB dengan Dart obfuscation. Semua bukti
di bawah berasal dari perubahan source serta output command lokal; tidak ada
uji perangkat, backend, MobSF, atau layanan distribusi yang diklaim.

Inventaris dependensi dilakukan dengan `flutter pub deps --style=compact` dan
`flutter pub outdated`. `flutter_secure_storage` terkunci pada 11.2.0.
Laporan outdated menunjukkan enam dependensi terkunci dapat diperbarui dan
`cupertino_icons` 1.0.9 memiliki major 2.0.0 yang lebih baru; tidak di-upgrade
karena tidak diperlukan untuk hardening ini dan perubahan major perlu review
terpisah. Ini bukan audit CVE, pemeliharaan upstream, lisensi, atau secret
history; pemeriksaan tersebut tetap perlu sebelum distribusi.

## Inventaris aplikasi

- **Aset/data:** kode dan integritas build, konfigurasi Firebase, serta event
  uji statis. Tidak ada akun, token, data pribadi, atau dataset lokal pada
  fungsi yang ditinjau. Secure token store yang baru ditambahkan belum dipakai
  alur login.
- **Endpoint:** tidak ada Dio/http client atau endpoint API milik proyek.
  Tidak ditemukan `google-services.json`; Firebase telemetry hanya dapat
  diaktifkan melalui konfigurasi dan build define yang disebut README Minggu
  14.
- **Penyimpanan lokal:** tidak ditemukan pemakaian SharedPreferences, cache,
  atau file JSON untuk token/data pengguna. Tidak ada nilai sesi yang dapat
  diperiksa dengan `adb run-as`.
- **Permission/komponen Android:** source main manifest tidak meminta
  permission eksplisit; `<queries>` hanya mengizinkan pencarian handler
  `PROCESS_TEXT`. Satu activity exported adalah launcher yang diperlukan;
  tidak ada komponen aplikasi lain yang dideklarasikan di manifest utama.
- **Konfigurasi rilis:** sebelum perubahan, release signing secara eksplisit
  memakai debug key; sekarang tidak ada konfigurasi signing di build type
  release. Artefak hasil build diverifikasi unsigned.

## Temuan

| ID | Temuan dan OWASP | Bukti / reproduksi | Dampak dan severity | Mitigasi / hasil / status |
|---|---|---|---|---|
| SEC-001 | Release memakai debug signing (M7, M8) | **Sebelum:** `minggu-14/android/app/build.gradle.kts` menetapkan `signingConfig = signingConfigs.getByName("debug")` di `release`. **Sesudah:** blok tersebut dihapus. Verifikasi: release AAB berhasil dibangun dengan `--obfuscate`; build bukan bukti tanda tangan release. | Identitas build distribusi dan batas pemisahan debug/release lemah. Tinggi untuk kandidat distribusi. | Gunakan keystore release yang dikelola secret manager/CI; konfigurasi sumber tidak berisi signing secret. **Diperbaiki sebagian** (debug key tidak lagi dipakai; distribusi belum siap). |
| SEC-002 | Backup dan cleartext tidak dibatasi secara eksplisit (M5, M8) | **Sebelum:** application manifest tidak memiliki `allowBackup`, `usesCleartextTraffic`, atau network security config. **Sesudah:** backup dan cleartext dinonaktifkan; config hanya mempercayai system CA. Verifikasi: Android release build sukses. | Risiko ekspos data aplikasi melalui backup dan koneksi tanpa TLS bila ada kode jaringan. Sedang. | Konfigurasi eksplisit pada `AndroidManifest.xml` dan `res/xml/network_security_config.xml`. Uji request negatif di perangkat belum dilakukan. **Diperbaiki; dinamis belum diverifikasi.** |
| SEC-003 | Belum ada secure token store (M1, M9) | **Sebelum:** repository tidak mempunyai login/token store; pencarian source tidak membuktikan token plaintext. **Sesudah:** `SecureTokenStore` menyimpan access/refresh melalui `flutter_secure_storage`; test memakai platform mock plugin untuk read/clear. Verifikasi perangkat belum tersedia. | Belum ada ekspos token pada fungsi saat ini; risiko bersyarat jika login dibuat tanpa perlindungan. Tinggi jika diimplementasikan tidak aman. | Tambah implementasi platform secure storage dan abstraksi yang dapat diuji; hapus dua token saat logout. **Implementasi tersedia; integrasi auth dan uji Keystore/Keychain belum dilakukan.** |
| SEC-004 | Error/logging belum memiliki kebijakan allow-list (M1, M6) | **Sebelum:** catch telemetry menampilkan `FirebaseException.code`, tidak ada logger aplikasi terpusat. **Sesudah:** UI memakai pesan generik; `logAppEvent` hanya menerima enum statis dan hanya mengirim event pada debug. | Informasi diagnostik tidak perlu dapat terbawa ke log/UI. Rendah pada source awal karena tidak ada payload/token. | Allow-list mencegah pemanggil memasukkan exception/payload arbitrer; event telemetry tetap statis. **Diperbaiki secara desain.** |
| SEC-005 | Perlindungan secret konfigurasi repo belum eksplisit (M1) | **Sebelum:** ignore file tidak mengecualikan `.env`, signing properties, atau semua suffix keystore pada root project. **Sesudah:** pola `.env`, `.env.*` (dengan pengecualian `.env.example`), `key.properties`, `*.keystore`, `*.jks` ditambahkan. | Secret yang ter-commit dapat diekstrak dan tetap tersimpan dalam sejarah Git. Sedang. | Jangan simpan API secret di aplikasi/`--dart-define`; rotasi bila pernah ter-commit. Ignore bukan secret scanner dan tidak menghapus riwayat. **Diperbaiki untuk pencegahan lokal; riwayat tidak dipindai/ditulis ulang.** |

## OWASP Mobile Top 10 (2024) — pemetaan

| Kategori | Hasil review pada target |
|---|---|
| M1 Improper Credential Usage | Tidak ada kredensial/token aktif yang ditemukan pada aplikasi; secure store disiapkan dan ignore/aturan log diperketat. |
| M2 Inadequate Supply Chain Security | Lockfile tersedia; `flutter pub deps` dan `flutter pub outdated` ditinjau; dependency secure storage dikunci. Audit CVE, asal, pemeliharaan, dan lisensi menyeluruh belum dilakukan. |
| M3 Insecure Authentication/Authorization | Tidak ada login, API, atau otorisasi untuk diuji. Wajibkan otorisasi server per objek sebelum backend kampus dibuat. |
| M4 Insufficient Input/Output Validation | Tidak ada input API/backend pada aplikasi ini; belum dapat dinilai untuk layanan. |
| M5 Insecure Communication | Tidak ada endpoint proyek; Android kini menolak cleartext dan membatasi trust anchor ke system CA. Sertifikat/pinning belum diuji. |
| M6 Inadequate Privacy Controls | Telemetry nonaktif secara default; event uji statis tanpa data pribadi. Review dashboard/retensi belum mungkin karena Firebase belum dikonfigurasi. |
| M7 Insufficient Binary Protections | Debug signing release dihapus; obfuscation dipakai saat build verifikasi. Obfuscation bukan enkripsi dan build distribusi belum ditandatangani. |
| M8 Security Misconfiguration | Tidak ada permission sensitif terlihat pada main manifest; backup/cleartext kini dinonaktifkan. Exported launcher activity diperlukan untuk peluncuran. |
| M9 Insecure Data Storage | Belum ada token/data pribadi lokal; secure storage siap untuk token di masa depan. Perangkat belum tersedia untuk inspeksi. |
| M10 Insufficient Cryptography | Tidak ada kriptografi buatan sendiri/secret key pada kode yang ditinjau; TLS diserahkan ke stack platform. Pinning belum diterapkan. |

## Perubahan dan verifikasi

| Perubahan | Bukti sebelum/sesudah | Verifikasi |
|---|---|---|
| Secure token storage | Sebelumnya tidak ada TokenStore; sekarang secure plugin platform + interface dan operasi hapus access/refresh | Dua unit test memverifikasi simpan/baca terpisah dan logout menghapus keduanya; belum membuktikan proteksi OS |
| Android transport/backup | Sebelumnya kebijakan implicit; sekarang `allowBackup=false`, `usesCleartextTraffic=false`, system CA only | Android release build sukses; uji HTTP/sertifikat di perangkat masih pending |
| Release signing | Sebelumnya explicit debug signing; sekarang tidak ada debug key pada release config | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` berhasil; signing artifact resmi belum tersedia |
| Logging/secrets | Sebelumnya tidak ada logger allow-list/ignore pola secret yang cukup; sekarang event logger statis dan ignore lokal | Analyze/test; source review memastikan tidak ada pemanggilan logger dengan nilai/token dinamis |

## Batasan dan tindak lanjut

- Certificate pinning tidak dipasang karena tidak ada endpoint/domain dan
  pemilik sertifikat untuk merancang pin primer/cadangan serta rotasi.
- Tidak ada test request API, 401/403/IDOR, refresh gagal, token revoke, atau
  certificate failure karena backend tidak ada.
- Uji `adb run-as`, rooted-device, backup/restore, screenshots, MobSF, dan
  Firebase console belum dijalankan. Gunakan hanya perangkat, aplikasi, serta
  backend sendiri/berizin dan data sintetis.
- Keystore release, konfigurasi CI secret scanning, audit dependency penuh,
  serta verifikasi build bertanda tangan tetap menjadi pekerjaan sebelum
  distribusi.
