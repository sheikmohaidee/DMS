import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrialService {
  final FirebaseFirestore _firestore;
  static const String _configDocId = 'trial_settings';

  TrialService(this._firestore);

  Stream<Map<String, dynamic>> _getConfigStream() {
    return _firestore
        .collection(COLLECTION_APP_CONFIG)
        .doc(_configDocId)
        .snapshots()
        .asyncMap((snapshot) async {
      if (!snapshot.exists) {
        // Initialize with default trial settings if document doesn't exist
        await _initializeDefaultConfig();
        return TrialConfig.defaults().toMap();
      }
      return snapshot.data()!;
    });
  }

  Future<void> _initializeDefaultConfig() async {
    await _firestore
        .collection(COLLECTION_APP_CONFIG)
        .doc(_configDocId)
        .set(TrialConfig.defaults().toMap());
  }

  Stream<bool> isTrialActiveStream() {
    return _getConfigStream().map((config) {
      // Check manual overrides first
      if (config['trialEnabled'] == false) return false;

      // Calculate trial status based on duration
      // Calculate trial status based on duration
      DateTime trailStartDate;
      try {
        if (config['startDate'] is Timestamp) {
          trailStartDate = (config['startDate'] as Timestamp).toDate();
        } else if (config['startDate'] is String) {
          trailStartDate = DateTime.parse(config['startDate']);
        } else {
          trailStartDate = DateTime.now(); // Fallback
        }
      } catch (e) {
        trailStartDate = DateTime.now();
      }
      final trialDuration = config['trialDurationDays'] ?? 7;
      final trialEndDate = trailStartDate.add(Duration(days: trialDuration));

      return DateTime.now().isBefore(trialEndDate);
    });
  }
}
