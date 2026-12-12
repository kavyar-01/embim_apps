import '../utils/format.dart';

/// Enumerasi StatusKecocokan (class diagram).
enum StatusKecocokan {
  sesuai,
  tidakSesuai;

  /// Nilai yang disimpan di kolom `status_kecocokan`.
  String get nilaiDb => this == sesuai ? 'sesuai' : 'tidak_sesuai';

  String get label => this == sesuai ? 'SESUAI' : 'TIDAK SESUAI';

  static StatusKecocokan dariDb(String nilai) =>
      nilai == 'sesuai' ? sesuai : tidakSesuai;
}

/// Kelas DetailKecocokan (class diagram) / tabel `detail_kecocokan` (TRD).
/// Satu objek = hasil cek ganjil-genap untuk satu tanggal di satu area.
class DetailKecocokan {
  const DetailKecocokan({
    required this.idArea,
    required this.namaArea,
    required this.kota,
    required this.tanggal,
    required this.status,
  });

  final int idArea;
  final String namaArea;
  final String kota;
  final DateTime tanggal;
  final StatusKecocokan status;

  bool isSesuai() => status == StatusKecocokan.sesuai;

  /// Menentukan status: pelat ganjil cocok di tanggal ganjil dan
  /// pelat genap cocok di tanggal genap. Jika aturan sedang tidak berlaku
  /// (akhir pekan atau di luar jam pembatasan), hasilnya selalu sesuai.
  static StatusKecocokan tentukanStatus({
    required int digitPelat,
    required DateTime tanggal,
    required bool aturanBerlaku,
  }) {
    if (!aturanBerlaku) return StatusKecocokan.sesuai;
    return digitPelat.isOdd == tanggal.day.isOdd
        ? StatusKecocokan.sesuai
        : StatusKecocokan.tidakSesuai;
  }

  /// Dari JSON API MySQL (hasil JOIN dengan area_ganjil_genap).
  factory DetailKecocokan.fromJson(Map<String, dynamic> json) =>
      DetailKecocokan(
        idArea: keInt(json['id_area']),
        namaArea: json['nama_area'] as String? ?? '',
        kota: json['kota'] as String? ?? '',
        tanggal: parseTanggal(json['tanggal'] as String),
        status: StatusKecocokan.dariDb(json['status_kecocokan'] as String),
      );

  /// Dari baris SQLite tabel `draf_detail_kecocokan`.
  factory DetailKecocokan.fromMap(Map<String, Object?> map) => DetailKecocokan(
    idArea: keInt(map['id_area']),
    namaArea: map['nama_area'] as String? ?? '',
    kota: map['kota'] as String? ?? '',
    tanggal: parseTanggal(map['tanggal'] as String),
    status: StatusKecocokan.dariDb(map['status_kecocokan'] as String),
  );

  /// Bentuk JSON untuk dikirim ke API saat membuat pemesanan.
  Map<String, dynamic> toJson() => {
    'id_area': idArea,
    'tanggal': tanggalSql(tanggal),
    'status_kecocokan': status.nilaiDb,
  };
}
