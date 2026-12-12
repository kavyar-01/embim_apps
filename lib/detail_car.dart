import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'atur_perjalanan.dart' show AturPerjalananPage;
import 'landing_page.dart' show EmbimBottomNavBar;
import 'models/mobil.dart';
import 'my_bookings_page.dart' show MyBookingsPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/draf_service.dart';
import 'services/mobil_service.dart';
import 'widgets/status_view.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: kDebugMode,
      builder: (context) => const CarDetailMobileApp(),
    ),
  );
}

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);

class CarDetailMobileApp extends StatelessWidget {
  const CarDetailMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMBIM — Sewa Mobil',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue),
        scaffoldBackgroundColor: pageBackground,
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: ink,
          displayColor: ink,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      home: const CarDetailPage(),
    );
  }
}

// MODEL PEMESANAN

class BookingRequest {
  const BookingRequest({required this.pickup, required this.returnDate});

  final DateTime pickup;
  final DateTime returnDate;

  static const dailyPrice = 750000;

  int get days {
    final start = DateTime.utc(pickup.year, pickup.month, pickup.day);

    final end = DateTime.utc(returnDate.year, returnDate.month, returnDate.day);

    return end.difference(start).inDays;
  }

  int get total => days * dailyPrice;
}

// FORMAT RUPIAH DAN TANGGAL

String rupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'Rp $formatted';
}

String displayDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

DateTime nextCalendarDay(DateTime date) {
  return DateTime(date.year, date.month, date.day + 1);
}

// HALAMAN DETAIL MOBIL

class CarDetailPage extends StatefulWidget {
  const CarDetailPage({
    super.key,
    this.idMobil,
    this.onNavigate,
    this.onBooking,
    this.navigationIndex = 0,
  }) : assert(navigationIndex >= 0 && navigationIndex < 4);

  /// id_mobil yang ditampilkan. Jika null, diambil dari argumen route
  /// (Navigator.pushNamed(context, '/detail_car', arguments: id)).
  final int? idMobil;

  // Hubungkan dengan navigasi aplikasi Anda.
  final ValueChanged<String>? onNavigate;

  // Hubungkan dengan API pemesanan Anda.
  final Future<void> Function(BookingRequest request)? onBooking;

  // Menu aktif:
  // 0 = Home
  // 1 = My Booking
  // 2 = Maintenance
  // 3 = Account
  final int navigationIndex;

  @override
  State<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends State<CarDetailPage> {
  DateTime? _pickup;
  DateTime? _returnDate;

  final _service = const MobilService();
  Mobil? _mobil; // dari tabel `mobil` MySQL
  List<Mobil> _lainnya = [];
  bool _memuat = true;
  String? _error;
  bool _sudahDimuat = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahDimuat) return;
    _sudahDimuat = true;
    _muat();
  }

  int? get _idMobil =>
      widget.idMobil ?? ModalRoute.of(context)?.settings.arguments as int?;

  // READ (external): detail mobil dan kendaraan lainnya dari MySQL.
  Future<void> _muat() async {
    final id = _idMobil;
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      if (id == null) throw Exception('Mobil belum dipilih dari katalog.');
      final mobil = await _service.detail(id);
      final lainnya = await _service.daftar(kecuali: id);
      if (!mounted) return;
      setState(() {
        _mobil = mobil;
        _lainnya = lainnya.take(3).toList();
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _navigate(String route) {
    if (widget.onNavigate != null) {
      widget.onNavigate!(route);
      return;
    }

    if (route == 'browse') {
      Navigator.of(context).pop();
      return;
    }
    if (route == 'home') {
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    if (route == 'login') {
      Navigator.of(context).pushNamed('/login');
      return;
    }
    if (route == 'signup') {
      Navigator.of(context).pushNamed('/register');
      return;
    }
    if (route == 'bookings') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (context) => const MyBookingsPage()),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Halaman ini belum tersedia.')),
    );
  }

  Future<void> _chooseDate({required bool pickup}) async {
    final now = DateUtils.dateOnly(DateTime.now());

    final first = pickup ? now : nextCalendarDay(_pickup ?? now);

    final maximumReturn = DateTime(now.year + 5, 12, 31);

    // Setiap pickup harus menyisakan satu hari untuk pengembalian.
    final last = pickup
        ? DateTime(
            maximumReturn.year,
            maximumReturn.month,
            maximumReturn.day - 1,
          )
        : maximumReturn;

    final previous = pickup ? _pickup : _returnDate;

    final initial = previous != null && !previous.isBefore(first)
        ? previous
        : first;

    final selected = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(last) ? last : initial,
      firstDate: first,
      lastDate: last,
      helpText: pickup
          ? 'Pilih tanggal pengambilan'
          : 'Pilih tanggal pengembalian',
    );

    if (!mounted || selected == null) return;

    setState(() {
      if (pickup) {
        _pickup = selected;

        if (_returnDate != null && !_returnDate!.isAfter(selected)) {
          _returnDate = null;
        }
      } else {
        _returnDate = selected;
      }
    });
  }

  // CREATE (internal): membuat draf pemesanan di SQLite untuk mobil ini,
  // lalu lanjut mengatur perjalanan.
  Future<void> _continueBooking() async {
    final mobil = _mobil;
    if (mobil == null) return;
    try {
      await const DrafService().buatDari(mobil);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: AturPerjalananPage.routeName),
          builder: (context) => const AturPerjalananPage(),
        ),
      );
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  void _bukaMobil(Mobil mobil) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => CarDetailPage(idMobil: mobil.idMobil),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat || _error != null || _mobil == null) {
      return Scaffold(
        bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              Expanded(
                child: Center(
                  child: _memuat
                      ? const LoadingView(pesan: 'Memuat detail mobil...')
                      : ErrorView(
                          pesan: _error ?? 'Mobil tidak ditemukan.',
                          onCobaLagi: _muat,
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final mobil = _mobil!;
    return Scaffold(
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              KontenTengah(
                maxWidth: 760,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () => _navigate('maintenance'),
                          icon: const Icon(Icons.build_outlined, size: 16),
                          label: const Text('Pusat Perawatan'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryBlue,
                            side: const BorderSide(color: Color(0xFFBEDBFF)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _HeroCard(mobil: mobil),
                      const SizedBox(height: 16),
                      _bookingCard(),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Deskripsi',
                        icon: Icons.description_outlined,
                        child: Text(
                          mobil.deskripsi.isEmpty
                              ? '${mobil.nama} siap menemani perjalanan Anda.'
                              : mobil.deskripsi,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: Color(0xFF4A5565),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Highlights(mobil: mobil),
                      const SizedBox(height: 16),
                      const _SectionCard(
                        title: 'Denda & Pengembalian Dana',
                        icon: Icons.info_outline,
                        iconColor: muted,
                        child: Column(
                          children: [
                            _PolicyNotice(
                              title: 'Denda Keterlambatan',
                              description:
                                  'Pengembalian kendaraan melewati '
                                  'tanggal yang ditentukan dikenakan denda '
                                  'Rp 700.000 per hari keterlambatan.',
                              icon: Icons.warning_amber_rounded,
                              color: Color(0xFFE7000B),
                              background: Color(0xFFFEF2F2),
                              outline: Color(0xFFFFC9C9),
                            ),
                            SizedBox(height: 16),
                            _PolicyNotice(
                              title: 'Kebijakan Pembatalan',
                              description:
                                  'Pembatalan mengembalikan 80% dari total '
                                  'harga. 20% dipotong untuk biaya '
                                  'administrasi.',
                              icon: Icons.history,
                              color: Color(0xFFBB4D00),
                              background: Color(0xFFFFFBEB),
                              outline: Color(0xFFFEE685),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _Requirements(),
                      const SizedBox(height: 16),
                      _otherVehicles(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: KontenTengah(
        maxWidth: 728,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  Transform.translate(
                    offset: const Offset(-8, 0),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: ink),
                      tooltip: 'Kembali',
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text(
                      'EMBIM',
                      style: TextStyle(
                        color: primaryBlue,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: AuthService.instance.penggunaAktif,
                  builder: (context, akun, _) => akun == null
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _navigate('login'),
                              child: const Text(
                                'Masuk',
                                style: TextStyle(color: ink),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => _navigate('signup'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF155DFC),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                shape: const StadiumBorder(),
                                textStyle: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Daftar'),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }



  Widget _bookingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDBEAFE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x20155DFC),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'HARGA SEWA',
            style: TextStyle(
              color: Color(0xFF6A7282),
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: rupiah(_mobil!.hargaPerHari),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const TextSpan(
                  text: ' / hari',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: primaryBlue),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'STOK TERSEDIA',
                    style: TextStyle(
                      color: Color(0xFF1C398E),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_mobil!.stok} unit',
                    style: const TextStyle(
                      color: primaryBlue,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _mobil!.isTersedia() ? _continueBooking : null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF195CFF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: Text('Lanjutkan Pemesanan')),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'TANPA BIAYA TERSEMBUNYI. KONFIRMASI INSTAN.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF6A7282),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: .3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _otherVehicles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KENDARAAN LAINNYA',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Jelajahi pilihan lain dari armada kami',
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _navigate('browse'),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridResponsif(
          lebarMinKartu: 220,
          children: [
            for (final lain in _lainnya)
              _VehicleCard(
                name: lain.nama,
                year: '${lain.tahun}',
                transmission: lain.transmisi,
                price: lain.hargaPerHari,
                image: lain.gambar,
                onTap: () => _bukaMobil(lain),
              ),
          ],
        ),
      ],
    );
  }
}

// MOBILE NAVIGATION

class MobileNavigationBar extends StatelessWidget {
  const MobileNavigationBar({
    super.key,
    required this.onNavigate,
    this.selectedIndex = 0,
  }) : assert(selectedIndex >= 0 && selectedIndex < 4);

  final int selectedIndex;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _item(0, 'Beranda', 'home', Icons.home_outlined),
                    const SizedBox(width: 4),
                    _item(
                      1,
                      'Pesanan',
                      'bookings',
                      Icons.event_available_outlined,
                    ),
                    const SizedBox(width: 4),
                    _item(2, 'Perawatan', 'maintenance', Icons.build_outlined),
                    const SizedBox(width: 4),
                    _item(3, 'Akun', 'account', Icons.person_outline),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index, String label, String route, IconData icon) {
    final selected = selectedIndex == index;
    final color = selected ? primaryBlue : muted;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Tooltip(
          message: label,
          child: InkWell(
            onTap: () => onNavigate(route),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.only(top: 10, bottom: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFEFF6FF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(icon, size: 17, color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// KARTU UTAMA MOBIL

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.mobil});

  final Mobil mobil;

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CarPhoto(image: mobil.gambar, year: '${mobil.tahun}', height: 220),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mobil.nama,
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Badge(text: '${mobil.tahun}'),
                    _Badge(text: mobil.transmisi, icon: Icons.settings_outlined),
                    _Badge(text: mobil.noPelat, icon: Icons.pin_outlined),
                    mobil.isTersedia()
                        ? const _Badge(
                            text: 'Tersedia',
                            icon: Icons.circle,
                            background: Color(0xFFD0FAE5),
                            foreground: Color(0xFF007A55),
                          )
                        : const _Badge(
                            text: 'Stok Habis',
                            icon: Icons.circle,
                            background: Color(0xFFFEF2F2),
                            foreground: Color(0xFFB91C1C),
                          ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _FeatureTile(
                        icon: Icons.people_outline,
                        label: '${mobil.jumlahKursi} Kursi',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _FeatureTile(
                        icon: Icons.bolt_outlined,
                        label: mobil.bahanBakar,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// WIDGET DASAR KARTU

class _Surface extends StatelessWidget {
  const _Surface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

// FOTO MOBIL

class _CarPhoto extends StatelessWidget {
  const _CarPhoto({
    required this.image,
    required this.year,
    required this.height,
  });

  final String image;
  final String year;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          image, // path aset lengkap dari kolom `gambar` di MySQL
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          semanticLabel: 'Kendaraan sewa $image',
          errorBuilder: (_, error, stackTrace) {
            return SizedBox(
              height: height,
              child: const Center(child: Icon(Icons.directions_car, size: 64)),
            );
          },
        ),
        Positioned(
          top: 16,
          left: 16,
          child: _Badge(
            text: year,
            background: Colors.white,
            foreground: ink,
            bold: true,
          ),
        ),
      ],
    );
  }
}

// BADGE

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    this.icon,
    this.background = const Color(0xFFF3F4F6),
    this.foreground = const Color(0xFF364153),
    this.bold = false,
  });

  final String text;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: icon == Icons.circle ? 7 : 14, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontSize: 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// FITUR SINGKAT MOBIL

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(icon, color: primaryBlue, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF364153),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// INPUT TANGGAL

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.placeholder,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String placeholder;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF364153),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: label,
          child: Material(
            color: pageBackground,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: muted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value == null ? placeholder : displayDate(value!),
                        style: TextStyle(
                          fontSize: 14,
                          color: value == null ? const Color(0xFF6A7282) : ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// KARTU SECTION

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.iconColor = primaryBlue,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

// SPESIFIKASI MOBIL

class _Highlights extends StatelessWidget {
  const _Highlights({required this.mobil});

  final Mobil mobil;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Keunggulan Kendaraan',
      icon: Icons.verified_outlined,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Highlight(
                  icon: Icons.pin_outlined,
                  title: 'Pelat',
                  value: '${mobil.noPelat} (${mobil.labelPelat})',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Highlight(
                  icon: Icons.bolt_outlined,
                  title: 'Bahan Bakar',
                  value: mobil.bahanBakar,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Highlight(
                  icon: Icons.tune,
                  title: 'Transmisi',
                  value: mobil.transmisi,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Highlight(
                  icon: Icons.people_outline,
                  title: 'Kapasitas',
                  value: '${mobil.jumlahKursi} penumpang',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 130),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pageBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Icon(icon, color: muted, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6A7282),
              fontWeight: FontWeight.w700,
              letterSpacing: .3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

// KEBIJAKAN DENDA DAN PEMBATALAN

class _PolicyNotice extends StatelessWidget {
  const _PolicyNotice({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.background,
    required this.outline,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color background;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: outline),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(color: color, fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// PERSYARATAN PENYEWAAN

class _Requirements extends StatelessWidget {
  const _Requirements();

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Container(
        padding: const EdgeInsets.all(20),
        color: const Color(0xFFEFF6FF),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: primaryBlue,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'PERSYARATAN',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1C398E),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Wajib Ditunjukkan Saat Pengambilan',
              style: TextStyle(
                color: Color(0xFF1C398E),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Penyewa wajib menunjukkan dokumen asli berikut saat '
              'mengambil kendaraan:',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF1447E6),
              ),
            ),
            SizedBox(height: 16),
            _RequirementLine('KTP asli'),
            SizedBox(height: 8),
            _RequirementLine('SIM yang masih berlaku'),
          ],
        ),
      ),
    );
  }
}

class _RequirementLine extends StatelessWidget {
  const _RequirementLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_outline, size: 16, color: primaryBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1C398E),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// KARTU REKOMENDASI MOBIL

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.name,
    required this.year,
    required this.transmission,
    required this.price,
    required this.image,
    required this.onTap,
  });

  final String name;
  final String year;
  final String transmission;
  final int price;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CarPhoto(image: image, year: year, height: 160),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.settings_outlined,
                          color: muted,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          transmission,
                          style: const TextStyle(color: muted, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: rupiah(price),
                            style: const TextStyle(
                              color: primaryBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(
                            text: ' / hari',
                            style: TextStyle(color: muted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
