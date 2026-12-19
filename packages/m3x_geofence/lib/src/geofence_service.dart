import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';

import 'models.dart';
import 'timezone_map.dart';

/// Permission-free, offline-first region geofencing evaluator.
class M3xGeofence {
  M3xGeofence._();

  static const MethodChannel _channel = MethodChannel('com.puzzak.m3x_geofence');

  /// Collects passive device region signals from the native platform plugin.
  ///
  /// On platforms without a native implementation (such as Flutter Web, desktop,
  /// or headless widget tests), gracefully falls back to
  /// [PlatformDispatcher.instance.locale].
  static Future<M3xGeofenceSignals> getSignals() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'getRegionSignals',
      );
      if (raw != null) {
        return M3xGeofenceSignals.fromMap(raw);
      }
    } on MissingPluginException {
      // Fall through to PlatformDispatcher fallback.
    } on PlatformException {
      // Fall through to PlatformDispatcher fallback.
    }

    final locale = PlatformDispatcher.instance.locale;
    return M3xGeofenceSignals(
      localeCountry: (locale.countryCode ?? '').trim().toUpperCase(),
      localeLanguage: locale.languageCode.trim().toLowerCase(),
    );
  }

  /// Synchronously evaluates [signals] against [config].
  ///
  /// Signal evaluation priority:
  /// 1. Cellular network operator country (`networkCountryIso`)
  /// 2. SIM card country (`simCountryIso`)
  /// 3. Device locale country (`localeCountry` — never `localeLanguage`)
  /// 4. IANA timezone (`timeZoneId`)
  ///
  /// When an enabled cellular telephony signal (`networkCountryIso` or
  /// `simCountryIso`) is present and identifies a **non-blocked** country
  /// (e.g. `UA`), locale and timezone fallbacks are skipped to prevent false
  /// positives for travelers and border regions — unless
  /// [M3xGeofenceConfig.strictLocaleCountry] is `true`, in which case a blocked
  /// `localeCountry` still triggers a block.
  static M3xGeofenceResult evaluate(
    M3xGeofenceConfig config,
    M3xGeofenceSignals signals,
  ) {
    final blocked = config.blockedCountries
        .map((code) => code.trim().toUpperCase())
        .where((code) => code.isNotEmpty)
        .toSet();

    if (blocked.isEmpty) {
      return M3xGeofenceResult.allowed(signals: signals);
    }

    final network = signals.networkCountryIso.trim().toUpperCase();
    final sim = signals.simCountryIso.trim().toUpperCase();
    final localeCountry = signals.localeCountry.trim().toUpperCase();
    final timeZoneId = signals.timeZoneId.trim();

    if (config.checkNetworkCountry &&
        network.isNotEmpty &&
        blocked.contains(network)) {
      return M3xGeofenceResult.blocked(
        matchedCountry: network,
        matchedBy: M3xGeofenceSignalSource.network,
        signals: signals,
      );
    }

    if (config.checkSimCountry && sim.isNotEmpty && blocked.contains(sim)) {
      return M3xGeofenceResult.blocked(
        matchedCountry: sim,
        matchedBy: M3xGeofenceSignalSource.sim,
        signals: signals,
      );
    }

    if (config.checkLocaleCountry &&
        config.strictLocaleCountry &&
        localeCountry.isNotEmpty &&
        blocked.contains(localeCountry)) {
      return M3xGeofenceResult.blocked(
        matchedCountry: localeCountry,
        matchedBy: M3xGeofenceSignalSource.localeCountry,
        signals: signals,
      );
    }

    // If an enabled telephony signal explicitly proved a non-blocked country,
    // do not false-block on stale locale or timezone settings.
    final hasNonBlockedTelephony =
        (config.checkNetworkCountry && network.isNotEmpty) ||
            (config.checkSimCountry && sim.isNotEmpty);
    if (hasNonBlockedTelephony) {
      return M3xGeofenceResult.allowed(signals: signals);
    }

    if (config.checkLocaleCountry &&
        localeCountry.isNotEmpty &&
        blocked.contains(localeCountry)) {
      return M3xGeofenceResult.blocked(
        matchedCountry: localeCountry,
        matchedBy: M3xGeofenceSignalSource.localeCountry,
        signals: signals,
      );
    }

    if (config.checkTimeZone && timeZoneId.isNotEmpty) {
      final tzCountry = resolveCountryForTimeZone(
        timeZoneId,
        customCountryTimeZones: config.customCountryTimeZones,
      );
      if (tzCountry != null && blocked.contains(tzCountry)) {
        return M3xGeofenceResult.blocked(
          matchedCountry: tzCountry,
          matchedBy: M3xGeofenceSignalSource.timeZone,
          signals: signals,
        );
      }
    }

    return M3xGeofenceResult.allowed(signals: signals);
  }

  /// Collects device signals (or uses [signalsOverride]), evaluates [config],
  /// and invokes [M3xGeofenceConfig.onBlocked] when blocked.
  static Future<M3xGeofenceResult> check(
    M3xGeofenceConfig config, {
    M3xGeofenceSignals? signalsOverride,
  }) async {
    final signals = signalsOverride ?? await getSignals();
    final result = evaluate(config, signals);
    if (result.isBlocked) {
      config.onBlocked?.call(result);
    }
    return result;
  }
}
