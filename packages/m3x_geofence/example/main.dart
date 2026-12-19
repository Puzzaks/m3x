import 'package:flutter/material.dart';
import 'package:m3x_geofence/m3x_geofence.dart';

void main() {
  runApp(const M3xGeofenceExampleApp());
}

class M3xGeofenceExampleApp extends StatelessWidget {
  const M3xGeofenceExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = M3xGeofenceConfig(
      blockedCountries: const {'RU'},
      countryStyles: {
        'RU': M3xGeofenceCountryStyle(
          title: 'Service Unavailable',
          message: 'This application is not available in your region.',
          actionLabel: 'Learn more',
          actionUri: Uri.parse('https://puzzak.page'),
        ),
      },
    );

    return MaterialApp(
      title: 'm3x_geofence Example',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: M3xGeofenceGuard(
        config: config,
        child: const Scaffold(
          body: Center(
            child: Text('Access allowed'),
          ),
        ),
      ),
    );
  }
}
