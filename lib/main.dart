// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'presentation/screens/splash_screen.dart';
// import 'services/notification_service.dart';
//
// // Global dynamic theme tracking state notifier
// final ValueNotifier<ThemeMode> appThemeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);
//
// void main() async {
//   // Ensure Flutter framework widget bindings are completely loaded first
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize the Firebase connection instance behind the scenes
//   await Firebase.initializeApp();
//
//   // Initialize System Push Notifications Service
//   await NotificationService().init();
//
//   // Load saved Dark Mode state from local storage on app startup
//   final prefs = await SharedPreferences.getInstance();
//   final bool isDark = prefs.getBool('isDarkMode') ?? false;
//   appThemeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
//
//   runApp(const EaseFlowApp());
// }
//
// class EaseFlowApp extends StatelessWidget {
//   const EaseFlowApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ValueListenableBuilder<ThemeMode>(
//       valueListenable: appThemeNotifier,
//       builder: (context, currentMode, child) {
//         return MaterialApp(
//           title: 'Easeflow',
//           debugShowCheckedModeBanner: false,
//           themeMode: currentMode,
//           // Global Light Palette setup matching your branding colors
//           theme: ThemeData(
//             useMaterial3: true,
//             brightness: Brightness.light,
//             scaffoldBackgroundColor: const Color(0xFFFAF9FF),
//             colorScheme: ColorScheme.fromSeed(
//               seedColor: const Color(0xFF805253),
//               surface: const Color(0xFFFAF9FF),
//               brightness: Brightness.light,
//             ),
//           ),
//           // Global Dark Palette setup matching theme switches perfectly
//           darkTheme: ThemeData(
//             useMaterial3: true,
//             brightness: Brightness.dark,
//             scaffoldBackgroundColor: const Color(0xFF121214),
//             colorScheme: ColorScheme.fromSeed(
//               seedColor: const Color(0xFF805253),
//               surface: const Color(0xFF1F1F23),
//               brightness: Brightness.dark,
//             ),
//           ),
//           home: const SplashScreen(),
//         );
//       },
//     );
//   }
// }
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:easeflow/presentation/screens/resetpasswordscreen.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';

import 'presentation/screens/splash_screen.dart';
import 'services/notification_service.dart';

// ============================================================
// GLOBAL THEME
// ============================================================

final ValueNotifier<ThemeMode> appThemeNotifier =
ValueNotifier<ThemeMode>(ThemeMode.light);

// ============================================================
// GLOBAL NAVIGATOR
// ============================================================

final GlobalKey<NavigatorState> navigatorKey =
GlobalKey<NavigatorState>();

// ============================================================
// APP LINKS
// ============================================================

final AppLinks _appLinks = AppLinks();

StreamSubscription<Uri>? _deepLinkSubscription;

String? _lastHandledOobCode;

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ============================================================
  // FIREBASE
  // ============================================================
  await Supabase.initialize(
    url: 'https://naxrmnuvtldnaxgcbmar.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5heHJtbnV2dGxkbmF4Z2NibWFyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTEzNzgzMTQsImV4cCI6MjEwNjk1NDMxNH0.h1i0gp_OrSdSNPezSA-IPwFtcWMTsUN940BqB1NYsF0',
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ============================================================
  // FIREBASE APP CHECK
  // ============================================================
  //
  // DEBUG provider:
  // Used for local Flutter development/testing.
  //
  // PRODUCTION:
  // Change to AndroidProvider.playIntegrity
  //

  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );

  await FirebaseAppCheck.instance
      .setTokenAutoRefreshEnabled(true);

  debugPrint(
    '✅ Firebase App Check initialized with Android Debug Provider',
  );

  // ============================================================
  // NOTIFICATIONS
  // ============================================================

  await NotificationService().init();

  // ============================================================
  // THEME
  // ============================================================

  final SharedPreferences prefs =
  await SharedPreferences.getInstance();

  final bool isDark =
      prefs.getBool('isDarkMode') ?? false;

  appThemeNotifier.value =
  isDark ? ThemeMode.dark : ThemeMode.light;

  // ============================================================
  // DEEP LINKS
  // ============================================================

  await _initializeDeepLinks();

  // ============================================================
  // RUN APP
  // ============================================================

  runApp(const EaseFlowApp());
}

// ============================================================
// INITIALIZE DEEP LINKS
// ============================================================

Future<void> _initializeDeepLinks() async {
  // ----------------------------------------------------------
  // APP LINKS STREAM
  // ----------------------------------------------------------

  _deepLinkSubscription =
      _appLinks.uriLinkStream.listen(
            (Uri uri) {
          debugPrint('');
          debugPrint('====================================');
          debugPrint('🔗 DEEP LINK RECEIVED');
          debugPrint('URI: $uri');
          debugPrint('====================================');

          _handleDeepLink(uri);
        },
        onError: (Object error) {
          debugPrint(
            '❌ DEEP LINK STREAM ERROR: $error',
          );
        },
      );

  // ----------------------------------------------------------
  // INITIAL LINK
  // ----------------------------------------------------------

  try {
    final Uri? initialUri =
    await _appLinks.getInitialLink();

    if (initialUri != null) {
      debugPrint('');
      debugPrint('====================================');
      debugPrint('🔗 INITIAL DEEP LINK');
      debugPrint('URI: $initialUri');
      debugPrint('====================================');

      // Wait until MaterialApp is ready.
      WidgetsBinding.instance.addPostFrameCallback(
            (_) {
          _handleDeepLink(initialUri);
        },
      );
    }
  } catch (e) {
    debugPrint(
      '❌ INITIAL DEEP LINK ERROR: $e',
    );
  }
}

// ============================================================
// HANDLE DEEP LINK
// ============================================================

void _handleDeepLink(Uri uri) {
  debugPrint('');
  debugPrint('------------------------------------');
  debugPrint('HANDLING DEEP LINK');
  debugPrint('OUTER URI: $uri');

  Uri actionUri = uri;

  // ==========================================================
  // 1. FIND FIREBASE `link` PARAMETER
  // ==========================================================

  String? firebaseLink =
  uri.queryParameters['link'];

  debugPrint(
    'OUTER LINK PARAMETER: $firebaseLink',
  );

  // ==========================================================
  // 2. DECODE NESTED LINK
  // ==========================================================

  if (firebaseLink != null &&
      firebaseLink.isNotEmpty) {
    String decodedLink = firebaseLink;

    for (int i = 0; i < 3; i++) {
      try {
        final String next =
        Uri.decodeComponent(
          decodedLink,
        );

        if (next == decodedLink) {
          break;
        }

        decodedLink = next;
      } catch (e) {
        debugPrint(
          'Decode attempt ${i + 1} failed: $e',
        );

        break;
      }
    }

    debugPrint(
      'DECODED FIREBASE LINK:',
    );

    debugPrint(
      decodedLink,
    );

    // ========================================================
    // 3. PARSE FIREBASE ACTION URL
    // ========================================================

    try {
      actionUri =
          Uri.parse(decodedLink);

      debugPrint(
        'ACTION URI:',
      );

      debugPrint(
        actionUri.toString(),
      );
    } catch (e) {
      debugPrint(
        '❌ FAILED TO PARSE ACTION URI: $e',
      );
    }
  }

  // ==========================================================
  // 4. EXTRACT FIREBASE PARAMETERS
  // ==========================================================

  String? mode =
  actionUri.queryParameters['mode'];

  String? oobCode =
  actionUri.queryParameters['oobCode'];

  String? continueUrl =
  actionUri.queryParameters['continueUrl'];

  debugPrint(
    'MODE: $mode',
  );

  debugPrint(
    'OOB CODE: $oobCode',
  );

  debugPrint(
    'CONTINUE URL: $continueUrl',
  );

  // ==========================================================
  // 5. EXTRA FALLBACK
  // ==========================================================

  if ((oobCode == null ||
      oobCode.isEmpty) &&
      continueUrl != null &&
      continueUrl.isNotEmpty) {
    try {
      String decodedContinueUrl =
          continueUrl;

      for (int i = 0; i < 3; i++) {
        final String next =
        Uri.decodeComponent(
          decodedContinueUrl,
        );

        if (next ==
            decodedContinueUrl) {
          break;
        }

        decodedContinueUrl = next;
      }

      final Uri nestedUri =
      Uri.parse(
        decodedContinueUrl,
      );

      mode ??=
      nestedUri.queryParameters['mode'];

      oobCode ??=
      nestedUri.queryParameters['oobCode'];

      debugPrint(
        'FALLBACK CONTINUE URI:',
      );

      debugPrint(
        nestedUri.toString(),
      );

      debugPrint(
        'FALLBACK MODE: $mode',
      );

      debugPrint(
        'FALLBACK OOB CODE: $oobCode',
      );
    } catch (e) {
      debugPrint(
        '❌ CONTINUE URL PARSE ERROR: $e',
      );
    }
  }

  // ==========================================================
  // 6. PASSWORD RESET
  // ==========================================================

  if (mode == 'resetPassword' &&
      oobCode != null &&
      oobCode.isNotEmpty) {
    debugPrint('');
    debugPrint(
      '✅ PASSWORD RESET LINK DETECTED',
    );

    debugPrint(
      'Opening ResetPasswordScreen...',
    );

    _openResetPasswordScreen(
      oobCode,
    );

    return;
  }

  // ==========================================================
  // 7. NOT A RESET LINK
  // ==========================================================

  debugPrint('');

  debugPrint(
    '❌ This is not a password reset link.',
  );

  debugPrint(
    '------------------------------------',
  );
}

// ============================================================
// OPEN RESET PASSWORD SCREEN
// ============================================================

void _openResetPasswordScreen(
    String oobCode,
    ) {
  // ----------------------------------------------------------
  // DUPLICATE LINK PROTECTION
  // ----------------------------------------------------------

  if (_lastHandledOobCode == oobCode) {
    debugPrint(
      '⚠️ Same reset link already handled.',
    );

    return;
  }

  // ----------------------------------------------------------
  // NAVIGATOR
  // ----------------------------------------------------------

  final NavigatorState? navigator =
      navigatorKey.currentState;

  if (navigator == null) {
    debugPrint(
      '⏳ Navigator not ready. Retrying...',
    );

    Future.delayed(
      const Duration(
        milliseconds: 500,
      ),
          () {
        _openResetPasswordScreen(
          oobCode,
        );
      },
    );

    return;
  }

  // Mark as handled only once navigator exists.
  _lastHandledOobCode =
      oobCode;

  debugPrint(
    '🚀 NAVIGATING TO RESET PASSWORD SCREEN',
  );

  // ----------------------------------------------------------
  // OPEN RESET PASSWORD SCREEN
  // ----------------------------------------------------------

  navigator.pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) =>
          ResetPasswordScreen(
            oobCode: oobCode,
          ),
    ),
        (route) => false,
  );
}

// ============================================================
// EASEFLOW APP
// ============================================================

class EaseFlowApp extends StatelessWidget {
  const EaseFlowApp({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable:
      appThemeNotifier,
      builder: (
          context,
          currentMode,
          child,
          ) {
        return MaterialApp(
          // --------------------------------------------------
          // NAVIGATOR
          // --------------------------------------------------

          navigatorKey:
          navigatorKey,

          // --------------------------------------------------
          // BASIC
          // --------------------------------------------------

          title: 'EaseFlow',

          debugShowCheckedModeBanner:
          false,

          themeMode:
          currentMode,

          // --------------------------------------------------
          // LIGHT THEME
          // --------------------------------------------------

          theme: ThemeData(
            useMaterial3: true,
            brightness:
            Brightness.light,

            scaffoldBackgroundColor:
            const Color(
              0xFFFAF9FF,
            ),

            colorScheme:
            ColorScheme.fromSeed(
              seedColor:
              const Color(
                0xFF805253,
              ),
              surface:
              const Color(
                0xFFFAF9FF,
              ),
              brightness:
              Brightness.light,
            ),
          ),

          // --------------------------------------------------
          // DARK THEME
          // --------------------------------------------------

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness:
            Brightness.dark,

            scaffoldBackgroundColor:
            const Color(
              0xFF121214,
            ),

            colorScheme:
            ColorScheme.fromSeed(
              seedColor:
              const Color(
                0xFF805253,
              ),
              surface:
              const Color(
                0xFF1F1F23,
              ),
              brightness:
              Brightness.dark,
            ),
          ),

          // --------------------------------------------------
          // APP ENTRY
          // --------------------------------------------------

          home:
          const SplashScreen(),
        );
      },
    );
  }
}