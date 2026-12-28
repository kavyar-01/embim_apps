import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/local/notifikasi_dao.dart';
import 'detail_kecocokan_page.dart' show DetailKecocokanPage;
import 'models/cuaca.dart';
import 'models/models.dart';
import 'responsive.dart';
import 'services/draf_service.dart';
import 'services/mobil_service.dart';
import 'services/open_meteo_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9FB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF195CFF)),
        fontFamily: 'Roboto',
      ),
      home: const AturPerjalananPage(),
    );
  }
}

class AturPerjalananPage extends StatefulWidget {
  const AturPerjalananPage({super.key});

  static const routeName = '/atur_perjalanan';

  @override
  State<AturPerjalananPage> createState() => _AturPerjalananPageState();
}

class _AturPerjalananPageState extends State<AturPerjalananPage> {
  static const primary = Color(0xFF195CFF);
  static const dark = Color(0xFF172033);
  static const muted = Color(0xFF5F6B7D);

  final _drafService = const DrafService();
  final _mobilService = const MobilService();
  final _openMeteoService = OpenMeteoService();

  DrafPemesanan? _draf; // dibaca dari SQLite (penyimpanan internal)
  List<AreaGanjilGenap> _semuaArea = []; // dibaca dari MySQL (external)
  List<CuacaHarian> _prakiraanCuaca = [];
  LokasiCuaca? _lokasiCuaca;
  bool _memuatCuaca = false;
  String? _errorCuaca;
  int _permintaanCuaca = 0;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // READ: draf dari SQLite dan daftar area dari MySQL.
  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      var draf = await _drafService.aktif();
      final area = await _mobilService.daftarArea();
      if (draf != null) {
        final idAreaTujuan = area
            .where((item) => _kotaSama(item.kota, draf!.tujuan))
            .map((item) => item.idArea)
            .toSet();
        final areaValid = draf.areaDipilih.where(idAreaTujuan.contains).toList()
          ..sort();
        if (areaValid.length != draf.areaDipilih.length) {
          draf = await _drafService.ubah(draf.copyWith(areaDipilih: areaValid));
        }
      }
      if (!mounted) return;
      setState(() {
        _draf = draf;
        _semuaArea = area;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  // UPDATE: setiap perubahan langsung disimpan ke tabel draf_pemesanan.
  Future<void> _simpan(DrafPemesanan baru) async {
    try {
      final sebelumnya = _draf;
      final hasil = await _drafService.ubah(baru);
      if (mounted) {
        setState(() {
          _draf = hasil;
          if (sebelumnya != null &&
              (sebelumnya.tujuan != hasil.tujuan ||
                  sebelumnya.tanggalAmbil != hasil.tanggalAmbil ||
                  sebelumnya.tanggalKembali != hasil.tanggalKembali)) {
            _resetCuaca();
          }
        });
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal menyimpan: $e', gagal: true);
    }
  }

  void _resetCuaca() {
    _permintaanCuaca++;
    _prakiraanCuaca = [];
    _lokasiCuaca = null;
    _memuatCuaca = false;
    _errorCuaca = null;
  }

  Future<void> _cekCuaca() async {
    final draf = _draf;
    if (draf == null) return;
    final idPermintaan = ++_permintaanCuaca;
    setState(() {
      _memuatCuaca = true;
      _errorCuaca = null;
      _prakiraanCuaca = [];
      _lokasiCuaca = null;
    });

    try {
      final lokasi = await _openMeteoService.cariLokasi(draf.tujuan);
      if (!mounted || idPermintaan != _permintaanCuaca) return;
      if (lokasi.isEmpty) {
        setState(
          () => _errorCuaca = 'Kota tujuan tidak ditemukan. Periksa nama kota.',
        );
        return;
      }

      final pilihan = lokasi.length == 1
          ? lokasi.first
          : await _pilihLokasi(lokasi);
      if (pilihan == null || !mounted || idPermintaan != _permintaanCuaca) {
        return;
      }

      final semuaPrakiraan = await _openMeteoService.prakiraan(pilihan);
      if (!mounted || idPermintaan != _permintaanCuaca) return;
      final prakiraan = semuaPrakiraan.where((cuaca) {
        final tanggal = DateUtils.dateOnly(cuaca.tanggal);
        return !tanggal.isBefore(DateUtils.dateOnly(draf.tanggalAmbil)) &&
            !tanggal.isAfter(DateUtils.dateOnly(draf.tanggalKembali));
      }).toList();

      setState(() {
        _lokasiCuaca = pilihan;
        _prakiraanCuaca = prakiraan;
        if (prakiraan.isEmpty) {
          _errorCuaca =
              'Prakiraan untuk tanggal sewa belum tersedia. Open-Meteo '
              'menyediakan prakiraan hingga 16 hari ke depan.';
        }
      });
    } on OpenMeteoException catch (error) {
      if (mounted && idPermintaan == _permintaanCuaca) {
        setState(() => _errorCuaca = error.pesan);
      }
    } catch (error) {
      if (mounted && idPermintaan == _permintaanCuaca) {
        setState(() => _errorCuaca = 'Gagal memuat cuaca: $error');
      }
    } finally {
      if (mounted && idPermintaan == _permintaanCuaca) {
        setState(() => _memuatCuaca = false);
      }
    }
  }

  Future<LokasiCuaca?> _pilihLokasi(List<LokasiCuaca> lokasi) {
    return showDialog<LokasiCuaca>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih kota tujuan'),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final item in lokasi)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.nama),
                  subtitle: Text(
                    [item.admin1, item.negara]
                        .where((bagian) => bagian != null && bagian.isNotEmpty)
                        .join(', '),
                  ),
                  onTap: () => Navigator.pop(context, item),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  Future<void> _bukaAtribusiCuaca() async {
    final terbuka = await launchUrl(
      Uri.parse('https://open-meteo.com/'),
      mode: LaunchMode.externalApplication,
    );
    if (!terbuka && mounted) {
      tampilkanPesan(
        context,
        'Tidak dapat membuka situs Open-Meteo.',
        gagal: true,
      );
    }
  }

  List<AreaGanjilGenap> get _areaDipilih => _semuaArea
      .where((a) => _draf?.areaDipilih.contains(a.idArea) ?? false)
      .toList();

  List<AreaGanjilGenap> _areaUntukKota(String kota) =>
      _semuaArea.where((area) => _kotaSama(area.kota, kota)).toList();

  List<String> get _kotaTerdaftar =>
      _semuaArea.map((area) => area.kota).toSet().toList()..sort();

  bool _kotaSama(String pertama, String kedua) =>
      pertama.trim().toLowerCase() == kedua.trim().toLowerCase();

  Future<void> _ubahTujuan() async {
    final draf = _draf!;
    final asal = TextEditingController(text: draf.kotaAsal);
    final tujuan = TextEditingController(text: draf.tujuan);
    final idAreaTujuan = _areaUntukKota(draf.tujuan)
        .map((area) => area.idArea)
        .toSet();
    final dipilih = draf.areaDipilih.toSet().intersection(idAreaTujuan);
    final formKey = GlobalKey<FormState>();

    final simpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Tujuan & area berkendara',
                    style: TextStyle(
                      color: dark,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: asal,
                    decoration: const InputDecoration(labelText: 'Kota asal'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Kota asal wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tujuan,
                    decoration: const InputDecoration(labelText: 'Kota tujuan'),
                    onChanged: (value) {
                      final idAreaTersedia = _areaUntukKota(value)
                          .map((area) => area.idArea)
                          .toSet();
                      setSheet(() {
                        dipilih.removeWhere(
                          (idArea) => !idAreaTersedia.contains(idArea),
                        );
                      });
                    },
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Kota tujuan wajib diisi.'
                        : null,
                  ),
                  if (tujuan.text.trim().isNotEmpty &&
                      !_kotaTerdaftar.any(
                        (kota) => _kotaSama(kota, tujuan.text),
                      ) &&
                      _kotaTerdaftar.any(
                        (kota) => kota.toLowerCase().contains(
                          tujuan.text.trim().toLowerCase(),
                        ),
                      )) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Kota terdaftar:',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final kota
                            in _kotaTerdaftar
                                .where(
                                  (kota) => kota.toLowerCase().contains(
                                    tujuan.text.trim().toLowerCase(),
                                  ),
                                )
                                .take(5))
                          ActionChip(
                            label: Text(kota),
                            onPressed: () {
                              tujuan.text = kota;
                              setSheet(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Pilih area ganjil–genap yang akan dilewati',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (_areaUntukKota(tujuan.text).isEmpty)
                    Text(
                      'Belum ada area ganjil–genap terdaftar untuk '
                      '${tujuan.text.trim()}. Kamu dapat melanjutkan tanpa '
                      'memilih area.',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final area in _areaUntukKota(tujuan.text))
                          FilterChip(
                            label: Text(
                              '${area.namaArea} (${area.rentangJam})',
                            ),
                            selected: dipilih.contains(area.idArea),
                            onSelected: (pilih) => setSheet(() {
                              pilih
                                  ? dipilih.add(area.idArea)
                                  : dipilih.remove(area.idArea);
                            }),
                          ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      if (_areaUntukKota(tujuan.text).isNotEmpty &&
                          dipilih.isEmpty) {
                        tampilkanPesan(
                          sheetContext,
                          'Pilih minimal satu area di kota tujuan.',
                          gagal: true,
                        );
                        return;
                      }
                      Navigator.pop(sheetContext, true);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (simpan == true) {
      await _simpan(
        draf.copyWith(
          kotaAsal: asal.text.trim(),
          tujuan: tujuan.text.trim(),
          areaDipilih: dipilih.toList()..sort(),
        ),
      );
    }
  }

  Future<void> _ubahTanggal() async {
    final draf = _draf!;
    final hariIni = DateUtils.dateOnly(DateTime.now());
    final pilihan = await showDateRangePicker(
      context: context,
      firstDate: hariIni,
      lastDate: DateTime(hariIni.year + 1, hariIni.month, hariIni.day),
      initialDateRange: draf.tanggalAmbil.isBefore(hariIni)
          ? null
          : DateTimeRange(start: draf.tanggalAmbil, end: draf.tanggalKembali),
      helpText: 'Pilih tanggal ambil dan kembali',
    );
    if (pilihan == null) return;
    if (!pilihan.end.isAfter(pilihan.start)) {
      if (mounted) {
        tampilkanPesan(
          context,
          'Tanggal kembali harus minimal 1 hari setelah tanggal ambil.',
          gagal: true,
        );
      }
      return;
    }
    await _simpan(
      draf.copyWith(tanggalAmbil: pilihan.start, tanggalKembali: pilihan.end),
    );
  }

  String _keJam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  TimeOfDay _dariJam(String jam) {
    final menit = menitDariJam(jam);
    return TimeOfDay(hour: menit ~/ 60, minute: menit % 60);
  }

  Future<void> _ubahJam() async {
    final draf = _draf!;
    final mulai = await showTimePicker(
      context: context,
      initialTime: _dariJam(draf.jamMulai),
      helpText: 'Jam mulai berkendara',
    );
    if (mulai == null || !mounted) return;
    final selesai = await showTimePicker(
      context: context,
      initialTime: _dariJam(draf.jamSelesai),
      helpText: 'Jam selesai berkendara',
    );
    if (selesai == null || !mounted) return;
    if (menitDariJam(_keJam(selesai)) <= menitDariJam(_keJam(mulai))) {
      tampilkanPesan(
        context,
        'Jam selesai harus setelah jam mulai.',
        gagal: true,
      );
      return;
    }
    await _simpan(
      draf.copyWith(jamMulai: _keJam(mulai), jamSelesai: _keJam(selesai)),
    );
  }

  // READ / UPDATE / DELETE notifikasi di SQLite (ikon lonceng).
  Future<void> _bukaNotifikasi() async {
    const dao = NotifikasiDao();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => FutureBuilder<List<Notifikasi>>(
          future: dao.ambilSemua(),
          builder: (context, snapshot) {
            final daftar = snapshot.data ?? const <Notifikasi>[];
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pengingat perjalanan',
                    style: TextStyle(
                      color: dark,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (snapshot.connectionState != ConnectionState.done)
                    const LoadingView()
                  else if (daftar.isEmpty)
                    const EmptyView(
                      pesan:
                          'Belum ada pengingat. Pengingat dibuat otomatis '
                          'saat pemesanan dikonfirmasi dengan opsi '
                          '"Ingatkan sebelum berangkat".',
                      icon: Icons.notifications_off_outlined,
                    )
                  else
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final n in daftar)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                n.sudahDibaca
                                    ? Icons.notifications_none
                                    : Icons.notifications_active,
                                color: primary,
                              ),
                              title: Text(
                                n.judul,
                                style: TextStyle(
                                  fontWeight: n.sudahDibaca
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${n.pesan}\n${formatTanggal(n.waktuKirim)} '
                                '${jamPendek('${n.waktuKirim.hour}:${n.waktuKirim.minute}')}',
                              ),
                              isThreeLine: true,
                              onTap: () async {
                                await dao.tandaiDibaca(n.idNotifikasi!);
                                setSheet(() {});
                              },
                              trailing: IconButton(
                                tooltip: 'Hapus pengingat',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  await dao.hapus(n.idNotifikasi!);
                                  setSheet(() {});
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _konfirmasiDestinasi() async {
    final draf = _draf!;
    if (_areaUntukKota(draf.tujuan).isNotEmpty && draf.areaDipilih.isEmpty) {
      tampilkanPesan(
        context,
        'Pilih area ganjil–genap yang akan dilewati di kota tujuan.',
        gagal: true,
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: DetailKecocokanPage.routeName),
        builder: (context) => const DetailKecocokanPage(),
      ),
    );
    // Draf mungkin berubah di halaman berikutnya (mis. ganti kendaraan).
    if (mounted) _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _memuat
                  ? const Center(
                      child: LoadingView(pesan: 'Memuat perjalanan...'),
                    )
                  : _error != null
                  ? Center(
                      child: ErrorView(pesan: _error!, onCobaLagi: _muat),
                    )
                  : _draf == null
                  ? Center(
                      child: EmptyView(
                        pesan:
                            'Belum ada kendaraan yang dipilih.\n'
                            'Pilih mobil dari katalog terlebih dahulu.',
                        icon: Icons.directions_car_outlined,
                        labelAksi: 'Buka Katalog Mobil',
                        aksi: () =>
                            Navigator.of(context)
                                .pushReplacementNamed('/car_catalog'),
                      ),
                    )
                  : _buildIsi(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIsi() {
    return SingleChildScrollView(
      padding: Responsif.paddingTengah(context, maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBanner(),
          const SizedBox(height: 12),
          _buildTripDetails(),
          const SizedBox(height: 12),
          _buildCuaca(),
          const SizedBox(height: 12),
          _buildGanjilGenap(),
          const SizedBox(height: 12),
          _buildNotice(),
          const SizedBox(height: 12),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _konfirmasiDestinasi,
              label: const Text(
                'Konfirmasi Destinasi',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE9EDF2))),
      ),
      child: KontenTengah(
        maxWidth: 640,
        child: Row(
          children: [
            _headerButton(
              Icons.arrow_back_rounded,
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Destinasi',
                    style: TextStyle(
                      color: dark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'EMBIM • Sewa antarkota',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            _headerButton(
              Icons.notifications_none_rounded,
              onTap: _bukaNotifikasi,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerButton(IconData icon, {VoidCallback? onTap}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E9EF)),
      ),
      child: IconButton(
        onPressed: onTap ?? () {},
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 20, color: muted),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDF5FF), Color(0xFFDDEBFF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.near_me_outlined, size: 12, color: primary),
                SizedBox(width: 5),
                Text(
                  'PERJALANAN LUAR KOTA',
                  style: TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ke ${_draf!.tujuan} tanpa tebak aturan jalan',
            style: const TextStyle(
              color: dark,
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cocokkan pelat kendaraan dengan area, tanggal, '
            'dan jam perjalananmu.',
            style: TextStyle(color: muted, fontSize: 13, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildTripDetails() {
    final draf = _draf!;
    final area = _areaDipilih;
    return _whiteCard(
      child: Column(
        children: [
          _detailRow(
            icon: Icons.directions_car_outlined,
            label: 'Kendaraan',
            value: draf.mobil.nama,
            subtitle: '${draf.mobil.noPelat} • ${draf.mobil.labelPelat}',
          ),
          _divider(),
          _detailRow(
            icon: Icons.location_on_outlined,
            label: 'Tujuan / area berkendara',
            value: '${draf.kotaAsal} → ${draf.tujuan}',
            subtitle: area.isEmpty
                ? 'Belum ada area dipilih'
                : area.map((a) => a.namaArea).join(' • '),
            onTap: _ubahTujuan,
          ),
          _divider(),
          _detailRow(
            icon: Icons.calendar_month_outlined,
            label: 'Tanggal sewa',
            value: formatRentang(draf.tanggalAmbil, draf.tanggalKembali),
            subtitle: '${draf.hitungDurasi()} hari',
            onTap: _ubahTanggal,
          ),
          _divider(),
          _detailRow(
            icon: Icons.access_time_rounded,
            label: 'Perkiraan jam berkendara',
            value:
                '${jamPendek(draf.jamMulai)} — ${jamPendek(draf.jamSelesai)} WIB',
            onTap: _ubahJam,
          ),
        ],
      ),
    );
  }

  Widget _buildCuaca() {
    return _whiteCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _iconBox(Icons.cloud_outlined),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cuaca di kota tujuan',
                        style: TextStyle(
                          color: dark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Cek prakiraan selama tanggal sewa',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _memuatCuaca ? null : _cekCuaca,
              icon: _memuatCuaca
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.wb_cloudy_outlined, size: 18),
              label: Text(
                _memuatCuaca ? 'Memuat cuaca...' : 'Cek prakiraan cuaca',
              ),
            ),
            if (_errorCuaca != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorCuaca!,
                style: const TextStyle(color: Color(0xFFB42318), fontSize: 12),
              ),
            ],
            if (_prakiraanCuaca.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Prakiraan ${_lokasiCuaca!.label}',
                style: const TextStyle(
                  color: dark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final cuaca in _prakiraanCuaca) _barisCuaca(cuaca),
            ],
            const SizedBox(height: 8),
            InkWell(
              onTap: _bukaAtribusiCuaca,
              child: const Text(
                'Data cuaca: Open-Meteo',
                style: TextStyle(color: primary, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barisCuaca(CuacaHarian cuaca) {
    final ikon = switch (cuaca.kodeCuaca) {
      0 || 1 => Icons.wb_sunny_outlined,
      45 || 48 || 2 || 3 => Icons.cloud_outlined,
      95 || 96 || 99 => Icons.thunderstorm_outlined,
      71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit,
      _ => Icons.umbrella_outlined,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(ikon, color: primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatTanggalPanjang(cuaca.tanggal)} • ${cuaca.kondisi}',
                  style: const TextStyle(color: dark, fontSize: 12),
                ),
                if (cuaca.peluangHujanMaksimum != null)
                  Text(
                    'Peluang hujan maks. ${cuaca.peluangHujanMaksimum}%',
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
              ],
            ),
          ),
          Text(
            '${cuaca.suhuMinimum.round()}°–${cuaca.suhuMaksimum.round()}°C',
            style: const TextStyle(
              color: dark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            _iconBox(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF596579),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      color: dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 1, color: Color(0xFFF0F2F5)),
    );
  }

  Widget _buildGanjilGenap() {
    final dipilih = _areaDipilih;
    final tersedia = _areaUntukKota(_draf!.tujuan);
    return _whiteCard(
      child: _detailRow(
        icon: Icons.filter_center_focus_rounded,
        label: 'Area ganjil–genap',
        value: dipilih.isEmpty
            ? tersedia.isEmpty
                  ? 'Tidak ada area terdaftar'
                  : 'Belum ada area dipilih'
            : '${dipilih.length} area dipilih',
        subtitle: dipilih.isEmpty
            ? tersedia.isEmpty
                  ? 'Tujuan ini dapat dilanjutkan tanpa memilih area.'
                  : 'Pilih area yang akan dilewati.'
            : dipilih.map((area) => area.namaArea).join(' • '),
        onTap: _ubahTujuan,
      ),
    );
  }

  Widget _buildNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE7BA)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFB45309)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aturan dapat berubah sesuai area aktif, '
              'tanggal, dan waktu.',
              style: TextStyle(
                color: Color(0xFF9A4A0B),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE8EDF7)),
      ),
      child: Icon(icon, color: primary, size: 19),
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E9EF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
