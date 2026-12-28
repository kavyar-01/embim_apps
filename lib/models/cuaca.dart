class LokasiCuaca {
  const LokasiCuaca({
    required this.nama,
    required this.negara,
    required this.latitude,
    required this.longitude,
    this.admin1,
  });

  final String nama;
  final String negara;
  final String? admin1;
  final double latitude;
  final double longitude;

  String get label => [
    nama,
    admin1,
    negara,
  ].where((bagian) => bagian != null && bagian.isNotEmpty).join(', ');

  factory LokasiCuaca.fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    if (json['name'] is! String ||
        json['country'] is! String ||
        latitude is! num ||
        longitude is! num) {
      throw const OpenMeteoException(
        'Data lokasi dari layanan cuaca tidak valid.',
      );
    }
    return LokasiCuaca(
      nama: json['name'] as String,
      negara: json['country'] as String,
      admin1: json['admin1'] as String?,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }
}

class CuacaHarian {
  const CuacaHarian({
    required this.tanggal,
    required this.kodeCuaca,
    required this.suhuMinimum,
    required this.suhuMaksimum,
    this.peluangHujanMaksimum,
  });

  final DateTime tanggal;
  final int kodeCuaca;
  final double suhuMinimum;
  final double suhuMaksimum;
  final int? peluangHujanMaksimum;

  String get kondisi => switch (kodeCuaca) {
    0 => 'Cerah',
    1 => 'Cerah berawan',
    2 => 'Berawan sebagian',
    3 => 'Berawan',
    45 || 48 => 'Berkabut',
    51 || 53 || 55 || 56 || 57 => 'Gerimis',
    61 || 63 || 65 || 66 || 67 => 'Hujan',
    71 || 73 || 75 || 77 || 85 || 86 => 'Salju',
    80 || 81 || 82 => 'Hujan lokal',
    95 || 96 || 99 => 'Badai petir',
    _ => 'Kondisi tidak diketahui',
  };
}

class OpenMeteoException implements Exception {
  const OpenMeteoException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}
