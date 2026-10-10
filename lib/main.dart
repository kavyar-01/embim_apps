import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: kDebugMode,
      builder: (context) => const EmbimApp(),
    ),
  );
}

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);

class EmbimApp extends StatelessWidget {
  const EmbimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMBIM — Car Rental',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
        ),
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
  const BookingRequest({
    required this.pickup,
    required this.returnDate,
  });

  final DateTime pickup;
  final DateTime returnDate;

  static const dailyPrice = 750000;

  int get days {
    final start = DateTime.utc(
      pickup.year,
      pickup.month,
      pickup.day,
    );

    final end = DateTime.utc(
      returnDate.year,
      returnDate.month,
      returnDate.day,
    );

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
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

DateTime nextCalendarDay(DateTime date) {
  return DateTime(
    date.year,
    date.month,
    date.day + 1,
  );
}

// HALAMAN DETAIL MOBIL

class CarDetailPage extends StatefulWidget {
  const CarDetailPage({
    super.key,
    this.onNavigate,
    this.onBooking,
    this.navigationIndex = 0,
  }) : assert(navigationIndex >= 0 && navigationIndex < 4);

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
  bool _submitting = false;

  bool get _canBook {
    return _pickup != null &&
        _returnDate != null &&
        _returnDate!.isAfter(_pickup!) &&
        !_submitting;
  }

  void _navigate(String route) {
    if (widget.onNavigate != null) {
      widget.onNavigate!(route);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This destination is not connected yet.'),
      ),
    );
  }

  Future<void> _chooseDate({required bool pickup}) async {
    final now = DateUtils.dateOnly(DateTime.now());

    final first = pickup
        ? now
        : nextCalendarDay(_pickup ?? now);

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
          ? 'Select pickup date'
          : 'Select return date',
    );

    if (!mounted || selected == null) return;

    setState(() {
      if (pickup) {
        _pickup = selected;

        if (_returnDate != null &&
            !_returnDate!.isAfter(selected)) {
          _returnDate = null;
        }
      } else {
        _returnDate = selected;
      }
    });
  }

  Future<void> _continueBooking() async {
    if (!_canBook) return;

    final request = BookingRequest(
      pickup: _pickup!,
      returnDate: _returnDate!,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Booking summary'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Toyota Fortuner',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Text('Pickup: ${displayDate(request.pickup)}'),
              Text('Return: ${displayDate(request.returnDate)}'),
              const SizedBox(height: 16),
              Text(
                '${request.days} day(s) × '
                '${rupiah(BookingRequest.dailyPrice)}',
              ),
              const SizedBox(height: 8),
              Text(
                rupiah(request.total),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (widget.onBooking == null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Demo only. No reservation or payment will be made.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Back'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                widget.onBooking == null
                    ? 'Done'
                    : 'Submit booking',
              ),
            ),
          ],
        );
      },
    );

    if (!mounted ||
        confirmed != true ||
        widget.onBooking == null) {
      return;
    }

    setState(() => _submitting = true);

    try {
      await widget.onBooking!(request);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request submitted.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to submit. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: MobileNavigationBar(
        selectedIndex: widget.navigationIndex,
        onNavigate: _navigate,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => _navigate('browse'),
                            icon: const Icon(
                              Icons.arrow_back,
                              size: 16,
                            ),
                            label: const Text('Back to Cars'),
                            style: TextButton.styleFrom(
                              foregroundColor: muted,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: () => _navigate('maintenance'),
                            icon: const Icon(
                              Icons.build_outlined,
                              size: 16,
                            ),
                            label: const Text('Maintenance Hub'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryBlue,
                              side: const BorderSide(
                                color: Color(0xFFBEDBFF),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _HeroCard(),
                        const SizedBox(height: 16),
                        _bookingCard(),
                        const SizedBox(height: 16),
                        const _SectionCard(
                          title: 'Description',
                          icon: Icons.description_outlined,
                          child: Text(
                            'The Toyota Fortuner is a premium 7-seater '
                            'SUV built for both city driving and off-road '
                            'adventures. With a powerful diesel engine, '
                            'spacious interior, and advanced safety '
                            "features, it's the perfect choice for family "
                            'trips or business travel. Experience unmatched '
                            'comfort and confidence on every journey.',
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: Color(0xFF4A5565),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _Highlights(),
                        const SizedBox(height: 16),
                        const _SectionCard(
                          title: 'Fine & Refund Policy',
                          icon: Icons.info_outline,
                          iconColor: muted,
                          child: Column(
                            children: [
                              _PolicyNotice(
                                title: 'Late Fine',
                                description:
                                    'Returning the vehicle past the '
                                    'specified date will incur a fine of '
                                    'Rp 700.000 / day of delay.',
                                icon: Icons.warning_amber_rounded,
                                color: Color(0xFFE7000B),
                                background: Color(0xFFFEF2F2),
                                outline: Color(0xFFFFC9C9),
                              ),
                              SizedBox(height: 16),
                              _PolicyNotice(
                                title: 'Cancellation Policy',
                                description:
                                    'Cancellation refunds 80% of the '
                                    'total price. 20% is deducted for '
                                    'admin fees.',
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'EMBIM',
                  style: TextStyle(
                    color: primaryBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _navigate('login'),
                child: const Text(
                  'Login',
                  style: TextStyle(color: ink),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => _navigate('signup'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Sign Up'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _navItem('Home', 'home'),
              _navItem('Browse Cars', 'browse', selected: true),
              _navItem('My Bookings', 'bookings'),
              _navItem('Contact Us', 'contact'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    String label,
    String route, {
    bool selected = false,
  }) {
    return TextButton(
      onPressed: () => _navigate(route),
      style: TextButton.styleFrom(
        backgroundColor: selected
            ? const Color(0xFFEFF6FF)
            : null,
        foregroundColor: selected
            ? primaryBlue
            : const Color(0xFF4A5565),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }

  Widget _bookingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFDBEAFE),
        ),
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
            'RENTAL PRICE',
            style: TextStyle(
              color: Color(0xFF99A1AF),
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Rp 750.000',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: ' / day',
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
                const Icon(
                  Icons.circle,
                  size: 8,
                  color: primaryBlue,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'AVAILABLE STOCK',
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
                  child: const Text(
                    '2 Unit',
                    style: TextStyle(
                      color: primaryBlue,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _DateField(
            label: 'Pickup Date',
            placeholder: 'Select pickup date',
            value: _pickup,
            onTap: () => _chooseDate(pickup: true),
          ),
          const SizedBox(height: 20),
          _DateField(
            label: 'Return Date',
            placeholder: 'Select return date',
            value: _returnDate,
            onTap: () => _chooseDate(pickup: false),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _canBook ? _continueBooking : null,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: const Color(0xFFE5E7EB),
              disabledForegroundColor: const Color(0xFF99A1AF),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_submitting) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    _submitting
                        ? 'Submitting…'
                        : 'Continue Booking',
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'NO HIDDEN FEES. INSTANT CONFIRMATION.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF99A1AF),
              fontSize: 10,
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
                    'OTHER VEHICLES',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Explore more options from our fleet',
                    style: TextStyle(
                      fontSize: 14,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _navigate('browse'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _VehicleCard(
          name: 'Mitsubishi Xpander',
          year: '2023',
          transmission: 'Automatic',
          price: 450000,
          image: 'xpander',
          onTap: () => _navigate('xpander'),
        ),
        const SizedBox(height: 16),
        _VehicleCard(
          name: 'Honda HR-V',
          year: '2023',
          transmission: 'Automatic',
          price: 550000,
          image: 'hrv',
          onTap: () => _navigate('hrv'),
        ),
        const SizedBox(height: 16),
        _VehicleCard(
          name: 'Toyota Innova',
          year: '2022',
          transmission: 'Manual',
          price: 500000,
          image: 'innova',
          onTap: () => _navigate('innova'),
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
          border: Border(
            top: BorderSide(color: borderColor),
          ),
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
                    _item(
                      0,
                      'Home',
                      'home',
                      Icons.home_outlined,
                    ),
                    const SizedBox(width: 4),
                    _item(
                      1,
                      'My Booking',
                      'bookings',
                      Icons.event_available_outlined,
                    ),
                    const SizedBox(width: 4),
                    _item(
                      2,
                      'Maintenance',
                      'maintenance',
                      Icons.build_outlined,
                    ),
                    const SizedBox(width: 4),
                    _item(
                      3,
                      'Account',
                      'account',
                      Icons.person_outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    int index,
    String label,
    String route,
    IconData icon,
  ) {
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
              padding: const EdgeInsets.only(
                top: 10,
                bottom: 12,
              ),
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
                    child: Icon(
                      icon,
                      size: 17,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.2,
                      color: color,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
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
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CarPhoto(
            image: 'fortuner',
            year: '2023',
            height: 220,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOYOTA FORTUNER',
                  style: TextStyle(
                    fontSize: 28,
                    height: 1.28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Badge(text: '2023'),
                    _Badge(
                      text: 'Automatic',
                      icon: Icons.settings_outlined,
                    ),
                    _Badge(
                      text: 'Available',
                      icon: Icons.circle,
                      background: Color(0xFFD0FAE5),
                      foreground: Color(0xFF007A55),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      child: _FeatureTile(
                        icon: Icons.people_outline,
                        label: '7 Seats',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _FeatureTile(
                        icon: Icons.bolt_outlined,
                        label: 'Diesel',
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
          'assets/images/$image.png',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          semanticLabel: '$image rental vehicle',
          errorBuilder: (_, __, ___) {
            return SizedBox(
              height: height,
              child: const Center(
                child: Icon(Icons.directions_car, size: 64),
              ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: icon == Icons.circle ? 7 : 14,
              color: foreground,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontSize: 14,
              fontWeight: bold
                  ? FontWeight.w900
                  : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// FITUR SINGKAT MOBIL

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.label,
  });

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
            child: Icon(
              icon,
              color: primaryBlue,
              size: 24,
            ),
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
                        value == null
                            ? placeholder
                            : displayDate(value!),
                        style: TextStyle(
                          fontSize: 14,
                          color: value == null
                              ? const Color(0xFF99A1AF)
                              : ink,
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
  const _Highlights();

  @override
  Widget build(BuildContext context) {
    return const _SectionCard(
      title: 'Vehicle Highlights',
      icon: Icons.verified_outlined,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Highlight(
                  icon: Icons.sync,
                  title: 'Drivetrain',
                  value: '4WD',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _Highlight(
                  icon: Icons.bolt_outlined,
                  title: 'Engine',
                  value: '2.4L Turbodiesel',
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Highlight(
                  icon: Icons.tune,
                  title: 'Transmission',
                  value: 'Automatic',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _Highlight(
                  icon: Icons.directions_car_outlined,
                  title: 'Body Style',
                  value: 'SUV',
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
              fontSize: 10,
              color: Color(0xFF99A1AF),
              fontWeight: FontWeight.w700,
              letterSpacing: .3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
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
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    height: 1.5,
                  ),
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
                    'REQUIREMENTS',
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
              'Must be Shown Upon Pick Up',
              style: TextStyle(
                color: Color(0xFF1C398E),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Renters are required to show the following original '
              'documents when picking up the vehicle:',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF1447E6),
              ),
            ),
            SizedBox(height: 16),
            _RequirementLine('Original ID Card (KTP)'),
            SizedBox(height: 8),
            _RequirementLine("Driver's License (Active)"),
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
        const Icon(
          Icons.check_circle_outline,
          size: 16,
          color: primaryBlue,
        ),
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
              _CarPhoto(
                image: image,
                year: year,
                height: 160,
              ),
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
                          style: const TextStyle(
                            color: muted,
                            fontSize: 14,
                          ),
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
                            text: ' / day',
                            style: TextStyle(
                              color: muted,
                              fontSize: 14,
                            ),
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
