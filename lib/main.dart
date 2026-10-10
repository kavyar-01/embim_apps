import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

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
      title: 'EMBIM — Car Catalog',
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

// ============================================================
// KONSTANTA WARNA DAN FORMATTER
// ============================================================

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

// ============================================================
// MODEL DAN DATA CONTOH
// ============================================================

class Car {
  final String name;
  final int year;
  final int seats;
  final String fuel;
  final String transmission;
  final int stock;
  final int price;
  final String image;
  final int? plateLastDigit;

  const Car({
    required this.name,
    required this.year,
    required this.seats,
    required this.fuel,
    required this.transmission,
    required this.stock,
    required this.price,
    required this.image,
    this.plateLastDigit,
  });
}

const sampleCars = <Car>[
  Car(
    name: 'Daihatsu Sigra',
    year: 2022,
    seats: 7,
    fuel: 'Gasoline',
    transmission: 'Manual',
    stock: 3,
    price: 250000,
    image: 'assets/images/cars/sigra.jpg',
    plateLastDigit: 2,
  ),
  Car(
    name: 'Toyota Avanza',
    year: 2023,
    seats: 7,
    fuel: 'Gasoline',
    transmission: 'Automatic',
    stock: 2,
    price: 350000,
    image: 'assets/images/cars/avanza.jpg',
    plateLastDigit: 4,
  ),
  Car(
    name: 'Honda Brio',
    year: 2023,
    seats: 5,
    fuel: 'Gasoline',
    transmission: 'Automatic',
    stock: 4,
    price: 300000,
    image: 'assets/images/cars/brio.jpg',
    plateLastDigit: 7,
  ),
  Car(
    name: 'Mitsubishi Xpander',
    year: 2023,
    seats: 7,
    fuel: 'Gasoline',
    transmission: 'Automatic',
    stock: 2,
    price: 450000,
    image: 'assets/images/cars/xpander.jpg',
    plateLastDigit: 8,
  ),
  Car(
    name: 'Toyota Innova',
    year: 2022,
    seats: 8,
    fuel: 'Diesel',
    transmission: 'Manual',
    stock: 1,
    price: 500000,
    image: 'assets/images/cars/innova.jpg',
    plateLastDigit: 1,
  ),
  Car(
    name: 'Honda HR-V',
    year: 2023,
    seats: 5,
    fuel: 'Gasoline',
    transmission: 'Automatic',
    stock: 2,
    price: 550000,
    image: 'assets/images/cars/hrv.jpg',
    plateLastDigit: 3,
  ),
  Car(
    name: 'Suzuki Ertiga',
    year: 2023,
    seats: 7,
    fuel: 'Gasoline',
    transmission: 'Manual',
    stock: 3,
    price: 320000,
    image: 'assets/images/cars/ertiga.jpg',
    plateLastDigit: 6,
  ),
  Car(
    name: 'Hyundai Stargazer',
    year: 2023,
    seats: 7,
    fuel: 'Gasoline',
    transmission: 'Automatic',
    stock: 2,
    price: 380000,
    image: 'assets/images/cars/stargazer.jpg',
    plateLastDigit: 5,
  ),
  Car(
    name: 'Toyota Fortuner',
    year: 2022,
    seats: 7,
    fuel: 'Diesel',
    transmission: 'Automatic',
    stock: 1,
    price: 800000,
    image: 'assets/images/cars/fortuner.jpg',
    plateLastDigit: 9,
  ),
  Car(
    name: 'Mitsubishi Pajero',
    year: 2023,
    seats: 7,
    fuel: 'Diesel',
    transmission: 'Automatic',
    stock: 1,
    price: 850000,
    image: 'assets/images/cars/pajero.jpg',
    plateLastDigit: 0,
  ),
  Car(
    name: 'Wuling Air EV',
    year: 2023,
    seats: 4,
    fuel: 'Electric',
    transmission: 'Automatic',
    stock: 2,
    price: 300000,
    image: 'assets/images/cars/airev.jpg',
    plateLastDigit: 2,
  ),
  Car(
    name: 'Hyundai Ioniq 5',
    year: 2023,
    seats: 5,
    fuel: 'Electric',
    transmission: 'Automatic',
    stock: 1,
    price: 950000,
    image: 'assets/images/cars/ioniq5.jpg',
    plateLastDigit: 4,
  ),
];

// ============================================================
// HALAMAN CAR CATALOG
// ============================================================

class CarCatalogPage extends StatefulWidget {
  final List<Car> cars;
  final ValueChanged<Car>? onViewDetails;
  final ValueChanged<int>? onBottomNavigation;
  final ValueChanged<String>? onHeaderNavigation;

  const CarCatalogPage({
    super.key,
    this.cars = sampleCars,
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

  String _fuel = 'All';
  String _transmission = 'All';
  String _capacity = 'All';
  String _plate = 'All';

  String _activeHeaderNav = 'Browse Cars';
  int _bottomNavIndex = 0;

  List<Car> _results = [];
  int _page = 1;
  static const _pageSize = 6;

  int get _pageCount =>
      _results.isEmpty ? 1 : (_results.length / _pageSize).ceil();

  List<Car> get _visibleCars =>
      _results.skip((_page - 1) * _pageSize).take(_pageSize).toList();

  @override
  void initState() {
    super.initState();
    _results = List.of(widget.cars);
  }

  @override
  void didUpdateWidget(covariant CarCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cars != widget.cars) {
      _applyFilters(notify: false);
    }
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

  void _applyFilters({bool notify = true}) {
    final min = _parsePrice(_minPrice.text);
    final max = _parsePrice(_maxPrice.text);

    if (min != null && max != null && min > max) {
      if (notify) {
        _message('Harga minimum tidak boleh melebihi harga maksimum.');
      }
      return;
    }

    final query = _query.text.trim().toLowerCase();
    final seats = int.tryParse(_capacity.split(' ').first);

    final results = widget.cars.where((car) {
      final searchable =
          '${car.name} ${car.year} ${car.fuel} ${car.transmission}'
              .toLowerCase();

      if (!searchable.contains(query)) return false;
      if (_fuel != 'All' && car.fuel != _fuel) return false;
      if (_transmission != 'All' && car.transmission != _transmission) {
        return false;
      }
      if (seats != null && car.seats != seats) return false;
      if (min != null && car.price < min) return false;
      if (max != null && car.price > max) return false;

      if (_plate != 'All') {
        final digit = car.plateLastDigit;
        if (digit == null) return false;
        if (_plate == 'Ganjil' && digit.isEven) return false;
        if (_plate == 'Genap' && digit.isOdd) return false;
      }
      return true;
    }).toList();

    void update() {
      _results = results;
      _page = 1;
    }

    if (notify) {
      setState(update);
    } else {
      update();
    }
  }

  void _reset() {
    _query.clear();
    _minPrice.clear();
    _maxPrice.clear();

    setState(() {
      _fuel = 'All';
      _transmission = 'All';
      _capacity = 'All';
      _plate = 'All';
      _results = List.of(widget.cars);
      _page = 1;
    });
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _headerAction(String name) {
    if (name == 'Browse Cars') {
      setState(() {
        _activeHeaderNav = 'Browse Cars';
        _bottomNavIndex = 0; // Bagian utama Home di bawah tetap aktif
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

    if (name == 'Home') {
      setState(() {
        _bottomNavIndex = 0; // Tetap di bagian utama Home
        _activeHeaderNav = 'Home';
      });
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      } else {
        _message('Halaman Home.');
      }
      return;
    }

    if (name == 'My Bookings') {
      setState(() {
        _bottomNavIndex = 1; // Sinkron ke bagian My Booking di bawah
        _activeHeaderNav = 'My Bookings';
      });
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      } else {
        _message('Halaman My Bookings.');
      }
      return;
    }

    if (name == 'Contact Us') {
      setState(() {
        _bottomNavIndex = 0; // Bagian dari Home
        _activeHeaderNav = 'Contact Us';
      });
      if (widget.onHeaderNavigation != null) {
        widget.onHeaderNavigation!(name);
      } else {
        _message('Halaman Contact Us.');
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
      bottomNavigationBar: _bottomNavigation(),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Car Catalog',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Find our vehicles ready to accompany your journey',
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
                        text: 'Showing ',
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
                          const TextSpan(text: ' of '),
                          TextSpan(
                            text: '${_results.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          TextSpan(text: ' cars - Page $_page/$_pageCount'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'Tidak ada mobil yang sesuai dengan filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      ),
                    for (final car in _visibleCars)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _CarCard(
                          car: car,
                          onTap: () {
                            if (widget.onViewDetails != null) {
                              widget.onViewDetails!(car);
                            } else {
                              _message('Detail ${car.name} dipilih.');
                            }
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    _pagination(),
                    const SizedBox(height: 24),
                  ],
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Text(
                      'EMBIM',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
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
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _headerAction('Login'),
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
                    'Login',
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
                onTap: () => _headerAction('Sign Up'),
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
                    'Sign Up',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in [
                'Home',
                'Browse Cars',
                'My Bookings',
                'Contact Us',
              ])
                InkWell(
                  onTap: () => _headerAction(label),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _activeHeaderNav == label
                          ? const Color(0xFFEFF6FF)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _activeHeaderNav == label
                            ? const Color(0xFFDBEAFE)
                            : borderColor,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: _activeHeaderNav == label
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: _activeHeaderNav == label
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
          Row(
            children: [
              const Icon(Icons.tune, size: 18, color: primaryBlue),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Filter',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _reset,
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    color: primaryBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _query,
            onSubmitted: (_) => _applyFilters(),
            decoration: InputDecoration(
              hintText: 'brand, model, type...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF94A3B8),
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 20,
                color: Color(0xFF94A3B8),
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
          _choices(
            'FUEL TYPE',
            ['All', 'Diesel', 'Hybrid', 'Gasoline', 'Electric'],
            _fuel,
            (value) => setState(() => _fuel = value),
          ),
          _choices(
            'TRANSMISSION',
            ['All', 'Automatic', 'Manual'],
            _transmission,
            (value) => setState(() => _transmission = value),
          ),
          _choices(
            'CAPACITY',
            ['All', '5 Seats', '7 Seats', '8 Seats'],
            _capacity,
            (value) => setState(() => _capacity = value),
          ),
          _choices(
            'PLATE',
            ['All', 'Ganjil', 'Genap'],
            _plate,
            (value) => setState(() => _plate = value),
          ),
          const SizedBox(height: 16),
          const Text(
            'PRICE RANGE / DAY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minPrice,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 12, right: 6),
                      child: Text(
                        'Rp',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    hintText: 'Min price',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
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
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _maxPrice,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 12, right: 6),
                      child: Text(
                        'Rp',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    hintText: 'Max price',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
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
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => _applyFilters(),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Search',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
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
    return Row(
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
                  'Prev',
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
                  'Next',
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
    );
  }

  Widget _bottomNavigation() {
    final items = [
      {'label': 'Home', 'icon': Icons.home_outlined},
      {'label': 'My Booking', 'icon': Icons.event_available_outlined},
      {'label': 'Maintenance', 'icon': Icons.build_outlined},
      {'label': 'Account', 'icon': Icons.person_outline},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final active = _bottomNavIndex == index;
              final item = items[index];

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _bottomNavIndex = index;
                      // Saat memilih bagian Home di bawah, halaman Browse Cars tetap aktif di atas
                      if (index == 0) {
                        _activeHeaderNav = 'Browse Cars';
                      }
                    });
                    if (index == 0) {
                      _scroll.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                    if (widget.onBottomNavigation != null) {
                      widget.onBottomNavigation!(index);
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFEFF6FF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          size: 22,
                          color: active ? primaryBlue : const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: active ? primaryBlue : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  car.image,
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
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          car.name,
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
                    '${rupiah(car.price)}/day',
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
                  car.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${car.year}',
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
                      child: _spec(Icons.group_outlined, '${car.seats} Seats'),
                    ),
                    Expanded(
                      child: _spec(Icons.local_gas_station_outlined, car.fuel),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _spec(Icons.tune_outlined, car.transmission),
                    ),
                    Expanded(
                      child: _spec(
                        Icons.inventory_2_outlined,
                        'Stock: ${car.stock} Unit',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rupiah(car.price),
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'PER DAY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: onTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryBlue,
                        side: const BorderSide(color: primaryBlue, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'View Details',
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
