import 'package:material_ui/material_ui.dart';

import 'screen_catalog.dart';

abstract final class Vela {
  static const ink = Color(0xff19152d);
  static const purple = Color(0xff503c9a);
  static const inkPurple = Color(0xff261d43);
  static const violet = Color(0xffede8fb);
  static const canvas = Color(0xfff7f6fa);
  static const white = Colors.white;
  static const muted = Color(0xff5c566e);
  static const line = Color(0xffe9e5ef);
  static const lime = Color(0xffe3f4a4);
  static const teal = Color(0xffe9f5e7);
  static const yellow = Color(0xfffff0d5);
  static const rose = Color(0xfffae8e7);
  static const pale = Color(0xffdfd6ee);

  static const title = TextStyle(
    fontSize: 32,
    height: 1.06,
    letterSpacing: -1.35,
    fontWeight: FontWeight.w800,
  );
  static const body = TextStyle(fontSize: 14, height: 1.48, color: muted);
  static const small = TextStyle(
    fontSize: 12,
    height: 1.35,
    color: muted,
    fontWeight: FontWeight.w500,
  );
  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: .8,
    color: purple,
  );
  static const cardTitle = TextStyle(
    fontSize: 15,
    height: 1.24,
    fontWeight: FontWeight.w700,
  );
  static const darkGradient = LinearGradient(
    colors: [inkPurple, Color(0xff4b3588)],
  );

  static (Color, Color) paint(Tone tone) => switch (tone) {
    Tone.violet => (violet, purple),
    Tone.lime => (lime, ink),
    Tone.success => (teal, const Color(0xff2d5132)),
    Tone.warning => (yellow, const Color(0xff715016)),
    Tone.danger => (rose, const Color(0xff903c38)),
    Tone.dark => (inkPurple, white),
  };

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    fontFamilyFallback: const ['Noto Sans Tamil'],
    colorScheme: ColorScheme.fromSeed(seedColor: purple, surface: white),
    scaffoldBackgroundColor: canvas,
    textTheme: const TextTheme(bodyMedium: TextStyle(color: ink, fontSize: 14)),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: ink,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: inkPurple,
      contentTextStyle: const TextStyle(color: white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.color = Vela.white,
    this.radius = 18,
    this.border = true,
    this.gradient,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final bool border;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        color: color,
        gradient: gradient,
        border: border ? Border.all(color: Vela.line) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0c302044),
            blurRadius: 13,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: corners,
        child: InkWell(
          onTap: onTap,
          borderRadius: corners,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.tone = Tone.violet,
    this.size = 38,
    this.iconSize = 20,
  });
  final IconData icon;
  final Tone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = Vela.paint(tone);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * .32),
      ),
      child: Icon(icon, size: iconSize, color: foreground),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(
    this.label, {
    super.key,
    this.icon,
    this.onTap,
    this.tone = Tone.violet,
  });
  final String label;
  final IconData? icon;
  final Tone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = Vela.paint(tone);
    return Semantics(
      button: onTap != null,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13, color: foreground),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton(this.action, {super.key, required this.onPressed});
  final ActionSpec action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = action.outline
        ? (Vela.white, Vela.ink)
        : Vela.paint(action.tone);
    return Semantics(
      button: true,
      child: Surface(
        color: background,
        border: action.outline,
        radius: 17,
        gradient: !action.outline && action.tone == Tone.dark
            ? Vela.darkGradient
            : null,
        onTap: onPressed,
        padding: const EdgeInsets.fromLTRB(16, 9, 10, 9),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 34),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: action.tone == Tone.dark && !action.outline
                      ? const Color(0x29ffffff)
                      : const Color(0x55ffffff),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(action.icon, size: 18, color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureArt extends StatelessWidget {
  const FeatureArt(
    this.icon, {
    super.key,
    this.tone = Tone.violet,
    this.large = false,
  });
  final IconData icon;
  final Tone tone;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = Vela.paint(tone);
    return ClipRRect(
      borderRadius: BorderRadius.circular(large ? 22 : 20),
      child: Container(
        width: large ? double.infinity : 65,
        height: large ? 125 : 64,
        color: background,
        child: CustomPaint(
          painter: _OrbitPainter(foreground.withValues(alpha: .14)),
          child: Center(
            child: Transform.rotate(
              angle: -.13,
              child: Container(
                width: large ? 67 : 41,
                height: large ? 67 : 41,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xddffffff),
                  borderRadius: BorderRadius.circular(large ? 22 : 13),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x202b1957),
                      offset: Offset(0, 5),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(icon, size: large ? 36 : 24, color: foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final factor in [.49, .67, .86]) {
      canvas.drawCircle(center, size.height * factor, paint);
    }
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - size.height * .62, center.dy + size.height * .14),
      3,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + size.height * .57, center.dy - size.height * .25),
      4,
      paint,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => oldDelegate.color != color;
}

class PhotoHero extends StatelessWidget {
  const PhotoHero({
    super.key,
    required this.asset,
    required this.title,
    required this.caption,
    this.detail,
    this.action,
    this.photoAlignment = const Alignment(.5, -.15),
  });
  final String asset;
  final String title;
  final String caption;
  final String? detail;
  final Widget? action;
  final Alignment photoAlignment;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: ColoredBox(
        color: Vela.inkPurple,
        child: Stack(
          children: [
            Positioned.fill(
              left: 115,
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                alignment: photoAlignment,
                excludeFromSemantics: true,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Vela.inkPurple, Vela.inkPurple, Color(0x08261d43)],
                    stops: [0, .41, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 18, 8, 18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 212,
                  minHeight: 145,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption.toUpperCase(),
                      style: Vela.label.copyWith(color: Vela.lime),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      title,
                      style: Vela.title.copyWith(color: Colors.white),
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        detail!,
                        style: Vela.small.copyWith(color: Vela.pale),
                      ),
                    ],
                    if (action != null) ...[
                      const SizedBox(height: 12),
                      action!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
