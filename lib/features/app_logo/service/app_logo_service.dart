import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppLogoService {
  final FirebaseFirestore _firestore;
  static const String _configDocId = 'app_logo';

  AppLogoService(this._firestore);

  Stream<Map<String, dynamic>> _getConfigStream() {
    return _firestore
        .collection(COLLECTION_APP_CONFIG)
        .doc(_configDocId)
        .snapshots()
        .asyncMap((snapshot) async {
      if (!snapshot.exists) {
        await _initializeDefaultConfig();
        return AppLogo.fromMap(snapshot.data()!).toMap();
      }
      return snapshot.data()!;
    });
  }

  Future<void> _initializeDefaultConfig() async {
    await _firestore
        .collection(COLLECTION_APP_CONFIG)
        .doc(_configDocId)
        .set(AppLogo.defaults().toMap());
  }

  Stream<AppLogo> appLogo() {
    return _getConfigStream().map((map) => AppLogo.fromMap(map));
  }
}
