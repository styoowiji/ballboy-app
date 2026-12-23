# Ballboy App (MVP)

Aplikasi Flutter (Material 3, Android, Bahasa Indonesia) untuk **booking jasa ballboy** dengan Firebase Authentication (Email/Password) dan Cloud Firestore secara realtime. Tanpa Cloud Functions, Cloud Storage, atau payment gateway.

## Fitur Utama

- **Satu aplikasi, dua peran**: `pelanggan` (daftar/login) dan `admin` (diatur manual via Firebase Console).
- **Layar Pelanggan**: Login/Daftar, Beranda (daftar ballboy), Detail Ballboy, Form Booking (Total, DP 30%, Sisa Bayar, persetujuan aturan), Pesanan (Aktif & Riwayat), Detail Pesanan, Profil & Logout.
- **Layar Admin**: Daftar Pesanan (filter per status + badge jumlah perlu tindakan), Detail Pesanan Admin (terima/tolak, verifikasi DP, tandai selesai, verifikasi pelunasan transfer/tunai, jadwal ulang karena hujan, batalkan, catat pengembalian DP), Kelola Ballboy (tambah, ubah, aktif/nonaktif dengan validasi usia minimal 18 tahun).
- **Validasi**: field wajib, format nomor HP Indonesia, jadwal tidak boleh lampau, usia ballboy minimal 18 tahun, dan pencegahan bentrok jadwal ballboy saat admin menerima/memvalidasi DP/menjadwalkan ulang.
- **Keamanan**: dilengkapi `firestore.rules` yang membatasi akses per peran, mencegah perubahan `role` atau harga, mencegah pelanggan memverifikasi pembayaran sendiri, dan memvalidasi kecocokan harga terhadap tarif ballboy di Firestore.

## Struktur Folder `lib/`

```text
lib/
├── firebase_options.dart        # Placeholder, ditimpa oleh `flutterfire configure`
├── main.dart                    # Inisialisasi Firebase, Provider, AuthGate
├── models/
│   ├── ballboy_model.dart
│   ├── booking_model.dart
│   └── user_model.dart
├── providers/
│   ├── auth_provider.dart
│   ├── ballboy_provider.dart
│   └── booking_provider.dart
├── screens/
│   ├── admin/
│   │   ├── admin_ballboys_screen.dart
│   │   ├── admin_order_detail_screen.dart
│   │   ├── admin_orders_screen.dart
│   │   ├── admin_shell.dart
│   │   └── ballboy_form_screen.dart
│   ├── auth/
│   │   └── auth_screen.dart
│   ├── customer/
│   │   ├── ballboy_detail_screen.dart
│   │   ├── booking_form_screen.dart
│   │   ├── customer_order_detail_screen.dart
│   │   ├── customer_orders_screen.dart
│   │   ├── customer_shell.dart
│   │   └── home_screen.dart
│   ├── shared/
│   │   └── profile_screen.dart
│   └── setup_required_screen.dart
├── services/
│   ├── auth_service.dart
│   └── firestore_service.dart
├── utils/
│   ├── app_theme.dart
│   ├── constants.dart           # Ganti [DATA_PEMBAYARAN] di sini
│   ├── formatters.dart
│   └── validators.dart
└── widgets/
    ├── action_dialogs.dart
    ├── ballboy_avatar.dart
    ├── booking_card.dart
    ├── empty_state.dart
    ├── payment_info_card.dart
    ├── price_summary_card.dart
    ├── status_badge.dart
    └── status_timeline.dart
```

## 1. Mengisi Info Pembayaran

Buka [lib/utils/constants.dart](lib/utils/constants.dart), lalu ganti nilai:

```dart
static const String dataPembayaran = '[DATA_PEMBAYARAN]';
```

dengan nomor rekening bank / e-wallet / instruksi QRIS Anda yang sebenarnya.

## 2. Setup Firebase Console

1. Buka [Firebase Console](https://console.firebase.google.com/) dan klik **Add project** (buat proyek baru).
2. Di menu kiri, buka **Build → Authentication → Get started → Sign-in method**, lalu aktifkan **Email/Password**.
3. Di menu kiri, buka **Build → Firestore Database → Create database**. Pilih lokasi terdekat (misalnya `asia-southeast2` Jakarta), lalu pilih mode produksi (nanti akan kita pasang `firestore.rules`).

## 3. Hubungkan Proyek dengan `flutterfire configure`

Pastikan Node.js / Firebase CLI dan FlutterFire CLI terpasang:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Masuk ke folder `ballboy_app` lalu jalankan:

```bash
cd "C:\Users\admin\Desktop\proyek uas\ballboy_app"
flutterfire configure
```

Pilih proyek Firebase Anda dan centang platform **android**. Perintah ini akan menimpa `lib/firebase_options.dart` dan membuat `android/app/google-services.json` secara otomatis.

## 4. Pasang `firestore.rules`

Anda bisa memilih salah satu cara:

**Cara A (melalui Firebase Console — paling cepat):**
1. Buka **Firestore Database → Rules** di Firebase Console.
2. Salin seluruh isi file `firestore.rules` di root folder `ballboy_app`.
3. Tempel ke editor Rules, lalu klik **Publish**.

**Cara B (melalui Firebase CLI):**
1. Pastikan ada `firebase.json` (atau jalankan `firebase init firestore` dan arahkan ke `firestore.rules`).
2. Jalankan:
   ```bash
   firebase deploy --only firestore:rules
   ```

## 5. Membuat Akun Admin

1. Jalankan aplikasi lalu **Daftar** menggunakan email dan password Anda (akun akan otomatis dibuat dengan `role: "pelanggan"`).
2. Buka **Firebase Console → Firestore Database → Data → koleksi `users`**.
3. Cari dokumen milik akun Anda (cocokkan UID di menu **Authentication → Users**).
4. Ubah field `role` dari `"pelanggan"` menjadi `"admin"`, lalu klik **Update**.
5. Kembali ke aplikasi — layar akan otomatis berpindah ke tampilan **Admin** secara realtime.

> Catatan: Anda juga bisa menambahkan data ballboy awal lewat tampilan Admin (tab **Ballboy → Tambah**).

## 6. Menjalankan Aplikasi

```bash
cd "C:\Users\admin\Desktop\proyek uas\ballboy_app"
flutter pub get
flutter run
```

Catatan Android: `firebase_core`, `firebase_auth`, dan `cloud_firestore` membutuhkan Android dengan `minSdk` 23+ (pada Flutter 3.47 sudah memenuhi standar bawaan). Jika Gradle meminta versi lebih tinggi, atur `minSdk = 23` di `android/app/build.gradle.kts`.

## 7. Skenario Pengujian Alur Lengkap

1. **Kelola Ballboy (Admin)**: Tambah 1 ballboy (coba isi usia `< 18` untuk memastikan validasi menolak), lalu simpan dengan usia `>= 18` dan tarif misalnya `Rp50.000`.
2. **Daftar & Booking (Pelanggan)**: Buat akun pelanggan baru (cek validasi format HP), pilih ballboy, isi jadwal mendatang (coba jadwal lampau untuk cek validasi), durasi `2 jam` → Total `Rp100.000`, DP 30% `Rp30.000`, Sisa `Rp70.000`. Centang persetujuan aturan lalu kirim pesanan.
3. **Konfirmasi Pesanan (Admin)**: Buka tab Pesanan → Terima Pesanan → status menjadi `Menunggu DP`. (Coba buat 2 pesanan di jadwal yang sama; admin akan diblokir saat menerima pesanan kedua yang bentrok.)
4. **Bayar DP (Pelanggan)**: Buka pesanan → lihat `[DATA_PEMBAYARAN]` → tekan **Saya Sudah Bayar DP** → isi nama pengirim → status menjadi `Verifikasi DP`.
5. **Verifikasi DP (Admin)**: Uji **DP Tidak Valid** (wajib alasan, kembali ke `Menunggu DP`), lalu pelanggan kirim ulang, kemudian admin tekan **DP Valid (Jadwalkan)** → status menjadi `Terjadwal`.
6. **Selesaikan Pekerjaan (Admin)**: Tekan **Pekerjaan Selesai** → status menjadi `Menunggu Pelunasan`.
7. **Pelunasan (Pelanggan & Admin)**: Pelanggan tekan **Saya Sudah Lunas** → status menjadi `Verifikasi Pelunasan`. Admin konfirmasi via **Transfer** atau **Tunai** → status menjadi `Selesai`.
8. **Pembatalan & Hujan**:
   - Pelanggan batal `> 24 jam` sebelum jadwal (setelah bayar DP) → catatan `Menunggu pengembalian DP penuh`.
   - Pelanggan batal `<= 24 jam` sebelum jadwal (setelah bayar DP) → catatan `DP hangus`.
   - Admin pilih **Jadwal Ulang (Hujan)** → validasi bentrok jadwal tetap berjalan.
   - Admin pilih **Batalkan (Ballboy / Hujan)** → `Menunggu pengembalian DP penuh`, lalu tekan **Catat Pengembalian DP** setelah transfer manual.
"# ballboy-app" 
