# Changelog

## 0.0.4

- Upgraded `flutter_lints` to `^6.0.0` and tightened internal `m3x_core` (`^0.0.3`) and `m3x_dict` (`^0.0.4`) lower bounds.

## 0.0.3

- Added runnable `example/main.dart`, `pub.dev` package links, and Flutter 3.50 static analysis compatibility for 160/160 pub points.

## 0.0.2

- Standardized documentation and metadata to Material 3 eXtended (m3x) branding with independence disclaimer.

## 0.0.1

- Initial release of `m3x_storage` opinionated Hive persistence middleware.
- Provides type-safe primitives (`getString`, `setString`, `getBool`, `setBool`, `getInt`, `setInt`, `getDouble`, `setDouble`, `remove`, `delete`, `containsKey`, `clear`, `getAll`).
- Implements domain-specific chat message caching (`saveChatMessage`, `getChatMessages`, `clearChat`).
- Implements `asDictionaryStorage()` zero-overhead adapter for `m3x_dict` localization.
