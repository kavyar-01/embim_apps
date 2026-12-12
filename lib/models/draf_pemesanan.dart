import '../utils/format.dart';
import 'detail_kecocokan.dart';
import 'mobil.dart';
import 'pemesanan.dart';

/// Draf pemesanan yang sedang disusun pengguna, disimpan di SQLite
/// (penyimpanan internal) tabel `draf_pemesanan`.
///
/// Alur: Detail Car membuat draf (Create) → Atur Perjalanan, Detail
/// Kecocokan, dan Review Pemesanan membaca dan mengubah draf (Read/Update)
/// → Konfirmasi Pemesanan mengirim draf ke MySQL lalu menghapusnya (Delete).
class DrafPemesanan with PerhitunganSewa {
  DrafPemesanan({
    this.idDraf,
    required this.mobil,
    this.kotaAsal = 'Bandung',
    this.tujuan = 'Jakarta Pusat',
    this.areaDipilih = const [],
    required this.tanggalAmbil,
    required this.tanggalKembali,
    this.jamMulai = '07:00',
    this.jamSelesai = '10:00',
    this.sesuaiGanjilGenap = true,
    this.setujuKecocokan = false,
    this.ingatkan = true,
    this.catatan = '',
    this.idMetode,
    this.detailKecocokan = const [],
  });

  final int? idDraf;
  @override
  final Mobil mobil;
  final String kotaAsal;
  final String tujuan;
  final List<int> areaDipilih; // id_area yang akan dilewati
  @override
  final DateTime tanggalAmbil;
  @override
  final DateTime tanggalKembali;
  @override
  final String jamMulai; // "07:00"
  final String jamSelesai; // "10:00"
  final bool sesuaiGanjilGenap;
  final bool setujuKecocokan;
  final bool ingatkan;
  final String catatan;
  final int? idMetode;
  final List<DetailKecocokan> detailKecocokan;

  /// Draf baru: sewa mulai besok selama 2 hari.
  factory DrafPemesanan.baru(Mobil mobil) {
    final besok = DateTime.now().add(const Duration(days: 1));
    final ambil = DateTime(besok.year, besok.month, besok.day);
    return DrafPemesanan(
      mobil: mobil,
      tanggalAmbil: ambil,
      tanggalKembali: ambil.add(const Duration(days: 2)),
    );
  }

  int get jumlahSesuai => detailKecocokan.where((d) => d.isSesuai()).length;
  bool get semuaSesuai =>
      detailKecocokan.isNotEmpty && jumlahSesuai == detailKecocokan.length;

  String get rentangJam => '${jamPendek(jamMulai)}–${jamPendek(jamSelesai)}';

  DrafPemesanan copyWith({
    Mobil? mobil,
    String? kotaAsal,
    String? tujuan,
    List<int>? areaDipilih,
    DateTime? tanggalAmbil,
    DateTime? tanggalKembali,
    String? jamMulai,
    String? jamSelesai,
    bool? sesuaiGanjilGenap,
    bool? setujuKecocokan,
    bool? ingatkan,
    String? catatan,
    int? idMetode,
    List<DetailKecocokan>? detailKecocokan,
  }) {
    return DrafPemesanan(
      idDraf: idDraf,
      mobil: mobil ?? this.mobil,
      kotaAsal: kotaAsal ?? this.kotaAsal,
      tujuan: tujuan ?? this.tujuan,
      areaDipilih: areaDipilih ?? this.areaDipilih,
      tanggalAmbil: tanggalAmbil ?? this.tanggalAmbil,
      tanggalKembali: tanggalKembali ?? this.tanggalKembali,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      sesuaiGanjilGenap: sesuaiGanjilGenap ?? this.sesuaiGanjilGenap,
      setujuKecocokan: setujuKecocokan ?? this.setujuKecocokan,
      ingatkan: ingatkan ?? this.ingatkan,
      catatan: catatan ?? this.catatan,
      idMetode: idMetode ?? this.idMetode,
      detailKecocokan: detailKecocokan ?? this.detailKecocokan,
    );
  }

  /// Baris tabel SQLite `draf_pemesanan`.
  Map<String, Object?> toMap() => {
    'id_mobil': mobil.idMobil,
    'nama_mobil': mobil.nama,
    'tahun': mobil.tahun,
    'jumlah_kursi': mobil.jumlahKursi,
    'bahan_bakar': mobil.bahanBakar,
    'transmisi': mobil.transmisi,
    'stok': mobil.stok,
    'harga_per_hari': mobil.hargaPerHari,
    'gambar': mobil.gambar,
    'no_pelat': mobil.noPelat,
    'kota_asal': kotaAsal,
    'tujuan': tujuan,
    'area_dipilih': areaDipilih.join(','),
    'tanggal_ambil': tanggalSql(tanggalAmbil),
    'tanggal_kembali': tanggalSql(tanggalKembali),
    'jam_mulai': jamMulai,
    'jam_selesai': jamSelesai,
    'sesuai_ganjil_genap': sesuaiGanjilGenap ? 1 : 0,
    'setuju_kecocokan': setujuKecocokan ? 1 : 0,
    'ingatkan': ingatkan ? 1 : 0,
    'catatan': catatan,
    'id_metode': idMetode,
    'diubah_pada': DateTime.now().toIso8601String(),
  };

  factory DrafPemesanan.fromMap(
    Map<String, Object?> map, {
    List<DetailKecocokan> detailKecocokan = const [],
  }) {
    final area = (map['area_dipilih'] as String? ?? '')
        .split(',')
        .where((e) => e.isNotEmpty)
        .map(int.parse)
        .toList();
    return DrafPemesanan(
      idDraf: keInt(map['id_draf']),
      mobil: Mobil(
        idMobil: keInt(map['id_mobil']),
        nama: map['nama_mobil'] as String? ?? '-',
        tahun: keInt(map['tahun']),
        jumlahKursi: keInt(map['jumlah_kursi']),
        bahanBakar: map['bahan_bakar'] as String? ?? '-',
        transmisi: map['transmisi'] as String? ?? '-',
        stok: keInt(map['stok']),
        hargaPerHari: keInt(map['harga_per_hari']),
        gambar: map['gambar'] as String? ?? '',
        noPelat: map['no_pelat'] as String? ?? '',
      ),
      kotaAsal: map['kota_asal'] as String? ?? 'Bandung',
      tujuan: map['tujuan'] as String? ?? 'Jakarta Pusat',
      areaDipilih: area,
      tanggalAmbil: parseTanggal(map['tanggal_ambil'] as String),
      tanggalKembali: parseTanggal(map['tanggal_kembali'] as String),
      jamMulai: map['jam_mulai'] as String? ?? '07:00',
      jamSelesai: map['jam_selesai'] as String? ?? '10:00',
      sesuaiGanjilGenap: keBool(map['sesuai_ganjil_genap']),
      setujuKecocokan: keBool(map['setuju_kecocokan']),
      ingatkan: keBool(map['ingatkan']),
      catatan: map['catatan'] as String? ?? '',
      idMetode: map['id_metode'] == null ? null : keInt(map['id_metode']),
      detailKecocokan: detailKecocokan,
    );
  }
}
