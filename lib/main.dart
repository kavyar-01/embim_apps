import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';

import 'register_page.dart' show RegisterPage;
import 'landing_page.dart' show EmbimBottomNavBar, LandingPage;
import 'car_catalog.dart' show CarCatalogPage;
import 'detail_car.dart' show CarDetailPage;
import 'payment_proof.dart' show PaymentProofPage;
import 'payment_proof2.dart' show PaymentProofPage2;
import 'responsive.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const EmbimApp(),
    ),
  );
}

const primaryColor = Color(0xFF155DFC);
const backgroundColor = Color(0xFFF7F9FB);
const borderColor = Color(0xFFE5E7EB);
const mutedColor = Color(0xFF6A7282);

class EmbimApp extends StatelessWidget {
  const EmbimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMBIM',
      debugShowCheckedModeBanner: false,
      // Wajib agar ukuran layar, orientasi, dan skala teks dari
      // Device Preview benar-benar diterapkan ke aplikasi.
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        scaffoldBackgroundColor: backgroundColor,
        fontFamily: 'Inter',
      ),
      routes: {
        '/': (context) => const LandingPage(),
        '/login': (context) => const Scaffold(
          body: SafeArea(child: LoginPage()),
          bottomNavigationBar: EmbimBottomNavBar(activeIndex: 3),
        ),
        '/register': (context) =>
            RegisterPage(onLogin: () => Navigator.of(context).pop()),
        '/car_catalog': (context) => const CarCatalogPage(),
        '/detail_car': (context) => const CarDetailPage(),
        '/payment_proof': (context) => const PaymentProofPage(),
        '/payment_proof2': (context) => const PaymentProofPage2(),
      },
      initialRoute: '/',
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _login() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    _showMessage('Form valid. Layanan autentikasi belum terhubung.');
  }

  InputDecoration _decoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: mutedColor, fontSize: 13),
      filled: true,
      fillColor: backgroundColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
      child: KontenTengah(
        maxWidth: 480,
        child: Column(
          children: [
            const Text(
              'EMBIM',
              style: TextStyle(
                color: primaryColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    offset: Offset(0, 2),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Masuk',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF182234),
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => _showMessage(
                        'Masuk dengan nomor telepon belum tersedia.',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        minimumSize: const Size.fromHeight(50),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 20,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Image.asset(
                                  'assets/whatsapp_icon.png',
                                  width: 20,
                                  height: 20,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(6, 0),
                              child: const Text(
                                'Masuk dengan Nomor Telepon',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color.fromRGBO(54, 65, 83, 1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: borderColor)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'ATAU',
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 11,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: borderColor)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Alamat Email',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color.fromRGBO(54, 65, 83, 1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: _decoration('Masukkan alamat email'),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Email wajib diisi.';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Masukkan email yang valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Kata Sandi',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color.fromRGBO(54, 65, 83, 1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _login(),
                      decoration: _decoration(
                        'Masukkan kata sandi',
                        suffixIcon: IconButton(
                          tooltip: _hidePassword
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: mutedColor,
                            size: 20,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Kata sandi wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showMessage(
                          'Atur ulang kata sandi belum tersedia.',
                        ),
                        child: const Text(
                          'Lupa Kata Sandi?',
                          style: TextStyle(
                            color: Color.fromRGBO(21, 93, 252, 1),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromRGBO(21, 93, 252, 1),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed('/register'),
                      child: const Text(
                        'Buat Akun Baru',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          color: Color.fromRGBO(21, 93, 252, 1),
                          decorationColor: Color.fromRGBO(21, 93, 252, 1),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 44),
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Dengan masuk, Anda menyetujui '),
                  TextSpan(
                    text: 'Syarat & Ketentuan',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(
                    text: 'Kebijakan Privasi',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                  TextSpan(text: ', dan '),
                  TextSpan(
                    text: 'Kebijakan Penggunaan',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                  TextSpan(text: ' EMBIM.'),
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, fontSize: 12, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
