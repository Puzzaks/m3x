import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';

/// Full-screen, non-dismissible Material 3 Expressive screen shown when a
/// device is blocked by [M3xGeofenceGuard].
class M3xGeofenceBlockedScreen extends StatelessWidget {
  /// The geofence evaluation result that triggered this screen.
  final M3xGeofenceResult result;

  /// Active geofence configuration providing default translations and optional
  /// per-country visual styles.
  final M3xGeofenceConfig config;

  const M3xGeofenceBlockedScreen({
    super.key,
    required this.result,
    required this.config,
  });

  Future<void> _launchActionUri(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final style = config.styleForCountry(result.matchedCountry);
    final baseTheme = Theme.of(context);
    final effectiveTheme = style?.colorScheme != null
        ? baseTheme.copyWith(colorScheme: style!.colorScheme)
        : baseTheme;
    final colorScheme = effectiveTheme.colorScheme;
    final accentColor = style?.accentColor ?? colorScheme.primary;
    final fallbackBackgroundColor = colorScheme.surfaceContainerLowest;
    final backgroundDecoration =
        style?.resolveBackgroundDecoration(fallbackBackgroundColor) ??
            BoxDecoration(color: fallbackBackgroundColor);

    final title = style?.titleBuilder?.call(result) ??
        style?.title ??
        config.translate('geofence_blocked_title');
    final message = style?.messageBuilder?.call(result) ??
        style?.message ??
        config.translate('geofence_blocked_message');
    final actionUri = style?.actionUri;
    final actionLabel =
        style?.actionLabel ?? config.translate('geofence_blocked_learn_more');
    final regionCode = result.matchedCountry?.trim().toUpperCase();

    return PopScope(
      canPop: false,
      child: Theme(
        data: effectiveTheme,
        child: DecoratedBox(
          decoration: backgroundDecoration,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (style?.topWidget != null) ...[
                          style!.topWidget!,
                          const SizedBox(height: 20),
                        ],
                        Card(
                      elevation: 2,
                      shadowColor: colorScheme.shadow.withValues(alpha: 0.18),
                      color: colorScheme.surfaceContainerHigh
                          .withValues(alpha: 0.92),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 36,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            style?.headerWidget ??
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.public_off_rounded,
                                    size: 36,
                                    color: accentColor,
                                  ),
                                ),
                            const SizedBox(height: 24),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: effectiveTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style:
                                  effectiveTheme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                            if (actionUri != null) ...[
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: () => _launchActionUri(actionUri),
                                style: style?.accentColor != null
                                    ? FilledButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor:
                                            ThemeData.estimateBrightnessForColor(
                                                      accentColor,
                                                    ) ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : Colors.black,
                                      )
                                    : null,
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: Text(actionLabel),
                              ),
                            ],
                            if (regionCode != null && regionCode.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              Text(
                                regionCode,
                                style: effectiveTheme.textTheme.labelSmall
                                    ?.copyWith(
                                  color: colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.72),
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
