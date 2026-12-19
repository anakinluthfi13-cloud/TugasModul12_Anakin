# Sahabat Warga

## Penyimpanan lokal laporan

Data laporan disimpan secara permanen pada SQLite di perangkat melalui
`DatabaseHelper` (singleton). Android/iOS/macOS menggunakan `sqflite`, sedangkan
Windows/Linux menggunakan backend SQLite FFI. Tabel `laporan` menyimpan ID, judul, kategori,
prioritas, status, tujuan Polsek, alamat, deskripsi, tanggal, waktu, nama
pelapor, dan nomor telepon. Pada pemasangan pertama tiga laporan contoh
ditambahkan jika tabel masih kosong; setelah itu aplikasi membaca data dari
database lokal saat dibuka.

Pembuatan laporan menambahkan baris baru, perubahan status memperbarui baris
berdasarkan ID, dan penghapusan hanya menghapus baris dengan ID yang dipilih.
Menu **Pengaturan > Reset Data Laporan ke Semula** mengembalikan tiga laporan
contoh di database lokal.

## Penyimpanan Hive dan preferensi

Berita favorit disimpan permanen pada box Hive `berita_favorit` sebagai
`BeritaFavoritModel`, yang berisi ID berita dan waktu disimpan. Skema model
menggunakan `@HiveType`/`@HiveField`; adapter didaftarkan saat aplikasi mulai.
`HiveHelper` adalah singleton yang menyediakan operasi baca, simpan, hapus,
dan kosongkan favorit. Status notifikasi pembaruan laporan disimpan melalui
`PengaturanHelper` dengan SharedPreferences dan dimuat kembali pada halaman
Pengaturan.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
