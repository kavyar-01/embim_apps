import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'detail_car.dart' show CarDetailPage;
import 'landing_page.dart' show EmbimBottomNavBar;
import 'models/katalog_mobil.dart';
import 'models/mobil.dart';
import 'my_bookings_page.dart' show MyBookingsPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'widgets/status_view.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const CarCatalogMobileApp(),
    ),
  );
}

typedef RentalApp = CarCatalogMobileApp;

class CarCatalogMobileApp extends StatelessWidget {
  const CarCatalogMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EMBIM — Katalog Mobil',
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
        ),
        scaffoldBackgroundColor: pageBackground,
      ),
      home: const CarCatalogPage(),
    );
  }
}

// ===== KONSTANTA WARNA DAN FORMATTER =====

const primaryBlue = Color(0xFF155DFC);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE2E8F0);

String rupiah(int value) {
  final formatted = value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  return 'Rp $formatted';
}

// ===== MODEL =====
// Data mobil memakai kelas Mobil (lib/models/mobil.dart) yang dibaca dari
// tabel `mobil` MySQL. Car dipertahankan sebagai nama lain agar kode lama
// yang memakai tipe Car tetap berjalan.
typedef Car = Mobil;

// ===== HALAMAN CAR CATALOG =====

class CarCatalogPage extends StatefulWidget {
  final ValueChanged<Car>? onViewDetails;
  final ValueChanged<int>? onBottomNavigation;
  final ValueChanged<String>? onHeaderNavigation;

  const CarCatalogPage({
    super.key,
    this.onViewDetails,
    this.onBottomNavigation,
    this.onHeaderNavigation,
  });

  @override
  State<CarCatalogPage> createState() => _CarCatalogPageState();
}

class _CarCatalogPageState extends State<CarCatalogPage> {
  final _query = TextEditingController();
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  final _scroll = ScrollController();

  String _fuel = 'Semua';
  String _transmission = 'Semua';
  String _capacity = 'Semua';
  String _plate = 'Semua';

  String _activeHeaderNav = 'Cari Mobil';

  // Kelas KatalogMobil (class diagram) menyimpan filter dan hasil pencarian.
  final _katalog = KatalogMobil();
  List<Car> _results = [];
  bool _memuat = true;
  String? _error;
  int _page = 1;
  static const _pageSize = 6;

  int get _pageCount =>
      _results.isEmpty ? 1 : (_results.length / _pageSize).ceil();

  List<Car> get _visibleCars =>
      _results.skip((_page - 1) * _pageSize).take(_pageSize).toList();

  @override
  void initState() {
    super.initState();
    _applyFilters();
  }

  @override
  void dispose() {
    _query.dispose();
    _minPrice.dispose();
    _maxPrice.dispose();
    _scroll.dispose();
    super.dispose();
  }

  int? _parsePrice(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), ''));

  // READ (external): mencari mobil di MySQL sesuai kata kunci dan filter.
  // Penyaringan dilakukan oleh query SQL di server (WHERE ... AND ...).
  Future<void> _applyFilters() async {
    final min = _parsePrice(_minPrice.text);
    final max = _parsePrice(_maxPrice.text);

    if (min != null && max != null && min > max) {
      _message('Harga minimum tidak boleh melebihi harga maksimum.');
      return;
    }

    _katalog
      ..kataKunci = _query.text
      ..filterBahanBakar = _fuel
      ..filterTransmisi = _transmission
      ..filterKursi = _capacity
      ..filterPelat = _plate
      ..hargaMin = min
      ..hargaMax = max;

    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final hasil = await _katalog.cariMobil();
      if (!mounted) return;
      setState(() {
        _results = hasil;
        _page = 1;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _reset() {
    _query.clear();
    _minPrice.clear();
    _maxPrice.clear();

    setState(() {
      _fuel = 'Semua';
      _transmission = 'Semua';
      _capacity = 'Semua';
      _plate = 'Semua';
    });
    _applyFilters();
  }

  // Membuka halaman detail sesuai mobil yang diketuk.
  void _lihatDetail(Car car) {
    if (widget.onViewDetails != null) {
      widget.onViewDetails!(car);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CarDetailPage(idMobil: car.idMobil),
      ),
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _headerAction(String name) {
    if (name == 'Cari Mobil') {
      setState(() {
        _activeHeaderNav = 'Cari Mobil';
      });
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      }
      return;
    }

    if (name == 'Beranda') {
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      }
      return;
    }

    if (name == 'Masuk') {
      Navigator.of(context).pushNamed('/login');
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      }
      return;
    }

    if (name == 'Daftar') {
      Navigator.of(context).pushNamed('/register');
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      }
      return;
    }

    if (name == 'Pesanan Saya') {
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      } else {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (context) => const MyBookingsPage()),
        );
      }
      return;
    }

    if (name == 'Hubungi Kami') {
      setState(() {
        _activeHeaderNav = 'Hubungi Kami';
      });
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      } else {
        _message('Halaman Hubungi Kami belum tersedia.');
      }
      return;
    }

    if (widget.onHeaderNavigation != null) {
      widget.onHeaderNavigation!(name);
    } else {
      _message('Menu $name diklik.');
    }
  }

  void _changePage(int page) {
    if (page < 1 || page > _pageCount) return;
    setState(() => _page = page);
  }

  @override
  Widget build(BuildContext context) {
    final currentCount = _results.isEmpty
        ? 0
        : (_page * _pageSize).clamp(0, _results.length);

    return Scaffold(
      backgroundColor: pageBackground,
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              KontenTengah(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Katalog Mobil',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Temukan kendaraan yang siap menemani perjalanan Anda',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _filterPanel(),
                      const SizedBox(height: 18),
                      Text.rich(
                        TextSpan(
                          text: 'Menampilkan ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                          children: [
                            TextSpan(
                              text: '$currentCount',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const TextSpan(text: ' dari '),
                            TextSpan(
                              text: '${_results.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            TextSpan(
                              text: ' mobil · Halaman $_page/$_pageCount',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_memuat)
                        const LoadingView(pesan: 'Mencari mobil di database...')
                      else if (_error != null)
                        ErrorView(pesan: _error!, onCobaLagi: _applyFilters)
                      else if (_results.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'Tidak ada mobil yang sesuai dengan filter.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        ),
                      // 1 kolom di ponsel, 2–3 kolom di tablet
                      if (!_memuat && _error == null)
                        GridResponsif(
                          lebarMinKartu: 300,
                          children: [
                            for (final car in _visibleCars)
                              _CarCard(
                                car: car,
                                onTap: () => _lihatDetail(car),
                              ),
                          ],
                        ),
                      const SizedBox(height: 24),
                      _pagination(),
                      const SizedBox(height: 24),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: KontenTengah(
        maxWidth: 1068,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF0F172A),
                    ),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                    child: Stack(
                      children: [
                        Text(
                          'EMBIM',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 1.2
                              ..color = primaryBlue,
                          ),
                        ),
                        const Text(
                          'EMBIM',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: AuthService.instance.penggunaAktif,
                  builder: (context, akun, _) => akun == null
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _headerAction('Masuk'),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: borderColor),
                                ),
                                child: const Text(
                                  'Masuk',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _headerAction('Daftar'),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryBlue,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Daftar',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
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

  Widget _filterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _query,
            onSubmitted: (_) => _applyFilters(),
            decoration: InputDecoration(
              hintText: 'Cari merek, model, atau tipe...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 20,
                color: Color(0xFF64748B),
              ),
              fillColor: const Color(0xFFF8FAFC),
              filled: true,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: primaryBlue),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _quickFilterChip(
                        'Diesel',
                        _fuel == 'Diesel',
                        () => _toggleQuickFilter('fuel', 'Diesel'),
                      ),
                      _quickFilterChip(
                        'Hybrid',
                        _fuel == 'Hybrid',
                        () => _toggleQuickFilter('fuel', 'Hybrid'),
                      ),
                      _quickFilterChip(
                        'Bensin',
                        _fuel == 'Bensin',
                        () => _toggleQuickFilter('fuel', 'Bensin'),
                      ),
                      _quickFilterChip(
                        'Listrik',
                        _fuel == 'Listrik',
                        () => _toggleQuickFilter('fuel', 'Listrik'),
                      ),
                      _quickFilterChip(
                        'Otomatis',
                        _transmission == 'Otomatis',
                        () => _toggleQuickFilter('transmission', 'Otomatis'),
                      ),
                      _quickFilterChip(
                        'Manual',
                        _transmission == 'Manual',
                        () => _toggleQuickFilter('transmission', 'Manual'),
                      ),
                      _quickFilterChip(
                        '5 Kursi',
                        _capacity == '5 Kursi',
                        () => _toggleQuickFilter('capacity', '5 Kursi'),
                      ),
                      _quickFilterChip(
                        '7 Kursi',
                        _capacity == '7 Kursi',
                        () => _toggleQuickFilter('capacity', '7 Kursi'),
                      ),
                      _quickFilterChip(
                        '8 Kursi',
                        _capacity == '8 Kursi',
                        () => _toggleQuickFilter('capacity', '8 Kursi'),
                      ),
                      _quickFilterChip(
                        'Ganjil',
                        _plate == 'Ganjil',
                        () => _toggleQuickFilter('plate', 'Ganjil'),
                      ),
                      _quickFilterChip(
                        'Genap',
                        _plate == 'Genap',
                        () => _toggleQuickFilter('plate', 'Genap'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _showAllFilters,
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Filter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryBlue,
                  side: const BorderSide(color: borderColor),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _reset,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Hapus Filter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickFilterChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFFEFF6FF),
        side: BorderSide(
          color: selected ? const Color(0xFFBFDBFE) : borderColor,
        ),
        labelStyle: TextStyle(
          color: selected ? primaryBlue : const Color(0xFF334155),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  void _toggleQuickFilter(String category, String value) {
    setState(() {
      switch (category) {
        case 'fuel':
          _fuel = _fuel == value ? 'Semua' : value;
        case 'transmission':
          _transmission = _transmission == value ? 'Semua' : value;
        case 'capacity':
          _capacity = _capacity == value ? 'Semua' : value;
        case 'plate':
          _plate = _plate == value ? 'Semua' : value;
      }
    });
    _applyFilters();
  }

  Future<void> _showAllFilters() async {
    var fuel = _fuel;
    var transmission = _transmission;
    var capacity = _capacity;
    var plate = _plate;
    final minPrice = TextEditingController(text: _minPrice.text);
    final maxPrice = TextEditingController(text: _maxPrice.text);

    try {
      final apply = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (sheetContext) => StatefulBuilder(
          builder: (context, setSheetState) => Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              20,
              16,
              MediaQuery.viewInsetsOf(context).bottom + 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Filter Mobil',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _choices(
                            'BAHAN BAKAR',
                            ['Semua', 'Diesel', 'Hybrid', 'Bensin', 'Listrik'],
                            fuel,
                            (value) => setSheetState(() => fuel = value),
                          ),
                          _choices(
                            'TRANSMISI',
                            ['Semua', 'Otomatis', 'Manual'],
                            transmission,
                            (value) =>
                                setSheetState(() => transmission = value),
                          ),
                          _choices(
                            'KAPASITAS',
                            ['Semua', '5 Kursi', '7 Kursi', '8 Kursi'],
                            capacity,
                            (value) => setSheetState(() => capacity = value),
                          ),
                          _choices(
                            'PELAT',
                            ['Semua', 'Ganjil', 'Genap'],
                            plate,
                            (value) => setSheetState(() => plate = value),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 14),
                            child: Text(
                              'RENTANG HARGA / HARI',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _priceRangeFields(minPrice, maxPrice),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _reset();
                            Navigator.of(sheetContext).pop();
                          },
                          child: const Text('Atur Ulang'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      if (apply == true && mounted) {
        setState(() {
          _fuel = fuel;
          _transmission = transmission;
          _capacity = capacity;
          _plate = plate;
        });
        _minPrice.text = minPrice.text;
        _maxPrice.text = maxPrice.text;
        await _applyFilters();
      }
    } finally {
      minPrice.dispose();
      maxPrice.dispose();
    }
  }

  Widget _priceRangeFields(
    TextEditingController minPrice,
    TextEditingController maxPrice,
  ) {
    Widget field(TextEditingController controller, String hint) {
      return Expanded(
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 12, right: 6),
              child: Text(
                'Rp',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
            fillColor: const Color(0xFFF8FAFC),
            filled: true,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: primaryBlue),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        field(minPrice, 'Harga min.'),
        const SizedBox(width: 10),
        field(maxPrice, 'Harga maks.'),
      ],
    );
  }

  Widget _choices(
    String title,
    List<String> options,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                InkWell(
                  onTap: () => onChanged(option),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected == option
                          ? const Color(0xFFEFF6FF)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected == option
                            ? const Color(0xFFBFDBFE)
                            : borderColor,
                      ),
                    ),
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected == option
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected == option
                            ? primaryBlue
                            : const Color(0xFF334155),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pagination() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: _page > 1 ? () => _changePage(_page - 1) : null,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chevron_left,
                    size: 18,
                    color: _page > 1
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Sebelumnya',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _page > 1
                          ? const Color(0xFF475569)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          for (var page = 1; page <= _pageCount; page++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () => _changePage(page),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _page == page ? primaryBlue : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _page == page ? primaryBlue : borderColor,
                    ),
                  ),
                  child: Text(
                    '$page',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _page == page
                          ? Colors.white
                          : const Color(0xFF334155),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 10),
          InkWell(
            onTap: _page < _pageCount ? () => _changePage(_page + 1) : null,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Berikutnya',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _page < _pageCount
                          ? const Color(0xFF475569)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: _page < _pageCount
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// KARTU MOBIL
// ============================================================

class _CarCard extends StatelessWidget {
  final Car car;
  final VoidCallback onTap;

  const _CarCard({required this.car, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    car.gambar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFFF1F5F9),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.directions_car_filled_outlined,
                            size: 52,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            car.nama,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xD90F172A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${rupiah(car.hargaPerHari)}/hari',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.nama,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${car.tahun} • ${car.noPelat}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _spec(
                          Icons.group_outlined,
                          '${car.jumlahKursi} Kursi',
                        ),
                      ),
                      Expanded(
                        child: _spec(
                          Icons.local_gas_station_outlined,
                          car.bahanBakar,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _spec(Icons.tune_outlined, car.transmisi),
                      ),
                      Expanded(
                        child: _spec(
                          Icons.inventory_2_outlined,
                          'Stok: ${car.stok} unit',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rupiah(car.hargaPerHari),
                              style: const TextStyle(
                                color: primaryBlue,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'PER HARI',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: onTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryBlue,
                          side: const BorderSide(
                            color: primaryBlue,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Lihat Detail',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _spec(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: primaryBlue),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF475569),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
