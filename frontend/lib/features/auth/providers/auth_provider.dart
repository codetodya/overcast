import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:overcast/core/constants.dart';
import 'package:overcast/features/auth/models/user_model.dart';
import 'package:overcast/features/auth/repositories/auth_repository.dart';

/// In dev mode, emits a non-null sentinel so the router treats us as "logged in".
/// In production, streams real Firebase auth state.
final authStateProvider = StreamProvider<Object?>((ref) {
  if (kDevMode) {
    return Stream.value('dev-user');
  }
  return FirebaseAuth.instance.authStateChanges();
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final value = authState.valueOrNull;
  if (value == null) return null;

  if (kDevMode) {
    return UserModel(
      id: 'dev-user-id',
      firebaseUid: 'dev-firebase-uid',
      email: 'dev@overcast.local',
      displayName: 'Dev User',
      createdAt: DateTime.now(),
    );
  }

  final repo = ref.watch(authRepositoryProvider);
  return repo.verifyToken();
});

Future<UserCredential> signInWithGoogle() async {
  final googleUser = await GoogleSignIn().signIn();
  if (googleUser == null) {
    throw FirebaseAuthException(
      code: 'sign-in-cancelled',
      message: 'Google sign-in was cancelled',
    );
  }

  final googleAuth = await googleUser.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );

  return FirebaseAuth.instance.signInWithCredential(credential);
}

Future<UserCredential> signInWithEmail(
  String email,
  String password,
) async {
  return FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
}

Future<UserCredential> signUpWithEmail(
  String email,
  String password,
) async {
  return FirebaseAuth.instance.createUserWithEmailAndPassword(
    email: email,
    password: password,
  );
}

Future<void> signOut() async {
  if (kDevMode) return;
  await GoogleSignIn().signOut();
  await FirebaseAuth.instance.signOut();
}

class FirebaseAuthException implements Exception {
  final String code;
  final String message;

  FirebaseAuthException({required this.code, required this.message});

  @override
  String toString() => 'FirebaseAuthException($code): $message';
}
