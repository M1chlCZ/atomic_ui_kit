import 'package:material_ui/material_ui.dart';

import 'neu_theme.dart';

const Object _unset = Object();

/// Durations and curves shared by the animated widgets of this package.
///
/// Register the values on [AtomicTheme.motion] to restyle the timing of the
/// widgets in the subtree. The animated widgets shorten their durations to
/// zero when the platform asks for reduced motion.
@immutable
class AtomicMotion {
  /// Creates an [AtomicMotion].
  const AtomicMotion({
    this.fast = defaultFast,
    this.normal = defaultNormal,
    this.slow = defaultSlow,
    this.standard = defaultStandard,
    this.emphasized = defaultEmphasized,
  });

  /// Default duration of short interactions such as a press.
  static const Duration defaultFast = Duration(milliseconds: 120);

  /// Default duration of standard transitions such as a selection change.
  static const Duration defaultNormal = Duration(milliseconds: 200);

  /// Default duration of larger transitions such as an entrance.
  static const Duration defaultSlow = Duration(milliseconds: 400);

  /// Default curve of standard transitions.
  static const Curve defaultStandard = Curves.easeOutCubic;

  /// Default curve of emphasized transitions.
  static const Curve defaultEmphasized = Curves.easeInOutCubicEmphasized;

  /// Duration of short interactions such as a press.
  final Duration fast;

  /// Duration of standard transitions such as a selection change.
  final Duration normal;

  /// Duration of larger transitions such as an entrance.
  final Duration slow;

  /// Curve of standard transitions.
  final Curve standard;

  /// Curve of emphasized transitions.
  final Curve emphasized;

  /// Returns [duration], or [Duration.zero] when the platform asks for
  /// reduced motion.
  static Duration resolve(BuildContext context, Duration duration) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduceMotion ? Duration.zero : duration;
  }

  /// Creates a copy with the given values replaced.
  AtomicMotion copyWith({
    Duration? fast,
    Duration? normal,
    Duration? slow,
    Curve? standard,
    Curve? emphasized,
  }) {
    return AtomicMotion(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
      standard: standard ?? this.standard,
      emphasized: emphasized ?? this.emphasized,
    );
  }

  /// Interpolates the durations and picks the nearer curve preset.
  AtomicMotion lerp(AtomicMotion other, double t) {
    if (t <= 0) {
      return this;
    }
    if (t >= 1) {
      return other;
    }
    return AtomicMotion(
      fast: _lerpDuration(fast, other.fast, t),
      normal: _lerpDuration(normal, other.normal, t),
      slow: _lerpDuration(slow, other.slow, t),
      standard: t < 0.5 ? standard : other.standard,
      emphasized: t < 0.5 ? emphasized : other.emphasized,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AtomicMotion &&
        other.fast == fast &&
        other.normal == normal &&
        other.slow == slow &&
        other.standard == standard &&
        other.emphasized == emphasized;
  }

  @override
  int get hashCode => Object.hash(fast, normal, slow, standard, emphasized);
}

/// Theme values shared by the widgets of this package.
///
/// Register the extension on a [ThemeData] to restyle the widgets in the
/// subtree:
///
/// ```dart
/// Theme(
///   data: Theme.of(context).copyWith(
///     extensions: const <ThemeExtension<dynamic>>[
///       AtomicTheme(baseColor: Color(0xFF252F45), depth: 2),
///     ],
///   ),
///   child: const NeumorphicCard(child: Text('themed')),
/// );
/// ```
///
/// Widgets resolve each value in this order: the explicit widget argument,
/// the [NeuTheme] extension, this extension, and the built-in defaults.
///
/// Use [AtomicTheme.light] or [AtomicTheme.dark] for ready-made palettes.
@immutable
class AtomicTheme extends ThemeExtension<AtomicTheme> {
  /// Creates an [AtomicTheme].
  ///
  /// [baseColor] falls back to [ThemeData.canvasColor] in widgets.
  /// [lightShadow] and [darkShadow] fall back to [defaultLightShadow] and
  /// [defaultDarkShadow].
  const AtomicTheme({
    this.baseColor,
    this.lightShadow,
    this.darkShadow,
    this.depth = defaultDepth,
    this.radius = defaultRadius,
    this.motion = const AtomicMotion(),
  });

  /// Creates a light neumorphic theme.
  ///
  /// [baseColor] defaults to a soft cool white. When [lightShadow] or
  /// [darkShadow] is null, the color is derived from [baseColor]: a bright
  /// top-left shadow and a muted blue-grey bottom-right shadow. The presets
  /// use a larger radius than the base constructor.
  factory AtomicTheme.light({
    Color baseColor = const Color(0xFFE9EDF4),
    Color? lightShadow,
    Color? darkShadow,
    double depth = defaultDepth,
    double radius = 16,
    AtomicMotion motion = const AtomicMotion(),
  }) {
    return AtomicTheme(
      baseColor: baseColor,
      lightShadow:
          lightShadow ?? _mixShadow(baseColor, Colors.white, 0.70, 0.85),
      darkShadow:
          darkShadow ??
          _mixShadow(baseColor, const Color(0xFF1B2030), 0.62, 0.32),
      depth: depth,
      radius: radius,
      motion: motion,
    );
  }

  /// Creates a dark neumorphic theme.
  ///
  /// [baseColor] defaults to a deep blue-grey. When [lightShadow] or
  /// [darkShadow] is null, the color is derived from [baseColor]: a faint
  /// top-left highlight and a deep bottom-right shadow.
  factory AtomicTheme.dark({
    Color baseColor = const Color(0xFF242A33),
    Color? lightShadow,
    Color? darkShadow,
    double depth = defaultDepth,
    double radius = 16,
    AtomicMotion motion = const AtomicMotion(),
  }) {
    return AtomicTheme(
      baseColor: baseColor,
      lightShadow:
          lightShadow ?? _mixShadow(baseColor, Colors.white, 0.24, 0.10),
      darkShadow: darkShadow ?? _mixShadow(baseColor, Colors.black, 0.62, 0.55),
      depth: depth,
      radius: radius,
      motion: motion,
    );
  }

  /// Default color of the light neumorphic shadow at the top left.
  static const Color defaultLightShadow = Color.fromRGBO(134, 134, 134, 0.05);

  /// Default color of the dark neumorphic shadow at the bottom right.
  static const Color defaultDarkShadow = Color.fromRGBO(2, 2, 2, 0.25);

  /// Default shadow offset of the neumorphic shadows.
  static const double defaultDepth = 1.0;

  /// Default border radius of the widgets.
  static const double defaultRadius = 4.0;

  /// Base color of neumorphic surfaces.
  ///
  /// When null, the widgets use [ThemeData.canvasColor].
  final Color? baseColor;

  /// Color of the light shadow.
  ///
  /// When null, the shadows use [defaultLightShadow].
  final Color? lightShadow;

  /// Color of the dark shadow.
  ///
  /// When null, the shadows use [defaultDarkShadow].
  final Color? darkShadow;

  /// Shadow offset of the neumorphic shadows.
  ///
  /// The blur radius is four times this value. The default depth of `1`
  /// reproduces the built-in shadows of the package.
  final double depth;

  /// Border radius of the widgets.
  final double radius;

  /// Durations and curves used by the animated widgets.
  final AtomicMotion motion;

  /// Returns the [AtomicTheme] of [context].
  ///
  /// When the ambient theme registers no [AtomicTheme] extension, the method
  /// returns `const AtomicTheme()`.
  static AtomicTheme of(BuildContext context) =>
      Theme.of(context).extension<AtomicTheme>() ?? const AtomicTheme();

  /// Builds the two neumorphic shadows from the shadow colors and the depth.
  ///
  /// The light shadow sits at the top left and the dark shadow at the bottom
  /// right. The blur radius is always four times the offset. A non-null
  /// [depth] argument replaces [AtomicTheme.depth].
  List<BoxShadow> buildShadows({double? depth}) {
    final resolvedDepth = depth ?? this.depth;
    return <BoxShadow>[
      BoxShadow(
        offset: Offset(-resolvedDepth, -resolvedDepth),
        blurRadius: resolvedDepth * 4,
        color: lightShadow ?? defaultLightShadow,
      ),
      BoxShadow(
        offset: Offset(resolvedDepth, resolvedDepth),
        blurRadius: resolvedDepth * 4,
        color: darkShadow ?? defaultDarkShadow,
      ),
    ];
  }

  /// Resolves the shadow list of a widget against [context].
  ///
  /// Returns [shadows] when [shadows] is not null. Returns the ambient
  /// [NeuTheme.keyShadows] when a [NeuTheme] exists and [depth] is null.
  /// Builds the shadows from this extension in every other case.
  static List<BoxShadow> resolveShadows(
    BuildContext context, {
    List<BoxShadow>? shadows,
    double? depth,
  }) {
    if (shadows != null) {
      return shadows;
    }
    final neuTheme = Theme.of(context).extension<NeuTheme>();
    if (depth == null && neuTheme != null) {
      return neuTheme.keyShadows;
    }
    return AtomicTheme.of(context).buildShadows(depth: depth);
  }

  @override
  AtomicTheme copyWith({
    Object? baseColor = _unset,
    Object? lightShadow = _unset,
    Object? darkShadow = _unset,
    double? depth,
    double? radius,
    AtomicMotion? motion,
  }) {
    return AtomicTheme(
      baseColor: identical(baseColor, _unset)
          ? this.baseColor
          : baseColor as Color?,
      lightShadow: identical(lightShadow, _unset)
          ? this.lightShadow
          : lightShadow as Color?,
      darkShadow: identical(darkShadow, _unset)
          ? this.darkShadow
          : darkShadow as Color?,
      depth: depth ?? this.depth,
      radius: radius ?? this.radius,
      motion: motion ?? this.motion,
    );
  }

  @override
  AtomicTheme lerp(ThemeExtension<AtomicTheme>? other, double t) {
    if (other is! AtomicTheme) {
      return this;
    }
    return AtomicTheme(
      baseColor: Color.lerp(baseColor, other.baseColor, t),
      lightShadow: Color.lerp(lightShadow, other.lightShadow, t),
      darkShadow: Color.lerp(darkShadow, other.darkShadow, t),
      depth: depth + (other.depth - depth) * t,
      radius: radius + (other.radius - radius) * t,
      motion: motion.lerp(other.motion, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AtomicTheme &&
        other.baseColor == baseColor &&
        other.lightShadow == lightShadow &&
        other.darkShadow == darkShadow &&
        other.depth == depth &&
        other.radius == radius &&
        other.motion == motion;
  }

  @override
  int get hashCode =>
      Object.hash(baseColor, lightShadow, darkShadow, depth, radius, motion);
}

Duration _lerpDuration(Duration a, Duration b, double t) {
  return Duration(
    microseconds: (a.inMicroseconds + (b.inMicroseconds - a.inMicroseconds) * t)
        .round(),
  );
}

Color _mixShadow(Color base, Color target, double amount, double alpha) {
  return Color.lerp(base, target, amount)!.withValues(alpha: alpha);
}
