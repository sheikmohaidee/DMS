import 'dart:async';
import 'dart:io';
import 'package:beez_dms/core/exceptions/auth_exceptions.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/session_manager.dart';
import 'package:beez_dms/features/auth/domain/auth_repository.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  Completer<String>? _verificationCompleter;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? fireStoreAuth!,
        _firestore = firestore ?? fireStore!;

  @override
  Future<UserModel?> getUserByPhone(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore
          .collection(COLLECTION_USERS)
          .where('phoneNo', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return null;

      return UserModel.fromMap(querySnapshot.docs.first.data());
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  @override
  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? 'unknown-ios-id';
    }
    return 'unknown-device';
  }

  @override
  Future<String> sendOTP(String phoneNumber) async {
    _verificationCompleter = Completer<String>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          _verificationCompleter
              ?.completeError("Verification completed automatically");
        },
        verificationFailed: (FirebaseAuthException e) {
          _verificationCompleter?.completeError(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationCompleter?.complete(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationCompleter?.complete(verificationId);
        },
        timeout: const Duration(seconds: 60),
      );

      return await _verificationCompleter!.future;
    } catch (e) {
      _verificationCompleter = null;
      throw OTPException('Failed to send OTP: $e');
    }
  }

  @override
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      throw OTPVerificationException('Failed to verify OTP: $e');
    }
  }

  @override
  Future<void> updateDeviceId(String userId, String deviceId) async {
    try {
      await _firestore.collection(COLLECTION_USERS).doc(userId).update({
        'deviceId': deviceId,
        'lastLogin':
            FieldValue.serverTimestamp(), // Optional: add login timestamp
      });
    } catch (e) {
      throw Exception('Failed to update device ID: $e');
    }
  }

  @override
  Future<void> clearDeviceId(String userId) async {
    try {
      await _firestore.collection(COLLECTION_USERS).doc(userId).update({
        'deviceId': '', // Removes the field entirely
        'lastLogout': FieldValue.serverTimestamp(), // Optional
      });
    } catch (e) {
      throw Exception('Failed to clear device ID: $e');
    }
  }

  Future<void> logout(String userId, WidgetRef ref,
      {bool isLogout = true}) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    await SessionManager().setAuthCode(AUTH_CODE);
    try {
      // 1. Clear device ID from Firestore
      if (isLogout) await clearDeviceId(userId);

      // 2. Sign out from Firebase Auth
      await _auth.signOut();

      // 3. Clear user state
      ref.read(userProvider.notifier).clearUser();

      // 4. Clear local storage (SharedPreferences)
      await preferences.clear();
      await SessionManager().setAuthCode(AUTH_CODE);
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  @override
  Future<UserModel?> fetchUserById(String userId) async {
    try {
      if (userId.isEmpty) throw ArgumentError('User ID cannot be empty');

      final userDoc =
          await _firestore.collection(COLLECTION_USERS).doc(userId).get();

      if (!userDoc.exists) return null;

      return UserModel.fromMap(userDoc.data()!);
    } catch (e) {
      throw Exception('Failed to fetch user document: $e');
    }
  }
}
