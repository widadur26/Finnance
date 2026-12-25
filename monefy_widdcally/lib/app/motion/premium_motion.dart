import 'package:material_ui/material_ui.dart';

/// Animasi masuk yang konsisten untuk kartu, section, dan halaman.
class PremiumReveal extends StatefulWidget {
  const PremiumReveal({
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.045),
    this.duration = const Duration(milliseconds: 650),
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<PremiumReveal> createState() => _PremiumRevealState();
}

class _PremiumRevealState extends State<PremiumReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: widget.offset, end: Offset.zero)
            .animate(curve),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(curve),
          child: widget.child,
        ),
      ),
    );
  }
}
