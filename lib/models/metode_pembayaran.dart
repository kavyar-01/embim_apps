import '../utils/format.dart';

/// Kelas abstrak MetodePembayaran (class diagram) / tabel
/// `metode_pembayaran` (TRD). Kolom `jenis` menentukan kelas turunannya:
/// DompetDigital atau TransferBank (generalisasi).
abstract class MetodePembayaran {
  const MetodePembayaran({
    required this.idMetode,
    required this.namaMetode,
    required this.namaAkun,
    required this.noTujuan,
    required this.logo,
  });

  final int idMetode;
  final String namaMetode;
  final String namaAkun;
  final String noTujuan;
  final String logo;

  /// Label kelompok di halaman Konfirmasi Pemesanan.
  String get labelJenis;

  /// Label nomor tujuan, berbeda untuk setiap kelas turunan.
  String get labelNomor;

  /// Instruksi pembayaran (di-override oleh kelas turunan).
  String tampilkanInstruksi();

  factory MetodePembayaran.fromJson(Map<String, dynamic> json) {
    final jenis = (json['jenis'] ?? json['jenis_metode']) as String?;
    final id = keInt(json['id_metode']);
    final nama = json['nama_metode'] as String? ?? '-';
    final akun = json['nama_akun'] as String? ?? '-';
    final nomor = json['no_tujuan'] as String? ?? '-';
    final logo = json['logo'] as String? ?? '';
    return jenis == 'transfer_bank'
        ? TransferBank(
            idMetode: id,
            namaMetode: nama,
            namaAkun: akun,
            noTujuan: nomor,
            logo: logo,
          )
        : DompetDigital(
            idMetode: id,
            namaMetode: nama,
            namaAkun: akun,
            noTujuan: nomor,
            logo: logo,
          );
  }
}

class DompetDigital extends MetodePembayaran {
  const DompetDigital({
    required super.idMetode,
    required super.namaMetode,
    required super.namaAkun,
    required super.noTujuan,
    required super.logo,
  });

  String get noTelepon => noTujuan;

  @override
  String get labelJenis => 'Dompet Digital';

  @override
  String get labelNomor => 'Nomor Telepon';

  @override
  String tampilkanInstruksi() =>
      'Buka aplikasi $namaMetode, pilih Kirim/Transfer ke nomor $noTelepon '
      'atas nama $namaAkun.';
}

class TransferBank extends MetodePembayaran {
  const TransferBank({
    required super.idMetode,
    required super.namaMetode,
    required super.namaAkun,
    required super.noTujuan,
    required super.logo,
  });

  String get noRekening => noTujuan;

  @override
  String get labelJenis => 'Transfer Bank';

  @override
  String get labelNomor => 'Nomor Rekening';

  @override
  String tampilkanInstruksi() =>
      'Transfer melalui ATM, mobile banking, atau teller ke rekening '
      '$namaMetode $noRekening atas nama $namaAkun.';
}
