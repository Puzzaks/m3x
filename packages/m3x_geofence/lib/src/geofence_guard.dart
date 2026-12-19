import 'package:flutter/material.dart';

import 'blocked_screen.dart';
import 'geofence_service.dart';
import 'models.dart';

/// A lightweight wrapper widget that runs [M3xGeofence.check] when [enabled]
/// is `true` and replaces [child] with [M3xGeofenceBlockedScreen] if blocked.
class M3xGeofenceGuard extends StatefulWidget {
  /// Geofence configuration specifying blocked countries and optional styles.
  final M3xGeofenceConfig config;

  /// Normal application subtree rendered when access is allowed or [enabled] is `false`.
  final Widget child;

  /// Whether geofence enforcement is currently active.
  ///
  /// Set to `false` during onboarding or splash screens and flip to `true`
  /// once enforcement should begin.
  final bool enabled;

  /// Optional explicit signals override (useful for tests and previews).
  final M3xGeofenceSignals? signalsOverride;

  /// Optional custom builder for the blocked UI. Defaults to [M3xGeofenceBlockedScreen].
  final Widget Function(BuildContext context, M3xGeofenceResult result)?
      blockedBuilder;

  const M3xGeofenceGuard({
    super.key,
    required this.config,
    required this.child,
    this.enabled = true,
    this.signalsOverride,
    this.blockedBuilder,
  });

  @override
  State<M3xGeofenceGuard> createState() => _M3xGeofenceGuardState();
}

class _M3xGeofenceGuardState extends State<M3xGeofenceGuard> {
  M3xGeofenceResult? _result;
  int _checkGeneration = 0;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _runCheck();
    }
  }

  @override
  void didUpdateWidget(covariant M3xGeofenceGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      if (_result != null) {
        setState(() {
          _result = null;
        });
      }
      return;
    }

    final shouldRecheck = !oldWidget.enabled ||
        widget.signalsOverride != oldWidget.signalsOverride ||
        widget.config != oldWidget.config;
    if (shouldRecheck) {
      _runCheck();
    }
  }

  Future<void> _runCheck() async {
    final generation = ++_checkGeneration;
    final result = await M3xGeofence.check(
      widget.config,
      signalsOverride: widget.signalsOverride,
    );
    if (!mounted || generation != _checkGeneration || !widget.enabled) {
      return;
    }
    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (widget.enabled && result != null && result.isBlocked) {
      return widget.blockedBuilder?.call(context, result) ??
          M3xGeofenceBlockedScreen(
            result: result,
            config: widget.config,
          );
    }
    return widget.child;
  }
}
