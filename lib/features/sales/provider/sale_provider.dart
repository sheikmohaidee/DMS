import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:beez_dms/features/inventory/provider/invoice_provider.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Utils utils = Utils.instance;

final saleRepositoryProvider =
    StateNotifierProvider<RouteInventoryRepository, List<RouteModel>>((ref) {
  return RouteInventoryRepository(
      firestore: ref.read(firestoreProvider), ref: ref);
});

final allSales = Provider<List<RouteModel>>((ref) {
  final sales = ref.watch(saleRepositoryProvider);
  return sales;
});
final pendingSalesProvider = StreamProvider<List<Sale>>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final user = ref.watch(userProvider);

  return firestore
      .collection(COLLECTION_SALES)
      .where('salesmanId', isEqualTo: user!.userId)
      .where('status', isEqualTo: LegacyOrderStatus.pending.name)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => Sale.fromMap(doc.data())).toList();
  });
});

// product category list provider
final categoryListProvider = Provider<List<String>>((ref) {
  Iterable<String> categories = [];
  final appContext = ref.watch(appContextNotifier);
  final isLoadProductCart = appContext == AppContext.salesman.name;
  try {
    if (isLoadProductCart) {
      categories =
          ref.watch(productProvider).map((product) => product.category);
    } else {
      categories =
          ref.watch(allSales).first.inventory.map((e) => e.categoryName);
    }
    return categories.toSet().toList()..sort((a, b) => a.compareTo(b));
  } catch (e) {
    return [];
  }
});

// selected category index provider
final selectedCategoryProvider =
    StateProvider<String>((ref) => ref.watch(categoryListProvider)[0]);

final getAvailableQuantity = Provider.family<int, String>((ref, productId) {
  final localCart = ref.watch(getAllCartItems);
  return localCart
      .firstWhere((element) => element.productId == productId)
      .availableStock;
});
final selectedSales = StateProvider<Sale>((ref) {
  return Sale.emptyModel;
});

final selectedSalesNotifier =
    StateNotifierProvider<SelectedSalesNotifier, Sale>((ref) {
  return SelectedSalesNotifier(ref.watch(selectedSales));
});

class SelectedSalesNotifier extends StateNotifier<Sale> {
  SelectedSalesNotifier(super.isCustomerSelected);

  void setSales(Sale value) {
    state = value;
  }
}

class RouteInventoryRepository extends StateNotifier<List<RouteModel>> {
  final FirebaseFirestore firestore;
  final Ref ref;

  RouteInventoryRepository({
    required this.firestore,
    required this.ref,
  }) : super([]) {
    getRouteInventoryOnSales().listen((products) {
      state = products;
    });
  }
  Stream<List<RouteModel>> getRouteInventory() {
    try {
      final user = ref.watch(userProvider);

      return firestore
          .collection(COLLECTION_ROUTES_INVENTORY)
          .where('salesmanId', isEqualTo: user!.userId)
          .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
          .where('createdAt', isLessThanOrEqualTo: utils.getNextDate())
          .snapshots()
          .map((snapshot) {
        final routeModels =
            snapshot.docs.map((e) => RouteModel.fromJson(e.data())).toList();
        routeModels.first.inventory
            .sort((a, b) => b.loadedQty.compareTo(a.loadedQty));
        return routeModels;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Stream<List<RouteModel>> getRouteInventoryOnSales() {
    try {
      final user = ref.watch(userProvider);

      return firestore
          .collection(COLLECTION_ROUTES_INVENTORY)
          .where('salesmanId', isEqualTo: user!.userId)
          .where('status', isNotEqualTo: RouteStatus.closed.name)
          .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
          .where('createdAt', isLessThanOrEqualTo: utils.getNextDate())
          .snapshots()
          .map((snapshot) {
        final routeModels =
            snapshot.docs.map((e) => RouteModel.fromJson(e.data())).toList();
        if (routeModels.isNotEmpty) {
          routeModels.first.inventory
              .sort((a, b) => b.loadedQty.compareTo(a.loadedQty));
        }
        return routeModels;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> confirmSale(Sale sale, List<CartItem> cartItems) async {
    final routeInventory = await getRouteInventoryOnSales().first;

    if (routeInventory.isNotEmpty) {
      await _updateRouteInventory(routeInventory, sale, cartItems);
    }

    await firestore
        .collection(COLLECTION_SALES)
        .doc(sale.saleId)
        .set(sale.toMap());
  }

  Future<void> updatePayment(
      Sale sale, double amount, String paymentMode) async {
    double totalPaidAmount = calculateTotalPaidAmount(sale) + amount;
    double dues = sale.total - totalPaidAmount;

    await firestore.collection(COLLECTION_SALES).doc(sale.saleId).update({
      'dues': dues,
      'oldDues': sale.oldDues,
      'splitPayments': [
        if (sale.splitPayments != null)
          ...sale.splitPayments!.map((e) => e.toMap()),
        {
          'amount': amount,
          'paymentMode': paymentMode,
          'paidAt': Timestamp.now(),
        }
      ]
    });
    ref.read(invoiceRepositoryProvider.notifier).addOrUpdateInvoice(
          Invoice(
            invoiceId: '',
            date: sale.createdAt.toDate().toString(),
            customerName: sale.customerName,
            customerId: sale.customerId,
            salesmanId: sale.salesmanId,
            orderTotal: sale.total,
            paidAmount: totalPaidAmount,
            dues: dues,
            createdAt: Timestamp.now(),
          ),
        );
  }

  Future<void> _updateRouteInventory(
    List<RouteModel> routeInventory,
    Sale sale,
    List<CartItem> cartItems,
  ) async {
    final routeModel =
        RouteModel.fromJson(routeInventory.first.toJsonRouteInventory());

    for (final saleItem in sale.items) {
      final idx = routeModel.inventory
          .indexWhere((e) => e.productId == saleItem.productId);
      if (idx == -1) continue;

      final inventoryItem = routeModel.inventory[idx];

      // ONLY SUCCESS affects inventory
      if (sale.status == LegacyOrderStatus.success.name) {
        inventoryItem.soldQty += saleItem.quantity;
      }
    }

    await firestore
        .collection(COLLECTION_ROUTES_INVENTORY)
        .doc(routeModel.routeId)
        .update({
      'inventory': routeModel.inventory.map((e) => e.toJson()).toList(),
    });
  }
}
