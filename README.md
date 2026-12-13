# PELAJAR SUKSES

Aplikasi pencatat keuangan dan kalkulator finansial pelajar **100% offline** dan **tanpa login**, dibangun dengan Flutter (Dart).

## Fitur Utama
- **100% Offline & Tanpa Akun:** Semua data tersimpan lokal di perangkat (Android menggunakan SQLite / `sqflite`, Web menggunakan `shared_preferences`).
- **Onboarding Interaktif:** Meminta nama panggilan dan pilihan jenjang pendidikan (**SD**, **SMP**, **SMA/SMK**, **Mahasiswa**) saat pertama kali membuka aplikasi.
- **Beranda Informatif:** Sapaan personal, badge jenjang pendidikan, ringkasan saldo & pemasukan/pengeluaran bulan ini, monitor batas jajan harian, serta grafik batang 6 bulan terakhir.
- **Catat Transaksi & Riwayat:** Input pemasukan/pengeluaran dengan format nominal ribuan otomatis, filter riwayat (`Semua`, `Pemasukan`, `Pengeluaran`), dan *swipe-to-delete* dengan konfirmasi.
- **22 Rumus Keuangan Pelajar:** Mencakup aturan 50/30/20, 70/20/10, target tabungan impian, dana darurat pelajar, batas aman jajan harian, patungan/cicilan, proyeksi tabungan, BEP jualan kecil, hingga simulasi bunga majemuk.

## Teknologi
- **Framework:** Flutter & Dart
- **Penyimpanan:** `sqflite` (Android) & `shared_preferences` (Web & Pengaturan)
- **Grafik & Format:** `fl_chart` & `intl` (`id_ID`)

## Struktur Folder
- `lib/` — Kode utama aplikasi (UI, model, repository, dan 22 rumus kalkulator).
- `assets/` — Aset gambar termasuk logo aplikasi.
- `android/` — Konfigurasi proyek Android & launcher icon.

## Unduh APK (Rilis Android)
File APK siap pakai tersedia di tab **Releases**:
- **`app-arm64-v8a-release.apk`** (~17.8 MB) — direkomendasikan untuk sebagian besar HP Android modern (64-bit).
- **`app-armeabi-v7a-release.apk`** (~15.6 MB) — untuk perangkat Android 32-bit lama.
- **`app-release.apk`** (~50.7 MB) — versi universal untuk semua arsitektur CPU.

**Minimum Spesifikasi:** Android 5.0 (API 21) ke atas, disarankan RAM 3 GB+ dan ruang kosong ~150–200 MB.