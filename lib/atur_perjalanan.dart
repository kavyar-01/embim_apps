import 'package:flutter/material.dart';

import 'data/local/notifikasi_dao.dart';
import 'detail_kecocokan_page.dart' show DetailKecocokanPage;
import 'models/models.dart';
import 'responsive.dart';
import 'services/draf_service.dart';
import 'services/mobil_service.dart';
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

  DrafPemesanan? _draf; // dibaca dari SQLite (penyimpanan internal)
  List<AreaGanjilGenap> _semuaArea = []; // dibaca dari MySQL (external)
  bool _memuat = true;
  String? _error;

  bool get sesuaiGanjilGenap => _draf?.sesuaiGanjilGenap ?? true;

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
      // Draf baru belum punya area: pilih tiga area pertama sebagai awal.
      if (draf != null && draf.areaDipilih.isEmpty && area.isNotEmpty) {
        draf = await _drafService.ubah(
          draf.copyWith(areaDipilih: area.take(3).map((a) => a.idArea).toList()),
        );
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
      final hasil = await _drafService.ubah(baru);
      if (mounted) setState(() => _draf = hasil);
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal menyimpan: $e', gagal: true);
    }
  }

  List<AreaGanjilGenap> get _areaDipilih => _semuaArea
      .where((a) => _draf?.areaDipilih.contains(a.idArea) ?? false)
      .toList();

  Future<void> _ubahTujuan() async {
    final draf = _draf!;
    final asal = TextEditingController(text: draf.kotaAsal);
    final tujuan = TextEditingController(text: draf.tujuan);
    final dipilih = {...draf.areaDipilih};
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
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Kota tujuan wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Area ganjil–genap yang dilewati',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final area in _semuaArea)
                        FilterChip(
                          label: Text('${area.namaArea} (${area.rentangJam})'),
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
                      if (dipilih.isEmpty) {
                        tampilkanPesan(
                          sheetContext,
                          'Pilih minimal satu area.',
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
      tampilkanPesan(context, 'Jam selesai harus setelah jam mulai.', gagal: true);
      return;
    }
    await _simpan(draf.copyWith(jamMulai: _keJam(mulai), jamSelesai: _keJam(selesai)));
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
                      pesan: 'Belum ada pengingat. Pengingat dibuat otomatis '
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
    if (draf.areaDipilih.isEmpty) {
      tampilkanPesan(context, 'Pilih minimal satu area berkendara.', gagal: true);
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
                  ? const Center(child: LoadingView(pesan: 'Memuat perjalanan...'))
                  : _error != null
                  ? Center(child: ErrorView(pesan: _error!, onCobaLagi: _muat))
                  : _draf == null
                  ? Center(
                      child: EmptyView(
                        pesan: 'Belum ada kendaraan yang dipilih.\n'
                            'Pilih mobil dari katalog terlebih dahulu.',
                        icon: Icons.directions_car_outlined,
                        labelAksi: 'Buka Katalog Mobil',
                        aksi: () => Navigator.of(context)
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
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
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
            value: '${jamPendek(draf.jamMulai)} — ${jamPendek(draf.jamSelesai)} WIB',
            onTap: _ubahJam,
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
    return _whiteCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            _iconBox(Icons.filter_center_focus_rounded),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sesuai ganjil–genap',
                    style: TextStyle(
                      color: dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: sesuaiGanjilGenap,
              // UPDATE draf: preferensi disimpan ke SQLite.
              onChanged: (value) =>
                  _simpan(_draf!.copyWith(sesuaiGanjilGenap: value)),
              activeTrackColor: primary,
              activeThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE2E7EF),
              inactiveThumbColor: Colors.white,
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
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
