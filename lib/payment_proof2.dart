import 'package:flutter/material.dart';

import 'landing_page.dart' show EmbimBottomNavBar;
import 'my_bookings_page.dart';

// WARNA DAN GAYA

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);
const greenSuccess = Color(0xFF22C55E);

// FORMAT RUPIAH

String rupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'Rp $formatted';
}

// HALAMAN PEMBAYARAN BERHASIL

class PaymentProofPage2 extends StatelessWidget {
  const PaymentProofPage2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _breadcrumb(),
                        const SizedBox(height: 20),
                        _stepper(),
                        const SizedBox(height: 20),
                        _successCard(),
                        const SizedBox(height: 24),
                        _downloadReceiptButton(context),
                        const SizedBox(height: 12),
                        _viewMyBookingsButton(context),
                        const SizedBox(height: 12),
                        _backToHomeButton(context),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      // Tombol chat floating
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: primaryBlue,
        child: const Icon(
          Icons.chat_bubble_outline,
          color: Colors.white,
        ),
      ),
    );
  }

  // HEADER

  Widget _header(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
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
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF1F2937),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Algifari',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 20,
                color: muted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BREADCRUMB

  Widget _breadcrumb() {
    return Row(
      children: [
        Text(
          'Booking Confirmation',
          style: TextStyle(
            fontSize: 13,
            color: muted,
          ),
        ),
        const SizedBox(width: 6),
        const Icon(
          Icons.chevron_right,
          size: 16,
          color: muted,
        ),
        const SizedBox(width: 6),
        const Text(
          'Upload Payment Proof',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ],
    );
  }

  // STEPPER — SEMUA SELESAI

  Widget _stepper() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          // Step 1 - Booking Created (selesai)
          const Icon(
            Icons.check_circle,
            color: greenSuccess,
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            'Booking Created',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
          const SizedBox(width: 12),

          // Step 2 - Upload Proof (selesai)
          const Icon(
            Icons.check_circle,
            color: greenSuccess,
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            'Upload Proof',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
          const SizedBox(width: 12),

          // Step 3 - Completed (selesai)
          const Icon(
            Icons.check_circle,
            color: greenSuccess,
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            'Completed',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU SUKSES

  Widget _successCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon sukses
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFD0FAE5),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check,
              color: greenSuccess,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Payment successful!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vehicle is ready to be picked up!',
            style: TextStyle(
              fontSize: 14,
              color: ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Booking Number: ',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                  ),
                ),
                TextSpan(
                  text: '#0026',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Info mobil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                // Detail mobil
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: const Color(0xFFF3F4F6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/cars/ioniq5.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.directions_car, size: 24),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hyundai Ioniq 5',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '2025',
                            style: TextStyle(
                              fontSize: 13,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Detail booking
                _detailRow('Pickup Date', '08 October 2026'),
                const SizedBox(height: 10),
                _detailRow('Return Date', '10 October 2026'),
                const SizedBox(height: 10),
                _detailRow('Duration', '2 days'),
                const SizedBox(height: 10),
                _detailRow('Payment Method', 'DANA'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Total pembayaran
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Payment',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(
                rupiah(1900000),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: muted,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ],
    );
  }

  // TOMBOL DOWNLOAD RECEIPT

  Widget _downloadReceiptButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () {},
        style: FilledButton.styleFrom(
          backgroundColor: greenSuccess,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: const Text('Download Receipt'),
      ),
    );
  }

  // TOMBOL VIEW MY BOOKINGS

  Widget _viewMyBookingsButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => const MyBookingsPage(),
            ),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: const Text('View My Bookings'),
      ),
    );
  }

  // TOMBOL BACK TO HOME

  Widget _backToHomeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: const Text('Back to Home'),
      ),
    );
  }
}
