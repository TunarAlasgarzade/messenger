import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:messenger/services/profile_service.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _profileService = ProfileService();

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    
    await OneSignal.login(uid);
    await _firestore.collection("Users").doc(uid).set(
      {
        "email": email,
        "uid": uid
      }
    );
    await _profileService.setStatus(true);
  }

  Future<void> signUpWithEmailAndPassword(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;

    await OneSignal.login(uid);
    await _firestore.collection("Users").doc(uid).set(
      {
        "email": email,
        "uid": uid
      }
    );
    await _profileService.setStatus(true);
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    await _profileService.setStatus(false);
    await OneSignal.logout();
    await _auth.signOut();
  }

  Future<void> deleteAccount(String password) async {
    final currentUserID = _auth.currentUser!.uid;
    final user = _auth.currentUser!;
    final credential = EmailAuthProvider.credential(
      email: user.email!, 
      password: password
    );

    try {
      await user.reauthenticateWithCredential(credential);
      await _profileService.deleteProfilePhoto();
      await _deleteSubcollection(currentUserID, "profile");
      await _deleteSubcollection(currentUserID, "contacts");
      await _deleteSubcollection(currentUserID, "blocked_contacts");
      await _firestore.collection("Users").doc(currentUserID).delete();
      await OneSignal.logout();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == "wrong-password" || e.code == "invalid-credential") {
        throw Exception("Incorrect password.");
      } 
      rethrow;
    }
  }

  Future<void> _deleteSubcollection(String uid, String collectionName) async {
    final collection = _firestore
        .collection("Users")
        .doc(uid)
        .collection(collectionName);
    final documents = await collection.get();
    for (final document in documents.docs) {
      await document.reference.delete();
    }
  }
}