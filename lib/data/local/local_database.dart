import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Import bersyarat: versi web dipakai hanya saat build untuk Chrome.
import 'db_factory_stub.dart'
    if (dart.library.js_interop) 'db_factory_web.dart';

/// PENYIMPANAN INTERNAL: database SQLite `embim_lokal.db` di dalam perangkat.
///
/// Isinya data yang hanya perlu ada di perangkat ini:
/// - sesi_pengguna          : akun yang sedang login
/// - draf_pemesanan         : pemesanan yang sedang disusun (belum dikirim)
/// - draf_detail_kecocokan  : hasil cek ganjil-genap untuk draf
/// - notifikasi             : jadwal pengingat sebelum berangkat
///
/// Data tetap ada walaupun aplikasi ditutup, karena tersimpan di file
/// database, bukan di variabel.
class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const _namaFile = 'embim_lokal.db';
  static const _versi = 1;

  Database? _db;

  Future<Database> get database async => _db ??= await _buka();

  Future<Database> _buka() async {
    final factory = pilihDatabaseFactory();
    final lokasi = kIsWeb
        ? _namaFile
        : p.join(await factory.getDatabasesPath(), _namaFile);

    return factory.openDatabase(
      lokasi,
      options: OpenDatabaseOptions(
        version: _versi,
        // Mengaktifkan foreign key agar ON DELETE CASCADE berjalan.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _buatTabel,
      ),
    );
  }

  Future<void> _buatTabel(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE sesi_pengguna (
        id_pengguna  INTEGER PRIMARY KEY,
        nama         TEXT NOT NULL,
        email        TEXT NOT NULL,
        no_telepon   TEXT NOT NULL,
        login_pada   TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE draf_pemesanan (
        id_draf              INTEGER PRIMARY KEY AUTOINCREMENT,
        id_mobil             INTEGER NOT NULL,
        nama_mobil           TEXT NOT NULL,
        tahun                INTEGER,
        jumlah_kursi         INTEGER,
        bahan_bakar          TEXT,
        transmisi            TEXT,
        stok                 INTEGER,
        harga_per_hari       INTEGER NOT NULL,
        gambar               TEXT,
        no_pelat             TEXT,
        kota_asal            TEXT,
        tujuan               TEXT,
        area_dipilih         TEXT,
        tanggal_ambil        TEXT NOT NULL,
        tanggal_kembali      TEXT NOT NULL,
        jam_mulai            TEXT NOT NULL,
        jam_selesai          TEXT NOT NULL,
        sesuai_ganjil_genap  INTEGER NOT NULL DEFAULT 1,
        setuju_kecocokan     INTEGER NOT NULL DEFAULT 0,
        ingatkan             INTEGER NOT NULL DEFAULT 1,
        catatan              TEXT,
        id_metode            INTEGER,
        dibuat_pada          TEXT,
        diubah_pada          TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE draf_detail_kecocokan (
        id_draf           INTEGER NOT NULL,
        id_area           INTEGER NOT NULL,
        nama_area         TEXT,
        kota              TEXT,
        tanggal           TEXT NOT NULL,
        status_kecocokan  TEXT NOT NULL,
        PRIMARY KEY (id_draf, id_area, tanggal),
        FOREIGN KEY (id_draf) REFERENCES draf_pemesanan (id_draf)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE notifikasi (
        id_notifikasi  INTEGER PRIMARY KEY AUTOINCREMENT,
        id_pemesanan   INTEGER NOT NULL,
        judul          TEXT NOT NULL,
        pesan          TEXT NOT NULL,
        waktu_kirim    TEXT NOT NULL,
        sudah_dibaca   INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
