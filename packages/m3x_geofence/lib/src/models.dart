import 'package:flutter/material.dart';

/// Identifies which passive device signal triggered a geofence match.
enum M3xGeofenceSignalSource {
  /// ISO 3166-1 alpha-2 country code of the SIM card's provider.
  sim,

  /// ISO 3166-1 alpha-2 country code of the current cellular network operator.
  network,

  /// ISO 3166-1 alpha-2 country/region code of the device's default locale.
  localeCountry,

  /// IANA timezone identifier mapped to a country.
  timeZone,
}

/// Passive region signals collected from the device without runtime permissions.
@immutable
class M3xGeofenceSignals {
  /// Uppercase ISO 3166-1 alpha-2 country code from the SIM card, or empty.
  final String simCountryIso;

  /// Uppercase ISO 3166-1 alpha-2 country code from the cellular network, or empty.
  final String networkCountryIso;

  /// Uppercase ISO 3166-1 alpha-2 country code from the device locale, or empty.
  final String localeCountry;

  /// Lowercase ISO 639 language code from the device locale, or empty.
  ///
  /// Collected for diagnostics only; never used to block a user.
  final String localeLanguage;

  /// IANA timezone identifier (e.g. `Europe/Kyiv`), or empty.
  final String timeZoneId;

  const M3xGeofenceSignals({
    this.simCountryIso = '',
    this.networkCountryIso = '',
    this.localeCountry = '',
    this.localeLanguage = '',
    this.timeZoneId = '',
  });

  /// Creates an [M3xGeofenceSignals] instance from a platform channel map.
  factory M3xGeofenceSignals.fromMap(Map<Object?, Object?> map) {
    String readUpper(String key) =>
        (map[key]?.toString() ?? '').trim().toUpperCase();
    String readLower(String key) =>
        (map[key]?.toString() ?? '').trim().toLowerCase();
    String readRaw(String key) => (map[key]?.toString() ?? '').trim();

    return M3xGeofenceSignals(
      simCountryIso: readUpper('simCountryIso'),
      networkCountryIso: readUpper('networkCountryIso'),
      localeCountry: readUpper('localeCountry'),
      localeLanguage: readLower('localeLanguage'),
      timeZoneId: readRaw('timeZoneId'),
    );
  }

  /// Whether at least one cellular telephony signal (SIM or network) is present.
  bool get hasTelephonySignal =>
      simCountryIso.trim().isNotEmpty || networkCountryIso.trim().isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3xGeofenceSignals &&
        other.simCountryIso == simCountryIso &&
        other.networkCountryIso == networkCountryIso &&
        other.localeCountry == localeCountry &&
        other.localeLanguage == localeLanguage &&
        other.timeZoneId == timeZoneId;
  }

  @override
  int get hashCode => Object.hash(
        simCountryIso,
        networkCountryIso,
        localeCountry,
        localeLanguage,
        timeZoneId,
      );

  @override
  String toString() => 'M3xGeofenceSignals('
      'simCountryIso: $simCountryIso, '
      'networkCountryIso: $networkCountryIso, '
      'localeCountry: $localeCountry, '
      'localeLanguage: $localeLanguage, '
      'timeZoneId: $timeZoneId)';
}

/// Outcome of evaluating [M3xGeofenceSignals] against an [M3xGeofenceConfig].
@immutable
class M3xGeofenceResult {
  /// Whether the device matched a blocked country.
  final bool isBlocked;

  /// Uppercase ISO 3166-1 alpha-2 country code that matched, if blocked.
  final String? matchedCountry;

  /// Signal source that triggered the block, if blocked.
  final M3xGeofenceSignalSource? matchedBy;

  /// Snapshot of the raw device signals evaluated.
  final M3xGeofenceSignals signals;

  const M3xGeofenceResult({
    required this.isBlocked,
    this.matchedCountry,
    this.matchedBy,
    required this.signals,
  });

  /// Creates a non-blocked result.
  const M3xGeofenceResult.allowed({
    required this.signals,
  })  : isBlocked = false,
        matchedCountry = null,
        matchedBy = null;

  /// Creates a blocked result for [matchedCountry] and [matchedBy].
  const M3xGeofenceResult.blocked({
    required String this.matchedCountry,
    required M3xGeofenceSignalSource this.matchedBy,
    required this.signals,
  }) : isBlocked = true;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3xGeofenceResult &&
        other.isBlocked == isBlocked &&
        other.matchedCountry == matchedCountry &&
        other.matchedBy == matchedBy &&
        other.signals == signals;
  }

  @override
  int get hashCode =>
      Object.hash(isBlocked, matchedCountry, matchedBy, signals);

  @override
  String toString() => 'M3xGeofenceResult('
      'isBlocked: $isBlocked, '
      'matchedCountry: $matchedCountry, '
      'matchedBy: $matchedBy, '
      'signals: $signals)';
}

/// Optional per-country visual and copy overrides for [M3xGeofenceBlockedScreen].
@immutable
class M3xGeofenceCountryStyle {
  /// Optional Material 3 [ColorScheme] override for the blocked screen.
  final ColorScheme? colorScheme;

  /// Optional scaffold background color override.
  final Color? backgroundColor;

  /// Optional explicit [Gradient] override for the full-screen background.
  ///
  /// Takes precedence over [backgroundColors] and [backgroundColor].
  final Gradient? backgroundGradient;

  /// Optional 1, 2, or 3+ color background palette.
  ///
  /// - 1 color renders as a solid background.
  /// - 2+ colors render as a directional [LinearGradient] from [gradientBegin]
  ///   to [gradientEnd] (either smooth or crisp equal-width stripes when
  ///   [hardColorBands] is `true`).
  final List<Color>? backgroundColors;

  /// Starting alignment for the [LinearGradient] built from [backgroundColors].
  final AlignmentGeometry gradientBegin;

  /// Ending alignment for the [LinearGradient] built from [backgroundColors].
  final AlignmentGeometry gradientEnd;

  /// Optional custom color stops for the [LinearGradient] built from
  /// [backgroundColors].
  final List<double>? gradientStops;

  /// When `true` and [backgroundColors] has 2 or more colors (with no custom
  /// [gradientStops]), builds crisp equal-width color bands (e.g. flag stripes)
  /// with hard stop transitions along [gradientBegin] -> [gradientEnd].
  final bool hardColorBands;

  /// Optional accent color for the default icon badge and action button.
  final Color? accentColor;

  /// Optional custom widget rendered above the main card (e.g. an app logo or
  /// banner).
  final Widget? topWidget;

  /// Optional custom header widget inside the card (replaces the default icon badge).
  final Widget? headerWidget;

  /// Optional custom headline text.
  final String? title;

  /// Optional result-aware headline builder (takes precedence over [title]).
  ///
  /// Returning `null` falls through to [title] and then
  /// `config.translate('geofence_blocked_title')`.
  final String? Function(M3xGeofenceResult result)? titleBuilder;

  /// Optional custom explanatory body text.
  final String? message;

  /// Optional result-aware body text builder (takes precedence over [message]).
  ///
  /// Returning `null` falls through to [message] and then
  /// `config.translate('geofence_blocked_message')`.
  final String? Function(M3xGeofenceResult result)? messageBuilder;

  /// Optional label for the external action button (requires [actionUri]).
  final String? actionLabel;

  /// Optional external URI opened via `url_launcher` when the user taps the action button.
  final Uri? actionUri;

  const M3xGeofenceCountryStyle({
    this.colorScheme,
    this.backgroundColor,
    this.backgroundGradient,
    this.backgroundColors,
    this.gradientBegin = Alignment.topCenter,
    this.gradientEnd = Alignment.bottomCenter,
    this.gradientStops,
    this.hardColorBands = false,
    this.accentColor,
    this.topWidget,
    this.headerWidget,
    this.title,
    this.titleBuilder,
    this.message,
    this.messageBuilder,
    this.actionLabel,
    this.actionUri,
  });

  /// Resolves the full-screen background [BoxDecoration] for this style, falling
  /// back to [fallbackColor] when no background override is configured.
  BoxDecoration resolveBackgroundDecoration(Color fallbackColor) {
    if (backgroundGradient != null) {
      return BoxDecoration(gradient: backgroundGradient);
    }

    final colors = backgroundColors;
    if (colors != null && colors.isNotEmpty) {
      if (colors.length == 1) {
        return BoxDecoration(color: colors.first);
      }

      if (hardColorBands && gradientStops == null) {
        final n = colors.length;
        final expandedColors = <Color>[];
        final expandedStops = <double>[];
        for (var i = 0; i < n; i++) {
          final start = i == 0 ? 0.0 : i / n;
          final end = i == n - 1 ? 1.0 : (i + 1) / n;
          expandedColors
            ..add(colors[i])
            ..add(colors[i]);
          expandedStops
            ..add(start)
            ..add(end);
        }
        return BoxDecoration(
          gradient: LinearGradient(
            begin: gradientBegin,
            end: gradientEnd,
            colors: expandedColors,
            stops: expandedStops,
          ),
        );
      }

      return BoxDecoration(
        gradient: LinearGradient(
          begin: gradientBegin,
          end: gradientEnd,
          colors: colors,
          stops: gradientStops,
        ),
      );
    }

    return BoxDecoration(color: backgroundColor ?? fallbackColor);
  }
}

/// Configuration for [M3xGeofence.check] and [M3xGeofenceGuard].
@immutable
class M3xGeofenceConfig {
  /// Default English copy keyed by translation key.
  static const Map<String, String> defaultStrings = {
    'geofence_blocked_title': 'Unavailable in Your Region',
    'geofence_blocked_message':
        'This application is not available in your current country or region.',
    'geofence_blocked_learn_more': 'Learn more',
  };

  /// Set of ISO 3166-1 alpha-2 country codes to block (e.g. `const {'RU'}`).
  final Set<String> blockedCountries;

  /// Whether to check the SIM card country ISO code.
  final bool checkSimCountry;

  /// Whether to check the cellular network operator country ISO code.
  final bool checkNetworkCountry;

  /// Whether to check the device locale country code (never language).
  final bool checkLocaleCountry;

  /// When `true` and [checkLocaleCountry] is `true`, a blocked `localeCountry`
  /// (e.g. `ru_RU` -> `RU`) still triggers a block
  /// (`matchedBy: M3xGeofenceSignalSource.localeCountry`) even if a non-blocked
  /// SIM/network is present (while `ru_UA` -> `UA` is still never blocked).
  final bool strictLocaleCountry;

  /// Whether to check the device IANA timezone against known country zones.
  final bool checkTimeZone;

  /// Optional additional or overriding country-to-timezone mappings.
  final Map<String, Set<String>>? customCountryTimeZones;

  /// Optional translator function (e.g. `m3x_dict` lookup) for default UI copy keys:
  /// `geofence_blocked_title`, `geofence_blocked_message`, `geofence_blocked_learn_more`.
  final String Function(String key)? translator;

  /// Optional per-country visual and copy overrides keyed by ISO 3166-1 alpha-2 code.
  final Map<String, M3xGeofenceCountryStyle> countryStyles;

  /// Optional callback invoked when [M3xGeofence.check] evaluates to blocked.
  final void Function(M3xGeofenceResult result)? onBlocked;

  const M3xGeofenceConfig({
    required this.blockedCountries,
    this.checkSimCountry = true,
    this.checkNetworkCountry = true,
    this.checkLocaleCountry = true,
    this.strictLocaleCountry = false,
    this.checkTimeZone = true,
    this.customCountryTimeZones,
    this.translator,
    this.countryStyles = const {},
    this.onBlocked,
  });

  /// Resolves a translation [key] using [translator] if provided, falling back to
  /// built-in English strings.
  String translate(String key) {
    final translated = translator?.call(key);
    if (translated != null && translated.isNotEmpty) {
      return translated;
    }
    return defaultStrings[key] ?? key;
  }

  /// Looks up a [M3xGeofenceCountryStyle] for [countryCode] (case-insensitive).
  M3xGeofenceCountryStyle? styleForCountry(String? countryCode) {
    if (countryCode == null || countryCode.trim().isEmpty) return null;
    final normalized = countryCode.trim().toUpperCase();
    final direct = countryStyles[normalized];
    if (direct != null) return direct;
    for (final entry in countryStyles.entries) {
      if (entry.key.trim().toUpperCase() == normalized) {
        return entry.value;
      }
    }
    return null;
  }
}
