import 'package:flutter/material.dart';

import 'config/design_system.dart';
import 'deen_app.dart' as deen;
import 'services/haptics.dart';

Future<void> main() => deen.runDeenApp();

/// Compatibility palette retained for the legacy tracker screens and their tests.
/// The DEEN entry point uses its own emerald/neutral theme in `deen_app.dart`.
class TrackTheme {
  const TrackTheme._();

  static const blue = Editorial.accent;
  static const indigo = Editorial.accentStrong;
  static const purple = Color(0xFFB77735);
  static const pink = Editorial.accentStrong;
  static const red = Editorial.danger;
  static const orange = Editorial.accent;
  static const yellow = Color(0xFFE0A44A);
  static const green = Editorial.full;
  static const mint = Editorial.full;
  static const teal = Editorial.full;
  static const cyan = Color(0xFF63A7C8);

  static const radiusCard = Editorial.rCard;
  static const radiusSheet = Editorial.rSheet;
  static const radiusPill = Editorial.rPill;
  static const spring = Cubic(.2, .8, .2, 1);
  static const easeOut = Cubic(.2, 0, 0, 1);
  static const sheetCurve = Cubic(.2, .8, .2, 1);
  static const fontFamily = 'Inter';
  static const fontFamilyFallback = <String>['Roboto', 'Noto Sans', 'sans-serif'];

  static Color bg(bool dark) => dark ? Editorial.canvas : const Color(0xFFF6F5F3);
  static Color surface(bool dark) => dark ? Editorial.surface : Colors.white;
  static Color surfaceGlass(bool dark) => surface(dark);
  static Color label(bool dark) => dark ? Editorial.ink : const Color(0xFF16120F);
  static Color label2(bool dark) => dark ? Editorial.inkSecondary : const Color(0xFF5D5650);
  static Color label3(bool dark) => dark ? Editorial.inkTertiary : const Color(0xFF817A73);
  static Color separator(bool dark) => dark ? Editorial.hairline : const Color(0xFFD7D1CA);
  static Color fill(bool dark) => dark ? Editorial.well : const Color(0xFFECE9E5);

  static List<BoxShadow> cardShadow(bool dark) => dark
      ? const <BoxShadow>[]
      : <BoxShadow>[
          BoxShadow(color: const Color(0xFF101010).withValues(alpha: .04), blurRadius: 12, offset: const Offset(0, 3)),
        ];

  static const sheetShadow = <BoxShadow>[
    BoxShadow(color: Color(0x44000000), blurRadius: 22, offset: Offset(0, -4)),
  ];

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final color = ColorScheme.fromSeed(seedColor: blue, brightness: brightness);
    TextStyle text(double size, FontWeight weight, {Color? color, double? height, double? spacing}) => TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontSize: size,
          fontWeight: weight,
          color: color ?? label(dark),
          height: height,
          letterSpacing: spacing,
          decoration: TextDecoration.none,
        );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg(dark),
      colorScheme: color.copyWith(primary: blue, onPrimary: Colors.black, surface: surface(dark), onSurface: label(dark), outline: separator(dark)),
      textTheme: TextTheme(
        displayLarge: text(34, FontWeight.w700, height: 1.1, spacing: -1),
        titleLarge: text(22, FontWeight.w700, height: 1.2, spacing: -.5),
        titleMedium: text(17, FontWeight.w600, height: 1.25, spacing: -.25),
        bodyLarge: text(16, FontWeight.w400, height: 1.4),
        bodyMedium: text(14, FontWeight.w400, color: label2(dark), height: 1.4),
        labelLarge: text(15, FontWeight.w600),
        labelSmall: text(11, FontWeight.w600, color: label3(dark)),
      ),
      dividerColor: separator(dark),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface(dark),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet))),
      ),
    );
  }

  static final ThemeData _light = _build(Brightness.light);
  static final ThemeData _dark = _build(Brightness.dark);
  static ThemeData light() => _light;
  static ThemeData dark() => _dark;

  static Widget frosted({
    required Widget child,
    required bool dark,
    double blur = 0,
    double radius = radiusCard,
    EdgeInsets? padding,
    bool strong = false,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    BoxShadow? shadow,
  }) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: strong ? fill(dark) : surface(dark),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: separator(dark), width: .5),
              boxShadow: shadow == null ? cardShadow(dark) : <BoxShadow>[shadow],
            ),
            child: child,
          ),
        ),
      );
}

/// Legacy interaction wrapper; DEEN's primary surfaces use conventional InkWell
/// feedback and do not add haptic prompts to reading.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.onLongPress, this.scale = .962});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (mounted) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          _set(true);
          Haptics.light();
        },
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                Haptics.hold();
                widget.onLongPress!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: Duration(milliseconds: _down ? 120 : 340),
          curve: TrackTheme.spring,
          child: widget.child,
        ),
      );
}
