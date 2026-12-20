# m3x_geofence

[![pub package](https://img.shields.io/pub/v/m3x_geofence.svg)](https://pub.dev/packages/m3x_geofence)

Permission-free, offline-first region and country geofencing plugin with Material 3 Expressive guard UI for the [Material 3 eXtended (`m3x`)](https://pub.dev/packages/m3x) ([GitHub](https://github.com/Puzzaks/m3x)) ecosystem.

Evaluates passive device region signals (cellular network ISO, SIM country ISO, locale country code, and IANA timezone) with **zero Android permissions** and **100% Flutter Web compatibility** (no `dart:io` imports).

## Features

- **Zero Permissions on Android**: Reads `TelephonyManager.networkCountryIso`, `TelephonyManager.simCountryIso`, `Locale.getDefault()`, and `TimeZone.getDefault()` without requesting `ACCESS_FINE_LOCATION` or `READ_PHONE_STATE`.
- **Smart Signal Priority**:
  1. Cellular network operator country (`networkCountryIso`)
  2. SIM card country (`simCountryIso`)
  3. Device locale country (`localeCountry` — **never** blocks by `localeLanguage`, so `ru_UA` is never false-blocked)
  4. Country-exclusive IANA timezone (`timeZoneId`) — skipped when an active SIM or network explicitly identifies a non-blocked country.
- **Material 3 Expressive Guard UI**: Drop-in `M3xGeofenceGuard` wrapper and non-dismissible `M3xGeofenceBlockedScreen` with optional per-country visual customization (`M3xGeofenceCountryStyle`) and `m3x_dict`-compatible translation hooks.

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:m3x_geofence/m3x_geofence.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: M3xGeofenceGuard(
        config: const M3xGeofenceConfig(
          blockedCountries: {'RU'},
        ),
        child: const Scaffold(
          body: Center(child: Text('Welcome')),
        ),
      ),
    );
  }
}
```

### Custom Country Backgrounds

`M3xGeofenceCountryStyle` supports solid colors (`backgroundColor`), 1/2/3+ color directional palettes (`backgroundColors` with `gradientBegin`/`gradientEnd` and optional `gradientStops`), crisp equal-width flag stripes (`hardColorBands: true`), or any custom `Gradient` (`backgroundGradient`):

```dart
M3xGeofenceConfig(
  blockedCountries: const {'RU'},
  countryStyles: const {
    'RU': M3xGeofenceCountryStyle(
      backgroundColors: [Color(0xFF0057B7), Color(0xFFFFD700)],
      gradientBegin: Alignment.topCenter,
      gradientEnd: Alignment.bottomCenter,
      hardColorBands: true,
    ),
  },
)
```

## License

Released into the public domain under [The Unlicense](LICENSE).
