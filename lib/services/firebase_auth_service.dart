
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
FirebaseAuthService._();

static final FirebaseAuthService instance =
FirebaseAuthService._();

final FirebaseAuth _auth = FirebaseAuth.instance;

final FirebaseFirestore _firestore =
FirebaseFirestore.instance;

String? _verificationId;

int? _resendToken;

// ============================================================
// SEND OTP
// ============================================================

Future<void> sendOtp({
required String phoneNumber,
required void Function() onCodeSent,
required void Function(String message) onError,
}) async {
try {
await _auth.verifyPhoneNumber(
phoneNumber: phoneNumber,

timeout: const Duration(seconds: 60),

verificationCompleted:
(PhoneAuthCredential credential) async {
try {
await _signInWithCredential(credential);
} catch (e) {
onError(e.toString());
}
},

verificationFailed:
(FirebaseAuthException e) {
onError(
e.message ??
'Phone verification failed.',
);
},

codeSent: (
String verificationId,
int? resendToken,
) {
_verificationId = verificationId;
_resendToken = resendToken;

onCodeSent();
},

codeAutoRetrievalTimeout:
(String verificationId) {
_verificationId = verificationId;
},

forceResendingToken: _resendToken,
);
} catch (e) {
onError(e.toString());
}
}

// ============================================================
// VERIFY OTP
// ============================================================

Future<User?> verifyOtp({
required String otp,
}) async {
if (_verificationId == null) {
throw Exception(
'Verification session expired. Please request OTP again.',
);
}

if (otp.length != 6) {
throw Exception(
'Please enter a valid 6-digit OTP.',
);
}

final credential =
PhoneAuthProvider.credential(
verificationId: _verificationId!,
smsCode: otp,
);

return await _signInWithCredential(
credential,
);
}

// ============================================================
// SIGN IN
// ============================================================

Future<User?> _signInWithCredential(
PhoneAuthCredential credential,
) async {
final UserCredential result =
await _auth.signInWithCredential(
credential,
);

final User? user = result.user;

if (user == null) {
throw Exception(
'Firebase user could not be created.',
);
}

// Create/update users/{uid}
await _createOrUpdateUser(user);

return user;
}

// ============================================================
// CREATE FIRESTORE USER
// ============================================================

Future<void> _createOrUpdateUser(
User user,
) async {
final userRef = _firestore
    .collection('users')
    .doc(user.uid);

final snapshot = await userRef.get();

if (!snapshot.exists) {
await userRef.set({
'uid': user.uid,
'phone': user.phoneNumber,
'provider': 'phone',
'authenticated': true,
'profileCompleted': false,
'createdAt':
FieldValue.serverTimestamp(),
'lastLogin':
FieldValue.serverTimestamp(),
});
} else {
await userRef.set({
'uid': user.uid,
'phone': user.phoneNumber,
'provider': 'phone',
'authenticated': true,
'lastLogin':
FieldValue.serverTimestamp(),
}, SetOptions(merge: true));
}
}

// ============================================================
// CURRENT USER
// ============================================================

User? get currentUser {
return _auth.currentUser;
}

// ============================================================
// CURRENT UID
// ============================================================

String? get currentUid {
return _auth.currentUser?.uid;
}

// ============================================================
// USER DOCUMENT
// ============================================================

Future<DocumentSnapshot<Map<String, dynamic>>>
getCurrentUserDocument() async {
final user = _auth.currentUser;

if (user == null) {
throw Exception(
'No authenticated Firebase user.',
);
}

return await _firestore
    .collection('users')
    .doc(user.uid)
    .get();
}

// ============================================================
// SIGN OUT
// ============================================================

Future<void> signOut() async {
await _auth.signOut();
}
}
