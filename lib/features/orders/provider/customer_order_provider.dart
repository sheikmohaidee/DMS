import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Utils utils = Utils.instance;

final customerOrdersProvider =
    StreamProvider.family<List<Sale>, String>((ref, customerId) {
  final firestore = ref.read(firestoreProvider);
  return firestore
      .collection(COLLECTION_SALES)
      .where('customerId', isEqualTo: customerId)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => Sale.fromMap(doc.data())).toList());
});

final allOrdersProvider = StreamProvider<List<Sale>>((ref) {
  final firestore = ref.read(firestoreProvider);
  final user = ref.watch(userProvider);
  final query = firestore.collection(COLLECTION_SALES);

  if (user!.role == AppContext.admin.name) {
    return query
        .where('createdAt', isGreaterThanOrEqualTo: utils.getSevenDaysBefore())
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Sale.fromMap(doc.data())).toList());
  } else {
    return query
        .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
        .where('salesmanId', isEqualTo: user.userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Sale.fromMap(doc.data())).toList());
  }
});

final allTodayOrdersById =
    StreamProvider.family<List<Sale>, String>((ref, customerId) {
  final firestore = ref.read(firestoreProvider);
  return firestore
      .collection(COLLECTION_SALES)
      .where('customerId', isEqualTo: customerId)
      .where('createdAt', isGreaterThanOrEqualTo: utils.getTodayDate())
      .where('createdAt', isLessThanOrEqualTo: utils.getNextDate())
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => Sale.fromMap(doc.data())).toList());
});
final defaultSortBy = StateProvider<String>((ref) {
  return 'dateDesc';
});

final dashboardData = StateProvider<DashboardModel>((ref) {
  try {
    final allOrders = ref.watch(allOrdersProvider).asData!.value.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final todaysOrders = ref
        .watch(allOrdersProvider)
        .asData!
        .value
        .where(
            (element) => element.createdAt.toDate().day == DateTime.now().day)
        .toList();
    final all = DashboardModel(
      allOrders: allOrders,
      shopVisited: todaysOrders.map((e) => e.customerId).toSet().length,
      allSales: todaysOrders
              .where((element) =>
                  element.status.toLowerCase() == LegacyOrderStatus.success.name)
              .isEmpty
          ? 0
          : todaysOrders
              .where((element) =>
                  element.status.toLowerCase() == LegacyOrderStatus.success.name)
              .map((e) => e.total - e.dues!)
              .reduce((value, element) => value + element),
      allCashPayments: todaysOrders.fold<double>(0, (previousValue, element) {
        double totalCash = previousValue;
        if (element.paymentMode == PaymentMode.cash.name) {
          totalCash += element.paidAmount!;
        }
        if (element.splitPayments != null &&
            element.splitPayments!.isNotEmpty) {
          for (var payment in element.splitPayments!) {
            if (payment.paymentMode == PaymentMode.cash.name) {
              totalCash += payment.amount;
            }
          }
        }
        return totalCash;
      }),
      allUpiPayments: todaysOrders.fold<double>(
        0,
        (previousValue, element) {
          double totalUpi = previousValue;
          if (element.paymentMode == PaymentMode.upi.name) {
            totalUpi += element.paidAmount!;
          }
          if (element.splitPayments != null &&
              element.splitPayments!.isNotEmpty) {
            for (var payment in element.splitPayments!) {
              if (payment.paymentMode == PaymentMode.upi.name) {
                totalUpi += payment.amount;
              }
            }
          }
          return totalUpi;
        },
      ),
      allPendingPayments: todaysOrders
              .where((element) =>
                  element.status.toLowerCase() == LegacyOrderStatus.pending.name)
              .isEmpty
          ? 0
          : todaysOrders
              .where((element) =>
                  element.status.toLowerCase() == LegacyOrderStatus.pending.name)
              .map((e) => e.total)
              .reduce((value, element) => value + element),
    );
    return all;
  } catch (e) {
    return DashboardModel.emptyModel();
  }
});

List<Sale> sortSales(List<Sale> sales, String sortBy, WidgetRef ref) {
  switch (sortBy) {
    case 'priceAsc':
      sales.sort((a, b) => a.total.compareTo(b.total));
      ref.read(defaultSortBy.notifier).state = sortBy;
      break;
    case 'priceDesc':
      sales.sort((a, b) => b.total.compareTo(a.total));
      ref.read(defaultSortBy.notifier).state = sortBy;
      break;
    case 'dateAsc':
      sales.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      ref.read(defaultSortBy.notifier).state = sortBy;
      break;
    case 'dateDesc':
      sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      ref.read(defaultSortBy.notifier).state = sortBy;
      break;
    case 'pending':
      sales = sales
          .where((element) => element.status == LegacyOrderStatus.pending.name)
          .toList();
      ref.read(defaultSortBy.notifier).state = sortBy;
      break;
  }
  return sales;
}

final sortBy = {
  "priceAsc": "Amount (low → high)",
  "priceDesc": "Amount (high → low)",
  "dateDesc": "Orders (newest → oldest)",
  "dateAsc": "Orders (oldest → newest)",
  "pending": "Pending orders",
};

class DashboardModel {
  final int shopVisited;
  final double allSales;
  final double allCashPayments;
  final double allUpiPayments;
  final double allPendingPayments;
  final List<Sale> allOrders;

  DashboardModel({
    required this.shopVisited,
    required this.allSales,
    required this.allCashPayments,
    required this.allUpiPayments,
    required this.allPendingPayments,
    required this.allOrders,
  });

  factory DashboardModel.emptyModel() => DashboardModel(
        shopVisited: 0,
        allSales: 0,
        allCashPayments: 0,
        allUpiPayments: 0,
        allPendingPayments: 0,
        allOrders: [],
      );
}
