# MadanClean – Aplikasi Layanan Jasa Cleaning Service

## 1. Deskripsi Aplikasi

**MadanClean** merupakan aplikasi layanan jasa cleaning service berbasis mobile yang dikembangkan menggunakan Flutter. Aplikasi ini bertujuan untuk memudahkan pelanggan dalam memilih layanan kebersihan, melakukan pemesanan, melihat status pesanan, serta memberikan penilaian terhadap layanan yang telah selesai.

Aplikasi ini memiliki dua jenis pengguna, yaitu pelanggan dan admin. Admin dapat mengelola pesanan, pengguna, layanan, promosi, laporan, dan melihat ulasan pelanggan.

## 2. Fitur Aplikasi

### A. Fitur Pelanggan
- Registrasi dan login pengguna.
- Melihat daftar layanan cleaning service.
- Melihat informasi dan harga layanan.
- Melakukan pemesanan jasa cleaning service.
- Mengelola informasi profil dan alamat.
- Melihat riwayat pemesanan.
- Melihat status pesanan.
- Menerima notifikasi perubahan status pesanan di dalam aplikasi.
- Memberikan rating dan ulasan setelah pesanan selesai.
- Menggunakan promo yang tersedia.

### B. Fitur Admin
- Dashboard admin.
- Melihat statistik jumlah pesanan.
- Grafik statistik pesanan.
- Mengelola seluruh pesanan pelanggan.
- Menerima dan menolak pesanan.
- Mengubah status pesanan.
- Mengelola data pengguna.
- Mengelola layanan cleaning service.
- Mengelola promo.
- Melihat laporan pemesanan.
- Melihat notifikasi admin.
- Melihat rating dan ulasan pelanggan.

## 3. Teknologi yang Digunakan

- **Flutter** – Framework pengembangan aplikasi.
- **Dart** – Bahasa pemrograman.
- **SQLite** – Database lokal aplikasi.
- **fl_chart** – Menampilkan grafik statistik.
- **crypto** – Membantu proses hashing kata sandi.
- **VS Code** – Editor pengembangan aplikasi.

## 4. Jenis Layanan

Layanan yang tersedia pada aplikasi MadanClean meliputi:

| No. | Nama Layanan | Harga |
|---|---|---:|
| 1 | Cleaning Rumah | Rp150.000 |
| 2 | Cleaning Kamar | Rp75.000 |
| 3 | Cleaning Sofa | Rp100.000 |
| 4 | Cleaning Kamar Mandi | Rp85.000 |
| 5 | Deep Cleaning | Rp250.000 |

## 5. Struktur Folder

```text
madanclean/
├── android/
├── assets/
│   └── images/
├── lib/
│   ├── database/
│   │   └── database_helper.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── main_navigation.dart
│   │   ├── booking_screen.dart
│   │   ├── orders_screen.dart
│   │   ├── profile_screen.dart
│   │   └── admin_screen.dart
│   └── main.dart
├── web/
├── pubspec.yaml
└── README.md
```

## 6. Cara Menjalankan Aplikasi

Pastikan Flutter dan Dart sudah terpasang.

1. Clone repository:

```bash
git clone https://github.com/galihramadhandjb-svg/UAS-MOBILE-701240089-CleaningService.git
```

2. Masuk ke folder proyek:

```bash
cd UAS-MOBILE-701240089-CleaningService
```

3. Instal dependencies:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome --web-port 8080
```

## 7. Cara Membuat APK Android

Untuk menghasilkan APK versi release, jalankan:

```bash
flutter build apk --release
```

File APK akan tersimpan pada:

```text
build/app/outputs/flutter-apk/app-release.apk
```

APK tersebut dapat dipindahkan dan diinstal pada perangkat Android.

## 8. Database

MadanClean menggunakan SQLite sebagai database lokal untuk menyimpan data pengguna, layanan, pesanan, notifikasi, promo, dan ulasan.

Data database tersimpan secara lokal pada perangkat masing-masing. Data dari satu perangkat tidak otomatis tersinkronisasi dengan perangkat lainnya.

## 9. Tujuan Pengembangan

Pengembangan aplikasi MadanClean bertujuan untuk menerapkan teknologi mobile dalam penyediaan layanan cleaning service, mempermudah proses pemesanan, serta membantu admin mengelola operasional layanan secara lebih terstruktur.

## 10. Pengembang

**Nama:** Galih Ramadhan  
**Program Studi:** Sistem Informasi  
**Fakultas:** Sains dan Teknologi  
**Universitas:** UIN Sulthan Thaha Saifuddin Jambi  
**Tahun Akademik:** 2025/2026

---

**MadanClean – Clean Home, Comfortable Life.**