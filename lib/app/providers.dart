import 'package:beez_dms/core/utils/const.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Firebase Providers
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => fireStoreAuth!);
final firestoreProvider = Provider<FirebaseFirestore>((ref) => fireStore!);
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return firebaseStorage!;
});

// Connectivity Provider
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

// Auth State Provider
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});
final authProvider = Provider<FirebaseAuth>((ref) {
  return fireStoreAuth!;
});
