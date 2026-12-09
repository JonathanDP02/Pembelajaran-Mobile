# Minggu 15 — Keamanan Aplikasi Mobile & Hardening

## Tujuan dan ruang lingkup

Review ini memakai aplikasi Flutter **Minggu 14** sebagai target yang benar-benar
tersedia di repository. Aplikasi tersebut adalah demo monitoring beta dengan
Analytics dan Crashlytics yang nonaktif secara default; pemeriksaan kode
menemukan bahwa aplikasi belum memiliki login, token, endpoint API milik
proyek, atau data pribadi pengguna. Karena itu, hasil berikut membedakan
kontrol yang dapat diterapkan sekarang dari kontrol yang baru dapat diuji
setelah backend dan perangkat uji tersedia.

Threat model, temuan beserta bukti, dan keputusan risiko terperinci:

- [docs/threat-model.md](docs/threat-model.md)
- [docs/security-review.md](docs/security-review.md)
- [docs/risk-register.md](docs/risk-register.md)

## Ringkasan hasil dan perubahan

Perbaikan dilakukan langsung pada aplikasi Minggu 14, bukan menyalin seluruh
proyek ke folder ini.

1. **Secure storage:** menambahkan kontrak `TokenStore` dan implementasi
   `SecureTokenStore` menggunakan `flutter_secure_storage` untuk access/refresh
   token, termasuk operasi hapus saat logout. Aplikasi belum mempunyai alur
   login; implementasi ini belum diklaim sebagai bukti penyimpanan pada
   perangkat.
2. **Jaringan dan backup Android:** `allowBackup=false`,
   `usesCleartextTraffic=false`, serta konfigurasi yang hanya mempercayai
   system CA. Tidak ada domain/API milik proyek, sehingga certificate pinning
   sengaja tidak dipasang.
3. **Build release:** menghapus konfigurasi release yang menandatangani dengan
   debug key. Build lokal tanpa keystore release bukan artefak distribusi.
   Obfuscation Dart dan pemisahan simbol dilakukan pada perintah build
   verifikasi, bukan dianggap enkripsi.
4. **Log dan secret hygiene:** log aplikasi hanya menerima enum event statis
   dan hanya aktif pada debug; error telemetry tidak memasukkan detail
   exception ke UI/log. `.gitignore` mengecualikan `.env`, key properties, dan
   keystore.
5. **Verifikasi kode:** test secure storage dengan platform mock memeriksa
   pembacaan access/refresh token dan penghapusan keduanya. Status hasil
   analyzer, test, dan release build dicatat di bawah.

## Pemeriksaan dan batas bukti

Pemeriksaan yang dijalankan dari `minggu-14`:

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Hasil lokal: **format lulus; analyze lulus; 3 test lulus** (1 test widget
telemetry dan 2 test secure-token-store); **AAB release obfuscated berhasil
dibangun**. `jarsigner -verify` menyatakan AAB **unsigned**, sebagaimana
dimaksud setelah debug signing dihapus. Ukuran AAB 45,295,144 byte; simbol
Dart terpisah di `build/symbols/`. Build juga memperingatkan bahwa beberapa
native ELF masih berisi DWARF yang tidak di-obfuscate; obfuscation Dart bukan
perlindungan untuk seluruh binary. Bukti ini menguji kompilasi dan kontrak
secure store dengan platform mock, bukan keamanan Keystore/Keychain fisik,
konfigurasi endpoint produksi, atau sertifikat pinning pada perangkat.

Belum dilakukan karena tidak tersedia dalam konteks pengerjaan: instalasi pada
perangkat/emulator, inspeksi storage dengan `adb`, pengujian MITM/pinning,
dashboard Firebase, MobSF, distribusi, dan screenshot. Direktori
[`screenshots/`](screenshots/) disediakan, tetapi tidak berisi screenshot
palsu. Debug signing telah dihapus, tetapi penandatanganan release resmi
memerlukan keystore milik pemilik aplikasi dan secret CI; jangan menyimpan
nilainya di repository.

## Jawaban latihan dan AI challenge

### Threat modeling

Threat model dengan enam aset, ancaman, kontrol yang sudah ada/ditambahkan,
serta tingkat risiko awal ada di [docs/threat-model.md](docs/threat-model.md).
Ancaman yang diprioritaskan adalah kebocoran key rilis, lalu lintas cleartext,
backup data aplikasi, serta penggunaan token di masa depan.

### AI review yang diverifikasi

**Prompt tersanitasi yang digunakan:** “Tinjau konfigurasi Android dan kode
Flutter lokal untuk aplikasi beta. Petakan hipotesis ke OWASP Mobile Top 10
(2024); untuk setiap hipotesis berikan bukti yang perlu dicek, dampak, dan
verifikasi. Jangan berasumsi aplikasi mempunyai login, API, atau kredensial.”
Tidak ada kredensial, data pribadi, URL privat, log pengguna, atau keseluruhan
repository yang dikirim ke layanan eksternal.

**Hipotesis yang terkonfirmasi:** release build sebelumnya secara eksplisit
memakai debug signing; manifest Android tidak menetapkan kebijakan backup dan
cleartext secara eksplisit. Keduanya diverifikasi pada konfigurasi sumber dan
diubah. Penyimpanan token tidak dapat dinyatakan rentan pada keadaan awal:
fitur login/token memang tidak ada. Implementasi secure store adalah
hardening untuk kebutuhan autentikasi berikutnya.

**Koreksi/ketidakpastian:** pinning bukan perbaikan yang bisa dipasang dengan
aman tanpa backend dan domain yang dikuasai, sertifikat, serta rencana rotasi.
Membuat pin contoh atau menerima sertifikat apa pun akan memberi rasa aman
palsu. Tidak ada klaim bahwa kontrol server, token rotation/revocation, uji
dinamis, maupun secure storage pada perangkat sudah diverifikasi.

### Refactoring challenge

Temuan prioritas tinggi yang dipilih adalah SEC-001: release Gradle dipaksa
memakai debug key. Refactoring menghapus signing config debug dari build
release, sehingga build lokal tidak menyamar sebagai artefak bertanda tangan
untuk distribusi. Bukti verifikasi: AAB release berhasil dibuat dan
`jarsigner -verify` melaporkan `jar is unsigned`; ini keadaan yang disengaja
sampai pemilik menyediakan signing key yang aman. Untuk temuan secure storage,
test platform mock juga memastikan `SecureTokenStore` menulis, membaca, dan
menghapus kedua token. Tidak satu pun test ini menggantikan inspeksi perangkat.

### Privacy review dan minimisasi data

- Data event yang dikodekan hanya nama statis `beta_feedback_sent` dan
  parameter konstan `screen_name=home`; error non-fatal uji memakai pesan
  statis. Tidak ada formulir, email, ID pengguna, token, atau payload pengguna.
- Firebase tidak dikonfigurasi dan telemetry tidak aktif secara default;
  penerimaan event/retensi dashboard belum diverifikasi. Tidak ada data lokal
  pribadi yang dikumpulkan aplikasi saat ini.
- Tidak ada kebutuhan menyimpan data "untuk berjaga-jaga". Jika fitur kampus
  ditambahkan, tetapkan tujuan, persetujuan/transparansi sesuai kebijakan,
  retensi dan penghapusan sebelum implementasi. Pemrosesan data pribadi harus
  ditinjau terhadap UU No. 27 Tahun 2022 dan kebijakan institusi; laporan ini
  bukan klaim kepatuhan hukum.

### Mini project / Industry Challenge — aplikasi kampus

Skenario: aplikasi kampus beta yang kelak menampilkan informasi akademik dan
mengirim telemetry diagnostik. Ini skenario desain, **bukan** klaim bahwa
fungsi atau backend tersebut sudah ada.

- **Tiga aset kritis:** kredensial/sesi mahasiswa; data akademik; integritas
  artefak rilis dan kunci penandatanganan.
- **Dua kontrol wajib sebelum pilot:** (1) otorisasi per objek dan validasi
  input di backend, dengan token berumur pendek dan revocation; (2) HTTPS/TLS,
  penyimpanan token lewat secure storage OS, dan kebijakan log/telemetry
  tanpa data pribadi.
- **Dua risiko yang diterima sementara:** (1) perangkat yang di-root dapat
  mengamati data ketika token sedang digunakan di memori; mitigasi terbatas
  karena kontrol klien tidak dapat menjamin perangkat tepercaya. Batasi masa
  token dan cabut sesi dari server; (2) certificate pinning belum ada karena
  domain/PKI backend dan prosedur rotasi belum ditetapkan. Terima hanya untuk
  tahap demo tanpa data nyata; pemilik backend harus menutup risiko sebelum
  pilot yang memproses data mahasiswa.
- **Rencana verifikasi satu sprint:** hari 1 inventaris data/API dan threat
  model; hari 2–3 tinjau otorisasi per objek, validasi input dan TLS di
  staging yang diizinkan; hari 3–4 unit test logout/refresh dan uji negatif
  401/403/IDOR dengan akun sintetis; hari 5 uji secure storage, backup,
  log, serta build release pada emulator/perangkat; hari 6 perbaiki temuan;
  hari 7 ulangi regresi, simpan bukti tersamarkan, dan tinjau risk register.
  Jangan menguji IDOR atau layanan pihak lain tanpa izin.
- **Trade-off:** secure storage, TLS, dan pembatasan telemetry menambah usaha
  integrasi dan dapat mengurangi diagnostik; pinning menambah risiko outage
  saat rotasi. Menunda pilot data nyata menjaga jadwal demo, tetapi bukan
  alasan menerima otorisasi server yang lemah. Pinning baru layak setelah
  pemilik sertifikat dan mekanisme backup/rotasi ditetapkan.

## Refleksi

- **Risiko paling berdampak:** debug key pada release karena artefak distribusi
  yang memakai key pengembangan tidak memiliki pemisahan kepercayaan rilis
  yang layak. Konfigurasi itu telah dihapus; artefak resmi tetap menunggu
  signing key yang dikelola aman.
- **Kontrol yang belum ada dan prioritas:** backend auth/otorisasi, rotasi dan
  pencabutan token, serta endpoint TLS belum dapat diuji sebab tidak ada API
  pada aplikasi ini. Prioritas pertama untuk integrasi berikutnya adalah
  otorisasi server dan sesi; secure token store, backup restriction, dan
  cleartext rejection disiapkan di klien.
- **Bagian AI yang ditolak/dibatasi:** klaim bahwa token bocor dari
  SharedPreferences atau rekomendasi memasang pin sertifikat generik tidak
  didukung source/backend yang tersedia. Tidak ada token tersimpan dan tidak
  ada backend milik proyek; keduanya ditandai sebagai hipotesis/tindak lanjut,
  bukan temuan terkonfirmasi.
- **Risiko sisa yang diterima:** perangkat rooted dapat mengamati data saat
  digunakan, dan pinning belum tersedia. Penerimaan hanya untuk demo tanpa
  data nyata; sebelum pilot kampus, sesi harus dapat dicabut server dan
  pemilik backend harus membuat rencana pin/rotasi atau menerima risiko secara
  formal.

## Cara verifikasi di perangkat dan sebelum rilis

1. Pada emulator/perangkat milik sendiri, simpan token sintetis melalui
   `SecureTokenStore`, logout, dan pastikan kedua nilai hilang. Jangan
   menampilkan atau menyalin token ke log/screenshot.
2. Verifikasi request HTTP ditolak dan koneksi HTTPS dengan sertifikat tidak
   tepercaya gagal hanya terhadap endpoint staging yang dimiliki/diizinkan.
   Pinning belum dikonfigurasi untuk aplikasi ini.
3. Siapkan release keystore di secret manager/CI, bangun release dari source
   bersih dengan obfuscation, simpan simbol debug secara terbatas, dan
   verifikasi tanda tangan serta regresi sebelum distribusi.
4. Lengkapi screenshot tersamarkan dan catat perangkat, versi, serta hasil
   aktual. Jangan mengisi bukti yang belum diambil.
