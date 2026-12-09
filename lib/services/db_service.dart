import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../config/app_config.dart';
import '../models/data_contoh.dart';
import '../models/dompet.dart';

// Semua SQL ada di sini
class DbService {
  static Database? _db;

  static Future<void> buka({
    String? lokasi,
    bool dataContoh = AppConfig.dataContoh,
  }) async {
    lokasi ??= join(await getDatabasesPath(), AppConfig.dbName);
    // Buat tabel saat database baru
    _db = await openDatabase(
      lokasi,
      version: 1,
      onCreate: (db, versi) => _buatTabel(db, dataContoh),
    );
  }

  static Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }

  static Future<void> _buatTabel(Database db, bool dataContoh) async {
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori TEXT NOT NULL,
        catatan TEXT NOT NULL,
        nominal INTEGER NOT NULL,
        indeks_ikon INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        is_pemasukan INTEGER NOT NULL,
        is_transfer INTEGER NOT NULL,
        sumber_dana TEXT NOT NULL,
        sumber_tujuan TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        indeks_ikon INTEGER NOT NULL,
        is_pemasukan INTEGER NOT NULL,
        indeks_warna INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE kantong (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori TEXT NOT NULL,
        batas INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE utang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT NOT NULL,
        nama TEXT NOT NULL,
        nominal INTEGER NOT NULL,
        keterangan TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        lunas INTEGER NOT NULL,
        terbayar INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE impian (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        mata_uang TEXT NOT NULL,
        harga_asing INTEGER NOT NULL,
        target_idr INTEGER NOT NULL,
        terkumpul_idr INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE dompet (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        indeks_ikon INTEGER NOT NULL,
        saldo_awal INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE pesan_ai (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dari_pengguna INTEGER NOT NULL,
        teks TEXT NOT NULL,
        waktu TEXT NOT NULL,
        lanjutan TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE pengaturan (
        kunci TEXT PRIMARY KEY,
        nilai TEXT NOT NULL
      )
    ''');
    await _isiBawaan(db, dataContoh ? contohDompet() : dompetBawaan());
    if (dataContoh) await _isiContoh(db);
  }

  static Future<void> _isiBawaan(
    DatabaseExecutor db,
    List<Dompet> daftarDompet,
  ) async {
    for (var d in daftarDompet) {
      await db.insert('dompet', d.toMap());
    }
    for (var k in kategoriBawaan()) {
      await db.insert('kategori', k.toMap());
    }
  }

  // Isi data contoh
  static Future<void> _isiContoh(Database db) async {
    for (var b in contohBudget()) {
      await db.insert('kantong', b.toMap());
    }
    for (var t in contohTransaksi().reversed) {
      await db.insert('transaksi', t.toMap());
    }
    for (var w in contohWishlist().reversed) {
      await db.insert('impian', w.toMap());
    }
    for (var u in contohUtang().reversed) {
      await db.insert('utang', u.toMap());
    }
  }

  static const List<String> _kunciTetap = [
    'kurs_ke_idr',
    'kurs_diperbarui',
    'cakupan_sembunyi',
    'sembunyikan_saat_dibuka',
    'ai_disetujui',
    'jatah_ai_tanggal',
    'jatah_ai_jumlah',
  ];

  // Hapus semua data sekaligus
  static Future<void> kosongkan() async {
    Database? db = _db;
    if (db == null) return;
    await db.transaction((txn) async {
      for (String tabel in [
        'transaksi',
        'kategori',
        'kantong',
        'utang',
        'impian',
        'dompet',
        'pesan_ai',
      ]) {
        await txn.delete(tabel);
      }
      await txn.delete(
        'pengaturan',
        where: 'kunci NOT IN (?, ?, ?, ?, ?, ?, ?)',
        whereArgs: _kunciTetap,
      );
      await _isiBawaan(txn, dompetBawaan());
    });
  }

  static Future<int?> tambah(String tabel, Map<String, dynamic> data) async {
    Database? db = _db;
    if (db == null) return null;
    return db.insert(tabel, data);
  }

  static Future<void> ubah(String tabel, Map<String, dynamic> data) async {
    Database? db = _db;
    if (db == null || data['id'] == null) return;
    await db.update(tabel, data, where: 'id = ?', whereArgs: [data['id']]);
  }

  static Future<void> hapus(String tabel, int? id) async {
    Database? db = _db;
    if (db == null || id == null) return;
    await db.delete(tabel, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> hapusSemua(String tabel) async {
    Database? db = _db;
    if (db == null) return;
    await db.delete(tabel);
  }

  static Future<List<Map<String, dynamic>>> ambilSemua(
    String tabel, {
    bool terbaruDulu = false,
  }) async {
    Database? db = _db;
    if (db == null) return [];
    return db.query(tabel, orderBy: terbaruDulu ? 'id DESC' : 'id ASC');
  }

  // Ganti nama dompet di transaksi
  static Future<void> gantiNamaDompet(String lama, String baru) async {
    Database? db = _db;
    if (db == null) return;
    await db.rawUpdate(
      'UPDATE transaksi SET sumber_dana = ? WHERE sumber_dana = ?',
      [baru, lama],
    );
    await db.rawUpdate(
      'UPDATE transaksi SET sumber_tujuan = ? WHERE sumber_tujuan = ?',
      [baru, lama],
    );
  }

  static Future<void> simpanPengaturan(String kunci, String nilai) async {
    Database? db = _db;
    if (db == null) return;
    await db.insert('pengaturan', {
      'kunci': kunci,
      'nilai': nilai,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Map<String, String>> ambilPengaturan() async {
    Map<String, String> hasil = {};
    Database? db = _db;
    if (db == null) return hasil;
    List<Map<String, dynamic>> semua = await db.query('pengaturan');
    for (var baris in semua) {
      hasil[baris['kunci']] = baris['nilai'];
    }
    return hasil;
  }
}
