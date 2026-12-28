import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'detail_car.dart' show CarDetailPage;
import 'models/models.dart';
import 'my_bookings_page.dart' show MyBookingsPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/mobil_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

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
// Statistik, kendaraan unggulan, dan testimoni dibaca dari MySQL lewat API
// (lihat _LandingPageState._muat). Teks di bawah ini adalah konten statis.

const _features = [
  (
    Icons.auto_awesome,
    'Armada Premium',
    'Kendaraan mewah terbaru yang dipilih untuk kenyamanan, gaya, dan '
        'keandalan.',
  ),
  (
    Icons.bolt_outlined,
    'Pesan dalam Hitungan Menit',
    'Proses pemesanan dibuat semudah mungkin. Pilih kendaraan, atur jadwal, '
        'lalu konfirmasi.',
  ),
  (
    Icons.payments_outlined,
    'Harga Transparan, Tanpa Kejutan',
    'Tanpa biaya tersembunyi. Harga yang Anda lihat adalah harga yang Anda '
        'bayar — jelas, jujur, dan bersaing.',
  ),
  (
    Icons.headset_mic_outlined,
    'Layanan Pelanggan 24/7',
    'Tim kami siap membantu kapan pun Anda butuhkan, sejak pertanyaan '
        'pertama.',
  ),
  (
    Icons.verified_user_outlined,
    'Dilindungi Asuransi Penuh',
    'Setiap penyewaan sudah termasuk asuransi menyeluruh agar perjalanan Anda '
        'lebih tenang.',
  ),
  (
    Icons.location_on_outlined,
    'Diantar ke Lokasi Anda',
    'Kami mengantar kendaraan ke alamat, hotel, vila, atau bandara Anda.',
  ),
];

const _requirements = [
  (
    Icons.badge_outlined,
    'Kartu Identitas yang Berlaku',
    'KTP/SIM asli atau salinan yang dilegalisasi. Dokumen identitas harus '
        'masih berlaku.',
  ),
  (
    Icons.badge_outlined,
    'Surat Izin Mengemudi',
    'Anda wajib memiliki SIM yang berlaku untuk mengemudikan kendaraan '
        'pribadi.',
  ),
  (
    Icons.person_outline,
    'Batas Usia Minimum',
    'Usia minimal 21 tahun untuk menyewa kendaraan.',
  ),
  (
    Icons.photo_camera_outlined,
    'Swafoto dengan Identitas',
    'Swafoto terbaru yang jelas sambil memegang kartu identitas resmi Anda.',
  ),
  (
    Icons.phone_outlined,
    'Kontak yang Aktif',
    'Alamat email dan nomor telepon yang aktif. Kami memakainya untuk '
        'mengonfirmasi pemesanan Anda.',
  ),
  (
    Icons.credit_card_outlined,
    'Metode Pembayaran yang Sah',
    'Kartu kredit, kartu debit, atau dompet digital yang sah untuk '
        'mengamankan pemesanan Anda.',
  ),
];

const _notes = [
  'Semua dokumen harus jelas, terbaca, dan dalam kondisi baik.',
  'Penyewa warga negara asing wajib menunjukkan paspor dan Surat Izin '
      'Mengemudi Internasional (IDP).',
  'Kami berhak meminta dokumen atau verifikasi tambahan bila diperlukan.',
];

const _steps = [
  (Icons.person_add_outlined, 'Buat Akun'),
  (Icons.search, 'Pilih Kendaraan'),
  (Icons.calendar_today_outlined, 'Isi Formulir'),
  (Icons.credit_card_outlined, 'Pembayaran'),
  (Icons.check_circle_outline, 'Konfirmasi'),
  (Icons.vpn_key_outlined, 'Ambil & Berkendara!'),
];

const _footerLinks = [
  ('TAUTAN CEPAT', ['Beranda', 'Cari Mobil', 'Cara Menyewa', 'Tentang Kami']),
  (
    'INFORMASI',
    ['Pusat Bantuan', 'Ketentuan Layanan', 'Kebijakan Privasi', 'Asuransi'],
  ),
  (
    'KONTAK',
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
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _service = const MobilService();

  StatistikEmbim? _statistik;
  List<Mobil> _mobil = [];
  List<Ulasan> _ulasan = [];
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // READ (external): statistik, mobil unggulan, dan ulasan dari MySQL.
  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final hasil = await Future.wait([
        _service.statistik(),
        _service.daftar(),
        _service.ulasanTerbaru(),
      ]);
      if (!mounted) return;
      setState(() {
        _statistik = hasil[0] as StatistikEmbim;
        // Kendaraan unggulan: 3 mobil tersedia dengan harga termurah.
        _mobil = (hasil[1] as List<Mobil>).where((m) => m.isTersedia()).toList()
          ..sort((a, b) => a.hargaPerHari.compareTo(b.hargaPerHari));
        _ulasan = hasil[2] as List<Ulasan>;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _logout() async {
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Keluar dari akun?',
      isi: 'Apakah Anda yakin ingin logout?',
      labelYa: 'Ya',
      labelTidak: 'Tidak',
    );
    if (!yakin) return;

    await AuthService.instance.logout();
    if (mounted) tampilkanPesan(context, 'Anda telah keluar.');
  }

  List<(String, String)> get _stats {
    final st = _statistik;
    final rating = st?.ratingRataRata;
    return [
      (st == null ? '–' : '${st.jumlahMobil}', 'Kendaraan Tersedia'),
      (st == null ? '–' : '${st.jumlahPelanggan}', 'Pelanggan'),
      (rating == null ? '–' : '${rating.toStringAsFixed(1)}★', 'Rating Rata-rata'),
      ('24/7', 'Layanan Aktif'),
    ];
  }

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
          ValueListenableBuilder(
            valueListenable: AuthService.instance.penggunaAktif,
            builder: (context, akun, _) => Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pushNamed('/login'),
                child: Text(
                  akun == null ? 'Masuk' : 'Halo, ${akun.namaDepan}',
                  style: txt(14, weight: .w600, color: kBody),
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: AuthService.instance.penggunaAktif,
            builder: (context, akun, _) => Center(
              child: akun == null
                  ? FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed('/register'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Daftar',
                        style: txt(14, weight: .w700, color: Colors.white),
                      ),
                    )
                  : OutlinedButton(
                      onPressed: _logout,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.7),
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFDC2626)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: txt(
                          14,
                          weight: .w700,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Tombol chat
      floatingActionButtonLocation: .endFloat,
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
      body: RefreshIndicator(
        onRefresh: _muat,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _heroSection(),
              _whyChooseUsSection(_stats),
              _vehiclesSection(
                context,
                mobil: _mobil.take(3).toList(),
                memuat: _memuat,
                error: _error,
                onCobaLagi: _muat,
              ),
              _requirementsSection(),
              _bookingFlowSection(context),
              _testimonialsSection(ulasan: _ulasan, memuat: _memuat),
              _newsletterSection(),
              _footerSection(),
            ],
          ),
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
    (Icons.home_outlined, 'Beranda'),
    (Icons.event_available_outlined, 'Pesanan'),
    (Icons.build_outlined, 'Perawatan'),
    (Icons.person_outline, 'Akun'),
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
          MaterialPageRoute<void>(builder: (context) => const MyBookingsPage()),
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
      child: KontenTengah(
        maxWidth: 600,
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
                                12,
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
    child: KontenTengah(
      maxWidth: 1080,
      child: Column(crossAxisAlignment: .stretch, children: children),
    ),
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
        style: txt(12, weight: .w800, color: kBlue, spacing: 0.6),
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
      if (center)
        KontenTengah(
          maxWidth: 640,
          child: Text(
            subtitle,
            textAlign: align,
            style: txt(15, color: kBody, height: 1.55),
          ),
        )
      else
        Text(subtitle, style: txt(15, color: kBody, height: 1.55)),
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

Widget _button(String label, {bool outlined = false, VoidCallback? onPressed}) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  final text = Text(
    label,
    style: txt(15, weight: .w700, color: outlined ? kBlue : Colors.white),
  );
  return SizedBox(
    height: 48,
    child: outlined
        ? OutlinedButton(
            onPressed: onPressed ?? () {},
            style: OutlinedButton.styleFrom(
              shape: shape,
              side: const BorderSide(color: kBlue, width: 1.2),
            ),
            child: text,
          )
        : FilledButton(
            onPressed: onPressed ?? () {},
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
  final title = txt(36, weight: .w800, height: 1.15, spacing: -1);
  return _section(padding: const EdgeInsets.fromLTRB(24, 56, 24, 72), [
    Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Mobilitas Mudah\n', style: title),
          TextSpan(
            text: 'Pesan dalam Hitungan Menit',
            style: title.copyWith(color: kBlue),
          ),
        ],
      ),
      textAlign: .center,
    ),
    const SizedBox(height: 20),
    KontenTengah(
      maxWidth: 640,
      child: Text(
        'Solusi sewa mobil premium paling praktis untuk Anda yang ingin '
        'pengalaman tanpa repot. Karena liburan atau perjalanan bisnis Anda '
        'layak mendapatkan yang terbaik!',
        textAlign: .center,
        style: txt(15, color: kBody, height: 1.55),
      ),
    ),
    const SizedBox(height: 44),
    KontenTengah(
      maxWidth: 560,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Image.asset(
          'assets/images/hero_car.png',
          errorBuilder: _noImage,
        ),
      ),
    ),
  ]);
}

// ===== Why Choose Us =====
Widget _whyChooseUsSection(List<(String, String)> stats) {
  return _section(padding: const EdgeInsets.fromLTRB(24, 24, 24, 64), [
    ..._header(
      'Pengalaman Berkendara Tiada Duanya',
      eyebrow: 'MENGAPA MEMILIH KAMI',
      subtitle:
          'Lebih dari sekadar sewa mobil — kami menghadirkan kenyamanan, '
          'kepercayaan, dan kebebasan berkendara di setiap perjalanan.',
    ),
    // Kartu fitur: 1 kolom di ponsel, 2–3 kolom di tablet
    GridResponsif(
      lebarMinKartu: 280,
      children: [
        for (final (icon, title, description) in _features)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _card(shadow: true),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                _badge(icon),
                const SizedBox(height: 14),
                Text(title, style: txt(17, weight: .w700)),
                const SizedBox(height: 8),
                Text(description, style: txt(14, color: kBody, height: 1.5)),
              ],
            ),
          ),
      ],
    ),
    const SizedBox(height: 32),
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
          for (final (value, label) in stats)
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
                    style: txt(11, color: Colors.white, height: 1.3),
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
Widget _vehiclesSection(
  BuildContext context, {
  required List<Mobil> mobil,
  required bool memuat,
  String? error,
  VoidCallback? onCobaLagi,
}) {
  return _section(gradient: true, [
    Text('Kendaraan Unggulan', style: txt(28, weight: .w800, spacing: -0.5)),
    const SizedBox(height: 8),
    Row(
      children: [
        Expanded(
          child: Text(
            'Jelajahi koleksi mobil kami.',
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
                'Lihat Semua',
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
    if (memuat)
      const LoadingView(pesan: 'Memuat kendaraan dari database...')
    else if (error != null)
      ErrorView(pesan: error, onCobaLagi: onCobaLagi)
    else if (mobil.isEmpty)
      const EmptyView(pesan: 'Belum ada kendaraan tersedia.')
    else
    // Kartu mobil (dari tabel `mobil` di MySQL)
    GridResponsif(
      lebarMinKartu: 260,
      jarak: 20,
      children: [
        for (final m in mobil)
          Container(
            clipBehavior: .antiAlias,
            decoration: _card(border: kBlueBorder),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    m.gambar,
                    fit: .cover,
                    errorBuilder: _noImage,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Text(m.nama, style: txt(18, weight: .w700)),
                      const SizedBox(height: 8),
                      Text(
                        '${m.transmisi}   •   ${m.jumlahKursi} Kursi   •   AC',
                        style: txt(13, color: kMuted),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        formatRupiah(m.hargaPerHari),
                        style: txt(20, weight: .w800, color: kBlue),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PER HARI',
                        style: txt(11, color: kMuted, spacing: 0.5),
                      ),
                      const SizedBox(height: 16),
                      _button(
                        'Sewa Sekarang',
                        outlined: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                CarDetailPage(idMobil: m.idMobil),
                          ),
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
    const SizedBox(height: 24),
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
      'Persyaratan Pemesanan',
      subtitle:
          'Agar proses sewa berjalan lancar, siapkan dokumen berikut dan '
          'penuhi persyaratan ini sebelum memesan.',
    ),
    // Kartu syarat
    GridResponsif(
      lebarMinKartu: 320,
      kolomMaks: 2,
      jarak: 12,
      children: [
        for (final (icon, title, description) in _requirements)
          Container(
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
                        style: txt(13, color: kBody, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    const SizedBox(height: 18),
    // Catatan penting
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
              Text('Catatan Penting', style: txt(15, weight: .w700)),
            ],
          ),
          const SizedBox(height: 12),
          for (final note in _notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '•  $note',
                style: txt(13, color: kBody, height: 1.5),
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
      'Alur Pemesanan EMBIM',
      eyebrow: 'CEPAT & MUDAH',
      subtitle:
          'Dari memilih kendaraan sampai mulai berkendara — cukup beberapa '
          'langkah!',
    ),
    // Kartu langkah
    GridResponsif(
      lebarMinKartu: 280,
      jarak: 12,
      children: [
        for (final (i, (icon, title)) in _steps.indexed)
          Container(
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
                        'LANGKAH ${i + 1}',
                        style: txt(
                          11,
                          weight: .w800,
                          color: kBlue,
                          spacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(title, style: txt(16, weight: .w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    const SizedBox(height: 24),
    // Tombol mulai pesan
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
          'Mulai Pesan Sekarang  →',
          style: txt(15, weight: .w700, color: Colors.white),
        ),
      ),
    ),
  ]);
}

// ===== Testimonials =====
Widget _testimonialsSection({
  required List<Ulasan> ulasan,
  required bool memuat,
}) {
  return _section([
    ..._header(
      'Kata Pelanggan Kami',
      subtitle: 'Cerita nyata dari pelanggan yang memilih EMBIM.',
      center: false,
    ),
    if (!memuat && ulasan.isEmpty)
      const EmptyView(
        pesan: 'Belum ada ulasan. Ulasan pelanggan muncul di sini setelah '
            'pesanan selesai dan diberi ulasan.',
        icon: Icons.rate_review_outlined,
      ),
    // Kartu testimoni (dari tabel `ulasan` di MySQL)
    GridResponsif(
      lebarMinKartu: 280,
      children: [
        for (final u in ulasan)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _card(shadow: true),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        Icons.star_rounded,
                        size: 19,
                        color: i <= u.rating
                            ? const Color(0xFFFDC700)
                            : const Color(0xFFE5E7EB),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('“${u.komentar}”', style: txt(14, height: 1.6)),
                const Divider(height: 28, color: kBorder),
                Text(u.namaPengguna ?? 'Pelanggan', style: txt(13, weight: .w700)),
                const SizedBox(height: 2),
                Text(
                  'PENYEWA ${(u.namaMobil ?? 'TERVERIFIKASI').toUpperCase()}',
                  style: txt(11, weight: .w800, color: kBlue, spacing: 0.4),
                ),
              ],
            ),
          ),
      ],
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
      'Jangan Lewatkan Promo!',
      subtitle:
          'Berlangganan untuk mendapatkan penawaran terbaru, produk baru, dan '
          'diskon eksklusif.',
    ),
    KontenTengah(
      maxWidth: 560,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          TextField(
            style: txt(14),
            decoration: InputDecoration(
              hintText: 'Masukkan email Anda',
              hintStyle: txt(14, color: kMuted),
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: border(kBorder),
              focusedBorder: border(kBlue),
            ),
          ),
          const SizedBox(height: 12),
          _button('Berlangganan'),
        ],
      ),
    ),
  ]);
}

// ===== Footer =====
Widget _footerSection() {
  final small = txt(12, color: kMuted);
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
    child: KontenTengah(
      maxWidth: 1080,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text('EMBIM', style: txt(24, weight: .w800)),
          const SizedBox(height: 12),
          Text(
            'EMBIM (Easy Mobility Booking In Minutes) adalah layanan sewa mobil '
            'premium dengan beragam pilihan kendaraan dan pemesanan yang mudah '
            'untuk semua kebutuhan berkendara Anda.',
            style: txt(14, color: kBody, height: 1.6),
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
          Text('© 2026 EMBIM. Hak cipta dilindungi.', style: small),
          const SizedBox(height: 10),
          Text('Privasi      Ketentuan      Cookie', style: small),
        ],
      ),
    ),
  );
}
