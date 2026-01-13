import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:intl/intl.dart';

final allUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final snapshot = await fireStore!.collection(COLLECTION_USERS).get();
  return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
});

final salesByUserProvider =
    FutureProvider<Map<String, Map<String, dynamic>>>((ref) async {
  const dateFormat = 'dd-MMM-yyyy';
  final today = DateFormat(dateFormat).format(DateTime.now());
  final allOrders = await ref.watch(allOrdersProvider.future).then((orders) =>
      orders
          .where((order) =>
              DateFormat(dateFormat).format(order.createdAt.toDate()) == today)
          .toList());
  final allUsers = await ref.watch(allUsersProvider.future);

  final userIdToName = {
    for (var user in allUsers) user.userId: user.name,
  };
  final Map<String, Map<String, dynamic>> salesReport = {};
  for (var order in allOrders) {
    if (order.status.toLowerCase() != LegacyOrderStatus.success.name) continue;

    final userId = order.salesmanId;
    final userName = userIdToName[userId] ?? 'Unknown';

    salesReport[userId] ??= {
      'name': userName,
      'total': 0.0,
      'upi': 0.0,
      'cash': 0.0,
    };

    salesReport[userId]!['total'] += order.total;

    if (order.paymentMode == PaymentMode.upi.name) {
      salesReport[userId]!['upi'] += order.total;
    } else if (order.paymentMode == PaymentMode.cash.name) {
      salesReport[userId]!['cash'] += order.total;
    }
  }

  return salesReport;
});
