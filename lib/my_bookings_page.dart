import 'package:flutter/material.dart';

import 'landing_page.dart' show EmbimBottomNavBar;
import 'responsive.dart';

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
const textHint = Color(0xFF64748B);
const textDisabled = Color(0xFFCBD5E1);

// Dekorasi kartu yang dipakai di panel filter dan kartu mobil
const cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(14)),
  border: Border.fromBorderSide(BorderSide(color: borderColor)),
);

// Warna status (My Bookings)
const successColor = Color(0xFF047857);
const successBackground = Color(0xFFECFDF5);
const successBorder = Color(0xFFA7F3D0);

const dangerColor = Color(0xFFB91C1C);
const dangerBackground = Color(0xFFFEF2F2);
const dangerBorder = Color(0xFFFECACA);

const purpleColor = Color(0xFF9333EA);
const purpleBackground = Color(0xFFFAF5FF);
const purpleBorder = Color(0xFFE9D5FF);

const warningColor = Color(0xFFB45309);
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

enum BookingStatus { confirmed, ongoing, completed, cancelled }

extension BookingStatusStyle on BookingStatus {
  String get label => switch (this) {
    BookingStatus.confirmed => 'Terkonfirmasi',
    BookingStatus.ongoing => 'Berlangsung',
    BookingStatus.completed => 'Selesai',
    BookingStatus.cancelled => 'Dibatalkan',
  };

  Color get color => switch (this) {
    BookingStatus.confirmed => primaryBlue,
    BookingStatus.ongoing => purpleColor,
    BookingStatus.completed => successColor,
    BookingStatus.cancelled => dangerColor,
  };

  Color get background => switch (this) {
    BookingStatus.confirmed => lightBlue,
    BookingStatus.ongoing => purpleBackground,
    BookingStatus.completed => successBackground,
    BookingStatus.cancelled => dangerBackground,
  };

  Color get border => switch (this) {
    BookingStatus.confirmed => chipBorderBlue,
    BookingStatus.ongoing => purpleBorder,
    BookingStatus.completed => successBorder,
    BookingStatus.cancelled => dangerBorder,
  };
}

class RentalBooking {
  final String id;
  final String carName;
  final int year;
  final String imagePath;
  final BookingStatus status;
  final String startDate;
  final String endDate;
  final int durationDays;
  final bool isPaid;
  final int totalPayment;
  final int fine;
  final String? note;
  final int? plateLastDigit;

  const RentalBooking({
    required this.id,
    required this.carName,
    required this.year,
    required this.imagePath,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.isPaid,
    required this.totalPayment,
    this.fine = 0,
    this.note,
    this.plateLastDigit,
  });

  RentalBooking withStatus(BookingStatus newStatus) {
    return RentalBooking(
      id: id,
      carName: carName,
      year: year,
      imagePath: imagePath,
      status: newStatus,
      startDate: startDate,
      endDate: endDate,
      durationDays: durationDays,
      isPaid: isPaid,
      totalPayment: totalPayment,
      fine: fine,
      note: note,
      plateLastDigit: plateLastDigit,
    );
  }
}

const sampleBookings = <RentalBooking>[
  RentalBooking(
    id: '0001',
    carName: 'Toyota Fortuner',
    year: 2023,
    imagePath: 'assets/images/cars/fortuner.jpg',
    status: BookingStatus.confirmed,
    startDate: '15 Jun 2026',
    endDate: '18 Jun 2026',
    durationDays: 3,
    isPaid: true,
    totalPayment: 2250000,
    note: 'Mohon siapkan kendaraan di pusat kota Bandung.',
    plateLastDigit: 9,
  ),
  RentalBooking(
    id: '0002',
    carName: 'Mitsubishi Xpander',
    year: 2023,
    imagePath: 'assets/images/cars/xpander.jpg',
    status: BookingStatus.ongoing,
    startDate: '10 Jun 2026',
    endDate: '13 Jun 2026',
    durationDays: 3,
    isPaid: true,
    totalPayment: 1350000,
    plateLastDigit: 8,
  ),
  RentalBooking(
    id: '0003',
    carName: 'Honda HR-V',
    year: 2023,
    imagePath: 'assets/images/cars/hrv.jpg',
    status: BookingStatus.completed,
    startDate: '20 Mei 2026',
    endDate: '23 Mei 2026',
    durationDays: 3,
    isPaid: true,
    totalPayment: 1650000,
    plateLastDigit: 3,
  ),
  // #0004 dan #0005 contoh data supaya jumlahnya 6 seperti desain Figma
  RentalBooking(
    id: '0004',
    carName: 'Toyota Avanza',
    year: 2023,
    imagePath: 'assets/images/cars/avanza.jpg',
    status: BookingStatus.completed,
    startDate: '05 Mei 2026',
    endDate: '08 Mei 2026',
    durationDays: 3,
    isPaid: true,
    totalPayment: 1050000,
    plateLastDigit: 4,
  ),
  RentalBooking(
    id: '0005',
    carName: 'Honda Brio',
    year: 2023,
    imagePath: 'assets/images/cars/brio.jpg',
    status: BookingStatus.cancelled,
    startDate: '01 Jun 2026',
    endDate: '03 Jun 2026',
    durationDays: 2,
    isPaid: false,
    totalPayment: 600000,
    plateLastDigit: 7,
  ),
  RentalBooking(
    id: '0006',
    carName: 'Toyota Innova',
    year: 2022,
    imagePath: 'assets/images/cars/innova.jpg',
    status: BookingStatus.confirmed,
    startDate: '20 Jun 2026',
    endDate: '23 Jun 2026',
    durationDays: 3,
    isPaid: false,
    totalPayment: 1500000,
    fine: 700000,
    plateLastDigit: 1,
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

const _smallMuted = TextStyle(fontSize: 12, color: textMuted);
const _infoLabel = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.3,
  color: textMuted,
);

// Kartu satu pemesanan
class BookingCard extends StatelessWidget {
  final RentalBooking booking;
  final ValueChanged<String> onAction;
  final VoidCallback onCancel;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onAction,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final note = booking.note;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: Image.asset(
              booking.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: borderColor,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.directions_car_outlined,
                  size: 64,
                  color: textHint,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _titleRow(),
                const SizedBox(height: 14),
                _information(),
                const SizedBox(height: 14),
                const Divider(color: borderColor, height: 1),
                const SizedBox(height: 12),
                const Text('Total Pembayaran', style: _smallMuted),
                const SizedBox(height: 2),
                Text(
                  rupiah(booking.totalPayment),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(height: 12),
                _actions(),
              ],
            ),
          ),
          if (note != null) _noteBar(note),
        ],
      ),
    );
  }

  // Nama mobil di kiri, badge status (dan denda) di kanan
  Widget _titleRow() {
    final status = booking.status;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pemesanan #${booking.id}', style: _smallMuted),
              const SizedBox(height: 4),
              Text(
                booking.carName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text('${booking.year}', style: _smallMuted),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _badge(
              status.label,
              status.color,
              status.background,
              status.border,
              large: true,
              dot: true,
            ),
            if (booking.fine > 0) ...[
              const SizedBox(height: 8),
              _badge(
                'Denda: ${rupiah(booking.fine)}',
                dangerColor,
                dangerBackground,
                dangerBorder,
                large: true,
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Tanggal mulai, selesai, durasi, dan status pembayaran dalam satu baris
  Widget _information() {
    final payment = booking.isPaid
        ? _badge('Lunas', successColor, successBackground, successBackground)
        : _badge(
            'Belum Lunas',
            warningColor,
            warningBackground,
            warningBackground,
          );

    final items = [
      _info('TGL. MULAI', _infoValue(booking.startDate)),
      _info('TGL. SELESAI', _infoValue(booking.endDate)),
      _info('DURASI', _infoValue('${booking.durationDays} hari')),
      _info('PEMBAYARAN', payment),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final kolom = constraints.maxWidth >= 420 ? 4 : 2;
        final lebar = ((constraints.maxWidth - 12 * (kolom - 1)) / kolom)
            .floorToDouble();

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items) SizedBox(width: lebar, child: item),
          ],
        );
      },
    );
  }

  // Tombol berbeda tergantung status pemesanan
  Widget _actions() {
    final status = booking.status;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _pillButton(
          'Unduh Struk',
          color: successColor,
          border: successBorder,
          onTap: () => onAction('receipt'),
        ),
        if (status == BookingStatus.confirmed) ...[
          _pillButton(
            'Batalkan',
            color: dangerColor,
            border: dangerBorder,
            onTap: onCancel,
          ),
          _pillButton(
            'Lihat Detail',
            color: Colors.white,
            border: primaryBlue,
            fill: primaryBlue,
            onTap: () => onAction('details'),
          ),
        ],
        if (status == BookingStatus.ongoing)
          _badge(
            'Berlangsung',
            status.color,
            status.background,
            status.border,
            large: true,
          ),
        if (status == BookingStatus.completed) ...[
          _pillButton(
            'Beri Ulasan',
            color: warningColor,
            border: warningBorder,
            icon: Icons.star_border,
            onTap: () => onAction('review'),
          ),
          _pillButton(
            'Sewa Lagi',
            color: primaryBlue,
            border: chipBorderBlue,
            onTap: () => onAction('rentAgain'),
          ),
        ],
      ],
    );
  }

  // Catatan kuning di bagian bawah kartu
  Widget _noteBar(String note) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: noteBackground,
        border: Border(top: BorderSide(color: warningBackground)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 14, color: warningColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note,
              style: const TextStyle(
                fontSize: 12,
                color: noteTextColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillButton(
    String label, {
    required Color color,
    required Color border,
    required VoidCallback onTap,
    Color? fill,
    IconData? icon,
  }) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor: fill,
        side: BorderSide(color: border),
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14), const SizedBox(width: 4)],
          Text(label),
        ],
      ),
    );
  }

  Widget _info(String label, Widget value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _infoLabel),
        const SizedBox(height: 4),
        value,
      ],
    );
  }

  Widget _infoValue(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textDark,
      ),
    );
  }

  // Badge berbentuk pil, large untuk status dan denda, dot untuk titik status
  Widget _badge(
    String label,
    Color color,
    Color background,
    Color border, {
    bool large = false,
    bool dot = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 8,
        vertical: large ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: large ? 12 : 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class MyBookingsPage extends StatefulWidget {
  final void Function(String action, RentalBooking booking)? onBookingAction;

  const MyBookingsPage({super.key, this.onBookingAction});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  static const _plateOptions = ['Ganjil', 'Genap'];
  static const _actionMessages = {
    'details': 'Halaman detail belum dihubungkan.',
    'receipt': 'Unduhan bukti pembayaran belum dihubungkan.',
    'review': 'Form ulasan belum dihubungkan.',
    'rentAgain': 'Halaman pemesanan ulang belum dihubungkan.',
  };
  static const _filterLabelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: textMuted,
  );

  final _scroll = ScrollController();

  List<RentalBooking> _bookings = List.of(sampleBookings);
  BookingStatus? _selectedStatus;
  String? _plateFilter;

  List<RentalBooking> get _plateFiltered {
    return _bookings.where((booking) {
      if (_plateFilter == null) return true;

      final digit = booking.plateLastDigit;
      if (digit == null) return false;

      return _plateFilter == 'Ganjil' ? digit.isOdd : digit.isEven;
    }).toList();
  }

  List<RentalBooking> _byStatus(BookingStatus? status) {
    return _plateFiltered
        .where((booking) => status == null || booking.status == status)
        .toList();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onAction(String action, RentalBooking booking) {
    final callback = widget.onBookingAction;
    if (callback != null) {
      callback(action, booking);
    } else {
      _showMessage(_actionMessages[action] ?? 'Fitur belum dihubungkan.');
    }
  }

  Future<void> _cancelBooking(RentalBooking booking) async {
    if (booking.status != BookingStatus.confirmed) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Pesanan?'),
        content: Text(
          'Batalkan pemesanan ${booking.carName} #${booking.id}?\n\n'
          'Ini simulasi lokal. Tidak ada transaksi atau '
          'pengembalian dana yang diproses.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak, Simpan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _bookings = [
        for (final item in _bookings)
          item.id == booking.id
              ? item.withStatus(BookingStatus.cancelled)
              : item,
      ];
    });
    _showMessage('Status pemesanan diubah secara lokal.');
  }

  Widget _mobileWidth(Widget child) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _byStatus(_selectedStatus);

    return Scaffold(
      backgroundColor: pageBackground,
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scroll,
          child: _mobileWidth(
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pesanan Saya',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Riwayat dan status penyewaan kendaraan Anda',
                    style: TextStyle(fontSize: 13, color: textHint),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _plateFilterCard(),
                  ),
                  const SizedBox(height: 16),
                  _statusFilterCard(),
                  const SizedBox(height: 16),
                  if (bookings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'Tidak ada pemesanan untuk filter ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textMuted),
                      ),
                    ),
                  GridResponsif(
                    lebarMinKartu: 340,
                    children: [
                      for (final booking in bookings)
                        BookingCard(
                          booking: booking,
                          onAction: (action) => _onAction(action, booking),
                          onCancel: () => _cancelBooking(booking),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _plateFilterCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: cardDecoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Filter Pelat', style: _filterLabelStyle),
          for (final option in _plateOptions) ...[
            const SizedBox(width: 8),
            PillChip(
              label: option,
              active: _plateFilter == option,
              onTap: () => setState(() {
                _plateFilter = _plateFilter == option ? null : option;
              }),
              fontSize: 12,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              activeBorderColor: chipBorderBlue,
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusFilterCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Filter Status', style: _filterLabelStyle),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final kolom = constraints.maxWidth >= 560 ? 5 : 2;
              final width = ((constraints.maxWidth - 8 * (kolom - 1)) / kolom)
                  .floorToDouble();

              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in <BookingStatus?>[
                    null,
                    ...BookingStatus.values,
                  ])
                    SizedBox(width: width, child: _statusButton(status)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statusButton(BookingStatus? status) {
    final active = _selectedStatus == status;

    return Material(
      color: active ? primaryBlue : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: active ? primaryBlue : borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = status),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  status?.label ?? 'Semua',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : textMuted,
                  ),
                ),
              ),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF447EFF)
                      : placeholderBackground,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${_byStatus(status).length}',
                  style: TextStyle(
                    fontSize: 11,
                    color: active ? Colors.white : textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
