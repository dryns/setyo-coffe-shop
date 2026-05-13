# PRD - Setyo Coffee Shop

## 1. Ringkasan Produk

Setyo Coffee Shop adalah aplikasi Android Flutter untuk coffee shop sederhana berbasis data lokal. Aplikasi ini dibuat untuk tugas UTS mahasiswa dengan fokus pada UI modern, alur belanja sederhana, login lokal, keranjang, riwayat, dan checkout melalui WhatsApp.

## 2. Tujuan

- Menampilkan daftar menu coffee shop dari JSON lokal.
- Memudahkan pengguna memfilter produk berdasarkan kategori.
- Memungkinkan pengguna menambahkan produk ke keranjang.
- Membatasi akses checkout hanya untuk pengguna yang sudah login.
- Mengirim detail pesanan ke WhatsApp tanpa backend.
- Menyediakan halaman akun dengan login, register, profile, edit profile, dan favorite menu.

## 3. Target Pengguna

- Mahasiswa yang membutuhkan aplikasi Flutter untuk presentasi UTS.
- Pengguna Android yang ingin melihat menu coffee shop dan checkout cepat via WhatsApp.

## 4. Platform

- Android
- Flutter
- Dart
- Offline-first dengan data lokal

## 5. Batasan

- Tidak menggunakan Firebase.
- Tidak menggunakan backend.
- Tidak menggunakan API online.
- Data produk berasal dari JSON lokal.
- State utama menggunakan local state sederhana dan `shared_preferences`.

## 6. Fitur Utama

### Home

- AppBar dengan greeting berdasarkan waktu.
- Banner promo otomatis bergeser.
- Filter kategori: All, Coffee, Non Coffee, Dessert.
- Grid produk 2 kolom.
- Product card berisi gambar, nama, kategori, harga, tombol tambah keranjang, dan icon favorit.

### Cart

- Menampilkan item keranjang.
- Menampilkan quantity item.
- Tombol kurang dan tambah quantity.
- Hitung subtotal dan total harga.
- Clear cart.
- Tombol checkout dengan validasi login.

### Checkout

- Nama pembeli otomatis dari akun login.
- Input alamat wajib.
- Input catatan opsional.
- Pilihan pembayaran: Transfer BCA, QRIS, COD.
- Tampilan pembayaran kondisional.
- Checkout membuka WhatsApp dengan format pesanan.

### Account

- Login lokal dengan email dan password.
- Quick account picker saat field email ditekan.
- Register akun baru.
- Profile setelah login.
- Edit username, email, dan foto profile dari gallery.
- My Account.
- My Orders.
- Favorite Menu.
- Logout.

### History

- Menampilkan riwayat checkout lokal selama aplikasi berjalan.

## 7. Data Produk

File data:

```text
assets/json/menu.json
```

Field produk:

- id
- name
- price
- image
- category

Total produk: 60 item.

Kategori:

- Coffee
- Non Coffee
- Dessert

## 8. Dependency

- google_fonts
- shared_preferences
- url_launcher
- flutter_native_splash
- image_picker

## 9. Struktur Project

```text
lib/
├── data/
├── models/
├── pages/
├── services/
├── utils/
├── widgets/
└── main.dart
```

## 10. Alur Checkout

1. User menambahkan produk ke cart.
2. User membuka halaman Cart.
3. User menekan tombol Checkout.
4. Jika belum login, user diarahkan ke halaman Account.
5. Jika sudah login, user masuk halaman Checkout.
6. User mengisi alamat dan catatan.
7. User memilih metode pembayaran.
8. User menekan Checkout via WhatsApp.
9. WhatsApp terbuka dengan detail pesanan.
10. Setelah berhasil, cart dikosongkan dan order masuk riwayat.

## 11. Kriteria Sukses

- Aplikasi dapat dijalankan di emulator Android.
- Semua gambar produk tampil.
- Filter kategori berfungsi.
- Cart quantity dapat ditambah dan dikurangi.
- Checkout hanya bisa diakses setelah login.
- Nama pembeli otomatis sesuai akun.
- WhatsApp checkout terbuka dengan detail pesanan.
- Favorite menu muncul sesuai produk yang dipilih.
- UI terlihat modern, clean, dan cocok untuk presentasi UTS.
