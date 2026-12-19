import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3x_geofence/m3x_geofence.dart';

void main() {
  group('M3xGeofence evaluation', () {
    const baseConfig = M3xGeofenceConfig(blockedCountries: {'RU'});

    test('blocks when networkCountryIso is RU with matchedBy network', () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          networkCountryIso: 'RU',
          simCountryIso: 'UA',
          localeCountry: 'UA',
          localeLanguage: 'uk',
          timeZoneId: 'Europe/Kyiv',
        ),
      );

      expect(result.isBlocked, isTrue);
      expect(result.matchedCountry, 'RU');
      expect(result.matchedBy, M3xGeofenceSignalSource.network);
    });

    test('blocks when simCountryIso is RU with matchedBy sim', () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          networkCountryIso: 'PL',
          simCountryIso: 'RU',
          localeCountry: 'PL',
          localeLanguage: 'pl',
          timeZoneId: 'Europe/Warsaw',
        ),
      );

      expect(result.isBlocked, isTrue);
      expect(result.matchedCountry, 'RU');
      expect(result.matchedBy, M3xGeofenceSignalSource.sim);
    });

    test('never blocks ru_UA user with Ukrainian SIM', () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          simCountryIso: 'UA',
          localeLanguage: 'ru',
          localeCountry: 'UA',
          timeZoneId: 'Europe/Kyiv',
        ),
      );

      expect(result.isBlocked, isFalse);
      expect(result.matchedCountry, isNull);
      expect(result.matchedBy, isNull);
    });

    test('does not false-block Ukrainian SIM on a stale Moscow timezone',
        () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          simCountryIso: 'UA',
          localeLanguage: 'ru',
          localeCountry: 'RU',
          timeZoneId: 'Europe/Moscow',
        ),
      );

      expect(result.isBlocked, isFalse);
    });

    test('blocks Wi-Fi tablet when localeCountry is RU', () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          localeCountry: 'RU',
          localeLanguage: 'ru',
          timeZoneId: 'UTC',
        ),
      );

      expect(result.isBlocked, isTrue);
      expect(result.matchedCountry, 'RU');
      expect(result.matchedBy, M3xGeofenceSignalSource.localeCountry);
    });

    test('blocks Wi-Fi tablet when timeZoneId is Europe/Moscow', () async {
      final result = await M3xGeofence.check(
        baseConfig,
        signalsOverride: const M3xGeofenceSignals(
          localeCountry: 'US',
          localeLanguage: 'en',
          timeZoneId: 'Europe/Moscow',
        ),
      );

      expect(result.isBlocked, isTrue);
      expect(result.matchedCountry, 'RU');
      expect(result.matchedBy, M3xGeofenceSignalSource.timeZone);
    });

    test('Europe/Simferopol and Europe/Kyiv are never mapped to RU', () {
      expect(resolveCountryForTimeZone('Europe/Simferopol'), isNull);
      expect(resolveCountryForTimeZone('Europe/Kyiv'), isNull);
      expect(kDefaultCountryTimeZones['RU'], isNot(contains('Europe/Kyiv')));
      expect(
        kDefaultCountryTimeZones['RU'],
        isNot(contains('Europe/Simferopol')),
      );
    });

    test('onBlocked fires once when blocked and never when allowed', () async {
      final blockedEvents = <M3xGeofenceResult>[];
      final config = M3xGeofenceConfig(
        blockedCountries: const {'RU'},
        onBlocked: blockedEvents.add,
      );

      await M3xGeofence.check(
        config,
        signalsOverride: const M3xGeofenceSignals(
          simCountryIso: 'UA',
          localeCountry: 'UA',
          localeLanguage: 'uk',
          timeZoneId: 'Europe/Kyiv',
        ),
      );
      expect(blockedEvents, isEmpty);

      await M3xGeofence.check(
        config,
        signalsOverride: const M3xGeofenceSignals(
          simCountryIso: 'RU',
        ),
      );
      expect(blockedEvents, hasLength(1));
      expect(blockedEvents.single.matchedCountry, 'RU');
      expect(blockedEvents.single.matchedBy, M3xGeofenceSignalSource.sim);
    });
  });

  group('M3xGeofenceBlockedScreen & M3xGeofenceGuard widgets', () {
    testWidgets('M3xGeofenceBlockedScreen renders default title and message',
        (tester) async {
      const config = M3xGeofenceConfig(blockedCountries: {'RU'});
      const result = M3xGeofenceResult.blocked(
        matchedCountry: 'RU',
        matchedBy: M3xGeofenceSignalSource.sim,
        signals: M3xGeofenceSignals(simCountryIso: 'RU'),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: M3xGeofenceBlockedScreen(
            result: result,
            config: config,
          ),
        ),
      );

      expect(find.text('Unavailable in Your Region'), findsOneWidget);
      expect(
        find.text(
          'This application is not available in your current country or region.',
        ),
        findsOneWidget,
      );
      expect(find.text('RU'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets(
        'M3xGeofenceBlockedScreen renders custom M3xGeofenceCountryStyle',
        (tester) async {
      final config = M3xGeofenceConfig(
        blockedCountries: const {'RU'},
        countryStyles: {
          'RU': M3xGeofenceCountryStyle(
            headerWidget: const Icon(Icons.flag_rounded, key: Key('custom_hdr')),
            title: 'Custom Blocked Title',
            message: 'Custom regional notice body.',
            actionLabel: 'Read Statement',
            actionUri: Uri.parse('https://puzzak.page'),
          ),
        },
      );
      const result = M3xGeofenceResult.blocked(
        matchedCountry: 'RU',
        matchedBy: M3xGeofenceSignalSource.network,
        signals: M3xGeofenceSignals(networkCountryIso: 'RU'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: M3xGeofenceBlockedScreen(
            result: result,
            config: config,
          ),
        ),
      );

      expect(find.byKey(const Key('custom_hdr')), findsOneWidget);
      expect(find.text('Custom Blocked Title'), findsOneWidget);
      expect(find.text('Custom regional notice body.'), findsOneWidget);
      expect(find.text('Read Statement'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
    });

    testWidgets(
        'M3xGeofenceGuard renders child when allowed and blocked screen when blocked',
        (tester) async {
      const config = M3xGeofenceConfig(blockedCountries: {'RU'});

      await tester.pumpWidget(
        const MaterialApp(
          home: M3xGeofenceGuard(
            config: config,
            signalsOverride: M3xGeofenceSignals(
              simCountryIso: 'UA',
              localeCountry: 'UA',
              localeLanguage: 'ru',
              timeZoneId: 'Europe/Kyiv',
            ),
            child: Scaffold(body: Text('Allowed App Content')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Allowed App Content'), findsOneWidget);
      expect(find.byType(M3xGeofenceBlockedScreen), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(
          home: M3xGeofenceGuard(
            config: config,
            signalsOverride: M3xGeofenceSignals(
              networkCountryIso: 'RU',
            ),
            child: Scaffold(body: Text('Allowed App Content')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Allowed App Content'), findsNothing);
      expect(find.byType(M3xGeofenceBlockedScreen), findsOneWidget);
      expect(find.text('Unavailable in Your Region'), findsOneWidget);
    });
  });
}
