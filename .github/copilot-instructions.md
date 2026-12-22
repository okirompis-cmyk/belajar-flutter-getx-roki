# MASTER PROMPT — PENGEMBANGAN APLIKASI KASIR WARUNG BERBASIS FLUTTER

## 1. PERAN DAN TUGAS

Bertindaklah sebagai Senior Flutter Developer, Mobile App Architect, UI/UX Designer, dan Software Engineer.

Saya ingin mengembangkan aplikasi mobile **Kasir Warung** menggunakan Flutter pada proyek yang sudah tersedia dan sedang terbuka di Visual Studio Code.

Tugasmu adalah memeriksa struktur proyek yang sudah ada, merancang arsitektur aplikasi, membuat seluruh file kode yang diperlukan, mengimplementasikan fitur, menghubungkan antarhalaman, dan memastikan aplikasi dapat dijalankan.

**PENTING:**
- Jangan membuat proyek Flutter baru.
- Gunakan direktori proyek Flutter yang sedang terbuka.
- Jangan hanya memberikan contoh kode atau tutorial. Buat dan isi file secara langsung di dalam proyek.
- Jangan menghapus konfigurasi yang sudah ada tanpa alasan teknis.
- Jangan membuat kode hanya berupa placeholder, tombol tidak berfungsi, atau halaman kosong.
- Pastikan seluruh fitur saling terhubung dan dapat digunakan.
- Gunakan kode yang rapi, modular, konsisten, dan mudah dikembangkan.

---

## 2. TEKNOLOGI WAJIB

Gunakan konfigurasi berikut:

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework aplikasi mobile |
| Dart | Bahasa pemrograman |
| GetX | State management, routing, dependency injection |
| GetStorage | Penyimpanan data lokal |
| Local Authentication | Login dan register |
| flutter_local_notifications | Notifikasi lokal |
| Material 3 | Desain antarmuka |
| intl | Format mata uang dan tanggal |

Ketentuan:
1. Gunakan GetX sebagai state management utama.
2. Gunakan GetStorage sebagai penyimpanan lokal persisten.
3. Gunakan GetX Route Management untuk navigasi.
4. Gunakan dependency injection melalui Bindings.
5. Gunakan Repository Pattern untuk memisahkan pengolahan data dari UI.
6. Gunakan Model dan Controller yang terpisah.
7. Gunakan null safety dan asynchronous programming dengan benar.

Pilih versi dependency yang kompatibel dengan versi Flutter dan Dart yang terpasang. Periksa terlebih dahulu sebelum memperbarui `pubspec.yaml`.

---

## 3. KONSEP DAN TUJUAN APLIKASI

Nama aplikasi: **Kasir Warung**

Aplikasi ini digunakan oleh pemilik warung atau kasir untuk mengelola produk, persediaan barang, transaksi penjualan, dan laporan penjualan.

Aplikasi harus mengutamakan kemudahan penggunaan, tampilan modern, dan pengoperasian offline.

Target platform utama: Android.

Bahasa antarmuka: Bahasa Indonesia.

Mata uang: Rupiah (IDR).

Format harga: Rp10.000.

Format tanggal: dd-MM-yyyy.

---

## 4. FITUR UTAMA YANG WAJIB DIBUAT

### A. AUTENTIKASI — LOGIN DAN REGISTER

Buat sistem autentikasi dengan halaman:

1. Splash Screen.
2. Login.
3. Register.
4. Logout.

Fungsi login:
- Input email atau username.
- Input password.
- Validasi data.
- Memeriksa akun yang sudah terdaftar.
- Menyimpan status login.
- Mengarahkan pengguna ke Dashboard setelah berhasil login.
- Menampilkan pesan kesalahan jika autentikasi gagal.

Fungsi register:
- Nama lengkap.
- Email.
- Password.
- Konfirmasi password.
- Validasi email.
- Validasi password.
- Memastikan email tidak digunakan oleh akun lain.
- Menyimpan akun pengguna.

Ketentuan autentikasi:
- Gunakan penyimpanan lokal untuk kebutuhan demonstrasi.
- Jangan menyimpan password dalam bentuk teks biasa.
- Gunakan mekanisme hashing password dengan salt.
- Simpan sesi pengguna menggunakan GetStorage.
- Pengguna yang sudah login tidak perlu login kembali setiap membuka aplikasi.
- Sediakan fungsi logout.
- Jangan menggunakan akun atau password hardcode sebagai autentikasi utama.

Berikan catatan bahwa autentikasi lokal ini merupakan implementasi demonstrasi dan belum setara dengan autentikasi server untuk aplikasi produksi.

### B. DASHBOARD

Buat halaman Dashboard yang menampilkan ringkasan aktivitas warung.

Komponen dashboard:
- Nama aplikasi.
- Nama pengguna yang sedang login.
- Total produk.
- Total stok barang.
- Jumlah transaksi hari ini.
- Total pendapatan hari ini.
- Produk dengan stok menipis.
- Transaksi terbaru.
- Tombol navigasi ke fitur utama.

Dashboard harus mengambil data secara dinamis dari penyimpanan lokal, bukan menggunakan angka statis.

### C. MANAJEMEN PRODUK — CRUD WAJIB

Buat modul pengelolaan produk dengan fungsi lengkap:

1. Create — Tambah produk.
2. Read — Melihat daftar dan detail produk.
3. Update — Mengedit produk.
4. Delete — Menghapus produk.

Data produk:
- ID produk.
- Nama produk.
- Kode produk atau SKU.
- Kategori.
- Harga modal.
- Harga jual.
- Jumlah stok.
- Satuan.
- Batas minimum stok.
- Tanggal dibuat.
- Tanggal diperbarui.

Fungsi tambahan:
- Pencarian produk.
- Filter kategori.
- Pengurutan produk.
- Validasi harga dan stok.
- Konfirmasi sebelum menghapus produk.
- Pemberitahuan setelah berhasil menambahkan, mengedit, atau menghapus data.

Gunakan model Product dan ProductController.

### D. MANAJEMEN KATEGORI

Buat pengelolaan kategori produk.

Contoh kategori:
- Makanan.
- Minuman.
- Sembako.
- Perlengkapan rumah.
- Lainnya.

Pengguna dapat menambah, melihat, mengedit, dan menghapus kategori.

Pastikan produk tidak kehilangan informasi kategori secara tidak terkendali ketika kategori dihapus.

### E. TRANSAKSI PENJUALAN / KASIR

Buat halaman kasir untuk melakukan transaksi.

Fungsi:
- Menampilkan daftar produk.
- Mencari produk.
- Menambahkan produk ke keranjang.
- Menambah dan mengurangi kuantitas.
- Menghapus barang dari keranjang.
- Menghitung subtotal.
- Menginput diskon.
- Menghitung total pembayaran.
- Menginput uang yang dibayarkan.
- Menghitung uang kembalian.
- Memilih metode pembayaran.
- Menyelesaikan transaksi.

Metode pembayaran:
- Tunai.
- Transfer.
- QRIS (pencatatan metode pembayaran, bukan integrasi pembayaran otomatis).

Saat transaksi berhasil:
1. Simpan transaksi.
2. Simpan detail barang yang dibeli.
3. Kurangi stok produk.
4. Hitung total penjualan.
5. Kosongkan keranjang.
6. Tampilkan ringkasan transaksi.
7. Kirim notifikasi lokal bahwa transaksi berhasil.

Validasi:
- Produk tidak boleh dibeli melebihi stok.
- Jumlah barang harus lebih dari nol.
- Uang pembayaran tunai tidak boleh kurang dari total transaksi.
- Hindari transaksi tersimpan dua kali akibat tombol checkout ditekan berulang kali.

### F. RIWAYAT TRANSAKSI

Buat halaman riwayat transaksi.

Informasi yang ditampilkan:
- Nomor invoice.
- Tanggal dan waktu.
- Nama kasir.
- Jumlah barang.
- Total transaksi.
- Metode pembayaran.

Fungsi:
- Melihat seluruh transaksi.
- Mencari transaksi.
- Memfilter berdasarkan tanggal.
- Melihat detail transaksi.
- Menampilkan rincian produk yang dibeli.

Simpan transaksi secara permanen dalam penyimpanan lokal hingga pengguna menghapus data aplikasi.

### G. MANAJEMEN STOK

Buat halaman manajemen stok.

Fungsi:
- Melihat stok seluruh produk.
- Menambah stok.
- Mengurangi stok melalui penyesuaian manual.
- Melihat produk dengan stok menipis.
- Melihat produk yang stoknya habis.
- Menampilkan riwayat perubahan stok jika memungkinkan.

Setiap perubahan stok harus memperbarui data produk yang tersimpan.

### H. LAPORAN PENJUALAN

Buat halaman laporan yang menampilkan:
- Pendapatan hari ini.
- Pendapatan mingguan.
- Pendapatan bulanan.
- Jumlah transaksi.
- Produk paling banyak terjual.
- Ringkasan penjualan berdasarkan periode.

Semua laporan harus dihitung berdasarkan data transaksi yang benar-benar tersimpan.

Jangan menggunakan angka penjualan palsu atau statis.

### I. LOCAL NOTIFICATION — WAJIB

Implementasikan local notification menggunakan package flutter_local_notifications.

Fungsi notifikasi:
1. Notifikasi ketika transaksi berhasil.
2. Notifikasi ketika stok produk mencapai batas minimum.
3. Notifikasi ketika stok produk habis.
4. Pengingat harian untuk memeriksa laporan penjualan.

Ketentuan:
- Inisialisasi notifikasi saat aplikasi dimulai.
- Atur konfigurasi Android.
- Tangani izin notifikasi pada Android 13 ke atas.
- Gunakan timezone untuk notifikasi terjadwal jika diperlukan.
- Buat NotificationService terpisah.
- Pastikan notifikasi tidak menyebabkan aplikasi crash.
- Sediakan pengaturan untuk mengaktifkan atau menonaktifkan notifikasi tertentu.

### J. PUSH NOTIFICATION — OPSIONAL

Push notification bukan fitur wajib pada tahap pertama.

Jangan memaksakan Firebase Cloud Messaging jika konfigurasi Firebase belum tersedia.

Buat arsitektur yang memungkinkan integrasi Firebase Cloud Messaging pada pengembangan selanjutnya.

---

## 5. STRUKTUR FOLDER YANG DIHARAPKAN

Buat struktur folder modular di dalam `lib` seperti berikut:

lib/
│
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── routes/
│   │   ├── app_pages.dart
│   │   └── app_routes.dart
│   │
│   ├── bindings/
│   │   └── initial_binding.dart
│   │
│   └── theme/
│       ├── app_colors.dart
│       ├── app_theme.dart
│       └── app_text_styles.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── storage_keys.dart
│   │
│   ├── services/
│   │   ├── storage_service.dart
│   │   ├── notification_service.dart
│   │   └── auth_service.dart
│   │
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   ├── date_formatter.dart
│   │   └── validators.dart
│   │
│   └── widgets/
│       ├── custom_button.dart
│       ├── custom_text_field.dart
│       ├── loading_widget.dart
│       └── empty_state_widget.dart
│
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── product_model.dart
│   │   ├── category_model.dart
│   │   ├── transaction_model.dart
│   │   ├── transaction_item_model.dart
│   │   └── stock_history_model.dart
│   │
│   └── repositories/
│       ├── auth_repository.dart
│       ├── product_repository.dart
│       ├── category_repository.dart
│       ├── transaction_repository.dart
│       └── report_repository.dart
│
├── modules/
│   ├── splash/
│   ├── auth/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── dashboard/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── products/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── categories/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── cashier/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── transactions/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── inventory/
│   │   ├── controllers/
│   │   └── views/
│   │
│   ├── reports/
│   │   ├── controllers/
│   │   └── views/
│   │
│   └── settings/
│       ├── controllers/
│       └── views/
│
└── widgets/

Struktur ini merupakan panduan. Silakan menyesuaikan apabila ada struktur yang sudah tersedia, tetapi pertahankan pemisahan tanggung jawab antara UI, Controller, Model, Repository, dan Service.

---

## 6. DESAIN UI/UX

Buat antarmuka aplikasi yang profesional dan modern.

Karakteristik:
- Material Design 3.
- Clean UI.
- Minimalis.
- Tidak terlalu banyak dekorasi.
- Navigasi mudah dipahami.
- Konsistensi warna dan ukuran komponen.
- Responsif terhadap berbagai ukuran layar Android.

Gunakan:
- AppBar yang konsisten.
- Bottom Navigation Bar untuk fitur utama.
- Card untuk informasi dashboard.
- Floating Action Button untuk menambah data jika sesuai.
- Dialog konfirmasi untuk tindakan penting.
- Snackbar untuk notifikasi proses.
- Loading indicator saat memproses data.
- Empty state saat belum terdapat data.

Buat navigasi utama:
1. Dashboard.
2. Produk.
3. Kasir.
4. Transaksi.
5. Profil/Pengaturan.

Halaman laporan dan stok dapat diakses melalui Dashboard atau menu tambahan.

Gunakan Bahasa Indonesia pada seluruh tampilan aplikasi.

Pastikan tampilan halaman Login, Register, Dashboard, Produk, Kasir, Transaksi, Laporan, dan Pengaturan memiliki identitas desain yang konsisten.

---

## 7. SISTEM PENYIMPANAN DATA

Gunakan GetStorage untuk menyimpan data lokal.

Buat mekanisme penyimpanan yang terorganisasi menggunakan Repository Pattern.

Pisahkan penyimpanan berdasarkan key:
- users
- current_user
- products
- categories
- transactions
- stock_history
- app_settings

Ketentuan:
- Data tidak hilang ketika aplikasi ditutup.
- Data tetap tersedia setelah aplikasi dibuka kembali.
- Implementasikan fungsi tambah, baca, ubah, dan hapus.
- Gunakan ID unik untuk setiap data.
- Gunakan serialization dan deserialization JSON.
- Tangani data null atau format yang tidak sesuai.
- Gunakan default value saat belum terdapat data.
- Jangan mengakses GetStorage secara acak dari seluruh halaman.
- Semua pengolahan data dilakukan melalui Repository atau Service.

Pastikan proses checkout menyimpan transaksi dan memperbarui stok secara konsisten.

---

## 8. KETENTUAN KUALITAS KODE

Wajib:
- Menggunakan null safety.
- Tidak ada fungsi utama yang dibiarkan kosong.
- Tidak ada tombol yang hanya menjadi dekorasi.
- Tidak ada halaman yang tidak memiliki fungsi.
- Hindari duplikasi kode.
- Gunakan penamaan variabel dan fungsi yang jelas.
- Pisahkan UI dan business logic.
- Gunakan try-catch untuk proses asynchronous yang berisiko.
- Tangani error penyimpanan dan validasi.
- Hindari penggunaan kode deprecated.
- Tambahkan komentar pada bagian logika yang kompleks.

Gunakan GetX dengan benar:
- GetxController untuk business logic.
- Obx atau GetBuilder untuk memperbarui UI.
- Get.put atau Get.lazyPut melalui Bindings.
- Get.toNamed untuk navigasi.
- Get.offAllNamed untuk navigasi setelah login/logout.

---

## 9. TAHAPAN PENGERJAAN

Jangan mengerjakan semua file tanpa memeriksa kondisi proyek terlebih dahulu.

Lakukan secara berurutan:

### Tahap 1 — Audit Proyek
- Periksa pubspec.yaml.
- Periksa versi Flutter dan Dart.
- Periksa folder lib.
- Periksa main.dart.
- Periksa konfigurasi Android.
- Periksa apakah sudah terdapat dependency.
- Identifikasi kode yang sudah ada.
- Pertahankan konfigurasi yang masih dibutuhkan.

### Tahap 2 — Persiapan
- Rapikan dependency.
- Tambahkan package yang dibutuhkan.
- Konfigurasikan GetX.
- Konfigurasikan GetStorage.
- Siapkan theme.
- Buat struktur folder.

### Tahap 3 — Autentikasi
- Buat splash screen.
- Buat login.
- Buat register.
- Buat session management.
- Buat logout.
- Uji alur autentikasi.

### Tahap 4 — Fitur Utama
- Dashboard.
- CRUD produk.
- CRUD kategori.
- Kasir dan keranjang.
- Transaksi.
- Manajemen stok.
- Laporan.

### Tahap 5 — Notifikasi
- Implementasikan local notification.
- Uji notifikasi transaksi.
- Uji notifikasi stok.
- Uji pengingat terjadwal.

### Tahap 6 — Integrasi dan Pengujian
- Hubungkan seluruh halaman.
- Periksa seluruh tombol.
- Periksa validasi input.
- Periksa persistensi data.
- Periksa perhitungan transaksi.
- Periksa pengurangan stok.
- Periksa navigasi login/logout.

---

## 10. PENGUJIAN WAJIB

Setelah selesai membuat kode:

Jalankan:
1. flutter pub get
2. dart format .
3. flutter analyze
4. flutter test
5. flutter run

Perbaiki error yang ditemukan.

Jika perintah gagal:
- Jelaskan penyebabnya.
- Tunjukkan file dan bagian yang bermasalah.
- Lakukan perbaikan jika memungkinkan.
- Jangan menyatakan aplikasi berhasil dijalankan apabila belum benar-benar diuji.

Buat pengujian minimal untuk:
- Login.
- Register.
- Tambah produk.
- Edit produk.
- Hapus produk.
- Penyimpanan produk.
- Perhitungan total transaksi.
- Perhitungan uang kembalian.
- Pengurangan stok.
- Penyimpanan transaksi.

---

## 11. KRITERIA HASIL AKHIR

Aplikasi dianggap selesai apabila:

[ ] Aplikasi Flutter dapat dijalankan.

[ ] Halaman splash screen berfungsi.

[ ] Login dan register berfungsi.

[ ] Session login tersimpan.

[ ] Dashboard menampilkan data aktual.

[ ] Tambah produk berfungsi.

[ ] Edit produk berfungsi.

[ ] Hapus produk berfungsi.

[ ] Lihat detail produk berfungsi.

[ ] Kategori dapat dikelola.

[ ] Transaksi penjualan dapat dilakukan.

[ ] Keranjang belanja berfungsi.

[ ] Total pembayaran dihitung dengan benar.

[ ] Uang kembalian dihitung dengan benar.

[ ] Stok produk otomatis berkurang setelah transaksi.

[ ] Riwayat transaksi tersimpan.

[ ] Laporan penjualan dapat ditampilkan.

[ ] Local notification berfungsi.

[ ] Data tetap tersimpan setelah aplikasi ditutup.

[ ] Logout berfungsi.

[ ] Tidak terdapat error kritis pada flutter analyze.

---

## 12. INSTRUKSI TERAKHIR

Mulai dengan memeriksa seluruh isi proyek Flutter yang sedang terbuka.

Setelah audit, berikan ringkasan kondisi proyek dan rencana implementasi singkat, kemudian langsung lanjutkan pengerjaan file secara bertahap.

Jangan berhenti hanya pada pembuatan struktur folder.

Buat seluruh kode yang diperlukan, integrasikan setiap fitur, dan lakukan pengujian.

Jika terdapat konfigurasi yang membutuhkan tindakan manual seperti izin Android atau Firebase, jelaskan secara spesifik file dan langkah yang harus saya lakukan.

Prioritaskan aplikasi yang benar-benar berfungsi daripada sekadar tampilan yang bagus.

**Target akhir: Aplikasi Kasir Warung berbasis Flutter yang memiliki autentikasi, CRUD produk, pengelolaan stok, transaksi penjualan, laporan, penyimpanan lokal, dan local notification dengan arsitektur GetX yang rapi dan mudah dikembangkan.**# Aturan proyek di sini
