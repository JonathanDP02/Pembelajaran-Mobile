# Risk Register — Minggu 15

Skala: likelihood (L) dan impact (I) rendah/sedang/tinggi; prioritas
ditentukan gabungan keduanya. Status **diterima** berarti ada alasan, batas
waktu/pemicu tinjau, dan mitigasi sementara, bukan pernyataan risiko hilang.

| ID | Risiko sisa | L × I / prioritas | Status dan keputusan | Mitigasi / pemicu tinjau |
|---|---|---|---|---|
| R-01 | Debug signing telah dihapus tetapi belum ada key release resmi; AAB lokal tidak cocok untuk distribusi | Sedang × Tinggi / Tinggi | Terbuka; distribusi ditahan | Pemilik menyiapkan signing key di secret manager/CI, verifikasi signer, lalu build dari commit bersih sebelum beta |
| R-02 | Tidak ada backend sehingga otorisasi objek, refresh/revocation, dan validasi server belum dapat ditinjau | Tidak diketahui × Tinggi / Tinggi | Diterima hanya selama demo tanpa data nyata; bukan untuk pilot | Sebelum integrasi backend/pilot, review server-side auth, negative test 401/403/IDOR dengan akun sintetis dan bukti izin |
| R-03 | Certificate pinning belum ada karena endpoint dan pemilik sertifikat tidak ditetapkan | Sedang × Sedang / Sedang | Diterima sementara untuk demo tanpa data nyata | Pemilik backend menetapkan domain, sertifikat/CA, pin cadangan, masa berlaku dan prosedur rotasi sebelum data kampus dikirim |
| R-04 | Token secure store belum diuji pada Keystore/Keychain; perangkat yang rooted dapat mengamati data saat digunakan | Rendah pada fungsi sekarang; Sedang × Tinggi jika auth ditambahkan | Diterima pada kondisi belum ada login; bukan bukti proteksi runtime | Uji perangkat sendiri, pendekkan masa access token, revoke server saat logout/ganti password, dan hindari log |
| R-05 | Dependency audit menyeluruh/secret scan CI dan pemeriksaan sejarah Git belum dilakukan | Sedang × Tinggi / Tinggi | Terbuka | Jalankan audit dependency dan secret scanning sebelum distribusi; rotasi segera secret jika ditemukan dalam riwayat |
| R-06 | Tidak ada screenshot atau pengujian fisik/dinamis dalam sesi ini | Tinggi × Rendah / Sedang | Diterima sebagai keterbatasan bukti, bukan risiko produk yang sudah diuji | Pemilik melakukan uji perangkat dan melampirkan bukti tersamarkan; jangan menyatakan storage/pinning aman sebelum langkah ini |

## Keputusan penerimaan eksplisit

1. **Pinning ditunda** hanya karena tidak ada backend yang dikuasai untuk
   dipin. Pin salah atau tanpa rotasi dapat memutus konektivitas semua
   pengguna. Keputusan berlaku hanya untuk demo tanpa data pribadi.
2. **Risiko perangkat rooted** tidak dapat dihilangkan sepenuhnya oleh aplikasi
   klien. Pada demo tanpa autentikasi tidak ada token aktif; untuk aplikasi
   kampus nyata, server-side revocation, token berumur pendek, dan minimisasi
   data adalah prasyarat, bukan opsi.

Tidak ada risiko otorisasi server yang diterima untuk produksi. Build belum
siap didistribusikan sampai R-01 dan kontrol server yang relevan ditutup.
