import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/motion/premium_motion.dart';

/// Onboarding/login visual. Tombol tetap masuk ke dashboard yang sudah ada.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _next() => context.go('/ringkasan');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F1E9),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0B3B32),
              borderRadius: BorderRadius.circular(34),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 34,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              PremiumReveal(
                duration: const Duration(milliseconds: 500),
                child: Row(
                  children: [
                    const Text('01 / 03', style: TextStyle(color: Color(0xFFE9F3E8), fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 18),
                    Expanded(child: Row(children: [_progress(active: true), _progress(active: false), _progress(active: false)])),
                    TextButton(
                      onPressed: _next,
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFE9F3E8), padding: EdgeInsets.zero, minimumSize: const Size(42, 32)),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              const PremiumReveal(
                delay: Duration(milliseconds: 100),
                child: Text('Your Money\nBetter Days', style: TextStyle(color: Color(0xFFF6F5ED), fontSize: 42, height: .98, fontWeight: FontWeight.w700, letterSpacing: -1.4)),
              ),
              const SizedBox(height: 18),
              const PremiumReveal(
                delay: Duration(milliseconds: 180),
                child: Text('Save, spend and grow your wealth —\nall in one simple place.', style: TextStyle(color: Color(0xFFC9DED0), fontSize: 15, height: 1.45)),
              ),
              Expanded(
                child: Center(
                  child: PremiumReveal(
                    delay: const Duration(milliseconds: 260),
                    offset: const Offset(0, .08),
                    child: AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) => Transform.translate(offset: Offset(0, _floatController.value * 12), child: child),
                      child: const _WalletIllustration(),
                    ),
                  ),
                ),
              ),
              PremiumReveal(delay: const Duration(milliseconds: 360), offset: const Offset(0, .12), child: _StartButton(onPressed: _next)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _progress({required bool active}) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(color: active ? const Color(0xFFF6F5ED) : const Color(0x557EA99A), borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}

class _StartButton extends StatefulWidget {
  const _StartButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onPressed(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? .97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: const Color(0xFFF6F5ED),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Get Started', style: TextStyle(color: Color(0xFF123B31), fontSize: 15, fontWeight: FontWeight.w700)),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, color: Color(0xFF123B31)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletIllustration extends StatelessWidget {
  const _WalletIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -.20,
            child: Container(
              width: 170,
              height: 105,
              decoration: BoxDecoration(color: const Color(0xFFD8E2D6), borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 18, offset: Offset(5, 12))]),
              child: const Align(alignment: Alignment(0.65, -.35), child: Icon(Icons.credit_card_rounded, color: Color(0xFF53776A), size: 34)),
            ),
          ),
          Transform.rotate(
            angle: .10,
            child: Container(
              width: 205,
              height: 140,
              decoration: BoxDecoration(color: const Color(0xFF164C3F), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0x668EBBA5), width: 2), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(4, 18))]),
              child: const Align(alignment: Alignment(0.62, 0), child: Icon(Icons.circle_outlined, color: Color(0xFFC5D9C7), size: 24)),
            ),
          ),
          Positioned(right: 28, bottom: 22, child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: Color(0xFFD8B45C), shape: BoxShape.circle), child: const Icon(Icons.attach_money_rounded, color: Color(0xFF6C4A17), size: 18))),
        ],
      ),
    );
  }
}
