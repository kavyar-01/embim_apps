import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'my_bookings_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

// ===== Pengaturan =====
const bool kShowPhoneFrame = true;

bool useGoogleFonts = true;

// ===== Warna & Teks =====
const kBlue = Color(0xFF155DFC);
const kBlueLight = Color(0xFFEFF6FF);
const kBlueBorder = Color(0xFFDBEAFE);
const kDark = Color(0xFF101828);
const kBody = Color(0xFF4A5565);
const kMuted = Color(0xFF6A7282);
const kBorder = Color(0xFFE5E7EB);

TextStyle txt(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = kDark,
  double? height,
  double? spacing,
  TextDecoration? decoration,
}) {
  final style = TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
    decoration: decoration,
    decorationColor: color,
  );
  return useGoogleFonts ? GoogleFonts.inter(textStyle: style) : style;
}

// ===== Data Konten =====
const _stats = [
  ('12+', 'Available Vehicles'),
  ('48+', 'Customers'),
  ('4.8★', 'Average Rating'),
  ('24/7', 'Active Service'),
];

const _features = [
  (
    Icons.auto_awesome,
    'Premium Fleet',
    'Brand-new luxury vehicles selected for comfort, style and reliability.',
  ),
  (
    Icons.bolt_outlined,
    'Booking in Minutes',
    'A booking process designed to be as easy as possible. Choose a vehicle, '
        'add a schedule, and confirm.',
  ),
  (
    Icons.payments_outlined,
    'Transparent Prices, No Surprises',
    'No hidden fees. The price you see is the price you pay — clear, honest '
        'and competitive.',
  ),
  (
    Icons.headset_mic_outlined,
    '24/7 Customer Support',
    'Our team is ready to help whenever you need us, right from your first '
        'inquiry.',
  ),
  (
    Icons.verified_user_outlined,
    'Protected with Full Insurance',
    'Every rental includes comprehensive insurance protection for your peace '
        'of mind.',
  ),
  (
    Icons.location_on_outlined,
    'Delivery to Your Location',
    'We deliver your vehicle to your address, hotel, villa or airport.',
  ),
];

const _vehicles = [
  ('Daihatsu Sigra', 'Rp 250.000', 'daihatsu_sigra.jpg'),
  ('Toyota Avanza', 'Rp 350.000', 'toyota_avanza.jpg'),
  ('Honda Brio', 'Rp 300.000', 'honda_brio.jpg'),
];

const _requirements = [
  (
    Icons.badge_outlined,
    'Valid Identity Card',
    'Original or certified copy of Identity Card (KTP/SIM). The identity '
        'document must be valid and not expired.',
  ),
  (
    Icons.badge_outlined,
    "Driver's License",
    'You must possess a valid license that allows you to drive private '
        'vehicles.',
  ),
  (
    Icons.person_outline,
    'Minimum Age Requirement',
    'You must be at least 21 years old to rent a vehicle.',
  ),
  (
    Icons.photo_camera_outlined,
    'Self-Identity Photo',
    'A clear recent selfie or photo of yourself holding your official '
        'identity card.',
  ),
  (
    Icons.phone_outlined,
    'Valid Contact Information',
    'Valid email address and phone number. We will use this information to '
        'confirm your booking.',
  ),
  (
    Icons.credit_card_outlined,
    'Valid Payment Method',
    'Valid credit card, debit card, or digital payment method to secure your '
        'booking.',
  ),
];

const _notes = [
  'All documents must be clear, legible, and in good condition.',
  'International renters are required to present a passport and '
      'International Driving Permit (IDP).',
  'We reserve the right to request additional documents or verification if '
      'necessary.',
];

const _steps = [
  (Icons.person_add_outlined, 'Create Account'),
  (Icons.search, 'Choose a Vehicle'),
  (Icons.calendar_today_outlined, 'Fill the Form'),
  (Icons.credit_card_outlined, 'Payment'),
  (Icons.check_circle_outline, 'Confirmation'),
  (Icons.vpn_key_outlined, 'Pick Up & Drive!'),
];

const _reviews = [
  (
    'Dudi Santoso',
    'Pelayanan sangat memuaskan. Kendaraan dalam kondisi prima dan proses '
        'pemesanan sangat mudah.',
  ),
  (
    'Sari Dewi',
    'Harga terjangkau dengan kualitas kendaraan yang sangat baik. Customer '
        'service responsif dan ramah.',
  ),
  (
    'Ahmad Fauzi',
    'Proses booking sangat mudah dan cepat. Kendaraan diantarkan tepat waktu '
        'sesuai lokasi yang diminta.',
  ),
  (
    'Rina Kusuma',
    'Kendaraan bersih dan terawat. Driver yang mengantarkan sangat '
        'profesional.',
  ),
  (
    'Doni Pratama',
    'Pengalaman sewa yang sangat menyenangkan. Harga transparan, tidak ada '
        'biaya tersembunyi.',
  ),
  (
    'Maya Anggraini',
    'Secara keseluruhan pelayanan cukup baik. Beberapa hal bisa ditingkatkan '
        'namun saya cukup puas.',
  ),
];

const _footerLinks = [
  ('QUICK LINKS', ['Home', 'Browse Cars', 'How You Car', 'About Us']),
  (
    'RESOURCES',
    ['Help Center', 'Terms of Service', 'Privacy Policy', 'Insurance'],
  ),
  (
    'CONTACT',
    [
      'Jl. Sudirman No. 123, Jakarta, Indonesia',
      '0804-1234-5678',
      '+62 812-3456-7890',
      'info@embim.com',
    ],
  ),
];

// ===== Aplikasi =====
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMBIM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBlue, primary: kBlue),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: useGoogleFonts ? GoogleFonts.inter().fontFamily : null,
      ),
      scrollBehavior: const _DragScroll(),
      builder: (context, child) =>
          kShowPhoneFrame ? PhoneFrame(child: child!) : child!,
      home: const LandingPage(),
    );
  }
}

class _DragScroll extends MaterialScrollBehavior {
  const _DragScroll();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  Widget buildScrollbar(context, child, details) => child;
}

// ===== Bingkai HP =====
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const _w = 393.0, _h = 852.0, _edge = 16.0;
  static const _rim = Color(0xFF4A5064);
  static const _insets = EdgeInsets.only(top: 54, bottom: 34);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width < 500) return child;

    return ColoredBox(
      color: const Color(0xFFFEF7FF),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FittedBox(
            fit: .scaleDown,
            child: SizedBox(
              width: _w + _edge * 2 + 6,
              height: _h + _edge * 2,
              child: Stack(
                children: [
                  // Tombol samping
                  for (final (left, top, height) in const [
                    (true, 150.0, 30.0),
                    (true, 205.0, 60.0),
                    (true, 280.0, 60.0),
                    (false, 240.0, 92.0),
                  ])
                    Positioned(
                      left: left ? 0 : null,
                      right: left ? null : 0,
                      top: top,
                      width: 6,
                      height: height,
                      child: const ColoredBox(color: _rim),
                    ),
                  // Badan HP
                  Positioned.fill(
                    left: 3,
                    right: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: _rim, width: 5),
                        borderRadius: BorderRadius.circular(64),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x29000000),
                            blurRadius: 40,
                            offset: Offset(0, 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Layar
                  Positioned(
                    left: 3 + _edge,
                    top: _edge,
                    width: _w,
                    height: _h,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(48),
                      child: MediaQuery(
                        data: media.copyWith(
                          size: const Size(_w, _h),
                          padding: _insets,
                          viewPadding: _insets,
                          viewInsets: EdgeInsets.zero,
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(child: child),
                            const Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 54,
                              child: _StatusBar(),
                            ),
                            // Garis home
                            Positioned(
                              bottom: 8,
                              left: 130,
                              right: 130,
                              height: 5,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: kDark,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

// ===== Status Bar HP =====
class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Material(
      type: .transparency,
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Text('9:41', style: txt(15, weight: .w600)),
            ),
          ),
          Container(
            width: 122,
            height: 35,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const Expanded(
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Icon(Icons.signal_cellular_alt, size: 17, color: kDark),
                SizedBox(width: 4),
                Icon(Icons.wifi, size: 17, color: kDark),
                SizedBox(width: 4),
                RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.battery_full, size: 20, color: kDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Halaman Utama =====
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        titleSpacing: 24,
        shape: const Border(bottom: BorderSide(color: kBorder)),
        title: Text(
          'EMBIM',
          style: txt(22, weight: .w800, color: kBlue),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/login'),
              child: Text(
                'Login',
                style: txt(14, weight: .w600, color: kBody),
              ),
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pushNamed('/register'),
              style: FilledButton.styleFrom(
                backgroundColor: kBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Sign Up',
                style: txt(14, weight: .w700, color: Colors.white),
              ),
            ),
          ),
          // Ikon sidebar (belum berfungsi)
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu, color: kDark),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Tombol chat
      floatingActionButtonLocation: .centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.chat_bubble_outline),
      ),
      // Navigasi bawah
      bottomNavigationBar: const EmbimBottomNavBar(),
      // Isi halaman
      body: SingleChildScrollView(
        child: Column(
          children: [
            _heroSection(),
            _whyChooseUsSection(),
            _vehiclesSection(),
            _requirementsSection(),
            _bookingFlowSection(context),
            _testimonialsSection(),
            _newsletterSection(),
            _footerSection(),
          ],
        ),
      ),
    );
  }
}

// ===== Bottom Navigation =====
class EmbimBottomNavBar extends StatelessWidget {
  const EmbimBottomNavBar({super.key, this.activeIndex = 0});

  final int activeIndex;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.event_available_outlined, 'My Booking'),
    (Icons.build_outlined, 'Maintenance'),
    (Icons.person_outline, 'Account'),
  ];

  void _onTap(BuildContext context, int index) {
    // Jika tap tab yang sudah aktif, tidak perlu navigasi
    if (index == activeIndex) return;

    switch (index) {
      case 0:
        // Home: kembali ke halaman pertama (LandingPage) di semua kondisi
        Navigator.of(context).popUntil((route) => route.isFirst);
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const MyBookingsPage(),
          ),
        );
        break;
      case 3:
        // Account: navigasi ke halaman login
        Navigator.of(context).pushNamed('/login');
        break;
      default:
        // Tab belum tersedia
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Halaman ini belum tersedia.'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.only(top: 10, bottom: bottom > 0 ? bottom : 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kBorder)),
      ),
      child: Row(
        children: [
          for (final (i, (icon, label)) in _items.indexed)
            Expanded(
              child: InkWell(
                onTap: () => _onTap(context, i),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 46,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == activeIndex ? kBlueLight : null,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          icon,
                          size: 22,
                          color: i == activeIndex ? kBlue : kMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 18,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            label,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: txt(
                              11.5,
                              weight: .w500,
                              color: i == activeIndex ? kBlue : kBody,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ===== Helper =====
Widget _section(
  List<Widget> children, {
  bool gradient = false,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: gradient ? null : Colors.white,
      gradient: gradient
          ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [kBlueLight, Colors.white],
            )
          : null,
    ),
    child: Column(crossAxisAlignment: .stretch, children: children),
  );
}

List<Widget> _header(
  String title, {
  String? eyebrow,
  String? subtitle,
  bool center = true,
}) {
  final align = center ? TextAlign.center : TextAlign.start;
  return [
    if (eyebrow != null) ...[
      Text(
        eyebrow,
        textAlign: align,
        style: txt(11, weight: .w800, color: kBlue, spacing: 0.6),
      ),
      const SizedBox(height: 8),
    ],
    Text(
      title,
      textAlign: align,
      style: txt(28, weight: .w800, height: 1.2, spacing: -0.5),
    ),
    if (subtitle != null) ...[
      const SizedBox(height: 10),
      Text(
        subtitle,
        textAlign: align,
        style: txt(14.5, color: kBody, height: 1.55),
      ),
    ],
    const SizedBox(height: 28),
  ];
}

Widget _badge(IconData icon, {double size = 36}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: kBlue,
      borderRadius: BorderRadius.circular(size / 4.5),
    ),
    child: Icon(icon, color: Colors.white, size: size / 2),
  );
}

BoxDecoration _card({
  Color color = Colors.white,
  Color? border = kBorder,
  bool shadow = false,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(16),
    border: border == null ? null : Border.all(color: border),
    boxShadow: shadow
        ? const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ]
        : null,
  );
}

Widget _button(String label, {bool outlined = false}) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  final text = Text(
    label,
    style: txt(14.5, weight: .w700, color: outlined ? kBlue : Colors.white),
  );
  return SizedBox(
    height: 48,
    child: outlined
        ? OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              shape: shape,
              side: const BorderSide(color: kBlue, width: 1.2),
            ),
            child: text,
          )
        : FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(shape: shape),
            child: text,
          ),
  );
}

Widget _noImage(BuildContext context, Object error, StackTrace? stack) {
  return Container(
    height: 160,
    color: kBlueLight,
    child: const Icon(
      Icons.directions_car_outlined,
      size: 56,
      color: Color(0x66155DFC),
    ),
  );
}

// ===== Hero =====
Widget _heroSection() {
  final title = txt(40, weight: .w800, height: 1.12, spacing: -1);
  return _section(padding: const EdgeInsets.fromLTRB(24, 56, 24, 72), [
    Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Easy Mobility\n', style: title),
          TextSpan(
            text: 'Booking In Minutes',
            style: title.copyWith(color: kBlue),
          ),
        ],
      ),
      textAlign: .center,
    ),
    const SizedBox(height: 20),
    Text(
      'The most practical premium car rental solution for those who want a '
      'hassle-free experience. Because your vacation or business trip '
      'deserves the best!',
      textAlign: .center,
      style: txt(15, color: kBody, height: 1.55),
    ),
    const SizedBox(height: 44),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Image.asset('assets/images/hero_car.png', errorBuilder: _noImage),
    ),
  ]);
}

// ===== Why Choose Us =====
Widget _whyChooseUsSection() {
  return _section(padding: const EdgeInsets.fromLTRB(24, 24, 24, 64), [
    ..._header(
      'A Driving Experience Like No Other',
      eyebrow: 'WHY CHOOSE US',
      subtitle:
          'More than just a car rental — we bring comfort, trust, and a '
          'driving freedom for every journey.',
    ),
    // Kartu fitur
    for (final (icon, title, description) in _features)
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: _card(shadow: true),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            _badge(icon),
            const SizedBox(height: 14),
            Text(title, style: txt(17, weight: .w700)),
            const SizedBox(height: 8),
            Text(description, style: txt(13, color: kBody, height: 1.45)),
          ],
        ),
      ),
    const SizedBox(height: 16),
    // Statistik
    Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
      decoration: BoxDecoration(
        color: kBlue,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          for (final (value, label) in _stats)
            Expanded(
              child: Column(
                children: [
                  Text(
                    value,
                    style: txt(20, weight: .w800, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: .center,
                    style: txt(10, color: Colors.white, height: 1.3),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  ]);
}

// ===== Featured Vehicles =====
Widget _vehiclesSection() {
  return _section(gradient: true, [
    Text('Featured Vehicles', style: txt(28, weight: .w800, spacing: -0.5)),
    const SizedBox(height: 8),
    Row(
      children: [
        Expanded(
          child: Text(
            'Discover our car collection.',
            style: txt(14, color: kBody),
          ),
        ),
        Builder(
          builder: (context) => InkWell(
            onTap: () => Navigator.of(context).pushNamed('/car_catalog'),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Text(
                'View All',
                style: txt(
                  14,
                  weight: .w700,
                  color: kBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 24),
    // Kartu mobil
    for (final (name, price, image) in _vehicles)
      Container(
        margin: const EdgeInsets.only(bottom: 20),
        clipBehavior: .antiAlias,
        decoration: _card(border: kBlueBorder),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                'assets/images/$image',
                fit: .cover,
                errorBuilder: _noImage,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Text(name, style: txt(18, weight: .w700)),
                  const SizedBox(height: 8),
                  Text(
                    'Manual   •   5 Seats   •   AC',
                    style: txt(12.5, color: kMuted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    price,
                    style: txt(20, weight: .w800, color: kBlue),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PER DAY',
                    style: txt(10.5, color: kMuted, spacing: 0.5),
                  ),
                  const SizedBox(height: 16),
                  _button('Rent Now', outlined: true),
                ],
              ),
            ),
          ],
        ),
      ),
    // Titik penanda halaman
    Row(
      mainAxisAlignment: .center,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == 0 ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == 0 ? kBlue : const Color(0xFFD1D5DC),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  ]);
}

// ===== Booking Requirements =====
Widget _requirementsSection() {
  return _section([
    ..._header(
      'Booking Requirements',
      subtitle:
          'To ensure a smooth rental process, please prepare the following '
          'documents and fulfill these requirements before making a booking.',
    ),
    // Kartu syarat
    for (final (icon, title, description) in _requirements)
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: _card(color: kBlueLight, border: null),
        child: Row(
          crossAxisAlignment: .start,
          children: [
            _badge(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(title, style: txt(15, weight: .w700)),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: txt(12.5, color: kBody, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    const SizedBox(height: 18),
    // Important Notes
    Container(
      padding: const EdgeInsets.all(18),
      decoration: _card(color: const Color(0xFFF8FAFF), border: kBlueBorder),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: kDark),
              const SizedBox(width: 6),
              Text('Important Notes', style: txt(15, weight: .w700)),
            ],
          ),
          const SizedBox(height: 12),
          for (final note in _notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '•  $note',
                style: txt(12, color: kBody, height: 1.5),
              ),
            ),
        ],
      ),
    ),
  ]);
}

// ===== Booking Flow =====
Widget _bookingFlowSection(BuildContext context) {
  return _section(gradient: true, [
    ..._header(
      'Booking Flow EMBIM',
      eyebrow: 'FAST & EASY',
      subtitle:
          'From choosing a vehicle to hitting the road — it only takes a few '
          'steps!',
    ),
    // Kartu langkah
    for (final (i, (icon, title)) in _steps.indexed)
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: _card(border: kBlueBorder),
        child: Row(
          children: [
            _badge(icon, size: 44),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    'STEP ${i + 1}',
                    style: txt(10.5, weight: .w800, color: kBlue, spacing: 0.4),
                  ),
                  const SizedBox(height: 2),
                  Text(title, style: txt(15.5, weight: .w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    const SizedBox(height: 20),
    // Tombol Start Booking
    Center(
      child: FilledButton(
        onPressed: () => Navigator.of(context).pushNamed('/car_catalog'),
        style: FilledButton.styleFrom(
          backgroundColor: kBlue,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Start Booking Now  →',
          style: txt(14.5, weight: .w700, color: Colors.white),
        ),
      ),
    ),
  ]);
}

// ===== Testimonials =====
Widget _testimonialsSection() {
  return _section([
    ..._header(
      'What Our Customers Say',
      subtitle: 'Real stories from travelers who chose EMBIM.',
      center: false,
    ),
    // Kartu testimoni
    for (final (name, quote) in _reviews)
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: _card(shadow: true),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: List.filled(
                5,
                const Icon(
                  Icons.star_rounded,
                  size: 19,
                  color: Color(0xFFFDC700),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('“$quote”', style: txt(14, height: 1.6)),
            const Divider(height: 28, color: kBorder),
            Text(name, style: txt(13, weight: .w700)),
            const SizedBox(height: 2),
            Text(
              'VERIFIED RENTER',
              style: txt(9.5, weight: .w800, color: kBlue, spacing: 0.4),
            ),
          ],
        ),
      ),
  ]);
}

// ===== Newsletter =====
Widget _newsletterSection() {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: color),
  );

  return _section([
    ..._header(
      'Never Miss a Deal!',
      subtitle:
          'Subscribe to get the latest offers, new products, and exclusive '
          'discounts.',
    ),
    TextField(
      style: txt(14),
      decoration: InputDecoration(
        hintText: 'Enter your email',
        hintStyle: txt(14, color: kMuted),
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: border(kBorder),
        focusedBorder: border(kBlue),
      ),
    ),
    const SizedBox(height: 12),
    _button('Subscribe'),
  ]);
}

// ===== Footer =====
Widget _footerSection() {
  final small = txt(11.5, color: kMuted);
  const socials = [
    FontAwesomeIcons.instagram,
    FontAwesomeIcons.facebookF,
    FontAwesomeIcons.twitter,
    FontAwesomeIcons.envelope,
  ];

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(24, 48, 24, 96),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: kBorder)),
    ),
    child: Column(
      crossAxisAlignment: .start,
      children: [
        Text('EMBIM', style: txt(24, weight: .w800)),
        const SizedBox(height: 12),
        Text(
          'Easy Mobility Booking In Minutes. Premium car rental service with '
          'diverse vehicle choices and easy booking solutions for all your '
          'driving needs.',
          style: txt(13.5, color: kBody, height: 1.6),
        ),
        const SizedBox(height: 14),
        // Ikon sosial media
        Row(
          children: [
            for (final icon in socials)
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: FaIcon(icon, size: 18, color: kBody),
              ),
          ],
        ),
        // Kelompok link
        for (final (title, items) in _footerLinks) ...[
          const SizedBox(height: 28),
          Text(title, style: txt(12, weight: .w800, spacing: 0.4)),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(item, style: txt(14, color: kBody)),
            ),
        ],
        // Copyright
        const Divider(height: 56, color: kBorder),
        Text('© 2026 EMBIM. All rights reserved.', style: small),
        const SizedBox(height: 10),
        Text('Privacy      Terms      Cookies', style: small),
      ],
    ),
  );
}
