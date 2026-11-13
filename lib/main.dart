
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'car_catalog_page.dart';
import 'my_bookings_page.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const EmbimApp(),
    ),
  );
}

class EmbimApp extends StatelessWidget {
  const EmbimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EMBIM',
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
      home: const MainShellPage(),
    );
  }
}

// ==========================================
// KONSTANTA WARNA
// ==========================================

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

// Dekorasi kartu
const cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(14)),
  border: Border.fromBorderSide(
    BorderSide(color: borderColor),
  ),
);

// Warna status My Bookings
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

// ==========================================
// WIDGET PILL CHIP
// ==========================================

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
          border: Border.all(
            color: active ? activeBorderColor : borderColor,
          ),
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

// ==========================================
// HEADER NAVIGATION
// ==========================================

class AppHeaderNav extends StatelessWidget {
  final String activeMenu;
  final ValueChanged<String> onTap;

  const AppHeaderNav({
    super.key,
    required this.activeMenu,
    required this.onTap,
  });

  static const menus = [
    'Home',
    'Browse Cars',
    'My Bookings',
    'Contact Us',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris pertama: Logo dan tombol autentikasi
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'EMBIM',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                  _authButton('Login', filled: false),
                  const SizedBox(width: 8),
                  _authButton('Sign Up', filled: true),
                ],
              ),

              const SizedBox(height: 12),

              // Baris kedua: Menu navigasi responsif
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final menu in menus)
                    PillChip(
                      label: menu,
                      active: activeMenu == menu,
                      onTap: () => onTap(menu),
                      fontSize: 13,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      activeBorderColor: navBorderBlue,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tombol Login dan Sign Up
  Widget _authButton(
    String label, {
    required bool filled,
  }) {
    return InkWell(
      onTap: () => onTap(label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: filled ? 18 : 16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: filled ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: filled
              ? null
              : Border.all(color: borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: filled ? Colors.white : textMedium,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// BOTTOM NAVIGATION
// ==========================================

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    ('Home', Icons.home_outlined),
    ('My Booking', Icons.event_available_outlined),
    ('Maintenance', Icons.build_outlined),
    ('Account', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _item(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index) {
    final (label, icon) = _items[index];
    final active = index == currentIndex;

    return InkWell(
      onTap: () => onTap(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: active
                    ? lightBlue
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                icon,
                size: 24,
                color: active ? primaryBlue : textHint,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: active ? primaryBlue : textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// MAIN SHELL PAGE
// ==========================================

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;
  String _activeMenu = 'Browse Cars';

  // Navigasi melalui header
  void _onHeaderTap(String menu) {
    setState(() {
      _activeMenu = menu;

      if (menu == 'Browse Cars' || menu == 'Home') {
        _currentIndex = 0;
      } else if (menu == 'My Bookings') {
        _currentIndex = 1;
      }
    });
  }

  // Navigasi melalui bottom navigation
  void _onBottomTap(int index) {
    setState(() {
      _currentIndex = index;

      if (index == 0) {
        _activeMenu = 'Browse Cars';
      } else if (index == 1) {
        _activeMenu = 'My Bookings';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,

      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onBottomTap,
      ),

      body: Column(
        children: [
          AppHeaderNav(
            activeMenu: _activeMenu,
            onTap: _onHeaderTap,
          ),

          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: const [
                CarCatalogPage(),
                MyBookingsPage(),
                Center(
                  child: Text('Maintenance Page'),
                ),
                Center(
                  child: Text('Account Page'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
