import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Login, sign up, logout, profile, forgot password.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authChanges => _auth.authStateChanges();

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<String?> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final u = currentUser;
    if (u == null) return null;
    final doc = await _db.collection('users').doc(u.uid).get();
    return doc.data();
  }

  Future<String?> updateProfile({required String name, String? classLevel}) async {
    try {
      final u = currentUser;
      if (u == null) return 'Login kora nai';
      await u.updateDisplayName(name.trim());
      await _db.collection('users').doc(u.uid).set({
        'name': name.trim(),
        if (classLevel != null) 'classLevel': classLevel,
      }, SetOptions(merge: true));
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  String _msg(String code) {
    switch (code) {
      case 'invalid-email': return 'Email ti thik nei';
      case 'user-not-found': return 'Ei email diye account nei';
      case 'wrong-password': return 'Password ti bhul';
      case 'invalid-credential': return 'Email ba password bhul';
      case 'email-already-in-use': return 'Ei email age theke ache';
      case 'weak-password': return 'Password kom porpokkhe 6 akkhor hote hobe';
      case 'network-request-failed': return 'Internet nei';
      default: return 'Kichu ekta bhul hoyeche ($code)';
    }
  }
}