import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';

class PrintReceiptConfig {
  final BusinessInfoConfig config;
  List<int> bytes = [];

  PrintReceiptConfig(this.config);

  List<int> receiptHeader(generator, String customerName) {
    bytes += generator.text(config.businessName,
        styles: const PosStyles(
            align: PosAlign.center,
            height: PosTextSize.size2,
            width: PosTextSize.size1),
        linesAfter: 0);

    List<String> addressLines = config.address.split(',');
    if (addressLines.length > 1) {
      bytes += generator.text(addressLines.first,
          styles: const PosStyles(align: PosAlign.center));
      bytes += generator.text(addressLines.last,
          styles: const PosStyles(align: PosAlign.center));
    } else {
      bytes += generator.text(config.address,
          styles: const PosStyles(align: PosAlign.center));
    }
    bytes += generator.text(config.city,
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Phone No: ${config.phoneNumber}',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
        linesAfter: 1);

    bytes += generator.text("Customer: $customerName",
        styles: const PosStyles(align: PosAlign.left), linesAfter: 1);

    return bytes;
  }

  List<int> receipt58mm(generator, List<SaleItems> items) {
    bytes += generator.row([
      PosColumn(
          text: 'Item',
          width: 4,
          styles: const PosStyles(align: PosAlign.left, bold: true)),
      PosColumn(
          text: 'Qty',
          width: 2,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Price',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Amount',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]);
    bytes += generator.hr(ch: '-', len: 32);
    for (int i = 0; i < items.length; i++) {
      if (items[i].productName.length > 12) {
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
              text: items[i].quantity.toString(),
              width: 1,
              styles: const PosStyles(
                  align: PosAlign.center,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].price.toStringAsFixed(2),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: (items[i].quantity * items[i].price).toStringAsFixed(2),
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
              text: items[i].quantity.toString(),
              width: 1,
              styles: const PosStyles(
                  align: PosAlign.center,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: items[i].price.toStringAsFixed(2),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
          PosColumn(
              text: (items[i].quantity * items[i].price).toStringAsFixed(2),
              width: 3,
              styles: const PosStyles(
                  align: PosAlign.right,
                  height: PosTextSize.size1,
                  width: PosTextSize.size1)),
        ]);
      }
    }
    return bytes;
  }

  List<int> receipt80mm(generator, List<SaleItems> items) {
    bytes += generator.row([
      PosColumn(
          text: 'Item',
          width: 5,
          styles: const PosStyles(align: PosAlign.left, bold: true)),
      PosColumn(
          text: 'Qty',
          width: 1,
          styles: const PosStyles(align: PosAlign.center, bold: true)),
      PosColumn(
          text: 'Price',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
      PosColumn(
          text: 'Amount',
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
            text: items[i].quantity.toString(),
            width: 1,
            styles: const PosStyles(
                align: PosAlign.center,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
        PosColumn(
            text: items[i].price.toStringAsFixed(2),
            width: 3,
            styles: const PosStyles(
                align: PosAlign.right,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
        PosColumn(
            text: (items[i].quantity * items[i].price).toStringAsFixed(2),
            width: 3,
            styles: const PosStyles(
                align: PosAlign.right,
                height: PosTextSize.size1,
                width: PosTextSize.size1)),
      ]);
    }
    return bytes;
  }

  List<int> receiptTotal(generator, PrintInvoice invoice) {
    bytes += generator.hr(
        ch: '-', len: config.printerSize == PrinterPaperSize.twoInch ? 32 : 48);
    bytes += generator.text(
        'Sub Total: ${invoice.subTotal!.toStringAsFixed(2)}',
        styles: const PosStyles(align: PosAlign.right));
    if (invoice.discount != 0)
      bytes += generator.text(
          'Discount: ${invoice.discount!.toStringAsFixed(2)}',
          styles: const PosStyles(align: PosAlign.right));
    if (invoice.oldDues != 0)
      bytes += generator.text(
          'Old Dues: ${invoice.oldDues!.toStringAsFixed(2)}',
          styles: const PosStyles(align: PosAlign.right));

    bytes += generator.row([
      PosColumn(
          text: 'TOTAL:${invoice.orderTotal.toStringAsFixed(2)}',
          width: 12,
          styles: const PosStyles(
            align: PosAlign.right,
            height: PosTextSize.size1,
            width: PosTextSize.size2,
          )),
    ]);
    bytes += generator.hr(
        ch: '-', len: config.printerSize == PrinterPaperSize.twoInch ? 32 : 48);
    bytes += generator.text(
        'Paid Amount: ${invoice.paidAmount.toStringAsFixed(2)}',
        styles: const PosStyles(align: PosAlign.left));
    if (invoice.dues != 0)
      bytes += generator.text('New Dues: ${invoice.dues.toStringAsFixed(2)}',
          styles: const PosStyles(align: PosAlign.left));

    bytes += generator.hr(
        ch: '=', len: config.printerSize == PrinterPaperSize.twoInch ? 32 : 48);

    return bytes;
  }

  List<int> recepitFooter(generator, PrintInvoice invoice) {
    bytes += generator.text('Total Items: ${invoice.items!.length}',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Thank you!',
        styles: const PosStyles(align: PosAlign.center));

    bytes += generator.text(
        DateFormat('dd-MMM-yyyy h:mm:ss a')
            .format(DateTime.parse(invoice.date))
            .toString(),
        styles: const PosStyles(align: PosAlign.center),
        linesAfter: 0);

    bytes += generator.text('www.zealarc.com',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: false,
        ),
        linesAfter: 2);

    return bytes;
  }
}
