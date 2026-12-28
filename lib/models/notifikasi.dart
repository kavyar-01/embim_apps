import '../utils/format.dart';

/// Kelas Notifikasi (class diagram). Disimpan di SQLite (penyimpanan
/// internal) tabel `notifikasi`, karena pengingat hanya berlaku di
/// perangkat pengguna yang membuat pesanan.
class Notifikasi {
  const Notifikasi({
    this.idNotifikasi,
    required this.idPemesanan,
    required this.judul,
    required this.pesan,
    required this.waktuKirim,
    this.sudahDibaca = false,
  });

  final int? idNotifikasi;
  final int idPemesanan;
  final String judul;
  final String pesan;
  final DateTime waktuKirim;
  final bool sudahDibaca;

  factory Notifikasi.fromMap(Map<String, Object?> map) => Notifikasi(
    idNotifikasi: keInt(map['id_notifikasi']),
    idPemesanan: keInt(map['id_pemesanan']),
    judul: map['judul'] as String? ?? '',
    pesan: map['pesan'] as String? ?? '',
    waktuKirim: DateTime.parse(map['waktu_kirim'] as String),
    sudahDibaca: keBool(map['sudah_dibaca']),
  );

  Map<String, Object?> toMap() => {
    'id_pemesanan': idPemesanan,
    'judul': judul,
    'pesan': pesan,
    'waktu_kirim': waktuKirim.toIso8601String(),
    'sudah_dibaca': sudahDibaca ? 1 : 0,
  };
}
