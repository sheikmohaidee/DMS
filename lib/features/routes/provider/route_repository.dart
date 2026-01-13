import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Utils utils = Utils.instance;

final routeRepositoryProvider =
    StateNotifierProvider<RouteRepository, List<RouteModel>>((ref) {
  return RouteRepository(firestore: ref.read(firestoreProvider));
});

final allRoutes = Provider<List<RouteModel>>((ref) {
  final routes = ref.watch(routeRepositoryProvider);
  return routes;
});

final currentRoutesProvider = StreamProvider<List<RouteModel>>((ref) {
  final routeRepo = ref.read(routeRepositoryProvider.notifier);
  return routeRepo.getCurrentRoutes(ref);
});

class RouteRepository extends StateNotifier<List<RouteModel>> {
  RouteRepository({required this.firestore}) : super([]);

  final FirebaseFirestore firestore;

  bool _isTodayVisitDay(List<WeekDay> visitDays) {
    final today = DateTime.now().weekday;
    final weekDay = WeekDay.values[(today) % 7];
    return visitDays.contains(weekDay);
  }

  Stream<List<RouteModel>> getCurrentRoutes(Ref ref) {
    final user = ref.watch(userProvider);
    return firestore
        .collection(COLLECTION_ROUTES)
        .where('salesmanId', isEqualTo: user!.userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return [];

      final routes =
          snapshot.docs.map((doc) => RouteModel.fromJson(doc.data())).toList();

      // Filter routes where today is a visit day
      final todayRoutes =
          routes.where((route) => _isTodayVisitDay(route.visitDays)).toList();

      return todayRoutes;
    });
  }

// Create a new Route
  Future<void> addRoute(RouteModel routeModel) async {
    await firestore
        .collection(COLLECTION_ROUTES)
        .doc(routeModel.routeId)
        .set(routeModel.toJsonRoute());
  }

  // Read all Routes
  Stream<List<RouteModel>> getAllRoutes() {
    return firestore.collection(COLLECTION_ROUTES).snapshots().map((snapshot) =>
        snapshot.docs.map((e) => RouteModel.fromJson(e.data())).toList());
  }

// Read a single Route by ID
  Future<RouteModel?> getRoute(String routeId) async {
    final doc =
        await firestore.collection(COLLECTION_ROUTES).doc(routeId).get();
    if (doc.exists) {
      return RouteModel.fromJson(doc.data()!);
    }
    return null;
  }

  // Read a single Route by saleId
  Future<RouteModel?> getRouteBySalesman(String salesmanId) async {
    final query = await firestore
        .collection(COLLECTION_ROUTES)
        .where('salesmanId', isEqualTo: salesmanId)
        .get();
    if (query.docs.isNotEmpty) {
      return RouteModel.fromJson(query.docs.first.data());
    }
    return null;
  }

// Update an existing Route
  Future<void> editRoute(RouteModel routeModel) async {
    await firestore
        .collection(COLLECTION_ROUTES)
        .doc(routeModel.routeId)
        .update(routeModel.toJsonRoute());
  }

// Delete a Route by ID
  Future<void> deleteRoute(String routeId) async {
    await firestore.collection(COLLECTION_ROUTES).doc(routeId).delete();
  }

  // Read all Users
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await firestore.collection(COLLECTION_USERS).get();
    return snapshot.docs.map((e) => UserModel.fromMap(e.data())).toList();
  }

  // Read all Routes
  Future<List<RouteModel>> getAllRoute() {
    return firestore
        .collection(COLLECTION_ROUTES)
        .get()
        .then((snapshot) => snapshot.docs.map((e) {
              return RouteModel.fromJson(e.data());
            }).toList());
  }
}
