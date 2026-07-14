import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register User
  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'uid': credential.user!.uid,
        'name': name.trim(),
        'email': email.trim(),
        'profileImage': '',
        'about': 'Hey there! I am using Let\'s Chat.',
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Email already exists';

        case 'invalid-email':
          return 'Invalid email';

        case 'weak-password':
          return 'Password should be at least 6 characters';

        default:
          return e.message;
      }
    } catch (e) {
      return e.toString();
    }
  }

  // Login User
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .update({
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'User not found';

        case 'wrong-password':
          return 'Incorrect password';

        case 'invalid-email':
          return 'Invalid email';

        case 'invalid-credential':
          return 'Invalid email or password';

        default:
          return e.message;
      }
    } catch (e) {
      return e.toString();
    }
  }

  // Logout
  Future<void> logout() async {
    if (_auth.currentUser != null) {
      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .update({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }

    await _auth.signOut();
  }

  // Current User
  User? get currentUser => _auth.currentUser;
}