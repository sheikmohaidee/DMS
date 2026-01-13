import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:uuid/uuid.dart';

import '../../sales/provider/sale_provider.dart';
import '../model/purchase_order_model.dart';

final purchaseOrderRepositoryProvider =
    Provider<PurchaseOrderRepository>((ref) {
  return PurchaseOrderRepository(
    firestore: ref.read(firestoreProvider),
  );
});

class PurchaseOrderRepository extends StateNotifier<List<PurchaseOrder>> {
  final FirebaseFirestore firestore;
  final Uuid _uuid = const Uuid();

  PurchaseOrderRepository({
    required this.firestore,
  }) : super([]) {
    watchPurchaseOrders().listen((purchaseOrder) {
      state = purchaseOrder;
    });
  }

  Stream<List<PurchaseOrder>> watchPurchaseOrders() {
    return firestore
        .collection(COLLECTION_PURCHASE_ORDERS)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PurchaseOrder.fromMap(doc.data()))
          .toList();
    });
  }

  Future<PurchaseOrder?> getPurchaseOrderById(String id) async {
    final doc =
        await firestore.collection(COLLECTION_PURCHASE_ORDERS).doc(id).get();
    return doc.exists ? PurchaseOrder.fromMap(doc.data()!) : null;
  }

  Future<void> addPurchaseOrder({
    required String vendorName,
    required String productId,
    required int qtyInStock,
    required double currentPrice,
    required double purchasePrice,
    required double sellingPrice,
    required int newQty,
  }) async {
    final purchaseOrder = PurchaseOrder(
      id: _uuid.v4(),
      vendorName: vendorName,
      productId: productId,
      qtyInStock: qtyInStock,
      currentPrice: currentPrice,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      newQty: newQty,
      createdAt: Timestamp.fromDate(DateTime.now()),
      poNumber: generateUuidPoNumber(),
    );

    await firestore
        .collection(COLLECTION_PURCHASE_ORDERS)
        .doc(purchaseOrder.id)
        .set(purchaseOrder.toMap());
  }

  Future<void> updatePurchaseOrder(PurchaseOrder purchaseOrder) async {
    await firestore
        .collection(COLLECTION_PURCHASE_ORDERS)
        .doc(purchaseOrder.id)
        .update(purchaseOrder.toMap());
  }

  Future<void> deletePurchaseOrder(String purchaseOrderId) async {
    await firestore
        .collection(COLLECTION_PURCHASE_ORDERS)
        .doc(purchaseOrderId)
        .delete();
  }
}

// Provider
final vendorProvider =
    StateNotifierProvider<PurchaseOrderRepository, List<PurchaseOrder>>(
  (ref) => PurchaseOrderRepository(firestore: ref.read(firestoreProvider)),
);

// vendors list provider
final vendorListProvider = Provider<List<String>>((ref) {
  Iterable<String> vendors = [];
  try {
    vendors = ref.watch(vendorProvider).map((product) => product.vendorName);
    return vendors.toSet().toList()..sort((a, b) => a.compareTo(b));
  } catch (e) {
    return [];
  }
});

final purchaseOrderHistoryProvider = StreamProvider<List<PurchaseOrder>>((ref) {
  final firestore = ref.read(firestoreProvider);
  return firestore
      .collection(COLLECTION_PURCHASE_ORDERS)
      .where('createdAt', isGreaterThanOrEqualTo: utils.getSevenDaysBefore())
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => PurchaseOrder.fromMap(doc.data()))
          .toList());
});
