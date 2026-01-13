import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:uuid/uuid.dart';

mixin DateUtilsMixin {
  DateTime getTodayDate() {
    return DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);
  }

  DateTime getNextDate() {
    return DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day + 1);
  }

  DateTime getSevenDaysBefore() {
    return DateTime.now().subtract(Duration(days: HISTORY_OF_DATES));
  }
}

class Utils with DateUtilsMixin {
  Utils._();

  static final Utils instance = Utils._();
  DateTime get today => getTodayDate();

  DateTime get tomorrow => getNextDate();

  DateTime get sevenDaysBefore => getSevenDaysBefore();
}

extension StringExtension on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}

bool isValidLicensePlate(String licensePlate) {
  final licensePlateRegex =
      RegExp(r'^[A-Z]{2}[ -][0-9]{1,2}(?: [A-Z])?(?: [A-Z]*)? [0-9]{4}$');
  return licensePlateRegex.hasMatch(licensePlate);
}

//Purchase Order Number
String generateUuidPoNumber() {
  var uuid = Uuid();
  return 'PO-${uuid.v4().substring(0, 8).toUpperCase()}';
}

double calculateTotalPaidAmount(Sale order) {
  double totalPaid = order.paidAmount ?? 0.0;
  return order.splitPayments
          ?.fold(totalPaid, (sum, payment) => sum! + payment.amount) ??
      totalPaid;
}

String formatPaidAmount(Sale order) {
  String formattedPaidAmount =
      '${order.paymentMode}: $CURRENCY${order.paidAmount!.toStringAsFixed(2)}';

  if (order.splitPayments != null && order.splitPayments!.isNotEmpty) {
    for (var payment in order.splitPayments!) {
      formattedPaidAmount +=
          ', ${payment.paymentMode}: $CURRENCY${payment.amount.toStringAsFixed(2)}';
    }
  }
  return formattedPaidAmount;
}

double calculateDues(Sale order) {
  double totalPaid = calculateTotalPaidAmount(order);
  return order.total - totalPaid;
}

String paperSizeFromMM(PaperSize paperSize) {
  if (paperSize == PaperSize.mm58) {
    return '2"';
  } else if (paperSize == PaperSize.mm72) {
    return '2.8"';
  } else if (paperSize == PaperSize.mm80) {
    return '3"';
  } else {
    return '2"';
  }
}
