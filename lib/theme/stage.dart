import 'package:flutter/material.dart';

/// The Stage-Floor Setlist world: torn paper strips lettered in marker,
/// held to a stage floor with fluoro spike tape.
///
/// Paper always carries ink (black + red marker). Tape yellow appears only on
/// things you can press or the one thing that is selected / sounding.
@immutable
class Stage extends ThemeExtension<Stage> {
  final Color floor; // the ground behind everything
  final Color floorRaised; // nav bar, sheets' surround
  final Color onFloor; // primary text directly on the floor
  final Color onFloorMuted; // secondary text on the floor (AA on floor)
  final Color floorLine; // hairlines on the floor
  final Color paper; // the torn strips
  final Color ink; // sharpie black, on paper
  final Color red; // red marker, on paper
  final Color tape; // fluoro spike tape
  final Color onTape;
  final Color masking; // neutral tape that just holds paper down

  const Stage({
    required this.floor,
    required this.floorRaised,
    required this.onFloor,
    required this.onFloorMuted,
    required this.floorLine,
    required this.paper,
    required this.ink,
    required this.red,
    required this.tape,
    required this.onTape,
    required this.masking,
  });

  static const dark = Stage(
    floor: Color(0xFF17161A),
    floorRaised: Color(0xFF0F0E11),
    onFloor: Color(0xFFF5F3EE),
    onFloorMuted: Color(0xFFB9B6AE),
    floorLine: Color(0xFF34313A),
    paper: Color(0xFFF5F3EE),
    ink: Color(0xFF121212),
    red: Color(0xFFC21E34),
    tape: Color(0xFFF2E640),
    onTape: Color(0xFF121212),
    masking: Color(0xD9D9D2C0),
  );

  static const light = Stage(
    floor: Color(0xFFDDD9D1),
    floorRaised: Color(0xFFD2CEC5),
    onFloor: Color(0xFF121212),
    onFloorMuted: Color(0xFF45423C),
    floorLine: Color(0xFFBDB8AE),
    paper: Color(0xFFFBFAF6),
    ink: Color(0xFF121212),
    red: Color(0xFFC21E34),
    tape: Color(0xFFF2E640),
    onTape: Color(0xFF121212),
    masking: Color(0xCCC9C2AE),
  );

  static Stage of(BuildContext context) => Theme.of(context).extension<Stage>()!;

  @override
  Stage copyWith() => this;

  @override
  Stage lerp(ThemeExtension<Stage>? other, double t) =>
      (other is Stage && t > .5) ? other : this;
}

/// Font families bundled in pubspec.yaml.
const kHand = 'ShantellSans'; // calm hand for all UI text
const kMarker = 'PermanentMarker'; // chord names only

/// Test-only: font families to fall back to for glyphs the hand face lacks
/// (♭ ♯). On devices the OS font fallback covers these; leave null in the app.
List<String>? debugHandFallback;

/// Readable column on any width: 20dp gutters on phones, a centred column
/// up to [kMaxContent] wide on tablets.
const double kMaxContent = 640;

EdgeInsets pagePadding(BuildContext context, double top, double bottom) {
  final w = MediaQuery.sizeOf(context).width;
  final side = w > kMaxContent + 40 ? (w - kMaxContent) / 2 : 20.0;
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}

/// UI text in the hand face. [weight] drives the variable `wght` axis and
/// [informal] the `INFM` axis (0 = tidy, 100 = scrawled).
TextStyle hand(double size,
    {double weight = 400, double informal = 20, Color? color, double? height}) {
  return TextStyle(
    fontFamily: kHand,
    fontSize: size,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: [
      FontVariation('wght', weight),
      FontVariation('INFM', informal),
    ],
    color: color,
    height: height,
    fontFamilyFallback: debugHandFallback,
  );
}

ThemeData buildStageTheme(Brightness brightness) {
  final s = brightness == Brightness.dark ? Stage.dark : Stage.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: s.tape,
    onPrimary: s.onTape,
    secondary: s.red,
    onSecondary: Colors.white,
    error: s.red,
    onError: Colors.white,
    surface: s.floor,
    onSurface: s.onFloor,
    onSurfaceVariant: s.onFloorMuted,
    outline: s.onFloorMuted,
    outlineVariant: s.floorLine,
    surfaceContainerHighest: s.floorRaised,
    surfaceContainer: s.floorRaised,
    inverseSurface: s.paper,
    onInverseSurface: s.ink,
  );

  TextTheme text() => TextTheme(
        displayLarge: hand(48, weight: 800, informal: 40),
        headlineMedium: hand(28, weight: 750, informal: 40),
        headlineSmall: hand(24, weight: 750, informal: 40),
        titleLarge: hand(22, weight: 700, informal: 40),
        titleMedium: hand(17, weight: 650, informal: 30),
        titleSmall: hand(15, weight: 650, informal: 30),
        bodyLarge: hand(16, height: 1.45),
        bodyMedium: hand(15, height: 1.4),
        bodySmall: hand(13, height: 1.35),
        labelLarge: hand(16, weight: 700, informal: 30),
        labelMedium: hand(13, weight: 600),
        labelSmall: hand(12, weight: 600),
      ).apply(bodyColor: s.onFloor, displayColor: s.onFloor);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: s.floor,
    fontFamily: kHand,
    textTheme: text(),
    extensions: [s],
    appBarTheme: AppBarTheme(
      backgroundColor: s.floor,
      foregroundColor: s.onFloor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: hand(22, weight: 750, informal: 40, color: s.onFloor),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: s.floorRaised,
      surfaceTintColor: Colors.transparent,
      indicatorColor: s.tape,
      iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
            color: st.contains(WidgetState.selected) ? s.onTape : s.onFloorMuted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((st) => hand(
            12.5,
            weight: st.contains(WidgetState.selected) ? 700 : 500,
            color: st.contains(WidgetState.selected) ? s.onFloor : s.onFloorMuted,
          )),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: s.onFloor,
      unselectedLabelColor: s.onFloorMuted,
      indicatorColor: s.tape,
      dividerColor: s.floorLine,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: hand(16, weight: 700, informal: 30),
      unselectedLabelStyle: hand(16, weight: 500, informal: 30),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: s.paper,
      contentTextStyle: hand(15, weight: 600, color: s.ink),
      actionTextColor: s.red,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: s.floor,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: s.onFloorMuted,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? s.tape : Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? s.onTape : s.onFloor),
        side: WidgetStatePropertyAll(BorderSide(color: s.onFloorMuted, width: 1.5)),
        textStyle: WidgetStatePropertyAll(hand(14, weight: 650)),
      ),
    ),
    dividerTheme: DividerThemeData(color: s.floorLine, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: s.onFloor),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: s.tape),
  );
}

/// A pushed page on a wide screen: the whole page, app bar included, sits in
/// the reading column on the floor, so the back button lines up with content.
class ColumnPage extends StatelessWidget {
  final Widget child;
  const ColumnPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    const w = kMaxContent + 40;
    if (mq.size.width <= w + 160) return child;
    return ColoredBox(
      color: Stage.of(context).floor,
      child: Center(
        child: SizedBox(
          width: w,
          child: MediaQuery(data: mq.copyWith(size: Size(w, mq.size.height)), child: child),
        ),
      ),
    );
  }
}
