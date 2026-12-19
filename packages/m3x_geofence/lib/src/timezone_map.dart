/// Default mapping of ISO 3166-1 alpha-2 country codes to country-exclusive
/// IANA timezone identifiers.
///
/// Only internationally recognized, country-exclusive IANA zones are included.
/// Disputed or non-exclusive zones (such as `Europe/Kyiv` and
/// `Europe/Simferopol`) are intentionally never mapped to `RU`.
const Map<String, Set<String>> kDefaultCountryTimeZones = {
  'RU': {
    'Europe/Moscow',
    'Europe/Kaliningrad',
    'Europe/Samara',
    'Europe/Volgograd',
    'Europe/Saratov',
    'Europe/Astrakhan',
    'Europe/Ulyanovsk',
    'Europe/Kirov',
    'Asia/Yekaterinburg',
    'Asia/Omsk',
    'Asia/Novosibirsk',
    'Asia/Barnaul',
    'Asia/Tomsk',
    'Asia/Novokuznetsk',
    'Asia/Krasnoyarsk',
    'Asia/Irkutsk',
    'Asia/Chita',
    'Asia/Yakutsk',
    'Asia/Khandyga',
    'Asia/Vladivostok',
    'Asia/Ust-Nera',
    'Asia/Magadan',
    'Asia/Sakhalin',
    'Asia/Srednekolymsk',
    'Asia/Kamchatka',
    'Asia/Anadyr',
  },
};

/// Resolves an IANA [timeZoneId] to an uppercase ISO 3166-1 alpha-2 country code.
///
/// Checks [customCountryTimeZones] first when provided, then falls back to
/// [kDefaultCountryTimeZones]. Returns `null` if no mapping matches.
String? resolveCountryForTimeZone(
  String timeZoneId, {
  Map<String, Set<String>>? customCountryTimeZones,
}) {
  final normalizedTz = timeZoneId.trim();
  if (normalizedTz.isEmpty) return null;

  if (customCountryTimeZones != null) {
    for (final entry in customCountryTimeZones.entries) {
      if (entry.value.contains(normalizedTz)) {
        return entry.key.trim().toUpperCase();
      }
    }
  }

  for (final entry in kDefaultCountryTimeZones.entries) {
    if (entry.value.contains(normalizedTz)) {
      return entry.key.trim().toUpperCase();
    }
  }

  return null;
}
