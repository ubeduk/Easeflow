
import 'package:flutter/material.dart';

import '../../services/firebase_auth_service.dart';
import 'onboarding_details_screen.dart';
import 'home_screen.dart';

class OtpScreen extends StatefulWidget {
const OtpScreen({
super.key,
});

@override
State<OtpScreen> createState() =>
_OtpScreenState();
}

class _OtpScreenState
extends State<OtpScreen> {

final TextEditingController otpController =
TextEditingController();

bool isLoading = false;

Future<void> verifyOtp() async {
final otp =
otpController.text.trim();

if (otp.length != 6) {
showMessage(
'Enter the 6-digit OTP.',
);
return;
}

setState(() {
isLoading = true;
});

try {
final user =
await FirebaseAuthService.instance
    .verifyOtp(
otp: otp,
);

if (!mounted) return;

if (user == null) {
throw Exception(
'Authentication failed.',
);
}

// Check Firestore profile
final document =
await FirebaseAuthService.instance
    .getCurrentUserDocument();

if (!mounted) return;

final data = document.data();

final bool profileCompleted =
data?['profileCompleted'] == true;

setState(() {
isLoading = false;
});

if (profileCompleted) {

Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (_) =>
const HomeScreen(),
),
(route) => false,
);

} else {

Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (_) =>
const OnboardingDetailsScreen(),
),
(route) => false,
);
}

} catch (e) {

if (!mounted) return;

setState(() {
isLoading = false;
});

showMessage(
e.toString(),
);
}
}

void showMessage(String message) {
ScaffoldMessenger.of(context)
    .showSnackBar(
SnackBar(
content: Text(message),
),
);
}

@override
void dispose() {
otpController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text(
'Verify OTP',
),
),

body: Padding(
padding: const EdgeInsets.all(20),

child: Column(
children: [

TextField(
controller: otpController,
keyboardType:
TextInputType.number,
maxLength: 6,
decoration:
const InputDecoration(
labelText: 'Enter OTP',
border:
OutlineInputBorder(),
),
),

const SizedBox(height: 20),

SizedBox(
width: double.infinity,
height: 52,

child: ElevatedButton(
onPressed:
isLoading
? null
    : verifyOtp,

child: isLoading
? const CircularProgressIndicator()
    : const Text(
'VERIFY OTP',
),
),
),
],
),
),
);
}
}
