import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<String> sendOTP(String phoneNumber);
  Future<UserModel?> getUserByPhone(String phoneNumber);
  Future<String> getDeviceId(); // Add this
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String smsCode,
  });
  Future<void> updateDeviceId(String userId, String deviceId);
  Future<void> clearDeviceId(String userId);
  Future<UserModel?> fetchUserById(String userId);
}
