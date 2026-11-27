import 'package:material_ui/material_ui.dart';

/// The shield-and-padlock mark of the lock screen and the privacy cover
/// (mockup 17). Decorative: the title next to it says what it means.
class LockBadge extends StatelessWidget {
  const LockBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 104,
        height: 104,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          size: const Size.square(56),
          painter: _ShieldLockPainter(
            shield: scheme.primary,
            lock: scheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

/// Paths copied from the mockup's 72-unit SVG.
class _ShieldLockPainter extends CustomPainter {
  const _ShieldLockPainter({required this.shield, required this.lock});

  final Color shield;
  final Color lock;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72);
    final shieldPath = Path()
      ..moveTo(36, 8)
      ..lineTo(60, 17)
      ..lineTo(60, 34)
      ..cubicTo(60, 48, 50, 57, 36, 62)
      ..cubicTo(22, 57, 12, 48, 12, 34)
      ..lineTo(12, 17)
      ..close();
    canvas.drawPath(shieldPath, Paint()..color = shield);
    canvas.drawRRect(
      RRect.fromLTRBR(26, 32, 46, 48, const Radius.circular(3)),
      Paint()..color = lock,
    );
    final shackle = Path()
      ..moveTo(30, 32)
      ..lineTo(30, 28)
      ..arcToPoint(const Offset(42, 28), radius: const Radius.circular(6))
      ..lineTo(42, 32);
    canvas.drawPath(
      shackle,
      Paint()
        ..color = lock
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ShieldLockPainter old) =>
      old.shield != shield || old.lock != lock;
}
