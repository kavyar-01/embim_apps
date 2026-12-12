import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'atur_perjalanan.dart' show AturPerjalananPage;
import 'landing_page.dart' show EmbimBottomNavBar;
import 'models/models.dart';
import 'payment_proof.dart' show PaymentProofPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/draf_service.dart';
import 'services/pemesanan_service.dart';
import 'services/ulasan_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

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
    BookingStatus.confirmed => 'Dikonfirmasi',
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

  /// Data asli dari MySQL (tabel pemesanan + mobil + pembayaran + ulasan).
  final Pemesanan? sumber;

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
    this.sumber,
  });

  /// Mengubah objek Pemesanan (MySQL) menjadi data kartu My Bookings.
  factory RentalBooking.dariPemesanan(Pemesanan p) {
    return RentalBooking(
      id: p.idPemesanan.toString().padLeft(4, '0'),
      carName: p.mobil.nama,
      year: p.mobil.tahun,
      imagePath: p.mobil.gambar,
      status: switch (p.status) {
        StatusPemesanan.terkonfirmasi => BookingStatus.confirmed,
        StatusPemesanan.berlangsung => BookingStatus.ongoing,
        StatusPemesanan.selesai => BookingStatus.completed,
        StatusPemesanan.dibatalkan => BookingStatus.cancelled,
      },
      startDate: formatTanggal(p.tanggalAmbil),
      endDate: formatTanggal(p.tanggalKembali),
      durationDays: p.hitungDurasi(),
      isPaid: p.isLunas,
      totalPayment: p.totalBayar,
      fine: p.denda,
      note: (p.catatan == null || p.catatan!.isEmpty) ? null : p.catatan,
      plateLastDigit: p.mobil.digitAkhirPelat(),
      sumber: p,
    );
  }

  bool get punyaUlasan => sumber?.dataUlasan != null;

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
      sumber: sumber,
    );
  }
}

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
            booking.punyaUlasan ? 'Ubah Ulasan' : 'Beri Ulasan',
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
        if (status == BookingStatus.cancelled) ...[
          _pillButton(
            'Sewa Lagi',
            color: primaryBlue,
            border: chipBorderBlue,
            onTap: () => onAction('rentAgain'),
          ),
          _pillButton(
            'Hapus',
            color: dangerColor,
            border: dangerBorder,
            icon: Icons.delete_outline,
            onTap: () => onAction('delete'),
          ),
        ],
        if (status != BookingStatus.confirmed)
          _pillButton(
            'Lihat Detail',
            color: primaryBlue,
            border: chipBorderBlue,
            onTap: () => onAction('details'),
          ),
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
  static const _filterLabelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: textMuted,
  );

  final _scroll = ScrollController();
  final _search = TextEditingController();

  final _service = const PemesananService();

  List<RentalBooking> _bookings = [];
  bool _memuat = true;
  String? _error;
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

  List<RentalBooking> _searchBookings(List<RentalBooking> bookings) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return bookings;

    return bookings.where((booking) {
      final orderCode = booking.id.toLowerCase();
      final sourceOrderCode = booking.sumber?.nomor.toLowerCase() ?? '';
      return orderCode.contains(query) ||
          sourceOrderCode.contains(query) ||
          booking.carName.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool gagal = false}) {
    tampilkanPesan(context, message, gagal: gagal);
  }

  // READ (external): pesanan milik pengguna yang sedang login saja.
  Future<void> _muat() async {
    final akun = AuthService.instance.pengguna;
    if (akun == null) {
      setState(() {
        _memuat = false;
        _bookings = [];
      });
      return;
    }
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final daftar = await _service.daftar(akun.idPengguna);
      if (!mounted) return;
      setState(() {
        _bookings = daftar.map(RentalBooking.dariPemesanan).toList();
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _masuk() async {
    await Navigator.of(context).pushNamed('/login');
    if (mounted) _muat();
  }

  void _onAction(String action, RentalBooking booking) {
    final callback = widget.onBookingAction;
    if (callback != null) {
      callback(action, booking);
      return;
    }
    final p = booking.sumber;
    if (p == null) return;
    switch (action) {
      case 'receipt':
        _tampilkanStruk(p);
      case 'details':
        _tampilkanDetail(p);
      case 'review':
        _formUlasan(p);
      case 'rentAgain':
        _sewaLagi(p);
      case 'delete':
        _hapus(p);
    }
  }

  // UPDATE (external): status pesanan menjadi "dibatalkan".
  Future<void> _cancelBooking(RentalBooking booking) async {
    final p = booking.sumber;
    if (booking.status != BookingStatus.confirmed || p == null) return;

    final confirmed = await tanyaKonfirmasi(
      context,
      judul: 'Batalkan Pesanan?',
      isi: 'Batalkan pemesanan ${booking.carName} #${booking.id}?\n\n'
          'Sesuai kebijakan, 80% dari total harga dikembalikan dan 20% '
          'dipotong untuk biaya administrasi.',
      labelYa: 'Ya, Batalkan',
      labelTidak: 'Tidak, Simpan',
    );
    if (!mounted || !confirmed) return;

    try {
      await denganLoading(context, () => _service.batalkan(p.idPemesanan));
      if (!mounted) return;
      _showMessage('Pemesanan #${booking.id} dibatalkan.');
      await _muat();
    } catch (e) {
      if (mounted) _showMessage(e.toString(), gagal: true);
    }
  }

  // DELETE (external): menghapus riwayat pesanan yang sudah dibatalkan.
  Future<void> _hapus(Pemesanan p) async {
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Hapus riwayat pesanan?',
      isi: 'Pemesanan ${p.nomor} beserta pembayaran, hasil cek kecocokan, '
          'dan ulasannya akan dihapus permanen dari database.',
      labelYa: 'Hapus',
      labelTidak: 'Batal',
    );
    if (!yakin || !mounted) return;
    try {
      await denganLoading(context, () => _service.hapus(p.idPemesanan));
      if (!mounted) return;
      _showMessage('Pemesanan ${p.nomor} dihapus.');
      await _muat();
    } catch (e) {
      if (mounted) _showMessage(e.toString(), gagal: true);
    }
  }

  // CREATE (internal): membuat draf baru dari mobil pesanan lama.
  Future<void> _sewaLagi(Pemesanan p) async {
    await const DrafService().buatDari(p.mobil);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AturPerjalananPage.routeName),
        builder: (context) => const AturPerjalananPage(),
      ),
    );
  }

  Future<void> _tampilkanStruk(Pemesanan p) async {
    final teks = [
      'STRUK PEMESANAN EMBIM',
      'No. Pemesanan : ${p.nomor}',
      'Kendaraan     : ${p.mobil.nama} (${p.mobil.noPelat})',
      'Rute          : ${p.kotaAsal} → ${p.tujuan}',
      'Periode       : ${formatTanggal(p.tanggalAmbil)} – ${formatTanggal(p.tanggalKembali)}',
      'Metode        : ${p.dataPembayaran?.metode.namaMetode ?? '-'}',
      'Status bayar  : ${p.isLunas ? 'LUNAS' : 'BELUM LUNAS'}',
      'Total         : ${formatRupiah(p.totalBayar)}',
    ].join('\n');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Struk Pemesanan'),
        content: Text(
          teks,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: teks));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (mounted) _showMessage('Struk disalin ke clipboard.');
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Salin'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // READ detail + UPDATE catatan (external).
  Future<void> _tampilkanDetail(Pemesanan ringkas) async {
    final catatan = TextEditingController(text: ringkas.catatan ?? '');
    var berubah = false;
    // Future dibuat sekali saja supaya data tidak dimuat ulang setiap kali
    // sheet digambar ulang (misalnya saat keyboard muncul).
    final dataDetail = _service.detail(ringkas.idPemesanan);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.85,
        child: FutureBuilder<Pemesanan>(
          future: dataDetail,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: LoadingView());
            }
            if (snapshot.hasError) {
              return Center(child: ErrorView(pesan: '${snapshot.error}'));
            }
            final p = snapshot.data!;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
              ),
              children: [
                Text(
                  'Pemesanan ${p.nomor}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${p.mobil.nama} • ${p.mobil.noPelat}\n'
                  '${p.kotaAsal} → ${p.tujuan} • '
                  '${jamPendek(p.jamMulai)}–${jamPendek(p.jamSelesai)}',
                  style: const TextStyle(color: textMuted, height: 1.5),
                ),
                const SizedBox(height: 16),
                const Text('Hasil cek ganjil–genap', style: _infoLabel),
                const SizedBox(height: 6),
                if (p.detailKecocokan.isEmpty)
                  const Text('Tidak ada area ganjil–genap.', style: _smallMuted)
                else
                  for (final d in p.detailKecocokan)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        d.isSesuai() ? Icons.check_circle : Icons.warning_amber_rounded,
                        color: d.isSesuai() ? successColor : dangerColor,
                      ),
                      title: Text('${formatHariTanggal(d.tanggal)} • ${d.namaArea}'),
                      trailing: Text(
                        d.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: d.isSesuai() ? successColor : dangerColor,
                        ),
                      ),
                    ),
                const SizedBox(height: 12),
                const Text('Catatan', style: _infoLabel),
                const SizedBox(height: 6),
                TextField(
                  controller: catatan,
                  maxLines: 3,
                  maxLength: 300,
                  enabled: p.status != StatusPemesanan.dibatalkan,
                  decoration: const InputDecoration(
                    hintText: 'contoh: Antar ke Stasiun Gambir',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (p.status != StatusPemesanan.dibatalkan)
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () async {
                        try {
                          await _service.ubahCatatan(p.idPemesanan, catatan.text);
                          berubah = true;
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                          if (mounted) _showMessage('Catatan pemesanan disimpan.');
                        } catch (e) {
                          if (mounted) _showMessage(e.toString(), gagal: true);
                        }
                      },
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Simpan Catatan'),
                    ),
                  ),
                const SizedBox(height: 12),
                const Text('Pembayaran', style: _infoLabel),
                const SizedBox(height: 6),
                Text(
                  '${p.dataPembayaran?.metode.namaMetode ?? '-'} • '
                  '${p.isLunas ? 'Lunas' : 'Belum lunas'} • '
                  '${formatRupiah(p.totalBayar)}',
                  style: const TextStyle(color: textDark),
                ),
                if (p.status == StatusPemesanan.terkonfirmasi) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      await Navigator.of(this.context).push(
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              PaymentProofPage(idPemesanan: p.idPemesanan),
                        ),
                      );
                      berubah = true;
                      if (mounted) _muat();
                    },
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text(
                      p.isLunas ? 'Kelola Bukti Pembayaran' : 'Unggah Bukti Pembayaran',
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
    // Controller tidak di-dispose langsung karena sheet masih beranimasi
    // saat ditutup; objeknya dibersihkan otomatis oleh garbage collector.
    if (berubah && mounted) _muat();
  }

  // CREATE / UPDATE / DELETE ulasan (external).
  Future<void> _formUlasan(Pemesanan p) async {
    final lama = p.dataUlasan;
    var rating = lama?.rating ?? 5;
    final komentar = TextEditingController(text: lama?.komentar ?? '');
    final formKey = GlobalKey<FormState>();

    final aksi = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialog) => AlertDialog(
          title: Text(lama == null ? 'Beri Ulasan' : 'Ubah Ulasan'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${p.mobil.nama} • ${p.nomor}', style: _smallMuted),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '$i bintang',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setDialog(() => rating = i),
                        icon: Icon(
                          i <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                          color: const Color(0xFFFDC700),
                          size: 30,
                        ),
                      ),
                  ],
                ),
                TextFormField(
                  controller: komentar,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'Ceritakan pengalaman Anda',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Komentar minimal 5 karakter.'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            if (lama != null)
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'hapus'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Hapus'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, 'simpan');
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    final teks = komentar.text;
    if (aksi == null || !mounted) return;

    try {
      if (aksi == 'hapus' && lama?.idUlasan != null) {
        final yakin = await tanyaKonfirmasi(
          context,
          judul: 'Hapus ulasan?',
          isi: 'Ulasan untuk ${p.mobil.nama} akan dihapus.',
          labelYa: 'Hapus',
          labelTidak: 'Batal',
        );
        if (!yakin || !mounted) return;
        await denganLoading(context, () => const UlasanService().hapus(lama!.idUlasan!));
        if (mounted) _showMessage('Ulasan dihapus.');
      } else if (aksi == 'simpan') {
        // Method ulasan() milik kelas Pemesanan (revisi class diagram).
        final ulasan = p.ulasan(rating: rating, komentar: teks);
        await denganLoading(context, () => const UlasanService().simpan(ulasan));
        if (mounted) {
          _showMessage(lama == null ? 'Terima kasih atas ulasannya!' : 'Ulasan diperbarui.');
        }
      }
      if (mounted) await _muat();
    } catch (e) {
      if (mounted) _showMessage(e.toString(), gagal: true);
    }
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
    final bookings = _searchBookings(_byStatus(_selectedStatus));
    final sudahLogin = AuthService.instance.sudahLogin;

    return Scaffold(
      backgroundColor: pageBackground,
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: 1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _muat,
          child: SingleChildScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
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
                  if (!sudahLogin)
                    EmptyView(
                      pesan: 'Masuk untuk melihat pesanan Anda.',
                      icon: Icons.lock_outline,
                      labelAksi: 'Masuk',
                      aksi: _masuk,
                    )
                  else if (_memuat)
                    const LoadingView(pesan: 'Memuat pesanan dari database...')
                  else if (_error != null)
                    ErrorView(pesan: _error!, onCobaLagi: _muat)
                  else ...[
                  _filterPanel(),
                  const SizedBox(height: 16),
                  if (bookings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'Tidak ada pemesanan yang sesuai dengan filter atau pencarian.',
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
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _filterPanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari kode pesanan atau nama mobil...',
              hintStyle: const TextStyle(fontSize: 13, color: textHint),
              prefixIcon: const Icon(Icons.search, size: 20, color: textHint),
              fillColor: pageBackground,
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
                      _quickBookingFilter(
                        'Semua',
                        _selectedStatus == null,
                        () => setState(() => _selectedStatus = null),
                      ),
                      for (final status in BookingStatus.values)
                        _quickBookingFilter(
                          status.label,
                          _selectedStatus == status,
                          () => setState(
                            () => _selectedStatus =
                                _selectedStatus == status ? null : status,
                          ),
                        ),
                      for (final plate in _plateOptions)
                        _quickBookingFilter(
                          plate,
                          _plateFilter == plate,
                          () => setState(
                            () => _plateFilter =
                                _plateFilter == plate ? null : plate,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _showBookingFilters,
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Filter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryBlue,
                  side: const BorderSide(color: borderColor),
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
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
              onPressed: _resetFilters,
              style: TextButton.styleFrom(
                foregroundColor: dangerColor,
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Atur Ulang Filter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickBookingFilter(
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PillChip(
        label: label,
        active: active,
        onTap: onTap,
        fontSize: 12,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        activeBorderColor: chipBorderBlue,
      ),
    );
  }

  void _resetFilters() {
    _search.clear();
    setState(() {
      _selectedStatus = null;
      _plateFilter = null;
    });
  }

  Future<void> _showBookingFilters() async {
    var status = _selectedStatus;
    var plate = _plateFilter;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Filter Pesanan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('STATUS PEMESANAN', style: _filterLabelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final option in <BookingStatus?>[
                              null,
                              ...BookingStatus.values,
                            ])
                              _quickBookingFilter(
                                option?.label ?? 'Semua',
                                status == option,
                                () => setSheetState(
                                  () => status = status == option ? null : option,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('FILTER PELAT', style: _filterLabelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final option in _plateOptions)
                              _quickBookingFilter(
                                option,
                                plate == option,
                                () => setSheetState(
                                  () => plate = plate == option ? null : option,
                                ),
                              ),
                          ],
                        ),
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
                          _resetFilters();
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('Atur Ulang'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(true),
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

    if (applied == true && mounted) {
      setState(() {
        _selectedStatus = status;
        _plateFilter = plate;
      });
    }
  }
}
