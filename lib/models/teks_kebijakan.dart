// Satu teks biasa supaya bisa disalin apa adanya ke halaman web. Bagian dipisah baris kosong, baris pertama = judul.
// Kontak pengembang wajib ditambahkan sebelum aplikasi diunggah ke Play Console.
const String teksKebijakan = '''
Ringkas
Catatan keuangan disimpan di perangkat pengguna. Aplikasi ini tidak meminta akun, tidak punya server sendiri, dan tidak menampilkan iklan. Data hanya keluar dari perangkat saat pengguna bertanya kepada Bendahara AI.

Tempat data disimpan
Transaksi, dompet, kantong, utang, impian, dan percakapan dengan Bendahara AI disimpan di database lokal pada perangkat. Data tersebut tidak diunggah ke server pengembang dan tidak bisa dilihat oleh pengembang. Pencadangan otomatis ke akun Google juga dimatikan.

Penggunaan internet
Koneksi internet dipakai untuk dua hal: mengambil kurs mata uang terbaru dari layanan publik open.er-api.com, dan mengirim pertanyaan ke Bendahara AI. Permintaan kurs tidak menyertakan data pribadi maupun catatan keuangan. Tanpa internet, aplikasi tetap bisa dipakai dengan kurs terakhir yang tersimpan.

Bendahara AI
Bendahara AI memakai layanan Google Gemini. Saat pengguna bertanya, aplikasi mengirim pertanyaan tersebut, dua tanya-jawab terakhir, dan ringkasan angka bulan yang dipilih: total pemasukan, total pengeluaran, anggaran, lima kategori pengeluaran terbesar, serta impian terdekat. Daftar transaksi, nama dompet, dan saldo dompet tidak ikut dikirim. Pada layanan Gemini versi gratis, Google dapat memakai isi permintaan untuk meningkatkan layanannya, sehingga sebaiknya tidak menulis data pribadi di kolom pertanyaan. Fitur ini hanya berjalan setelah pengguna menyetujuinya dan bisa dimatikan kapan saja di Pengaturan.

Iklan dan pelacakan
Tidak ada iklan, alat analitik, atau pelacakan aktivitas. Aplikasi juga tidak meminta akses ke lokasi, kontak, kamera, maupun galeri.

Menghapus data
Seluruh catatan, termasuk riwayat percakapan dengan Bendahara AI, bisa dihapus kapan saja melalui Pengaturan → Hapus semua data. Menghapus aplikasi dari perangkat juga ikut menghapus semua data yang tersimpan. Data yang sudah terkirim ke Gemini mengikuti kebijakan privasi Google.

Perubahan kebijakan
Jika ada fitur baru yang mengubah cara data digunakan, kebijakan ini diperbarui lebih dulu dan perubahannya bisa dilihat di halaman ini.''';
