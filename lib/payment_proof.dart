import 'package:flutter/material.dart';

import 'landing_page.dart' show EmbimBottomNavBar;

// WARNA DAN GAYA

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);

// FORMAT RUPIAH

String rupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'Rp $formatted';
}

// HALAMAN UPLOAD BUKTI PEMBAYARAN

class PaymentProofPage extends StatelessWidget {
  const PaymentProofPage({super.key});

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
                        _breadcrumb(context),
                        const SizedBox(height: 20),
                        _stepper(),
                        const SizedBox(height: 20),
                        _orderSummary(),
                        const SizedBox(height: 16),
                        _paymentInstructions(),
                        const SizedBox(height: 16),
                        _uploadSection(),
                        const SizedBox(height: 24),
                        _confirmButton(context),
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

  Widget _breadcrumb(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.of(context).maybePop(),
          child: const Text(
            'Booking Confirmation',
            style: TextStyle(fontSize: 13, color: muted),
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

  // STEPPER

  Widget _stepper() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          // Step 1 - Booking Created (selesai)
          const Icon(
            Icons.check_circle,
            color: Color(0xFF22C55E),
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            'Booking Created',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF22C55E),
            ),
          ),
          const SizedBox(width: 12),

          // Step 2 - Upload Proof (aktif)
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: primaryBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '2',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Upload Proof',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: primaryBlue,
            ),
          ),
          const SizedBox(width: 12),

          // Step 3 - Completed (belum selesai)
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '3',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Completed',
            style: TextStyle(
              fontSize: 13,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }

  // ORDER SUMMARY

  Widget _orderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER SUMMARY',
            style: TextStyle(
              color: muted,
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Info mobil
          Row(
            children: [
              Container(
                width: 64,
                height: 48,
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
                      child: Icon(Icons.directions_car, size: 28),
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
                        fontSize: 16,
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
          const SizedBox(height: 20),

          // Detail booking
          _orderDetailRow(
            'Booking No.',
            'Created after payment',
            valueItalic: true,
          ),
          const SizedBox(height: 10),
          _orderDetailRow(
            'Rental Period',
            '08 Oct 2026 – 10 Oct 2026',
          ),
          const SizedBox(height: 10),
          _orderDetailRow(
            'Payment Method',
            'DANA',
          ),
          const SizedBox(height: 16),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 16),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(
                rupiah(1900000),
                style: const TextStyle(
                  fontSize: 18,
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

  Widget _orderDetailRow(
    String label,
    String value, {
    bool valueItalic = false,
  }) {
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
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontStyle: valueItalic ? FontStyle.italic : FontStyle.normal,
            color: ink,
          ),
        ),
      ],
    );
  }

  // PAYMENT INSTRUCTIONS

  Widget _paymentInstructions() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 18,
                color: primaryBlue,
              ),
              const SizedBox(width: 8),
              const Text(
                'Payment Instructions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Make payment via DANA to:',
            style: TextStyle(
              fontSize: 13,
              color: ink,
            ),
          ),
          const SizedBox(height: 12),

          // Detail pembayaran
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _paymentDetailRow('Phone Number', '0812-2144-7689'),
                const SizedBox(height: 10),
                _paymentDetailRow('Account Name', 'PT EMBIM Indonesia'),
                const SizedBox(height: 10),
                _paymentDetailRow('Amount', rupiah(1900000)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentDetailRow(String label, String value) {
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
            fontWeight: FontWeight.w700,
            color: primaryBlue,
          ),
        ),
      ],
    );
  }

  // UPLOAD PAYMENT PROOF

  Widget _uploadSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UPLOAD PAYMENT PROOF',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: ink,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Screenshot or photo of your transfer / payment receipt.',
            style: TextStyle(
              fontSize: 13,
              color: muted,
            ),
          ),
          const SizedBox(height: 16),

          // Area upload
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFD1D5DB),
                style: BorderStyle.solid,
              ),
              color: const Color(0xFFFAFAFA),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 40,
                  color: const Color(0xFFD1D5DB),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Click to upload proof',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'JPG, PNG, WebP • Max 5 MB',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Catatan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFFFBBF24),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ensure the amount and recipient name on the proof are clearly visible.',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TOMBOL KONFIRMASI

  Widget _confirmButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/payment_proof2');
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
        child: const Text('Confirm Payment'),
      ),
    );
  }
}
