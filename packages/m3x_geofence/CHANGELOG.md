# Changelog

## 0.1.0

- Initial release of `m3x_geofence`.
- Added permission-free Android plugin (`M3xGeofencePlugin`) exposing `getRegionSignals` over the `com.puzzak.m3x_geofence` MethodChannel with zero manifest permissions.
- Added web-safe `M3xGeofence` evaluation service with priority ordering (`network` -> `sim` -> `localeCountry` -> `timeZone`), authoritative non-blocked telephony protection, and `PlatformDispatcher` fallback.
- Added `kDefaultCountryTimeZones` and `resolveCountryForTimeZone` with country-exclusive IANA timezone mappings.
- Added Material 3 Expressive `M3xGeofenceBlockedScreen` and 1-line `M3xGeofenceGuard` wrapper with per-country `M3xGeofenceCountryStyle` overrides and `url_launcher` action button support.
