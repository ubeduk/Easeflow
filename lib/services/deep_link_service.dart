import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../presentation/screens/resetpasswordscreen.dart';



class DeepLinkService {
  DeepLinkService._();

  static final DeepLinkService instance =
  DeepLinkService._();

  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _subscription;

  GlobalKey<NavigatorState>?
  _navigatorKey;

  Uri? _pendingUri;

  String? _lastHandledUri;

  bool _initialized = false;

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> initialize(
      GlobalKey<NavigatorState> navigatorKey,
      ) async {
    if (_initialized) {
      return;
    }

    _initialized = true;

    _navigatorKey = navigatorKey;

    // Listen for links while the app is running.
    _subscription =
        _appLinks.uriLinkStream.listen(
              (Uri uri) {
            debugPrint(
              '🔗 Incoming URI: $uri',
            );

            _processUri(uri);
          },
          onError: (Object error) {
            debugPrint(
              '❌ Deep-link stream error: $error',
            );
          },
        );

    // Get link that launched a cold app.
    try {
      final Uri? initialUri =
      await _appLinks.getInitialLink();

      if (initialUri != null) {
        debugPrint(
          '🔗 Initial URI: $initialUri',
        );

        _processUri(initialUri);
      }
    } catch (e) {
      debugPrint(
        '❌ Initial deep-link error: $e',
      );
    }
  }

  // ============================================================
  // PROCESS URI
  // ============================================================

  void _processUri(Uri uri) {
    // Prevent the same Firebase link being
    // processed twice.
    if (_lastHandledUri == uri.toString()) {
      return;
    }

    final String? mode =
    uri.queryParameters['mode'];

    final String? oobCode =
    uri.queryParameters['oobCode'];

    debugPrint(
      '🔗 mode: $mode',
    );

    debugPrint(
      '🔗 oobCode available: ${oobCode != null}',
    );

    // Only handle password-reset actions.
    if (mode != 'resetPassword') {
      debugPrint(
        'ℹ️ Not a password-reset link.',
      );
      return;
    }

    if (oobCode == null ||
        oobCode.isEmpty) {
      debugPrint(
        '❌ Password reset oobCode missing.',
      );
      return;
    }

    final NavigatorState?
    navigator =
        _navigatorKey?.currentState;

    // If Flutter Navigator isn't ready yet,
    // save the link and process it later.
    if (navigator == null) {
      debugPrint(
        '⏳ Navigator not ready. Saving link.',
      );

      _pendingUri = uri;
      return;
    }

    _lastHandledUri =
        uri.toString();

    navigator.push(
      MaterialPageRoute(
        builder: (_) =>
            ResetPasswordScreen(
              oobCode: oobCode,
            ),
      ),
    );
  }

  // ============================================================
  // PROCESS PENDING LINK
  // ============================================================

  void processPendingLink() {
    final Uri? uri = _pendingUri;

    if (uri == null) {
      return;
    }

    _pendingUri = null;

    _processUri(uri);
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  Future<void> dispose() async {
    await _subscription?.cancel();

    _subscription = null;

    _initialized = false;

    _pendingUri = null;

    _lastHandledUri = null;
  }
}