import '../utils/format.dart';

/// Kelas Mobil (class diagram) / tabel `mobil` (TRD).
class Mobil {
  const Mobil({
    required this.idMobil,
    required this.nama,
    required this.tahun,
    required this.jumlahKursi,
    required this.bahanBakar,
    required this.transmisi,
    required this.stok,
    required this.hargaPerHari,
    required this.gambar,
    required this.noPelat,
    this.deskripsi = '',
  });

  final int idMobil;
  final String nama;
  final int tahun;
  final int jumlahKursi;
  final String bahanBakar;
  final String transmisi;
  final int stok;
  final int hargaPerHari;
  final String gambar;
  final String noPelat;
  final String deskripsi;

  factory Mobil.fromJson(Map<String, dynamic> json) => Mobil(
    idMobil: keInt(json['id_mobil']),
    nama: json['nama_mobil'] as String,
    tahun: keInt(json['tahun']),
    jumlahKursi: keInt(json['jumlah_kursi']),
    bahanBakar: json['bahan_bakar'] as String? ?? '-',
    transmisi: json['transmisi'] as String? ?? '-',
    stok: keInt(json['stok']),
    hargaPerHari: keInt(json['harga_per_hari']),
    gambar: json['gambar'] as String? ?? '',
    noPelat: json['no_pelat'] as String? ?? '',
    deskripsi: json['deskripsi'] as String? ?? '',
  );

  /// Angka terakhir pelat, contoh "B 1735 KZT" -> 5.
  int digitAkhirPelat() {
    final angka = noPelat.replaceAll(RegExp(r'[^0-9]'), '');
    return angka.isEmpty ? 0 : int.parse(angka[angka.length - 1]);
  }

  bool isPelatGanjil() => digitAkhirPelat().isOdd;

  bool isTersedia() => stok > 0;

  String get labelPelat => isPelatGanjil() ? 'Pelat Ganjil' : 'Pelat Genap';
}
