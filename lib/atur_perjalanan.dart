import 'package:flutter/material.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF195CFF),
        ),
        fontFamily: 'Roboto',
      ),
      home: const AturPerjalananPage(),
    );
  }
}

class AturPerjalananPage extends StatefulWidget {
  const AturPerjalananPage({super.key});

  @override
  State<AturPerjalananPage> createState() =>
      _AturPerjalananPageState();
}

class _AturPerjalananPageState extends State<AturPerjalananPage> {
  static const primary = Color(0xFF195CFF);
  static const dark = Color(0xFF172033);
  static const muted = Color(0xFF7B8495);

  bool sesuaiGanjilGenap = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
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
                        onPressed: () {},
                        icon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                        ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EDF2)),
        ),
      ),
      child: Row(
        children: [
          _headerButton(Icons.arrow_back_rounded),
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
                  'EMBIM • Rental antarkota',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          _headerButton(Icons.notifications_none_rounded),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E9EF)),
      ),
      child: IconButton(
        onPressed: () {},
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
          colors: [
            Color(0xFFEDF5FF),
            Color(0xFFDDEBFF),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.near_me_outlined,
                  size: 12,
                  color: primary,
                ),
                SizedBox(width: 5),
                Text(
                  'PERJALANAN LUAR KOTA',
                  style: TextStyle(
                    color: primary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Ke Jakarta tanpa tebak aturan jalan',
            style: TextStyle(
              color: dark,
              fontSize: 21,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cocokkan pelat kendaraan dengan area, tanggal, '
            'dan jam perjalananmu.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripDetails() {
    return _whiteCard(
      child: Column(
        children: [
          _detailRow(
            icon: Icons.location_on_outlined,
            label: 'Tujuan / area berkendara',
            value: 'Jakarta Pusat',
            subtitle: 'Sudirman • Thamrin • Gatot Subroto',
          ),
          _divider(),
          _detailRow(
            icon: Icons.calendar_month_outlined,
            label: 'Tanggal sewa',
            value: '12 Mei — 15 Mei 2026',
          ),
          _divider(),
          _detailRow(
            icon: Icons.access_time_rounded,
            label: 'Perkiraan jam berkendara',
            value: '07.00 — 10.00 WIB',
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
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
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
                    fontSize: 10,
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
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right_rounded,
            color: muted,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F2F5),
      ),
    );
  }

  Widget _buildGanjilGenap() {
    return _whiteCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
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
                  Text(
                    'Tampilkan mobil yang paling cocok '
                    'untuk jadwal ini.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: sesuaiGanjilGenap,
              onChanged: (value) {
                setState(() => sesuaiGanjilGenap = value);
              },
              activeTrackColor: primary,
              activeThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE2E7EF),
              inactiveThumbColor: Colors.white,
              trackOutlineColor:
                  const WidgetStatePropertyAll(Colors.transparent),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE7BA)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: Color(0xFFDC751B),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aturan dapat berubah sesuai area aktif, '
              'tanggal, dan waktu.',
              style: TextStyle(
                color: Color(0xFFCF701E),
                fontSize: 10,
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
