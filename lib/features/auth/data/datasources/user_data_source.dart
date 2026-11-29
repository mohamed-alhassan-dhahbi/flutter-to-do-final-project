import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo_app_2026/core/firebase/auth_service.dart';
import 'package:todo_app_2026/features/auth/data/models/user_model.dart';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

abstract class UserDataSource {
  Future<UserCredential> registerUser(UserModel userModel);
  Future<UserCredential> signInUser(UserModel userModel);
  Future<void> signOutUser();

  // ---- Profile ----
  Future<UserModel> getCurrentUser({required bool refresh});
  Future<void> updateProfile(UserModel userModel);
  Future<void> changeEmail(String newEmail, String currentPassword);
  Future<void> changePassword(String newPassword, String currentPassword);
  Future<void> deleteAccount(String currentPassword);
  Future<void> deactivateAccount(String currentPassword);
}

class UserDataSourceImpl implements UserDataSource {
  final AuthService authService;
  final FirebaseFirestore firestore;

  UserDataSourceImpl({required this.authService, required this.firestore});

  @override
  Future<UserCredential> registerUser(UserModel userModel) async {
    final credential = await authService.signUpWithEmailAndPassword(
      email: userModel.email,
      password: userModel.password,
    );
    // save the name typed in the register form
    await credential.user?.updateDisplayName(userModel.name);
    return credential;
  }

  @override
  Future<UserCredential> signInUser(UserModel userModel) async {
    final credential = await authService.signInWithEmailAndPassword(
      email: userModel.email,
      password: userModel.password,
    );
    // logging in again reactivates a deactivated account
    try {
      await firestore.collection('users').doc(credential.user!.uid).set(
        {'isActive': true},
        SetOptions(merge: true),
      );
    } on FirebaseException {
      // the user is already signed in: don't report the login as failed
    }
    return credential;
  }

  @override
  Future<void> signOutUser() {
    return authService.signOut();
  }

  // ---- Profile ----
  User get _user {
    final user = authService.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    return user;
  }

  Future<void> _reauthenticate(String currentPassword) async {
    final credential = EmailAuthProvider.credential(
      email: _user.email!,
      password: currentPassword,
    );
    await _user.reauthenticateWithCredential(credential);
  }

  @override
  Future<UserModel> getCurrentUser({required bool refresh}) async {
    if (refresh) await _user.reload();
    return UserModel.fromFirebaseAuth(_user);
  }

  @override
  Future<void> updateProfile(UserModel userModel) async {
    await _user.updateDisplayName(userModel.name);
    await _user.updatePhotoURL(userModel.profilURL);
  }

    @override
  Future<void> changeEmail(String newEmail, String currentPassword) async {
    // 1. check the current password
    await _reauthenticate(currentPassword);
    final idToken = await _user.getIdToken(true);

    // 2. change the email directly with the Firebase Auth REST API
    final apiKey = Firebase.app().options.apiKey;
    final response = await http.post(
      Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:update?key=$apiKey',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': idToken,
        'email': newEmail,
        'returnSecureToken': true,
      }),
    );

    if (response.statusCode != 200) {
      final String error = jsonDecode(response.body)['error']['message'];
      final code = switch (error) {
        'EMAIL_EXISTS' => 'email-already-in-use',
        'INVALID_EMAIL' => 'invalid-email',
        _ => 'operation-not-allowed',
      };
      throw FirebaseAuthException(code: code, message: error);
    }

    // 3. sign in again so the app gets a fresh session with the new email
    try {
      await authService.signInWithEmailAndPassword(
        email: newEmail,
        password: currentPassword,
      );
    } catch (_) {
      // the email has changed: ask the user to log in again
      await authService.signOut();
    }
  }

  @override
  Future<void> changePassword(
      String newPassword, String currentPassword) async {
    await _reauthenticate(currentPassword);
    await _user.updatePassword(newPassword);
  }

  @override
  Future<void> deleteAccount(String currentPassword) async {
    // 1. re-authenticate first: if it fails, nothing is deleted
    await _reauthenticate(currentPassword);
    // 2. delete the user's data while the user is still signed in (rules)
    final userDoc = firestore.collection('users').doc(_user.uid);
    await _deleteCollection(userDoc.collection('tasks'));
    await _deleteCollection(userDoc.collection('categories'));
    await userDoc.delete(); // the user document (isActive flag)
    // 3. delete the account
    await _user.delete();
  }

  @override
  Future<void> deactivateAccount(String currentPassword) async {
    await _reauthenticate(currentPassword);
    // nothing is deleted: we only mark the account, then sign out
    await firestore.collection('users').doc(_user.uid).set(
      {
        'isActive': false,
        'deactivatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await authService.signOut();
  }

  // a Firestore batch is limited in size, so delete in chunks
  Future<void> _deleteCollection(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    while (true) {
      final snapshot = await collection
          .limit(400)
          .get(const GetOptions(source: Source.server));
      if (snapshot.docs.isEmpty) return;

      final batch = firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}