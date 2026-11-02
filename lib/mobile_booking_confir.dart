import 'package:flutter/material.dart';

void main() {
  runApp(const BookingApp());
}

class BookingApp extends StatelessWidget {
  const BookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),
        fontFamily: 'Roboto',
      ),
      home: const BookingConfirmationPage(),
    );
  }
}

class BookingConfirmationPage extends StatefulWidget {
  const BookingConfirmationPage({super.key});

  @override
  State<BookingConfirmationPage> createState() =>
      _BookingConfirmationPageState();
}

class _BookingConfirmationPageState
    extends State<BookingConfirmationPage> {
  static const blue = Color(0xFF2563EB);
  static const dark = Color(0xFF111827);
  static const muted = Color(0xFF9CA3AF);
  static const border = Color(0xFFE5E7EB);
  static const fieldBackground = Color(0xFFF8FAFC);

  String selectedPayment = 'DANA';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 48,
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 21,
            color: dark,
          ),
        ),
        titleSpacing: 0,
        title: const Text(
          'Booking Form',
          style: TextStyle(
            color: dark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile.jpg',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFE5E7EB),
                  child: Icon(
                    Icons.person,
                    color: Color(0xFF64748B),
                    size: 23,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking Confirmation',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: dark,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Complete the following data to finish '
                    'your vehicle reservation',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            _vehicleCard(),
            const SizedBox(height: 16),
            _rentalDateCard(),
            const SizedBox(height: 16),
            _notesCard(),
            const SizedBox(height: 16),
            _identityCard(),
            const SizedBox(height: 16),
            _paymentCard(),
            const SizedBox(height: 16),
            _summaryCard(),
            const SizedBox(height: 16),
            _paymentInfo(),
          ],
        ),
      ),
      bottomNavigationBar: _bottomActions(),
      floatingActionButton: SizedBox(
        width: 48,
        height: 48,
        child: FloatingActionButton(
          onPressed: () {},
          elevation: 3,
          backgroundColor: blue,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          child: const Icon(
            Icons.chat_bubble_outline_rounded,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _card({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _vehicleCard() {
    return _card(
      title: 'Selected Vehicle',
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/hyundai_ioniq5.jpg',
              width: 96,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 96,
                height: 72,
                color: const Color(0xFFF1F5F9),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 48,
                  color: Color(0xFF94A3B8),
                ),
              ),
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
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '2025 · Automatic · Electric',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Rp 950.000',
                        style: TextStyle(
                          color: blue,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' / day',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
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
    );
  }

  Widget _rentalDateCard() {
    return _card(
      title: 'Rental Date Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dateField(
            label: 'Pickup Date',
            value: '08 October 2026',
          ),
          const SizedBox(height: 16),
          _dateField(
            label: 'Return Date',
            value: '10 October 2026',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rental Duration',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF475569),
                  ),
                ),
                Text(
                  '2 days',
                  style: TextStyle(
                    fontSize: 14,
                    color: blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: fieldBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: dark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notesCard() {
    return _card(
      title: 'Additional Notes',
      child: TextFormField(
        initialValue: 'Mobilnya bersih',
        minLines: 3,
        maxLines: 3,
        style: const TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 14,
          height: 1.5,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: fieldBackground,
          contentPadding: const EdgeInsets.all(14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: blue),
          ),
        ),
      ),
    );
  }

  Widget _identityCard() {
    return _card(
      title: 'Identity Verification',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Upload a selfie photo holding your ID Card / "
            "Driver's License. Ensure your face and the text "
            "on the document are clearly visible.",
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/identity_verification.jpg',
              height: 166,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 166,
                decoration: BoxDecoration(
                  color: fieldBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: border),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      color: blue,
                      size: 30,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Click to upload photo',
                      style: TextStyle(
                        color: dark,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'JPG, PNG, WebP · Max 5 MB',
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: muted,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Your identity data is only used '
                  'for verification purposes.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    const wallets = [
      ('GoPay', Color(0xFF00AED6)),
      ('OVO', Color(0xFF6125DE)),
      ('DANA', Color(0xFF118EEA)),
      ('Shopeepay', Color(0xFFEE4D2D)),
    ];

    const banks = [
      ('BCA', Color(0xFF07549C)),
      ('Mandiri', Color(0xFF003D79)),
      ('BNI', Color(0xFFF15A24)),
      ('BRI', Color(0xFF00529C)),
      ('Seabank', Color(0xFFED6B24)),
    ];

    return _card(
      title: 'Payment Method',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fieldLabel('E-Wallet'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < wallets.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _paymentOption(
                    wallets[i].$1,
                    wallets[i].$2,
                    wallet: true,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          _fieldLabel('Bank Transfer'),
          const SizedBox(height: 10),
          for (int i = 0; i < banks.length; i += 2) ...[
            Row(
              children: [
                Expanded(
                  child: _paymentOption(
                    banks[i].$1,
                    banks[i].$2,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < banks.length
                      ? _paymentOption(
                          banks[i + 1].$1,
                          banks[i + 1].$2,
                        )
                      : const SizedBox(),
                ),
              ],
            ),
            if (i + 2 < banks.length)
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _paymentOption(
    String name,
    Color color, {
    bool wallet = false,
  }) {
    final selected = selectedPayment == name;

    return InkWell(
      onTap: () {
        setState(() => selectedPayment = name);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: wallet ? 80 : 64,
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFEFF6FF)
              : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? blue : border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (wallet)
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              )
            else
              Text(
                name == 'Mandiri' ? 'mandiri' : name,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontStyle: name == 'BCA'
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
              ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard() {
    return _card(
      title: 'Order Summary',
      child: Column(
        children: [
          _summaryRow('Price per day', 'Rp 950.000'),
          const SizedBox(height: 14),
          _summaryRow('Duration', '2 days'),
          const SizedBox(height: 14),
          _summaryRow(
            'Service fee',
            'Free',
            valueColor: const Color(0xFF16A34A),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(height: 1, color: border),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payment',
                style: TextStyle(
                  fontSize: 14,
                  color: dark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Rp 1.900.000',
                style: TextStyle(
                  fontSize: 20,
                  color: blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color valueColor = dark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _paymentInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: Color(0xFFD97706),
              ),
              SizedBox(width: 7),
              Text(
                'Payment Info',
                style: TextStyle(
                  color: Color(0xFFB45309),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '• Booking status becomes Confirmed after '
            'payment proof is uploaded',
            style: TextStyle(
              color: Color(0xFFD97706),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '• Payment instructions are sent to your email',
            style: TextStyle(
              color: Color(0xFFD97706),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Confirm Booking',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 46,
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF6B7280),
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
