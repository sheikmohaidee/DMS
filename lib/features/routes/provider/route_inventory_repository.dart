import 'dart:developer';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/settings/provider/printer_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Utils utils = Utils.instance;

final routeInventoryRepositoryProvider =
    StateNotifierProvider<RouteInventoryRepository, List<RouteModel>>((ref) {
  return RouteInventoryRepository(ref, firestore: ref.read(firestoreProvider));
});

final allRoutes = Provider<List<RouteModel>>((ref) {
  final routes = ref.watch(routeInventoryRepositoryProvider);
  return routes;
});

class RouteInventoryRepository extends StateNotifier<List<RouteModel>> {
  RouteInventoryRepository(this._ref, {required this.firestore}) : super([]);

  final FirebaseFirestore firestore;
  final Ref _ref;

  Future<void> addInvetory(RouteModel inventory) async {
    state = [...state, inventory];
    try {
      await _ref.read(printingServiceProvider).printInventory(inventory);
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> confirmLoad(RouteModel routeModel) async {
    await firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .doc(routeModel.routeId)
        .set(routeModel.toJsonRouteInventory());
  }

  Future<List<RouteModel>> getRouteInventory(String salesmanId) async {
    // this requires an index to be created on the collection
    return firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .where('salesmanId', isEqualTo: salesmanId)
        .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
        .where('createdAt', isLessThanOrEqualTo: utils.getNextDate())
        .get()
        .then((snapshot) {
      return snapshot.docs.map((e) => RouteModel.fromJson(e.data())).toList();
    });
  }

  Future<List<RouteModel>> getRouteInventoryOnSales(String salesmanId) async {
    // this requires an index to be created on the collection
    return firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .where('salesmanId', isEqualTo: salesmanId)
        .where('status', isNotEqualTo: RouteStatus.closed.name)
        .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
        .where('createdAt', isLessThanOrEqualTo: utils.getNextDate())
        .get()
        .then((snapshot) {
      return snapshot.docs.map((e) => RouteModel.fromJson(e.data())).toList();
    });
  }

  Future<void> updateRouteInventory(RouteModel routeModel) async {
    try {
      await firestore
          .collection(COLLECTION_ROUTES_INVENTORY)
          .doc(routeModel.routeId)
          .update(routeModel.toJsonUpdateInventory());
    } catch (e) {
      rethrow;
    }
  }
}
