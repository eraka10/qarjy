import 'package:firebase_auth/firebase_auth.dart';

import 'finance_repository.dart';

/// Firebase Authentication арқылы тіркелу, кіру және шығу
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// Пайдаланушының кіру күйінің өзгерісін бақылау
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Тіркелу: Auth-та аккаунт ашу + Firestore-да профиль құжатын құру
  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) return;
    await user.updateDisplayName(name.trim());
    try {
      await FinanceRepository(user.uid).createProfile(name.trim(), email.trim());
    } catch (_) {
      // Профиль сақталмаса да, аккаунт ашылды — кейін қайта жазылады
    }
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();

  /// FirebaseAuthException кодтарын қазақша хабарламаға айналдыру
  static String messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email форматы қате';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email немесе құпиясөз қате';
      case 'email-already-in-use':
        return 'Бұл email бұрын тіркелген';
      case 'weak-password':
        return 'Құпиясөз тым әлсіз';
      case 'user-disabled':
        return 'Бұл аккаунт бұғатталған';
      case 'too-many-requests':
        return 'Әрекет тым көп. Біраздан кейін қайталаңыз';
      case 'network-request-failed':
        return 'Интернет байланысы жоқ';
      default:
        return 'Қате: ${e.message ?? e.code}';
    }
  }
}
