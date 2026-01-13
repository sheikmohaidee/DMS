import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/settings/model/printer_model.dart'; // IMPORT printer model!
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the current user
final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier(firestore: ref.read(firestoreProvider));
});

// Provider for all users
final allUsersProvider = StreamProvider<List<UserModel>>((ref) {
  final userRepo = ref.read(userRepositoryProvider);
  return userRepo.getAllUsers();
});

// Repository for user operations
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(firestore: ref.read(firestoreProvider));
});

// --- USER NOTIFIER ---
class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier({required this.firestore}) : super(null);

  final FirebaseFirestore firestore;

  // Set current user
  void setUser(UserModel user) {
    state = user;
  }

  void clearUser() {
    state = null;
  }

  // Update user profile (full update)
  Future<void> updateUser(UserModel user) async {
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .doc(user.userId)
          .update(user.toMap());
      state = user; // Update local provider state
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  // ----------- PRINTERS LOGIC -------------
  // Update only the printers array in Firestore, and local state
  Future<void> setUserPrinters(List<Printer> printers) async {
    if (state == null) return;
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .doc(state!.userId)
          .update({'printers': printers.map((p) => p.toJson()).toList()});
      state = state!.copyWith(printers: printers);
    } catch (e) {
      print('Error updating printers: $e');
      rethrow;
    }
  }
}

// --- USER REPOSITORY ---
class UserRepository {
  UserRepository({required this.firestore});
  final FirebaseFirestore firestore;

  // Create a new user
  Future<void> addUser(UserModel user) async {
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .doc(user.userId)
          .set(user.toMap());
    } catch (e) {
      print('Error adding user: $e');
      rethrow;
    }
  }

  // Get all users
  Stream<List<UserModel>> getAllUsers() {
    return firestore.collection(COLLECTION_USERS).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  // Get user by id
  Future<UserModel?> getUser(String userId) async {
    final snapshot =
        await firestore.collection(COLLECTION_USERS).doc(userId).get();
    if (snapshot.exists) {
      return UserModel.fromMap(snapshot.data()!);
    } else {
      return null;
    }
  }

  // Update user (full update)
  Future<void> updateUser(UserModel user) async {
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .doc(user.userId)
          .update(user.toMap());
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<void> forceLogoutUser(UserModel user) async {
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .doc(user.userId)
          .update({'deviceId': ''});
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<void> adminForceLogout(String phoneNo) async {
    try {
      await firestore
          .collection(COLLECTION_USERS)
          .where('phoneNo', isEqualTo: phoneNo)
          .where('role', isEqualTo: AppContext.admin.name)
          .get()
          .then((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          snapshot.docs.first.reference.update({'deviceId': ''});
        }
      });
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  // Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await firestore.collection(COLLECTION_USERS).doc(userId).delete();
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }
}
