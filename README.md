# Frontend Aplikasi Kasir POS UMKM

Aplikasi Mobile Kasir & Manajemen Usaha UMKM modern dengan tema **Solid Cyan (tanpa gradient)** yang terhubung langsung ke backend cloud:
👉 **URL Server API**: `https://project-backend-kasir.vercel.app`

---

## 🎨 Tema & Tampilan
- **Warna Utama**: Solid Cyan (`#00ACC1` / `#00838F` / `#E0F7FA`), bersih dan minimalis.
- **Tanpa Gradient**: Seluruh header, tombol, dan kartu menggunakan warna solid modern yang rapi.
- **Responsif & Multi-Platform**: Mendukung Android, iOS, Windows Desktop, dan Web Chrome.

---

## ⚡ Seluruh Fitur Backend yang Terintegrasi

1. **Autentikasi & Profil Pengguna (`/api/login`, `/api/logout`, `/api/me`)**
   - Login dengan Username / Email & Password (tersedia tombol cepat Demo Login Admin & Kasir).
   - Register akun staf / pegawai kasir baru.
   - Pengecekan profil pengguna dan role secara real-time.

2. **Manajemen Akun Pegawai & Hak Akses (Khusus Admin) (`/api/users`)**
   - Menampilkan seluruh daftar staf / pegawai kasir beserta role dan status akun.
   - Pencarian pegawai berdasarkan nama, username, atau email.
   - Filter pegawai berdasarkan role (Admin / Pegawai).
   - Tambah akun pegawai baru dari aplikasi.
   - Edit data akun pegawai (nama, email, phone, role, password baru, status aktif).
   - Hapus / Nonaktifkan pegawai dengan konfirmasi dialog pengguna.

3. **Katalog & Manajemen Produk (`/api/products`)**
   - Menampilkan daftar produk dengan filter kategori, sortir (nama, harga termurah/termahal, stok terendah/terbanyak), dan live search.
   - Detail produk lengkap (gambar resolusi penuh, SKU, kategori, harga jual, stok, deskripsi).
   - Khusus Admin: Menampilkan Harga Modal HPP & persentase margin keuntungan (+%).
   - Tambah produk baru dengan upload foto via Galeri / Kamera langsung ke Cloudinary.
   - Edit produk & ganti foto produk yang tersimpan di Cloudinary.
   - Hapus produk dengan konfirmasi pengguna (`ConfirmDialog`).
   - Ubah stok cepat (`PATCH /api/products/:id/stock`).
   - Sembunyikan / Tampilkan produk dari kasir (`PATCH /api/products/:id/visibility`).

4. **Kelola Kategori Produk (`/api/categories`)**
   - Melihat seluruh daftar kategori produk beserta jumlah produk terkait.
   - Tambah kategori baru dari aplikasi.
   - Edit kategori yang sudah ada.
   - Hapus kategori dengan dialog konfirmasi.

5. **Manajemen Shift Kasir & Uang Kas Laci (`/api/shifts`)**
   - Buka shift kasir baru dengan input modal uang kas awal (`/api/shifts/open`).
   - Pantau ringkasan shift kasir aktif real-time: modal awal, total penjualan tunai (cash), non-tunai (QRIS/Debit), estimasi uang kas yang harus ada di laci, dan total transaksi (`/api/shifts/current`).
   - Tutup shift kasir dengan input uang fisik kas aktual di laci dan kalkulasi selisih kas otomatis (`/api/shifts/close`).
   - Riwayat shift kasir sebelumnya beserta status OPEN/CLOSED (`/api/shifts`).

6. **Transaksi Penjualan Kasir POS & Struk Digital (`/api/orders`)**
   - Point of Sale (POS): Pilih produk cepat, atur quantity, tambah catatan per item.
   - Keranjang kasir interaktif dengan kalkulasi otomatis subtotal, diskon, dan pajak.
   - Pilihan metode bayar: TUNAI (CASH), QRIS, DEBIT, dan TRANSFER.
   - Tombol "Uang Pas" dan kalkulator kembalian otomatis instan.
   - Ubah status pesanan (COMPLETED, CANCELLED) via `PATCH /api/orders/:id/status`.
   - Ubah status pembayaran (PAID, REFUNDED) via `PATCH /api/orders/:id/payment`.
   - Cetak struk belanja thermal Bluetooth & bagikan link publik struk digital via token (`/api/orders/receipt/:token`).

7. **Notifikasi & Konfirmasi Pengguna**
   - Dialog konfirmasi (`ConfirmDialog`) pada setiap aksi penting (Hapus produk, Hapus kategori, Hapus pegawai, Tutup shift, Keluar akun).
   - Floating SnackBar interaktif: Berhasil (Hijau), Gagal/Error dari server (Merah), Peringatan (Kuning), Informasi (Cyan).

---

## 🚀 Cara Menjalankan

1. Masuk ke folder frontend:
   ```powershell
   cd D:\XI_TUGAS\project_ats_kasir\frontend
   ```
2. Jalankan aplikasi:
   - **Chrome Web**: `flutter run -d chrome`
   - **Windows**: `flutter run -d windows`
   - **Android Emulator**: `flutter run -d emulator`
   - **HP Android Fisik**: `flutter run`

Aplikasi secara default langsung terhubung ke Vercel Cloud Server:
`https://project-backend-kasir.vercel.app`
*(Dapat juga diubah sewaktu-waktu melalui tombol ikon server di pojok kanan atas layar login/profil)*.

---

## 🔑 Akun Demo Pengujian
- **Admin**: `admin` | Password: `admin123`
- **Kasir**: `kasir1` | Password: `kasir123`
