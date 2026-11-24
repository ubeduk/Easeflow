// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'login_screen.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//         );
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFFAF9FF),
//       body: SafeArea(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // 1. Your Custom App Logo
//               Image.asset(
//                 'assets/images/logo.png', // Corrected filename case
//                 width: 140,
//                 height: 140,
//                 fit: BoxFit.contain,
//                 errorBuilder: (context, error, stackTrace) {
//                   // Secondary attempt if filename is uppercase 'logo.PNG'
//                   return Image.asset(
//                     'assets/images/logo.PNG',
//                     width: 140,
//                     height: 140,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, err, stack) {
//                       return Container(
//                         width: 140,
//                         height: 140,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(48),
//                           boxShadow: [
//                             BoxShadow(
//                               color: const Color(0xFF805253).withOpacity(0.06),
//                               blurRadius: 24,
//                               offset: const Offset(0, 8),
//                             ),
//                           ],
//                         ),
//                         child: const Icon(Icons.broken_image_rounded, size: 40, color: Colors.grey),
//                       );
//                     },
//                   );
//                 },
//               ),
//               const SizedBox(height: 32),
//
//               // 2. Main App Branding Text (Literata Headline Typography)
//               Text(
//                 'Easeflow',
//                 style: GoogleFonts.literata(
//                   textStyle: const TextStyle(
//                     fontFamily: 'serif',
//                     fontSize: 40,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF1A1B20),
//                     letterSpacing: -0.8,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_screen.dart';
// TODO: Update this import to the actual path of MainLayout.

import 'main_layout.dart';

class SplashScreen extends StatefulWidget {
const SplashScreen({super.key});

@override
State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
@override
void initState() {
super.initState();
_checkAuthentication();
}

Future<void> _checkAuthentication() async {
// Keep the splash visible while checking the saved session.
await Future.delayed(const Duration(seconds: 2));

if (!mounted) return;

final user = FirebaseAuth.instance.currentUser;

if (user != null) {
// Returning authenticated user: open the main app.
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (_) =>  MainLayout(),
),
);
} else {
// No authenticated user: open login.
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (_) => const LoginScreen(),
),
);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFFAF9FF),
body: SafeArea(
child: Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Image.asset(
'assets/images/logo.png',
width: 140,
height: 140,
fit: BoxFit.contain,
errorBuilder: (_, __, ___) => Image.asset(
'assets/images/logo.PNG',
width: 140,
height: 140,
fit: BoxFit.contain,
errorBuilder: (_, __, ___) => const Icon(
Icons.broken_image_rounded,
size: 60,
color: Colors.grey,
),
),
),
const SizedBox(height: 32),
Text(
'Easeflow',
style: GoogleFonts.literata(
textStyle: const TextStyle(
fontFamily: 'serif',
fontSize: 40,
fontWeight: FontWeight.w600,
color: Color(0xFF1A1B20),
letterSpacing: -0.8,
),
),
),
],
),
),
),
);
}
}
