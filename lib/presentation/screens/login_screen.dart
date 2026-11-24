// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'onboarding_details_screen.dart'; // Connected to our next screen destination
// import 'home_screen.dart'; // Added dependency import to check profile bypass route
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _fullNameController = TextEditingController();
//   final _mobileController = TextEditingController();
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     // Check if user is already authenticated to handle silent auto-login persistence bypass
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (FirebaseAuth.instance.currentUser != null) {
//         setState(() => _isLoading = true);
//         try {
//           final QuerySnapshot query = await FirebaseFirestore.instance.collection('users').get();
//           String? matchedDocId;
//           bool hasProfile = false;
//
//           for (var doc in query.docs) {
//             final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
//             if (data['auth'] != null && data['auth']['authenticated'] == true) {
//               matchedDocId = doc.id;
//               hasProfile = data.containsKey('profile');
//               break;
//             }
//           }
//
//           if (mounted) {
//             if (matchedDocId != null && hasProfile) {
//               Navigator.of(context).pushReplacement(
//                 MaterialPageRoute(builder: (context) => const HomeScreen()),
//               );
//             } else {
//               Navigator.of(context).pushReplacement(
//                 MaterialPageRoute(builder: (context) => const OnboardingDetailsScreen()),
//               );
//             }
//           }
//         } catch (e) {
//           debugPrint("Bypass query error: $e");
//         } finally {
//           if (mounted) setState(() => _isLoading = false);
//         }
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _fullNameController.dispose();
//     _mobileController.dispose();
//     super.dispose();
//   }
//
//   // Simplified custom authentication pipeline using only Name and Phone number rules
//   Future<void> _handleSimplifiedAuthentication() async {
//     final String rawPhone = _mobileController.text.trim();
//     final String fullName = _fullNameController.text.trim();
//
//     if (rawPhone.isEmpty || fullName.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please fill in both name and mobile details.', style: GoogleFonts.plusJakartaSans())),
//       );
//       return;
//     }
//
//     // Standardize input values to +91 country requirements cleanly
//     String formattedPhone = rawPhone;
//     if (!formattedPhone.startsWith('+91')) {
//       if (formattedPhone.startsWith('91') && formattedPhone.length > 10) {
//         formattedPhone = '+$formattedPhone';
//       } else {
//         formattedPhone = '+91$formattedPhone';
//       }
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final DocumentReference userDoc = FirebaseFirestore.instance.collection('users').doc(formattedPhone);
//       final DocumentSnapshot docSnapshot = await userDoc.get();
//       bool profileCompleted = false;
//
//       if (!docSnapshot.exists) {
//         // Initial create routine using the verified phone number string directly as the unique Document ID
//         await userDoc.set({
//           'auth': {
//             'name': fullName,
//             'phone': formattedPhone,
//             'createdAt': FieldValue.serverTimestamp(),
//             'lastLogin': FieldValue.serverTimestamp(),
//             'authenticated': true,
//           }
//         }, SetOptions(merge: true));
//       } else {
//         final Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
//         profileCompleted = data.containsKey('profile');
//         // Log timestamps for returning profiles matching the current mobile string criteria
//         await userDoc.set({
//           'auth': {
//             'name': fullName, // Keep name synchronized if user alters text entry updates
//             'lastLogin': FieldValue.serverTimestamp(),
//             'authenticated': true,
//           }
//         }, SetOptions(merge: true));
//       }
//
//       // Establish local context token mapping using anonymous fallback session management rules
//       if (FirebaseAuth.instance.currentUser == null) {
//         await FirebaseAuth.instance.signInAnonymously();
//       }
//
//       if (mounted) {
//         if (profileCompleted) {
//           Navigator.of(context).pushReplacement(
//             MaterialPageRoute(builder: (context) => const HomeScreen()),
//           );
//         } else {
//           Navigator.of(context).pushReplacement(
//             MaterialPageRoute(builder: (context) => const OnboardingDetailsScreen()),
//           );
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString().replaceAll('Exception:', ''), style: GoogleFonts.plusJakartaSans())),
//       );
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFFAF9FF), // Surface Blush
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 48),
//
//               // Welcome Header Section
//               Text(
//                 "Let's Get Started",
//                 style: GoogleFonts.literata(
//                   fontSize: 32,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1A1B20),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Sign in to continue your wellness journey',
//                 style: GoogleFonts.plusJakartaSans(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w400,
//                   color: const Color(0xFF544242).withOpacity(0.7),
//                 ),
//               ),
//
//               const SizedBox(height: 48),
//
//               // Full Name Input Field
//               Text(
//                 'Full Name',
//                 style: GoogleFonts.plusJakartaSans(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1A1B20),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _fullNameController,
//                 keyboardType: TextInputType.name,
//                 decoration: InputDecoration(
//                   hintText: 'John Doe',
//                   hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF9295AB)),
//                   filled: true,
//                   fillColor: Colors.white,
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFFDAC1C0), width: 1),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFFE2E2E8), width: 1),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFF805253), width: 1.5),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//
//               // Mobile Number Input Field
//               Text(
//                 'Mobile Number',
//                 style: GoogleFonts.plusJakartaSans(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1A1B20),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _mobileController,
//                 keyboardType: TextInputType.phone,
//                 decoration: InputDecoration(
//                   hintText: '+91 98765 43210',
//                   hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF9295AB)),
//                   filled: true,
//                   fillColor: Colors.white,
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFFDAC1C0), width: 1),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFFE2E2E8), width: 1),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(9999),
//                     borderSide: const BorderSide(color: Color(0xFF805253), width: 1.5),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 40),
//
//               // Primary Pill Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _handleSimplifiedAuthentication,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF805253),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(9999),
//                     ),
//                     elevation: 0,
//                   ),
//                   child: _isLoading
//                     ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
//                     : Text(
//                         'Sign In',
//                         style: GoogleFonts.plusJakartaSans(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // import 'package:flutter/material.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// //
// // import 'onboarding_details_screen.dart';
// // import 'home_screen.dart';
// //
// // class LoginScreen extends StatefulWidget {
// //   const LoginScreen({super.key});
// //
// //   @override
// //   State<LoginScreen> createState() => _LoginScreenState();
// // }
// //
// // class _LoginScreenState extends State<LoginScreen> {
// //   final _fullNameController = TextEditingController();
// //
// //   bool _isLoading = false;
// //
// //   // DEVELOPMENT ONLY
// //   static const bool bypassPhoneNumber = true;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       _checkExistingSession();
// //     });
// //   }
// //
// //   Future<void> _checkExistingSession() async {
// //     if (!mounted) return;
// //
// //     final user = FirebaseAuth.instance.currentUser;
// //
// //     if (user != null) {
// //       // Already authenticated.
// //       await _openUserFlow();
// //     }
// //   }
// //
// //   Future<void> _login() async {
// //     final fullName = _fullNameController.text.trim();
// //
// //     if (fullName.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text(
// //             'Please enter your name.',
// //             style: GoogleFonts.plusJakartaSans(),
// //           ),
// //         ),
// //       );
// //       return;
// //     }
// //
// //     setState(() {
// //       _isLoading = true;
// //     });
// //
// //     try {
// //       /*
// //        * DEVELOPMENT LOGIN
// //        *
// //        * No real phone number is required.
// //        * Firebase Anonymous Authentication creates the session.
// //        */
// //
// //       UserCredential credential;
// //
// //       if (FirebaseAuth.instance.currentUser == null) {
// //         credential = await FirebaseAuth.instance.signInAnonymously();
// //       } else {
// //         if (FirebaseAuth.instance.currentUser == null) {
// //           await FirebaseAuth.instance.signInAnonymously();
// //         }
// //
// //         final user = FirebaseAuth.instance.currentUser;
// //
// //         if (user == null) {
// //           throw Exception('Unable to create Firebase session.');
// //         }
// //       }
// //       final user = FirebaseAuth.instance.currentUser;
// //
// //       if (user == null) {
// //         throw Exception('Unable to create Firebase session.');
// //       }
// //
// //       /*
// //        * Use Firebase UID as the Firestore document ID.
// //        *
// //        * This is much safer than using a fake phone number as
// //        * the document ID.
// //        */
// //       final userDoc = FirebaseFirestore.instance
// //           .collection('users')
// //           .doc(user.uid);
// //
// //       final snapshot = await userDoc.get();
// //
// //       bool profileCompleted = false;
// //
// //       if (snapshot.exists) {
// //         final data = snapshot.data();
// //
// //         if (data != null) {
// //           profileCompleted = data.containsKey('profile');
// //         }
// //
// //         await userDoc.set(
// //           {
// //             'auth': {
// //               'name': fullName,
// //               'uid': user.uid,
// //               'authenticated': true,
// //               'anonymous': true,
// //               'lastLogin': FieldValue.serverTimestamp(),
// //             },
// //           },
// //           SetOptions(merge: true),
// //         );
// //       } else {
// //         await userDoc.set({
// //           'auth': {
// //             'name': fullName,
// //             'uid': user.uid,
// //             'authenticated': true,
// //             'anonymous': true,
// //             'createdAt': FieldValue.serverTimestamp(),
// //             'lastLogin': FieldValue.serverTimestamp(),
// //           },
// //         });
// //       }
// //
// //       if (!mounted) return;
// //
// //       if (profileCompleted) {
// //         Navigator.of(context).pushReplacement(
// //           MaterialPageRoute(
// //             builder: (_) => const HomeScreen(),
// //           ),
// //         );
// //       } else {
// //         Navigator.of(context).pushReplacement(
// //           MaterialPageRoute(
// //             builder: (_) => const OnboardingDetailsScreen(),
// //           ),
// //         );
// //       }
// //     } on FirebaseAuthException catch (e) {
// //       if (!mounted) return;
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text(
// //             e.message ?? 'Firebase authentication failed.',
// //             style: GoogleFonts.plusJakartaSans(),
// //           ),
// //         ),
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text(
// //             e.toString(),
// //             style: GoogleFonts.plusJakartaSans(),
// //           ),
// //         ),
// //       );
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //         });
// //       }
// //     }
// //   }
// //
// //   Future<void> _openUserFlow() async {
// //     final user = FirebaseAuth.instance.currentUser;
// //
// //     if (user == null) return;
// //
// //     try {
// //       final doc = await FirebaseFirestore.instance
// //           .collection('users')
// //           .doc(user.uid)
// //           .get();
// //
// //       bool profileCompleted = false;
// //
// //       if (doc.exists) {
// //         final data = doc.data();
// //
// //         if (data != null) {
// //           profileCompleted = data.containsKey('profile');
// //         }
// //       }
// //
// //       if (!mounted) return;
// //
// //       if (profileCompleted) {
// //         Navigator.of(context).pushReplacement(
// //           MaterialPageRoute(
// //             builder: (_) => const HomeScreen(),
// //           ),
// //         );
// //       } else {
// //         Navigator.of(context).pushReplacement(
// //           MaterialPageRoute(
// //             builder: (_) => const OnboardingDetailsScreen(),
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       debugPrint('Session check error: $e');
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _fullNameController.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFFAF9FF),
// //       body: SafeArea(
// //         child: SingleChildScrollView(
// //           padding: const EdgeInsets.symmetric(
// //             horizontal: 24,
// //             vertical: 16,
// //           ),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               const SizedBox(height: 48),
// //
// //               Text(
// //                 "Let's Get Started",
// //                 style: GoogleFonts.literata(
// //                   fontSize: 32,
// //                   fontWeight: FontWeight.w600,
// //                   color: const Color(0xFF1A1B20),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 8),
// //
// //               Text(
// //                 'Continue to your wellness journey',
// //                 style: GoogleFonts.plusJakartaSans(
// //                   fontSize: 16,
// //                   color: const Color(0xFF544242).withOpacity(0.7),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 48),
// //
// //               Text(
// //                 'Full Name',
// //                 style: GoogleFonts.plusJakartaSans(
// //                   fontSize: 14,
// //                   fontWeight: FontWeight.w600,
// //                   color: const Color(0xFF1A1B20),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 8),
// //
// //               TextField(
// //                 controller: _fullNameController,
// //                 keyboardType: TextInputType.name,
// //                 textCapitalization: TextCapitalization.words,
// //                 decoration: InputDecoration(
// //                   hintText: 'John Doe',
// //                   hintStyle: GoogleFonts.plusJakartaSans(
// //                     color: const Color(0xFF9295AB),
// //                   ),
// //                   filled: true,
// //                   fillColor: Colors.white,
// //                   contentPadding: const EdgeInsets.symmetric(
// //                     horizontal: 20,
// //                     vertical: 18,
// //                   ),
// //                   border: OutlineInputBorder(
// //                     borderRadius: BorderRadius.circular(9999),
// //                     borderSide: const BorderSide(
// //                       color: Color(0xFFE2E2E8),
// //                     ),
// //                   ),
// //                   enabledBorder: OutlineInputBorder(
// //                     borderRadius: BorderRadius.circular(9999),
// //                     borderSide: const BorderSide(
// //                       color: Color(0xFFE2E2E8),
// //                     ),
// //                   ),
// //                   focusedBorder: OutlineInputBorder(
// //                     borderRadius: BorderRadius.circular(9999),
// //                     borderSide: const BorderSide(
// //                       color: Color(0xFF805253),
// //                       width: 1.5,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 40),
// //
// //               SizedBox(
// //                 width: double.infinity,
// //                 height: 56,
// //                 child: ElevatedButton(
// //                   onPressed: _isLoading ? null : _login,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF805253),
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(9999),
// //                     ),
// //                     elevation: 0,
// //                   ),
// //                   child: _isLoading
// //                       ? const SizedBox(
// //                     width: 24,
// //                     height: 24,
// //                     child: CircularProgressIndicator(
// //                       color: Colors.white,
// //                       strokeWidth: 2,
// //                     ),
// //                   )
// //                       : Text(
// //                     'Continue',
// //                     style: GoogleFonts.plusJakartaSans(
// //                       fontSize: 16,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 24),
// //
// //               Center(
// //                 child: Text(
// //                   'Development mode • Phone verification disabled',
// //                   textAlign: TextAlign.center,
// //                   style: GoogleFonts.plusJakartaSans(
// //                     fontSize: 12,
// //                     color: Colors.grey,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }


// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:google_sign_in/google_sign_in.dart';
//
// import 'forgetpassword.dart';
// import 'home_screen.dart';
// import 'main_layout.dart';
// import 'onboarding_details_screen.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   // ============================================================
//   // CONTROLLERS
//   // ============================================================
//
//   final TextEditingController _emailController =
//   TextEditingController();
//
//   final TextEditingController _passwordController =
//   TextEditingController();
//
//   // ============================================================
//   // STATE
//   // ============================================================
//
//   bool _isLoading = false;
//   bool _isGoogleLoading = false;
//   bool _isPasswordVisible = false;
//   bool _isCreateAccount = false;
//
//   // ============================================================
//   // COLORS
//   // ============================================================
//
//   static const Color primaryColor =
//   Color(0xFF805253);
//
//   static const Color backgroundColor =
//   Color(0xFFFAF9FF);
//
//   static const Color textColor =
//   Color(0xFF1A1B20);
//
//   static const Color secondaryTextColor =
//   Color(0xFF6F7180);
//
//   // ============================================================
//   // INIT
//   // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkExistingSession();
//     });
//   }
//
//   // ============================================================
//   // EXISTING SESSION
//   // ============================================================
//
//   Future<void> _checkExistingSession() async {
//     final User? user =
//         FirebaseAuth.instance.currentUser;
//
//     if (user == null) {
//       return;
//     }
//
//     debugPrint(
//       'Existing Firebase user: ${user.uid}',
//     );
//
//     await _openUserFlow(user);
//   }
//
//   // ============================================================
//   // EMAIL / PASSWORD AUTH
//   // ============================================================
//
//   Future<void> _authenticate() async {
//     final String email =
//     _emailController.text.trim();
//
//     final String password =
//     _passwordController.text.trim();
//
//     // ----------------------------------------------------------
//     // VALIDATION
//     // ----------------------------------------------------------
//
//     if (email.isEmpty) {
//       _showMessage(
//         'Please enter your email address.',
//       );
//       return;
//     }
//
//     if (!_isValidEmail(email)) {
//       _showMessage(
//         'Please enter a valid email address.',
//       );
//       return;
//     }
//
//     if (password.isEmpty) {
//       _showMessage(
//         'Please enter your password.',
//       );
//       return;
//     }
//
//     if (password.length < 6) {
//       _showMessage(
//         'Password must contain at least 6 characters.',
//       );
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       // ========================================================
//       // CREATE ACCOUNT
//       // ========================================================
//
//       if (_isCreateAccount) {
//         final UserCredential credential =
//         await FirebaseAuth.instance
//             .createUserWithEmailAndPassword(
//           email: email,
//           password: password,
//         );
//
//         final User? user =
//             credential.user;
//
//         if (user == null) {
//           throw Exception(
//             'Unable to create your account.',
//           );
//         }
//
//         debugPrint(
//           '✅ Account created',
//         );
//
//         debugPrint(
//           '✅ UID: ${user.uid}',
//         );
//
//         await _saveUserToFirestore(
//           user: user,
//           isNewUser: true,
//         );
//
//         if (!mounted) return;
//
//         setState(() {
//           _isLoading = false;
//         });
//
//         Navigator.of(context)
//             .pushAndRemoveUntil(
//           MaterialPageRoute(
//             builder: (_) =>
//             const OnboardingDetailsScreen(),
//           ),
//               (route) => false,
//         );
//
//         return;
//       }
//
//       // ========================================================
//       // SIGN IN
//       // ========================================================
//
//       final UserCredential credential =
//       await FirebaseAuth.instance
//           .signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       final User? user =
//           credential.user;
//
//       if (user == null) {
//         throw Exception(
//           'Unable to sign in.',
//         );
//       }
//
//       debugPrint(
//         '✅ Email login successful',
//       );
//
//       debugPrint(
//         '✅ UID: ${user.uid}',
//       );
//
//       await _saveUserToFirestore(
//         user: user,
//         isNewUser: false,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//       });
//
//       await _openUserFlow(user);
//     } on FirebaseAuthException catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//       });
//
//       _showFirebaseError(e);
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//       });
//
//       _showMessage(
//         e.toString().replaceFirst(
//           'Exception: ',
//           '',
//         ),
//       );
//     }
//   }
//
//   // ============================================================
//   // GOOGLE SIGN-IN
//   // ============================================================
//
//   Future<void> _signInWithGoogle() async {
//     if (_isGoogleLoading || _isLoading) {
//       return;
//     }
//
//     setState(() {
//       _isGoogleLoading = true;
//     });
//
//     try {
//       // --------------------------------------------------------
//       // START GOOGLE ACCOUNT SELECTION
//       // --------------------------------------------------------
//
//       final GoogleSignIn googleSignIn =
//           GoogleSignIn.instance;
//
//       await googleSignIn.initialize();
//
//       final GoogleSignInAccount googleUser =
//       await googleSignIn.authenticate();
//
//       // --------------------------------------------------------
//       // GOOGLE AUTHENTICATION
//       // --------------------------------------------------------
//
//       final GoogleSignInAuthentication
//       googleAuth =
//           googleUser.authentication;
//
//       final AuthCredential credential =
//       GoogleAuthProvider.credential(
//         idToken: googleAuth.idToken,
//       );
//
//       // --------------------------------------------------------
//       // FIREBASE LOGIN
//       // --------------------------------------------------------
//
//       final UserCredential userCredential =
//       await FirebaseAuth.instance
//           .signInWithCredential(
//         credential,
//       );
//
//       final User? user =
//           userCredential.user;
//
//       if (user == null) {
//         throw Exception(
//           'Google authentication failed.',
//         );
//       }
//
//       debugPrint(
//         '✅ Google login successful',
//       );
//
//       debugPrint(
//         '✅ Firebase UID: ${user.uid}',
//       );
//
//       debugPrint(
//         '✅ Google Name: ${user.displayName}',
//       );
//
//       debugPrint(
//         '✅ Google Email: ${user.email}',
//       );
//
//       // --------------------------------------------------------
//       // SAVE GOOGLE USER TO FIRESTORE
//       // --------------------------------------------------------
//
//       await _saveUserToFirestore(
//         user: user,
//         isNewUser:
//         userCredential.additionalUserInfo
//             ?.isNewUser ??
//             false,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _isGoogleLoading = false;
//       });
//
//       // --------------------------------------------------------
//       // OPEN USER FLOW
//       // --------------------------------------------------------
//
//       await _openUserFlow(user);
//     } on FirebaseAuthException catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isGoogleLoading = false;
//       });
//
//       _showFirebaseError(e);
//     } on GoogleSignInException catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isGoogleLoading = false;
//       });
//
//       debugPrint(
//         'Google Sign-In Error: ${e.code}',
//       );
//
//       _showMessage(
//         'Google sign-in was cancelled or could not be completed.',
//       );
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isGoogleLoading = false;
//       });
//
//       debugPrint(
//         'Google login error: $e',
//       );
//
//       _showMessage(
//         e.toString().replaceFirst(
//           'Exception: ',
//           '',
//         ),
//       );
//     }
//   }
//
//   // ============================================================
//   // SAVE USER TO FIRESTORE
//   // ============================================================
//
//   Future<void> _saveUserToFirestore({
//     required User user,
//     required bool isNewUser,
//   }) async {
//     final DocumentReference<
//         Map<String, dynamic>>
//     userRef =
//     FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid);
//
//     final DocumentSnapshot<
//         Map<String, dynamic>>
//     existing =
//     await userRef.get();
//
//     // ----------------------------------------------------------
//     // NAME
//     // ----------------------------------------------------------
//     //
//     // Google users:
//     // user.displayName is saved.
//     //
//     // Email/password users:
//     // displayName may be null. Their name can be collected
//     // later in onboarding.
//     // ----------------------------------------------------------
//
//     final String? displayName =
//         user.displayName;
//
//     final Map<String, dynamic> authData = {
//       'uid': user.uid,
//       'email': user.email,
//       'provider': _getProvider(user),
//       'authenticated': true,
//       'lastLogin':
//       FieldValue.serverTimestamp(),
//     };
//
//     if (displayName != null &&
//         displayName.trim().isNotEmpty) {
//       authData['name'] = displayName;
//     }
//
//     if (!existing.exists || isNewUser) {
//       authData['createdAt'] =
//           FieldValue.serverTimestamp();
//     }
//
//     final Map<String, dynamic> data = {
//       'uid': user.uid,
//       'email': user.email,
//       'auth': authData,
//       'updatedAt':
//       FieldValue.serverTimestamp(),
//     };
//
//     if (displayName != null &&
//         displayName.trim().isNotEmpty) {
//       data['name'] = displayName;
//     }
//
//     await userRef.set(
//       data,
//       SetOptions(
//         merge: true,
//       ),
//     );
//
//     debugPrint(
//       '✅ Firestore saved: users/${user.uid}',
//     );
//   }
//
//   // ============================================================
//   // DETERMINE PROVIDER
//   // ============================================================
//
//   String _getProvider(User user) {
//     if (user.providerData.isEmpty) {
//       return 'unknown';
//     }
//
//     final String provider =
//         user.providerData.first.providerId;
//
//     if (provider ==
//         'google.com') {
//       return 'google';
//     }
//
//     if (provider ==
//         'password') {
//       return 'password';
//     }
//
//     return provider;
//   }
//
//   // ============================================================
//   // OPEN HOME / ONBOARDING
//   // ============================================================
//
// // ============================================================
// // OPEN USER FLOW
// // ============================================================
//
//   Future<void> _openUserFlow(User user) async {
//     try {
//       debugPrint(
//         'Checking user profile: ${user.uid}',
//       );
//
//       final DocumentSnapshot<Map<String, dynamic>>
//       document =
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .get();
//
//       final Map<String, dynamic>? data =
//       document.data();
//
//       final bool profileCompleted =
//           data?['profileCompleted'] == true ||
//               data?['profile'] != null;
//
//       debugPrint(
//         'Profile completed: $profileCompleted',
//       );
//
//       if (!mounted) return;
//
//       // ----------------------------------------------------------
//       // PROFILE COMPLETED
//       // ----------------------------------------------------------
//
//       if (profileCompleted) {
//         debugPrint(
//           '✅ Opening MainLayout',
//         );
//
//         Navigator.of(context).pushAndRemoveUntil(
//           MaterialPageRoute(
//             builder: (_) => MainLayout(),
//           ),
//               (route) => false,
//         );
//       }
//
//       // ----------------------------------------------------------
//       // PROFILE NOT COMPLETED
//       // ----------------------------------------------------------
//
//       else {
//         debugPrint(
//           '➡️ Opening OnboardingDetailsScreen',
//         );
//
//         Navigator.of(context).pushAndRemoveUntil(
//           MaterialPageRoute(
//             builder: (_) =>
//             const OnboardingDetailsScreen(),
//           ),
//               (route) => false,
//         );
//       }
//     } catch (e) {
//       debugPrint(
//         '❌ User flow error: $e',
//       );
//
//       if (!mounted) return;
//
//       _showMessage(
//         'Unable to load your profile.',
//       );
//     }
//   }
//   // ============================================================
//   // FORGOT PASSWORD
//   // ============================================================
//
//   Future<void> _forgotPassword() async {
//     final String email =
//     _emailController.text.trim();
//
//     if (email.isEmpty) {
//       _showMessage(
//         'Please enter your email address first.',
//       );
//       return;
//     }
//
//     if (!_isValidEmail(email)) {
//       _showMessage(
//         'Please enter a valid email address.',
//       );
//       return;
//     }
//
//     try {
//       await FirebaseAuth.instance
//           .sendPasswordResetEmail(
//         email: email,
//       );
//
//       if (!mounted) return;
//
//       _showMessage(
//         'Password reset email sent to $email.',
//       );
//     } on FirebaseAuthException catch (e) {
//       if (!mounted) return;
//
//       _showFirebaseError(e);
//     }
//   }
//
//   // ============================================================
//   // EMAIL VALIDATION
//   // ============================================================
//
//   bool _isValidEmail(
//       String email,
//       ) {
//     return RegExp(
//       r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
//     ).hasMatch(email);
//   }
//
//   // ============================================================
//   // FIREBASE ERRORS
//   // ============================================================
//
//   void _showFirebaseError(
//       FirebaseAuthException e,
//       ) {
//     String message;
//
//     switch (e.code) {
//       case 'invalid-email':
//         message =
//         'Please enter a valid email address.';
//         break;
//
//       case 'user-not-found':
//         message =
//         'No account exists with this email.';
//         break;
//
//       case 'wrong-password':
//       case 'invalid-credential':
//         message =
//         'Incorrect email or password.';
//         break;
//
//       case 'email-already-in-use':
//         message =
//         'An account already exists with this email.';
//         break;
//
//       case 'weak-password':
//         message =
//         'Password must contain at least 6 characters.';
//         break;
//
//       case 'too-many-requests':
//         message =
//         'Too many attempts. Please try again later.';
//         break;
//
//       case 'network-request-failed':
//         message =
//         'Please check your internet connection.';
//         break;
//
//       case 'account-exists-with-different-credential':
//         message =
//         'This email is already registered using another sign-in method.';
//         break;
//
//       default:
//         message =
//             e.message ??
//                 'Authentication failed.';
//     }
//
//     _showMessage(message);
//   }
//
//   // ============================================================
//   // TOGGLE LOGIN / CREATE ACCOUNT
//   // ============================================================
//
//   void _toggleMode() {
//     FocusScope.of(context)
//         .unfocus();
//
//     setState(() {
//       _isCreateAccount =
//       !_isCreateAccount;
//     });
//   }
//
//   // ============================================================
//   // MESSAGE
//   // ============================================================
//
//   void _showMessage(
//       String message,
//       ) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//         .hideCurrentSnackBar();
//
//     ScaffoldMessenger.of(context)
//         .showSnackBar(
//       SnackBar(
//         content: Text(
//           message,
//           style:
//           GoogleFonts.plusJakartaSans(
//             fontSize: 14,
//           ),
//         ),
//         behavior:
//         SnackBarBehavior.floating,
//       ),
//     );
//   }
//
//   // ============================================================
//   // DISPOSE
//   // ============================================================
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(
//       BuildContext context,
//       ) {
//     return Scaffold(
//       backgroundColor:
//       backgroundColor,
//
//       body: SafeArea(
//         child: GestureDetector(
//           onTap: () {
//             FocusScope.of(context)
//                 .unfocus();
//           },
//
//           child: SingleChildScrollView(
//             padding:
//             const EdgeInsets.symmetric(
//               horizontal: 24,
//               vertical: 16,
//             ),
//
//             child: Column(
//               crossAxisAlignment:
//               CrossAxisAlignment.start,
//
//               children: [
//                 const SizedBox(height: 48),
//
//                 // =================================================
//                 // HEADER
//                 // =================================================
//
//                 Text(
//                   _isCreateAccount
//                       ? 'Create Your Account'
//                       : "Let's Get Started",
//
//                   style:
//                   GoogleFonts.literata(
//                     fontSize: 32,
//                     fontWeight:
//                     FontWeight.w600,
//                     color: textColor,
//                   ),
//                 ),
//
//                 const SizedBox(height: 8),
//
//                 Text(
//                   _isCreateAccount
//                       ? 'Create an account to start your wellness journey'
//                       : 'Sign in to continue your wellness journey',
//
//                   style:
//                   GoogleFonts
//                       .plusJakartaSans(
//                     fontSize: 16,
//                     color:
//                     secondaryTextColor,
//                   ),
//                 ),
//
//                 const SizedBox(height: 48),
//
//                 // =================================================
//                 // EMAIL
//                 // =================================================
//
//                 Text(
//                   'Email Address',
//                   style:
//                   GoogleFonts
//                       .plusJakartaSans(
//                     fontSize: 14,
//                     fontWeight:
//                     FontWeight.w600,
//                     color: textColor,
//                   ),
//                 ),
//
//                 const SizedBox(height: 8),
//
//                 TextField(
//                   controller:
//                   _emailController,
//
//                   keyboardType:
//                   TextInputType.emailAddress,
//
//                   textInputAction:
//                   TextInputAction.next,
//
//                   enabled:
//                   !_isLoading &&
//                       !_isGoogleLoading,
//
//                   decoration:
//                   InputDecoration(
//                     hintText:
//                     'example@gmail.com',
//
//                     prefixIcon:
//                     const Icon(
//                       Icons.email_outlined,
//                       color:
//                       secondaryTextColor,
//                     ),
//
//                     hintStyle:
//                     GoogleFonts
//                         .plusJakartaSans(
//                       color:
//                       const Color(
//                         0xFF9295AB,
//                       ),
//                     ),
//
//                     filled: true,
//
//                     fillColor:
//                     Colors.white,
//
//                     contentPadding:
//                     const EdgeInsets
//                         .symmetric(
//                       horizontal: 20,
//                       vertical: 18,
//                     ),
//
//                     border:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         Color(0xFFDAC1C0),
//                       ),
//                     ),
//
//                     enabledBorder:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         Color(0xFFE2E2E8),
//                       ),
//                     ),
//
//                     focusedBorder:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         primaryColor,
//                         width: 1.5,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 24),
//
//                 // =================================================
//                 // PASSWORD
//                 // =================================================
//
//                 Text(
//                   'Password',
//                   style:
//                   GoogleFonts
//                       .plusJakartaSans(
//                     fontSize: 14,
//                     fontWeight:
//                     FontWeight.w600,
//                     color: textColor,
//                   ),
//                 ),
//
//                 const SizedBox(height: 8),
//
//                 TextField(
//                   controller:
//                   _passwordController,
//
//                   obscureText:
//                   !_isPasswordVisible,
//
//                   textInputAction:
//                   TextInputAction.done,
//
//                   enabled:
//                   !_isLoading &&
//                       !_isGoogleLoading,
//
//                   onSubmitted: (_) {
//                     if (!_isLoading &&
//                         !_isGoogleLoading) {
//                       _authenticate();
//                     }
//                   },
//
//                   decoration:
//                   InputDecoration(
//                     hintText:
//                     'Enter your password',
//
//                     prefixIcon:
//                     const Icon(
//                       Icons.lock_outline_rounded,
//                       color:
//                       secondaryTextColor,
//                     ),
//
//                     suffixIcon:
//                     IconButton(
//                       onPressed:
//                       (_isLoading ||
//                           _isGoogleLoading)
//                           ? null
//                           : () {
//                         setState(() {
//                           _isPasswordVisible =
//                           !_isPasswordVisible;
//                         });
//                       },
//
//                       icon:
//                       Icon(
//                         _isPasswordVisible
//                             ? Icons
//                             .visibility_outlined
//                             : Icons
//                             .visibility_off_outlined,
//
//                         color:
//                         secondaryTextColor,
//                       ),
//                     ),
//
//                     hintStyle:
//                     GoogleFonts
//                         .plusJakartaSans(
//                       color:
//                       const Color(
//                         0xFF9295AB,
//                       ),
//                     ),
//
//                     filled: true,
//
//                     fillColor:
//                     Colors.white,
//
//                     contentPadding:
//                     const EdgeInsets
//                         .symmetric(
//                       horizontal: 20,
//                       vertical: 18,
//                     ),
//
//                     border:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         Color(0xFFDAC1C0),
//                       ),
//                     ),
//
//                     enabledBorder:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         Color(0xFFE2E2E8),
//                       ),
//                     ),
//
//                     focusedBorder:
//                     OutlineInputBorder(
//                       borderRadius:
//                       BorderRadius.circular(
//                         9999,
//                       ),
//                       borderSide:
//                       const BorderSide(
//                         color:
//                         primaryColor,
//                         width: 1.5,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // =================================================
//                 // FORGOT PASSWORD
//                 // =================================================
//
//                 if (!_isCreateAccount)
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: (_isLoading || _isGoogleLoading)
//                           ? null
//                           : () {
//                         Navigator.of(context).push(
//                           MaterialPageRoute(
//                             builder: (_) =>
//                             const ForgotPasswordScreen(),
//                           ),
//                         );
//                       },
//                       child: Text(
//                         'Forgot Password?',
//                         style: GoogleFonts.plusJakartaSans(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                           color: const Color(0xFF805253),
//                         ),
//                       ),
//                     ),
//                   ),
//
//                 if (_isCreateAccount)
//                   const SizedBox(height: 20),
//
//                 // =================================================
//                 // EMAIL BUTTON
//                 // =================================================
//
//                 SizedBox(
//                   width:
//                   double.infinity,
//
//                   height: 56,
//
//                   child:
//                   ElevatedButton(
//                     onPressed:
//                     (_isLoading ||
//                         _isGoogleLoading)
//                         ? null
//                         : _authenticate,
//
//                     style:
//                     ElevatedButton
//                         .styleFrom(
//                       backgroundColor:
//                       primaryColor,
//
//                       foregroundColor:
//                       Colors.white,
//
//                       disabledBackgroundColor:
//                       primaryColor
//                           .withOpacity(
//                         0.60,
//                       ),
//
//                       shape:
//                       RoundedRectangleBorder(
//                         borderRadius:
//                         BorderRadius.circular(
//                           9999,
//                         ),
//                       ),
//
//                       elevation: 0,
//                     ),
//
//                     child:
//                     _isLoading
//                         ? const SizedBox(
//                       width: 24,
//                       height: 24,
//                       child:
//                       CircularProgressIndicator(
//                         color:
//                         Colors.white,
//                         strokeWidth:
//                         2,
//                       ),
//                     )
//                         : Text(
//                       _isCreateAccount
//                           ? 'CREATE ACCOUNT'
//                           : 'SIGN IN',
//
//                       style:
//                       GoogleFonts
//                           .plusJakartaSans(
//                         fontSize:
//                         16,
//                         fontWeight:
//                         FontWeight
//                             .w600,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 28),
//
//                 // =================================================
//                 // OR
//                 // =================================================
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child:
//                       Divider(
//                         color:
//                         const Color(
//                           0xFFE0DFE4,
//                         ),
//                       ),
//                     ),
//
//                     Padding(
//                       padding:
//                       const EdgeInsets
//                           .symmetric(
//                         horizontal: 16,
//                       ),
//                       child: Text(
//                         'OR',
//                         style:
//                         GoogleFonts
//                             .plusJakartaSans(
//                           fontSize: 12,
//                           fontWeight:
//                           FontWeight.w600,
//                           color:
//                           secondaryTextColor,
//                         ),
//                       ),
//                     ),
//
//                     Expanded(
//                       child:
//                       Divider(
//                         color:
//                         const Color(
//                           0xFFE0DFE4,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 28),
//
//                 // =================================================
//                 // GOOGLE BUTTON
//                 // =================================================
//
//                 SizedBox(
//                   width:
//                   double.infinity,
//
//                   height: 56,
//
//                   child:
//                   OutlinedButton(
//                     onPressed:
//                     (_isLoading ||
//                         _isGoogleLoading)
//                         ? null
//                         : _signInWithGoogle,
//
//                     style:
//                     OutlinedButton
//                         .styleFrom(
//                       backgroundColor:
//                       Colors.white,
//
//                       foregroundColor:
//                       textColor,
//
//                       side:
//                       const BorderSide(
//                         color:
//                         Color(0xFFE2E2E8),
//                         width: 1,
//                       ),
//
//                       shape:
//                       RoundedRectangleBorder(
//                         borderRadius:
//                         BorderRadius.circular(
//                           9999,
//                         ),
//                       ),
//                     ),
//
//                     child:
//                     _isGoogleLoading
//                         ? const SizedBox(
//                       width: 24,
//                       height: 24,
//                       child:
//                       CircularProgressIndicator(
//                         color:
//                         primaryColor,
//                         strokeWidth:
//                         2,
//                       ),
//                     )
//                         : Row(
//                       mainAxisAlignment:
//                       MainAxisAlignment
//                           .center,
//
//                       children: [
//                         // Simple Google icon.
//                         // Replace with your own Google
//                         // asset if your design already has one.
//                         Container(
//                           width:
//                           22,
//                           height:
//                           22,
//                           alignment:
//                           Alignment
//                               .center,
//                           child:
//                           Text(
//                             'G',
//                             style:
//                             GoogleFonts
//                                 .plusJakartaSans(
//                               fontSize:
//                               20,
//                               fontWeight:
//                               FontWeight
//                                   .w700,
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(
//                           width: 12,
//                         ),
//
//                         Text(
//                           'Continue with Google',
//                           style:
//                           GoogleFonts
//                               .plusJakartaSans(
//                             fontSize:
//                             15,
//                             fontWeight:
//                             FontWeight
//                                 .w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 28),
//
//                 // =================================================
//                 // SWITCH MODE
//                 // =================================================
//
//                 Center(
//                   child: Row(
//                     mainAxisAlignment:
//                     MainAxisAlignment
//                         .center,
//
//                     children: [
//                       Text(
//                         _isCreateAccount
//                             ? 'Already have an account?'
//                             : "Don't have an account?",
//
//                         style:
//                         GoogleFonts
//                             .plusJakartaSans(
//                           fontSize: 14,
//                           color:
//                           secondaryTextColor,
//                         ),
//                       ),
//
//                       TextButton(
//                         onPressed:
//                         (_isLoading ||
//                             _isGoogleLoading)
//                             ? null
//                             : _toggleMode,
//
//                         child: Text(
//                           _isCreateAccount
//                               ? 'Sign In'
//                               : 'Create Account',
//
//                           style: GoogleFonts
//                               .plusJakartaSans(
//                             fontSize: 14,
//                             fontWeight:
//                             FontWeight.w600,
//                             color:
//                             primaryColor,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 24),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'forgetpassword.dart';
import 'home_screen.dart';
import 'main_layout.dart';
import 'onboarding_details_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  // ============================================================
  // STATE
  // ============================================================

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isPasswordVisible = false;
  bool _isCreateAccount = false;
  bool _isCheckingSession = true;

  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryColor =
  Color(0xFF805253);

  static const Color backgroundColor =
  Color(0xFFFAF9FF);

  static const Color textColor =
  Color(0xFF1A1B20);

  static const Color secondaryTextColor =
  Color(0xFF6F7180);

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingSession();
    });
  }

  // ============================================================
  // EXISTING SESSION
  // ============================================================

  Future<void> _checkExistingSession() async {
    try {
      // Wait for Firebase's initial auth-state event. Reading currentUser
      // immediately can briefly return null while persisted auth is restoring,
      // which can make the login form flash on app startup.
      final User? user = await FirebaseAuth.instance.authStateChanges().first;

      if (!mounted) return;

      if (user != null) {
        debugPrint('Existing Firebase user: ${user.uid}');
        await _openUserFlow(user);
      }
    } catch (error, stackTrace) {
      debugPrint('Session restore error: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      // Only reveal the login form after Firebase has emitted its initial
      // auth state and, for signed-in users, the profile route was checked.
      if (mounted) {
        setState(() => _isCheckingSession = false);
      }
    }
  }

  // ============================================================
  // EMAIL / PASSWORD AUTH
  // ============================================================

  Future<void> _authenticate() async {
    final String email =
    _emailController.text.trim();

    final String password =
    _passwordController.text.trim();

    // ----------------------------------------------------------
    // VALIDATION
    // ----------------------------------------------------------

    if (email.isEmpty) {
      _showMessage(
        'Please enter your email address.',
      );
      return;
    }

    if (!_isValidEmail(email)) {
      _showMessage(
        'Please enter a valid email address.',
      );
      return;
    }

    if (password.isEmpty) {
      _showMessage(
        'Please enter your password.',
      );
      return;
    }

    if (password.length < 6) {
      _showMessage(
        'Password must contain at least 6 characters.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // ========================================================
      // CREATE ACCOUNT
      // ========================================================

      if (_isCreateAccount) {
        final UserCredential credential =
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final User? user =
            credential.user;

        if (user == null) {
          throw Exception(
            'Unable to create your account.',
          );
        }

        debugPrint(
          '✅ Account created',
        );

        debugPrint(
          '✅ UID: ${user.uid}',
        );

        await _saveUserToFirestore(
          user: user,
          isNewUser: true,
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        Navigator.of(context)
            .pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) =>
            const OnboardingDetailsScreen(),
          ),
              (route) => false,
        );

        return;
      }

      // ========================================================
      // SIGN IN
      // ========================================================

      final UserCredential credential =
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user =
          credential.user;

      if (user == null) {
        throw Exception(
          'Unable to sign in.',
        );
      }

      debugPrint(
        '✅ Email login successful',
      );

      debugPrint(
        '✅ UID: ${user.uid}',
      );

      await _saveUserToFirestore(
        user: user,
        isNewUser: false,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      await _openUserFlow(user);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showFirebaseError(e);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      );
    }
  }

  // ============================================================
  // GOOGLE SIGN-IN
  // ============================================================

  Future<void> _signInWithGoogle() async {
    if (_isGoogleLoading || _isLoading) {
      return;
    }

    setState(() {
      _isGoogleLoading = true;
    });

    try {
      // --------------------------------------------------------
      // START GOOGLE ACCOUNT SELECTION
      // --------------------------------------------------------

      final GoogleSignIn googleSignIn =
          GoogleSignIn.instance;

      await googleSignIn.initialize();

      final GoogleSignInAccount googleUser =
      await googleSignIn.authenticate();

      // --------------------------------------------------------
      // GOOGLE AUTHENTICATION
      // --------------------------------------------------------

      final GoogleSignInAuthentication
      googleAuth =
          googleUser.authentication;

      final AuthCredential credential =
      GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // --------------------------------------------------------
      // FIREBASE LOGIN
      // --------------------------------------------------------

      final UserCredential userCredential =
      await FirebaseAuth.instance
          .signInWithCredential(
        credential,
      );

      final User? user =
          userCredential.user;

      if (user == null) {
        throw Exception(
          'Google authentication failed.',
        );
      }

      debugPrint(
        '✅ Google login successful',
      );

      debugPrint(
        '✅ Firebase UID: ${user.uid}',
      );

      debugPrint(
        '✅ Google Name: ${user.displayName}',
      );

      debugPrint(
        '✅ Google Email: ${user.email}',
      );

      // --------------------------------------------------------
      // SAVE GOOGLE USER TO FIRESTORE
      // --------------------------------------------------------

      await _saveUserToFirestore(
        user: user,
        isNewUser:
        userCredential.additionalUserInfo
            ?.isNewUser ??
            false,
      );

      if (!mounted) return;

      setState(() {
        _isGoogleLoading = false;
      });

      // --------------------------------------------------------
      // OPEN USER FLOW
      // --------------------------------------------------------

      await _openUserFlow(user);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _isGoogleLoading = false;
      });

      _showFirebaseError(e);
    } on GoogleSignInException catch (e) {
      if (!mounted) return;

      setState(() {
        _isGoogleLoading = false;
      });

      debugPrint(
        'Google Sign-In Error: ${e.code}',
      );

      _showMessage(
        'Google sign-in was cancelled or could not be completed.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isGoogleLoading = false;
      });

      debugPrint(
        'Google login error: $e',
      );

      _showMessage(
        e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      );
    }
  }

  // ============================================================
  // SAVE USER TO FIRESTORE
  // ============================================================

  Future<void> _saveUserToFirestore({
    required User user,
    required bool isNewUser,
  }) async {
    final DocumentReference<
        Map<String, dynamic>>
    userRef =
    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    final DocumentSnapshot<
        Map<String, dynamic>>
    existing =
    await userRef.get();

    // ----------------------------------------------------------
    // NAME
    // ----------------------------------------------------------
    //
    // Google users:
    // user.displayName is saved.
    //
    // Email/password users:
    // displayName may be null. Their name can be collected
    // later in onboarding.
    // ----------------------------------------------------------

    final String? displayName =
        user.displayName;

    final Map<String, dynamic> authData = {
      'uid': user.uid,
      'email': user.email,
      'provider': _getProvider(user),
      'authenticated': true,
      'lastLogin':
      FieldValue.serverTimestamp(),
    };

    if (displayName != null &&
        displayName.trim().isNotEmpty) {
      authData['name'] = displayName;
    }

    if (!existing.exists || isNewUser) {
      authData['createdAt'] =
          FieldValue.serverTimestamp();
    }

    final Map<String, dynamic> data = {
      'uid': user.uid,
      'email': user.email,
      'auth': authData,
      'updatedAt':
      FieldValue.serverTimestamp(),
    };

    if (displayName != null &&
        displayName.trim().isNotEmpty) {
      data['name'] = displayName;
    }

    await userRef.set(
      data,
      SetOptions(
        merge: true,
      ),
    );

    debugPrint(
      '✅ Firestore saved: users/${user.uid}',
    );
  }

  // ============================================================
  // DETERMINE PROVIDER
  // ============================================================

  String _getProvider(User user) {
    if (user.providerData.isEmpty) {
      return 'unknown';
    }

    final String provider =
        user.providerData.first.providerId;

    if (provider ==
        'google.com') {
      return 'google';
    }

    if (provider ==
        'password') {
      return 'password';
    }

    return provider;
  }

  // ============================================================
  // OPEN HOME / ONBOARDING
  // ============================================================

// ============================================================
// OPEN USER FLOW
// ============================================================

  Future<void> _openUserFlow(User user) async {
    try {
      debugPrint(
        'Checking user profile: ${user.uid}',
      );

      final DocumentSnapshot<Map<String, dynamic>>
      document =
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final Map<String, dynamic>? data =
      document.data();

      final bool profileCompleted =
          data?['profileCompleted'] == true ||
              data?['profile'] != null;

      debugPrint(
        'Profile completed: $profileCompleted',
      );

      if (!mounted) return;

      // ----------------------------------------------------------
      // PROFILE COMPLETED
      // ----------------------------------------------------------

      if (profileCompleted) {
        debugPrint(
          '✅ Opening MainLayout',
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => MainLayout(),
          ),
              (route) => false,
        );
      }

      // ----------------------------------------------------------
      // PROFILE NOT COMPLETED
      // ----------------------------------------------------------

      else {
        debugPrint(
          '➡️ Opening OnboardingDetailsScreen',
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) =>
            const OnboardingDetailsScreen(),
          ),
              (route) => false,
        );
      }
    } catch (e) {
      debugPrint(
        '❌ User flow error: $e',
      );

      if (!mounted) return;

      _showMessage(
        'Unable to load your profile.',
      );
    }
  }
  // ============================================================
  // FORGOT PASSWORD
  // ============================================================

  Future<void> _forgotPassword() async {
    final String email =
    _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage(
        'Please enter your email address first.',
      );
      return;
    }

    if (!_isValidEmail(email)) {
      _showMessage(
        'Please enter a valid email address.',
      );
      return;
    }

    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      _showMessage(
        'Password reset email sent to $email.',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      _showFirebaseError(e);
    }
  }

  // ============================================================
  // EMAIL VALIDATION
  // ============================================================

  bool _isValidEmail(
      String email,
      ) {
    return RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);
  }

  // ============================================================
  // FIREBASE ERRORS
  // ============================================================

  void _showFirebaseError(
      FirebaseAuthException e,
      ) {
    String message;

    switch (e.code) {
      case 'invalid-email':
        message =
        'Please enter a valid email address.';
        break;

      case 'user-not-found':
        message =
        'No account exists with this email.';
        break;

      case 'wrong-password':
      case 'invalid-credential':
        message =
        'Incorrect email or password.';
        break;

      case 'email-already-in-use':
        message =
        'An account already exists with this email.';
        break;

      case 'weak-password':
        message =
        'Password must contain at least 6 characters.';
        break;

      case 'too-many-requests':
        message =
        'Too many attempts. Please try again later.';
        break;

      case 'network-request-failed':
        message =
        'Please check your internet connection.';
        break;

      case 'account-exists-with-different-credential':
        message =
        'This email is already registered using another sign-in method.';
        break;

      default:
        message =
            e.message ??
                'Authentication failed.';
    }

    _showMessage(message);
  }

  // ============================================================
  // TOGGLE LOGIN / CREATE ACCOUNT
  // ============================================================

  void _toggleMode() {
    FocusScope.of(context)
        .unfocus();

    setState(() {
      _isCreateAccount =
      !_isCreateAccount;
    });
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
      String message,
      ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
          style:
          GoogleFonts.plusJakartaSans(
            fontSize: 14,
          ),
        ),
        behavior:
        SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    if (_isCheckingSession) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAF9FF),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF805253),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
      backgroundColor,

      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context)
                .unfocus();
          },

          child: SingleChildScrollView(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                const SizedBox(height: 48),

                // =================================================
                // HEADER
                // =================================================

                Text(
                  _isCreateAccount
                      ? 'Create Your Account'
                      : "Let's Get Started",

                  style:
                  GoogleFonts.literata(
                    fontSize: 32,
                    fontWeight:
                    FontWeight.w600,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _isCreateAccount
                      ? 'Create an account to start your wellness journey'
                      : 'Sign in to continue your wellness journey',

                  style:
                  GoogleFonts
                      .plusJakartaSans(
                    fontSize: 16,
                    color:
                    secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 48),

                // =================================================
                // EMAIL
                // =================================================

                Text(
                  'Email Address',
                  style:
                  GoogleFonts
                      .plusJakartaSans(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w600,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller:
                  _emailController,

                  keyboardType:
                  TextInputType.emailAddress,

                  textInputAction:
                  TextInputAction.next,

                  enabled:
                  !_isLoading &&
                      !_isGoogleLoading,

                  decoration:
                  InputDecoration(
                    hintText:
                    'example@gmail.com',

                    prefixIcon:
                    const Icon(
                      Icons.email_outlined,
                      color:
                      secondaryTextColor,
                    ),

                    hintStyle:
                    GoogleFonts
                        .plusJakartaSans(
                      color:
                      const Color(
                        0xFF9295AB,
                      ),
                    ),

                    filled: true,

                    fillColor:
                    Colors.white,

                    contentPadding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),

                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        Color(0xFFDAC1C0),
                      ),
                    ),

                    enabledBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        Color(0xFFE2E2E8),
                      ),
                    ),

                    focusedBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // PASSWORD
                // =================================================

                Text(
                  'Password',
                  style:
                  GoogleFonts
                      .plusJakartaSans(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w600,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller:
                  _passwordController,

                  obscureText:
                  !_isPasswordVisible,

                  textInputAction:
                  TextInputAction.done,

                  enabled:
                  !_isLoading &&
                      !_isGoogleLoading,

                  onSubmitted: (_) {
                    if (!_isLoading &&
                        !_isGoogleLoading) {
                      _authenticate();
                    }
                  },

                  decoration:
                  InputDecoration(
                    hintText:
                    'Enter your password',

                    prefixIcon:
                    const Icon(
                      Icons.lock_outline_rounded,
                      color:
                      secondaryTextColor,
                    ),

                    suffixIcon:
                    IconButton(
                      onPressed:
                      (_isLoading ||
                          _isGoogleLoading)
                          ? null
                          : () {
                        setState(() {
                          _isPasswordVisible =
                          !_isPasswordVisible;
                        });
                      },

                      icon:
                      Icon(
                        _isPasswordVisible
                            ? Icons
                            .visibility_outlined
                            : Icons
                            .visibility_off_outlined,

                        color:
                        secondaryTextColor,
                      ),
                    ),

                    hintStyle:
                    GoogleFonts
                        .plusJakartaSans(
                      color:
                      const Color(
                        0xFF9295AB,
                      ),
                    ),

                    filled: true,

                    fillColor:
                    Colors.white,

                    contentPadding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),

                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        Color(0xFFDAC1C0),
                      ),
                    ),

                    enabledBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        Color(0xFFE2E2E8),
                      ),
                    ),

                    focusedBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        9999,
                      ),
                      borderSide:
                      const BorderSide(
                        color:
                        primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                // =================================================
                // FORGOT PASSWORD
                // =================================================

                if (!_isCreateAccount)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: (_isLoading || _isGoogleLoading)
                          ? null
                          : () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                            const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF805253),
                        ),
                      ),
                    ),
                  ),

                if (_isCreateAccount)
                  const SizedBox(height: 20),

                // =================================================
                // EMAIL BUTTON
                // =================================================

                SizedBox(
                  width:
                  double.infinity,

                  height: 56,

                  child:
                  ElevatedButton(
                    onPressed:
                    (_isLoading ||
                        _isGoogleLoading)
                        ? null
                        : _authenticate,

                    style:
                    ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      primaryColor,

                      foregroundColor:
                      Colors.white,

                      disabledBackgroundColor:
                      primaryColor
                          .withOpacity(
                        0.60,
                      ),

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          9999,
                        ),
                      ),

                      elevation: 0,
                    ),

                    child:
                    _isLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child:
                      CircularProgressIndicator(
                        color:
                        Colors.white,
                        strokeWidth:
                        2,
                      ),
                    )
                        : Text(
                      _isCreateAccount
                          ? 'CREATE ACCOUNT'
                          : 'SIGN IN',

                      style:
                      GoogleFonts
                          .plusJakartaSans(
                        fontSize:
                        16,
                        fontWeight:
                        FontWeight
                            .w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // =================================================
                // OR
                // =================================================

                Row(
                  children: [
                    Expanded(
                      child:
                      Divider(
                        color:
                        const Color(
                          0xFFE0DFE4,
                        ),
                      ),
                    ),

                    Padding(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 16,
                      ),
                      child: Text(
                        'OR',
                        style:
                        GoogleFonts
                            .plusJakartaSans(
                          fontSize: 12,
                          fontWeight:
                          FontWeight.w600,
                          color:
                          secondaryTextColor,
                        ),
                      ),
                    ),

                    Expanded(
                      child:
                      Divider(
                        color:
                        const Color(
                          0xFFE0DFE4,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // =================================================
                // GOOGLE BUTTON
                // =================================================

                SizedBox(
                  width:
                  double.infinity,

                  height: 56,

                  child:
                  OutlinedButton(
                    onPressed:
                    (_isLoading ||
                        _isGoogleLoading)
                        ? null
                        : _signInWithGoogle,

                    style:
                    OutlinedButton
                        .styleFrom(
                      backgroundColor:
                      Colors.white,

                      foregroundColor:
                      textColor,

                      side:
                      const BorderSide(
                        color:
                        Color(0xFFE2E2E8),
                        width: 1,
                      ),

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          9999,
                        ),
                      ),
                    ),

                    child:
                    _isGoogleLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child:
                      CircularProgressIndicator(
                        color:
                        primaryColor,
                        strokeWidth:
                        2,
                      ),
                    )
                        : Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .center,

                      children: [
                        // Simple Google icon.
                        // Replace with your own Google
                        // asset if your design already has one.
                        Container(
                          width:
                          22,
                          height:
                          22,
                          alignment:
                          Alignment
                              .center,
                          child:
                          Text(
                            'G',
                            style:
                            GoogleFonts
                                .plusJakartaSans(
                              fontSize:
                              20,
                              fontWeight:
                              FontWeight
                                  .w700,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 12,
                        ),

                        Text(
                          'Continue with Google',
                          style:
                          GoogleFonts
                              .plusJakartaSans(
                            fontSize:
                            15,
                            fontWeight:
                            FontWeight
                                .w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // =================================================
                // SWITCH MODE
                // =================================================

                Center(
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                    children: [
                      Text(
                        _isCreateAccount
                            ? 'Already have an account?'
                            : "Don't have an account?",

                        style:
                        GoogleFonts
                            .plusJakartaSans(
                          fontSize: 14,
                          color:
                          secondaryTextColor,
                        ),
                      ),

                      TextButton(
                        onPressed:
                        (_isLoading ||
                            _isGoogleLoading)
                            ? null
                            : _toggleMode,

                        child: Text(
                          _isCreateAccount
                              ? 'Sign In'
                              : 'Create Account',

                          style: GoogleFonts
                              .plusJakartaSans(
                            fontSize: 14,
                            fontWeight:
                            FontWeight.w600,
                            color:
                            primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
