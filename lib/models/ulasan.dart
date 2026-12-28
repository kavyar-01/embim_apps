import '../utils/format.dart';

/// Kelas Ulasan (class diagram) / tabel `ulasan` (TRD).
class Ulasan {
  const Ulasan({
    this.idUlasan,
    required this.idPemesanan,
    required this.rating,
    required this.komentar,
    this.tanggal,
    this.namaPengguna,
    this.namaMobil,
  });

  final int? idUlasan; // null jika belum tersimpan di database
  final int idPemesanan;
  final int rating;
  final String komentar;
  final DateTime? tanggal;
  final String? namaPengguna; // hanya untuk testimoni di Landing Page
  final String? namaMobil;

  factory Ulasan.fromJson(Map<String, dynamic> json) => Ulasan(
    idUlasan: keInt(json['id_ulasan']),
    idPemesanan: keInt(json['id_pemesanan']),
    rating: keInt(json['rating']),
    komentar: json['komentar'] as String? ?? '',
    tanggal: json['tanggal'] == null
        ? null
        : parseTanggal(json['tanggal'] as String),
    namaPengguna: json['nama_pengguna'] as String?,
    namaMobil: json['nama_mobil'] as String?,
  );

  /// Body untuk POST /api/ulasan (Create) dan PUT /api/ulasan/:id (Update).
  Map<String, dynamic> toJson() => {
    'id_pemesanan': idPemesanan,
    'rating': rating,
    'komentar': komentar,
  };
}
