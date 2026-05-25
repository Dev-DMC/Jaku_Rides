import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart'; // CORRECCIÓN: import GoRouter

// ── Paleta de colores ──────────────────────────────────────────────
const Color kPrimary = Color(0xFF1DB89A);
const Color kPrimaryLight = Color(0xFFE8F8F5);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextMuted = Color(0xFF6B7280);
const Color kButtonSecondary = Color(0xFFF3F4F6);

// ── Widget principal ────────────────────────────────────
class LoginContent extends StatelessWidget {
  const LoginContent({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _HeroSection(height: size.height * 0.42),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _AppBadge(),
                  const SizedBox(height: 16),
                  const _Headline(),
                  const SizedBox(height: 12),
                  const Text(
                    'La forma más rápida y segura de llegar a tu destino.... '
                    'Conductores verificados y precios justos.',
                    style: TextStyle(fontSize: 18, color: Color.fromARGB(255, 0, 0, 0), height: 1.55),
                  ),
                  const SizedBox(height: 28),
                  const _PhoneButton(),
                  const SizedBox(height: 12),
                  const _GoogleButton(),
                  const SizedBox(height: 24),
                  const _LegalFooter(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero Section ─────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final double height;
  const _HeroSection({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      color: kPrimary,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Image.asset(
            'assets/img/jaku_logo_01.png',
            width: MediaQuery.of(context).size.width * 0.62,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

// ── App Badge ────────────────────────────────────────────
class _AppBadge extends StatelessWidget {
  const _AppBadge();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: kPrimaryLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kPrimary.withOpacity(0.25)),
          ),
          padding: const EdgeInsets.all(6),
          child: Image.asset('assets/img/jaku_btn_1.png', fit: BoxFit.contain),
        ),
        const SizedBox(width: 10),
        const Text(
          'Jaku 2.0',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, color: kTextDark, letterSpacing: 0.2),
        ),
      ],
    );
  }
}

// ── Headline ─────────────────────────────────────────────
class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: const TextSpan(
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: kTextDark, height: 1.2, letterSpacing: -0.3),
        children: [
          TextSpan(text: 'Recorre la ciudad a tu '),
          TextSpan(
            text: 'ritmo!',
            style: TextStyle(color: kPrimary),
          ),
        ],
      ),
    );
  }
}

// ── Botón Teléfono ───────────────────────────────────────
class _PhoneButton extends StatelessWidget {
  const _PhoneButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        // CORRECCIÓN: Navigator.push → context.push('/home')
        onPressed: () => context.push('/home'),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text(
          'Continuar con el teléfono',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
      ),
    );
  }
}

// ── Botón Google ─────────────────────────────────────────
class _GoogleButton extends StatelessWidget {
  const _GoogleButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF3F4F6),
          foregroundColor: kTextDark,
          side: BorderSide.none,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 30, height: 30, child: Image.asset('assets/img/google_icon.png', fit: BoxFit.contain)),
            const SizedBox(width: 10),
            const Text(
              'Continuar con Google',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark, letterSpacing: 0.1),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Footer Legal ─────────────────────────────────────────
class _LegalFooter extends StatelessWidget {
  const _LegalFooter();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(fontSize: 12, color: kTextMuted, height: 1.6),
          children: [
            const TextSpan(text: 'Al unirse a nuestra aplicación, aceptas nuestros '),
            TextSpan(
              text: 'Términos de Uso',
              style: const TextStyle(
                color: kTextDark,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () {},
            ),
            const TextSpan(text: ' y '),
            TextSpan(
              text: 'Políticas de privacidad',
              style: const TextStyle(
                color: kTextDark,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () {},
            ),
          ],
        ),
      ),
    );
  }
}
