import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';

class PrintInventoryConfig {
  final BusinessInfoConfig config;

  PrintInventoryConfig(this.config);

  List<int> receiptHeader(generator, RouteModel inventory) {
    List<int> bytes = [];

    bytes += generator.text(config.businessName,
        styles: const PosStyles(
            align: PosAlign.center,
            height: PosTextSize.size2,
            width: PosTextSize.size1),
        linesAfter: 0);

    bytes += generator.text(config.address,
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Phone No: ${config.phoneNumber}',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
        linesAfter: 1);

    final statusFormatted = inventory.status.name.toUpperCase();
    bytes += generator.text("Salesman: ${inventory.name}",
        styles: const PosStyles(align: PosAlign.left));
    bytes += generator.text("Status: $statusFormatted",
        styles: const PosStyles(align: PosAlign.left));
    bytes += generator.text(
        "Date: ${DateFormat('dd-MMM-yyyy h:mm:ss a').format(inventory.createdAt.toDate()).toString()}",
        styles: const PosStyles(align: PosAlign.left),
        linesAfter: 1);

    return bytes;
  }

  List<int> receipt58mm(generator, List<RouteInventory> items) {
    List<int> bytes = [];

    bytes += generator.row([
      PosColumn(
          text: 'Item',
          width: 4,
          styles: const PosStyles(align: PosAlign.left, bold: true)),
      PosColumn(
          text: 'Load',
          width: 2,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Sold',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Return',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]);
    bytes += generator.hr(ch: '-', len: 32);
    for (int i = 0; i < items.length; i++) {
      if (items[i].productName.length > 8) {
        bytes += generator.row([
          PosColumn(
              text: items[i].categoryName.replaceAll('₹', 'Rs') +
                  '-' +
                  items[i].productName.toString(),
              width: 12,
              styles: const PosStyles(
                  align: PosAlign.left,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
        ]);
        bytes += generator.row([
          PosColumn(
              text: '',
              width: 5,
              styles: const PosStyles(
                  align: PosAlign.left,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].loadedQty.toString(),
              width: 1,
              styles: const PosStyles(
                  align: PosAlign.center,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].soldQty.toString(),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].closingQty.toString(),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
        ]);
      } else {
        bytes += generator.row([
          PosColumn(
              text: items[i].categoryName.replaceAll('₹', 'Rs') +
                  '-' +
                  items[i].productName.toString(),
              width: 5,
              styles: const PosStyles(
                  align: PosAlign.left,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].loadedQty.toString(),
              width: 1,
              styles: const PosStyles(
                  align: PosAlign.center,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].soldQty.toString(),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].closingQty.toString(),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
        ]);
      }
    }

    bytes += generator.hr(ch: '-', len: 32);
    return bytes;
  }

  List<int> receipt80mm(generator, List<RouteInventory> items) {
    List<int> bytes = [];

    bytes += generator.row([
      PosColumn(
          text: 'Item',
          width: 5,
          styles: const PosStyles(align: PosAlign.left, bold: true)),
      PosColumn(
          text: 'Load',
          width: 1,
          styles: const PosStyles(align: PosAlign.center, bold: true)),
      PosColumn(
          text: 'Sold',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Return',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]);
    bytes += generator.hr(ch: '-', len: 48);
    for (int i = 0; i < items.length; i++) {
      bytes += generator.row([
        PosColumn(
            text: items[i].categoryName.replaceAll('₹', 'Rs') +
                '-' +
                items[i].productName.toString(),
            width: 5,
            styles: const PosStyles(
                align: PosAlign.left,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
        PosColumn(
            text: items[i].loadedQty.toString(),
            width: 1,
            styles: const PosStyles(
                align: PosAlign.center,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
        PosColumn(
            text: items[i].soldQty.toString(),
            width: 3,
            styles: const PosStyles(
                align: PosAlign.right,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
        PosColumn(
            text: items[i].closingQty.toString(),
            width: 3,
            styles: const PosStyles(
                align: PosAlign.right,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
      ]);
    }

    bytes += generator.hr(ch: '-', len: 48);
    return bytes;
  }

  List<int> recepitFooter(generator, List<RouteInventory> inventory) {
    List<int> bytes = [];

    bytes += generator.text('Total Product: ${inventory.length}',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text(
        'Total Quantity:${inventory.fold(0, (sum, item) => sum + item.loadedQty)}',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text(
        'Total Amount: ${inventory.fold(0.0, (sum, item) => sum + ((item.loadedQty) * item.productPrice))}',
        styles: const PosStyles(align: PosAlign.center));

    bytes += generator.text('Thank you!',
        styles: const PosStyles(align: PosAlign.center));

    bytes += generator.text('www.zealarc.com',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: false,
        ),
        linesAfter: 2);

    return bytes;
  }
}
