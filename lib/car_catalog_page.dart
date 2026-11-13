import 'package:flutter/material.dart';


// Warna
const primaryBlue = Color(0xFF155DFC);
const lightBlue = Color(0xFFEFF6FF);
const navBorderBlue = Color(0xFFDBEAFE);
const chipBorderBlue = Color(0xFFBFDBFE);
const pageBackground = Color(0xFFF8FAFC);
const placeholderBackground = Color(0xFFF1F5F9);
const borderColor = Color(0xFFE2E8F0);
const priceBadgeColor = Color(0xD90F172A);

const textDark = Color(0xFF0F172A);
const textMedium = Color(0xFF334155);
const textSoft = Color(0xFF475569);
const textMuted = Color(0xFF64748B);
const textHint = Color(0xFF94A3B8);
const textDisabled = Color(0xFFCBD5E1);

// Dekorasi kartu yang dipakai di panel filter dan kartu mobil
const cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(14)),
  border: Border.fromBorderSide(BorderSide(color: borderColor)),
);

// Warna status (My Bookings)
const successColor = Color(0xFF059669);
const successBackground = Color(0xFFECFDF5);
const successBorder = Color(0xFFA7F3D0);

const dangerColor = Color(0xFFDC2626);
const dangerBackground = Color(0xFFFEF2F2);
const dangerBorder = Color(0xFFFECACA);

const purpleColor = Color(0xFF9333EA);
const purpleBackground = Color(0xFFFAF5FF);
const purpleBorder = Color(0xFFE9D5FF);

const warningColor = Color(0xFFD97706);
const warningBackground = Color(0xFFFEF3C7);
const warningBorder = Color(0xFFFDE68A);
const noteBackground = Color(0xFFFFFBEB);
const noteTextColor = Color(0xFF92400E);

String rupiah(int value) {
  final formatted = value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  return 'Rp $formatted';
}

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



// Chip berbentuk pil, dipakai di menu header dan pilihan filter
class PillChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final double fontSize;
  final EdgeInsets padding;
  final Color activeBorderColor;

  const PillChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    required this.fontSize,
    required this.padding,
    required this.activeBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: active ? lightBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? activeBorderColor : borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? primaryBlue : textMedium,
          ),
        ),
      ),
    );
  }
}



// Kartu satu mobil
class CarCard extends StatelessWidget {
  final Car car;
  final VoidCallback onTap;

  const CarCard({super.key, required this.car, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: cardDecoration,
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
                    color: placeholderBackground,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.directions_car_filled_outlined,
                          size: 52,
                          color: textHint,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          car.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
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
                    color: priceBadgeColor,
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
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${car.year}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: textMuted,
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
                            color: textMuted,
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
              color: textSoft,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}



class CarCatalogPage extends StatefulWidget {
  final List<Car> cars;
  final ValueChanged<Car>? onViewDetails;

  const CarCatalogPage({
    super.key,
    this.cars = sampleCars,
    this.onViewDetails,
  });

  @override
  State<CarCatalogPage> createState() => _CarCatalogPageState();
}

class _CarCatalogPageState extends State<CarCatalogPage> {
  static const _pageSize = 6;

  final _query = TextEditingController();
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  final _scroll = ScrollController();

  String _fuel = 'All';
  String _transmission = 'All';
  String _capacity = 'All';
  String _plate = 'All';

  late List<Car> _results = List.of(widget.cars);
  int _page = 1;

  int get _pageCount =>
      _results.isEmpty ? 1 : (_results.length / _pageSize).ceil();

  List<Car> get _visibleCars =>
      _results.skip((_page - 1) * _pageSize).take(_pageSize).toList();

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

  void _applyFilters() {
    final min = _parsePrice(_minPrice.text);
    final max = _parsePrice(_maxPrice.text);

    if (min != null && max != null && min > max) {
      _showMessage('Harga minimum tidak boleh melebihi harga maksimum.');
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

    setState(() {
      _results = results;
      _page = 1;
    });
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

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _onViewDetails(Car car) {
    final callback = widget.onViewDetails;
    if (callback != null) {
      callback(car);
    } else {
      _showMessage('Detail ${car.name} dipilih.');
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
    const countStyle = TextStyle(fontWeight: FontWeight.w700, color: textDark);

    return SingleChildScrollView(
      controller: _scroll,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Car Catalog',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: textDark,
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
                style: const TextStyle(fontSize: 12, color: textMuted),
                children: [
                  TextSpan(text: '$currentCount', style: countStyle),
                  const TextSpan(text: ' of '),
                  TextSpan(text: '${_results.length}', style: countStyle),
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
                  style: TextStyle(color: textMuted),
                ),
              ),
            for (final car in _visibleCars)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CarCard(
                  car: car,
                  onTap: () => _onViewDetails(car),
                ),
              ),
            const SizedBox(height: 8),
            _pagination(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _filterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration,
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
                    color: textDark,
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
            decoration: _fieldDecoration(
              'brand, model, type...',
              prefixIcon: const Icon(Icons.search, size: 20, color: textHint),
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
          const Text('PRICE RANGE / DAY', style: _labelStyle),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _priceField(_minPrice, 'Min price')),
              const SizedBox(width: 10),
              Expanded(child: _priceField(_maxPrice, 'Max price')),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: _applyFilters,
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

  static const _labelStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: textMuted,
  );

  InputDecoration _fieldDecoration(
    String hint, {
    Widget? prefixIcon,
    BoxConstraints? prefixIconConstraints,
  }) {
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: textHint),
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIconConstraints,
      fillColor: pageBackground,
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: outline(borderColor),
      enabledBorder: outline(borderColor),
      focusedBorder: outline(primaryBlue),
    );
  }

  Widget _priceField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: _fieldDecoration(
        hint,
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 12, right: 6),
          child: Text(
            'Rp',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textHint,
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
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
          Text(title, style: _labelStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                PillChip(
                  label: option,
                  active: selected == option,
                  onTap: () => onChanged(option),
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  activeBorderColor: chipBorderBlue,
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
        _pageButton(
          'Prev',
          Icons.chevron_left,
          enabled: _page > 1,
          onTap: () => _changePage(_page - 1),
          iconFirst: true,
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
                    color: _page == page ? Colors.white : textMedium,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 10),
        _pageButton(
          'Next',
          Icons.chevron_right,
          enabled: _page < _pageCount,
          onTap: () => _changePage(_page + 1),
          iconFirst: false,
        ),
      ],
    );
  }

  Widget _pageButton(
    String label,
    IconData icon, {
    required bool enabled,
    required VoidCallback onTap,
    required bool iconFirst,
  }) {
    final color = enabled ? textSoft : textDisabled;
    final iconWidget = Icon(icon, size: 18, color: color);
    final text = Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );

    return InkWell(
      onTap: enabled ? onTap : null,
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
          children: iconFirst
              ? [iconWidget, const SizedBox(width: 4), text]
              : [text, const SizedBox(width: 4), iconWidget],
        ),
      ),
    );
  }
}
