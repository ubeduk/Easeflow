import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController =
  TextEditingController();

  bool _isLoading = false;
  bool _emailSent = false;

  static const Color primaryColor =
  Color(0xFF805253);

  static const Color backgroundColor =
  Color(0xFFFAF9FF);

  static const Color textColor =
  Color(0xFF1A1B20);

  static const Color secondaryTextColor =
  Color(0xFF6F7180);

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);
  }

  Future<void> _sendResetEmail() async {
    final String email =
    _emailController.text.trim();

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

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.setLanguageCode('en');

      // ADD THIS HERE
      final ActionCodeSettings actionCodeSettings =
      ActionCodeSettings(
        url:
        'https://easeflow-ca1cb.firebaseapp.com/reset-password',

        handleCodeInApp: true,

        androidPackageName:
        'com.example.easeflow',

        androidInstallApp: true,

        androidMinimumVersion: '1',
      );

      // THEN USE IT HERE
      await FirebaseAuth.instance
          .sendPasswordResetEmail(
        email: email,
        actionCodeSettings:
        actionCodeSettings,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _emailSent = true;
      });

      _showMessage(
        'Password reset email sent.',
      );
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
        'Unable to send password reset email.',
      );
    }
  }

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
        'No account was found with this email address.';
        break;

      case 'network-request-failed':
        message =
        'Please check your internet connection.';
        break;

      case 'too-many-requests':
        message =
        'Too many requests. Please try again later.';
        break;

      case 'operation-not-allowed':
        message =
        'Email/password authentication is not enabled.';
        break;

      default:
        message =
            e.message ??
                'Unable to send password reset email.';
    }

    debugPrint(
      'Firebase error code: ${e.code}',
    );

    debugPrint(
      'Firebase error message: ${e.message}',
    );

    _showMessage(message);
  }

  void _useAnotherEmail() {
    setState(() {
      _emailSent = false;
    });

    _emailController.clear();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
          ),
        ),
        behavior:
        SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          onPressed: _isLoading
              ? null
              : () {
            Navigator.of(context).pop();
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textColor,
            size: 21,
          ),
        ),

        title: Text(
          'Forgot Password',
          style: GoogleFonts.literata(
            fontSize: 27,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        titleSpacing: 0,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 30,
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 10),

              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color:
                    primaryColor.withOpacity(
                      0.10,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    size: 46,
                    color: primaryColor,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Center(
                child: Text(
                  _emailSent
                      ? 'Check your email'
                      : 'Reset your password',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.literata(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Center(
                child: Text(
                  _emailSent
                      ? 'We sent a password reset link to your email address.'
                      : 'Enter the email address associated with your EaseFlow account and we will send you a password reset link.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    height: 1.55,
                    color: secondaryTextColor,
                  ),
                ),
              ),

              const SizedBox(height: 34),

              if (!_emailSent) ...[
                Text(
                  'Email Address',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: _emailController,
                  keyboardType:
                  TextInputType.emailAddress,
                  textInputAction:
                  TextInputAction.done,
                  enabled: !_isLoading,

                  onSubmitted: (_) {
                    if (!_isLoading) {
                      _sendResetEmail();
                    }
                  },

                  decoration: InputDecoration(
                    hintText: 'example@gmail.com',

                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: secondaryTextColor,
                    ),

                    filled: true,
                    fillColor: Colors.white,

                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),

                    hintStyle:
                    GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF9295AB),
                    ),

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(9999),
                      borderSide:
                      const BorderSide(
                        color: Color(0xFFDAC1C0),
                        width: 1,
                      ),
                    ),

                    enabledBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(9999),
                      borderSide:
                      const BorderSide(
                        color: Color(0xFFE2E2E8),
                        width: 1,
                      ),
                    ),

                    focusedBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(9999),
                      borderSide:
                      const BorderSide(
                        color: primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : _sendResetEmail,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      primaryColor.withOpacity(0.60),
                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(9999),
                      ),
                    ),

                    child: _isLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child:
                      CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      'SEND RESET LINK',
                      style:
                      GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(24),

                    boxShadow: [
                      BoxShadow(
                        color:
                        primaryColor.withOpacity(
                          0.05,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,

                        decoration: BoxDecoration(
                          color:
                          primaryColor.withOpacity(
                            0.10,
                          ),
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons
                              .mark_email_read_outlined,
                          size: 32,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Password reset link sent',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.literata(
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'We sent a password reset link to:',
                        textAlign: TextAlign.center,
                        style:
                        GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: secondaryTextColor,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        _emailController.text.trim(),
                        textAlign: TextAlign.center,
                        style:
                        GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding:
                        const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF9FF),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),

                        child: Text(
                          'Open your email and tap the password reset link. EaseFlow will open automatically if the app-link configuration is installed correctly.',
                          textAlign: TextAlign.center,
                          style:
                          GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            height: 1.5,
                            color:
                            secondaryTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Center(
                  child: TextButton(
                    onPressed:
                    _isLoading
                        ? null
                        : _useAnotherEmail,
                    child: Text(
                      'Use another email',
                      style:
                      GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                    Navigator.of(context).pop();
                  },

                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: primaryColor,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        'Back to Sign In',
                        style:
                        GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}