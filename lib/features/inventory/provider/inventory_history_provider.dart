import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inventoryHistoryProvider =
    StreamProvider.family<List<RouteModel>, String>((ref, salesmanId) {
  final firestore = ref.read(firestoreProvider);
  final user = ref.watch(userProvider);
  if (user!.role == AppContext.admin.name) {
    return firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .where('createdAt', isGreaterThanOrEqualTo: utils.getSevenDaysBefore())
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RouteModel.fromJson(doc.data()))
            .toList());
  } else {
    return firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .where('createdAt', isGreaterThanOrEqualTo: utils.getSevenDaysBefore())
        .where('salesmanId', isEqualTo: salesmanId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RouteModel.fromJson(doc.data()))
            .toList());
  }
});
