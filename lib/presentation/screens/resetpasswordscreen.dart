import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String oobCode;

  const ResetPasswordScreen({
    super.key,
    required this.oobCode,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends State<ResetPasswordScreen> {
  final TextEditingController _passwordController =
  TextEditingController();

  final TextEditingController
  _confirmPasswordController =
  TextEditingController();

  bool _checkingCode = true;
  bool _isLoading = false;

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  String? _email;
  String? _errorMessage;

  static const Color primaryColor =
  Color(0xFF805253);

  static const Color backgroundColor =
  Color(0xFFFAF9FF);

  static const Color textColor =
  Color(0xFF1A1B20);

  static const Color secondaryTextColor =
  Color(0xFF6F7180);

  @override
  void initState() {
    super.initState();

    _verifyResetCode();
  }

  // ============================================================
  // VERIFY FIREBASE RESET CODE
  // ============================================================

  Future<void> _verifyResetCode() async {
    try {
      final String email =
      await FirebaseAuth.instance
          .verifyPasswordResetCode(
        widget.oobCode,
      );

      if (!mounted) return;

      setState(() {
        _email = email;
        _checkingCode = false;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _checkingCode = false;
        _errorMessage =
            _firebaseError(e);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _checkingCode = false;
        _errorMessage =
        'This password reset link is invalid or expired.';
      });
    }
  }

  // ============================================================
  // RESET PASSWORD
  // ============================================================

  Future<void> _resetPassword() async {
    final String password =
        _passwordController.text;

    final String confirmPassword =
        _confirmPasswordController.text;

    if (password.isEmpty) {
      _showMessage(
        'Please enter a new password.',
      );
      return;
    }

    if (password.length < 6) {
      _showMessage(
        'Password must contain at least 6 characters.',
      );
      return;
    }

    if (confirmPassword.isEmpty) {
      _showMessage(
        'Please confirm your password.',
      );
      return;
    }

    if (password != confirmPassword) {
      _showMessage(
        'Passwords do not match.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance
          .confirmPasswordReset(
        code: widget.oobCode,
        newPassword: password,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      await _showSuccessDialog();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        _firebaseError(e),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        'Unable to reset the password.',
      );
    }
  }

  // ============================================================
  // SUCCESS
  // ============================================================

  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,

      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(24),
          ),

          title: Text(
            'Password Updated',
            style: GoogleFonts.literata(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          content: Text(
            'Your EaseFlow password has been changed successfully.',
            style:
            GoogleFonts.plusJakartaSans(
              fontSize: 14,
              height: 1.5,
              color: secondaryTextColor,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },

              child: Text(
                'CONTINUE',
                style:
                GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    Navigator.of(context)
        .pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
        const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // ============================================================
  // FIREBASE ERRORS
  // ============================================================

  String _firebaseError(
      FirebaseAuthException e,
      ) {
    switch (e.code) {
      case 'expired-action-code':
        return
          'This password reset link has expired. Please request a new one.';

      case 'invalid-action-code':
        return
          'This password reset link is invalid or has already been used.';

      case 'weak-password':
        return
          'The new password is too weak.';

      case 'user-disabled':
        return
          'This account has been disabled.';

      default:
        return e.message ??
            'Unable to reset the password.';
    }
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

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      backgroundColor,

      appBar: AppBar(
        backgroundColor:
        backgroundColor,
        elevation: 0,
        surfaceTintColor:
        Colors.transparent,

        title: Text(
          'Reset Password',
          style: GoogleFonts.literata(
            fontSize: 27,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),

      body: SafeArea(
        child: _checkingCode
            ? const Center(
          child:
          CircularProgressIndicator(
            color: primaryColor,
          ),
        )
            : _errorMessage != null
            ? _buildErrorView()
            : _buildResetForm(),
      ),
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _buildErrorView() {
    return Padding(
      padding: const EdgeInsets.all(28),

      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [
          const Icon(
            Icons.link_off_rounded,
            size: 64,
            color: primaryColor,
          ),

          const SizedBox(height: 24),

          Text(
            'Reset link unavailable',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 27,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style:
            GoogleFonts.plusJakartaSans(
              fontSize: 14,
              height: 1.5,
              color: secondaryTextColor,
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 56,

            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context)
                    .pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) =>
                    const LoginScreen(),
                  ),
                      (route) => false,
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(9999),
                ),
              ),

              child: Text(
                'BACK TO SIGN IN',
                style:
                GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RESET FORM
  // ============================================================

  Widget _buildResetForm() {
    return SingleChildScrollView(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 30,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,

              decoration:
              BoxDecoration(
                color:
                primaryColor.withOpacity(
                  0.10,
                ),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.lock_reset_rounded,
                size: 44,
                color: primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 28),

          Center(
            child: Text(
              'Create a new password',
              textAlign: TextAlign.center,
              style: GoogleFonts.literata(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Center(
            child: Text(
              _email ?? '',
              textAlign: TextAlign.center,
              style:
              GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 36),

          Text(
            'New Password',
            style:
            GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller:
            _passwordController,
            obscureText:
            !_passwordVisible,
            enabled: !_isLoading,

            decoration:
            InputDecoration(
              hintText:
              'Enter new password',

              prefixIcon:
              const Icon(
                Icons.lock_outline_rounded,
                color: secondaryTextColor,
              ),

              suffixIcon:
              IconButton(
                onPressed: _isLoading
                    ? null
                    : () {
                  setState(() {
                    _passwordVisible =
                    !_passwordVisible;
                  });
                },
                icon: Icon(
                  _passwordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: secondaryTextColor,
                ),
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
                color:
                const Color(0xFF9295AB),
              ),

              border:
              OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(9999),
                borderSide:
                const BorderSide(
                  color:
                  Color(0xFFDAC1C0),
                ),
              ),

              enabledBorder:
              OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(9999),
                borderSide:
                const BorderSide(
                  color:
                  Color(0xFFE2E2E8),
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

          const SizedBox(height: 24),

          Text(
            'Confirm Password',
            style:
            GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller:
            _confirmPasswordController,
            obscureText:
            !_confirmPasswordVisible,
            enabled: !_isLoading,

            decoration:
            InputDecoration(
              hintText:
              'Confirm new password',

              prefixIcon:
              const Icon(
                Icons.lock_outline_rounded,
                color: secondaryTextColor,
              ),

              suffixIcon:
              IconButton(
                onPressed: _isLoading
                    ? null
                    : () {
                  setState(() {
                    _confirmPasswordVisible =
                    !_confirmPasswordVisible;
                  });
                },
                icon: Icon(
                  _confirmPasswordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: secondaryTextColor,
                ),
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
                color:
                const Color(0xFF9295AB),
              ),

              border:
              OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(9999),
                borderSide:
                const BorderSide(
                  color:
                  Color(0xFFDAC1C0),
                ),
              ),

              enabledBorder:
              OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(9999),
                borderSide:
                const BorderSide(
                  color:
                  Color(0xFFE2E2E8),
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

          const SizedBox(height: 36),

          SizedBox(
            width: double.infinity,
            height: 56,

            child: ElevatedButton(
              onPressed:
              _isLoading
                  ? null
                  : _resetPassword,

              style: ElevatedButton.styleFrom(
                backgroundColor:
                primaryColor,
                foregroundColor:
                Colors.white,
                disabledBackgroundColor:
                primaryColor.withOpacity(0.60),
                elevation: 0,

                shape:
                RoundedRectangleBorder(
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
                'RESET PASSWORD',
                style:
                GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}