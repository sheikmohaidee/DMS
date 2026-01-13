import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:beez_dms/features/app_config/provider/business_info_provider.dart';
import 'package:beez_dms/features/app_logo/provider/app_logo_provider.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/settings/model/printer_model.dart';
import 'package:beez_dms/features/settings/provider/print_inventory_config.dart';
import 'package:beez_dms/features/settings/provider/print_receipt_config.dart';
import 'package:beez_dms/features/settings/provider/printer_provider.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart';

final printingServiceProvider = Provider<PrintingService>((ref) {
  return PrintingService(ref);
});

class PrintingService {
  final Ref _ref;

  PrintingService(this._ref);

  Future<bool> printInvoice(PrintInvoice invoice) async {
    final printers = _ref.read(printerProvider);
    final defaultPrinter =
        printers.isEmpty ? null : printers.firstWhere((p) => p.isDefault);

    if (defaultPrinter == null) return false;

    final bytes = await _generateReceipt(invoice, defaultPrinter.type);
    return await _ref
        .read(printerProvider.notifier)
        .printReceipt(defaultPrinter, bytes);
  }

  Future<bool> printInventory(RouteModel inventory) async {
    final printers = _ref.read(printerProvider);
    final defaultPrinter =
        printers.isEmpty ? null : printers.firstWhere((p) => p.isDefault);

    if (defaultPrinter == null) return false;

    final bytes =
        await _generateInventoryReceipt(inventory, defaultPrinter.type);
    return await _ref
        .read(printerProvider.notifier)
        .printReceipt(defaultPrinter, bytes);
  }

  Future<List<int>> _generateReceipt(
      PrintInvoice invoice, PrinterType printerType) async {
    try {
      final profile = await CapabilityProfile.load();
      final config = await _ref.read(businessInfoProvider).value;
      config!.printerSize = printerType == PrinterType.network
          ? PrinterPaperSize.threeInch
          : PrinterPaperSize.twoInch;
      final generator = Generator(
          config!.printerSize == PrinterPaperSize.twoInch
              ? PaperSize.mm58
              : PaperSize.mm80,
          profile);
      List<int> bytes = [];

      // if (SHOW_LOGO) {
      //   bytes += await loadLogo(generator);
      // }

      bytes += PrintReceiptConfig(config!)
          .receiptHeader(generator, invoice.customerName!);

      bytes += config.printerSize == PrinterPaperSize.twoInch
          ? PrintReceiptConfig(config).receipt58mm(generator, invoice.items!)
          : PrintReceiptConfig(config).receipt80mm(generator, invoice.items!);

      bytes += PrintReceiptConfig(config).receiptTotal(generator, invoice);

      bytes += PrintReceiptConfig(config).recepitFooter(generator, invoice);

      return bytes;
    } on Exception catch (e) {
      print('Error generating receipt: $e');
      return Future.error(e);
    }
  }

  Future<List<int>> _generateInventoryReceipt(
      RouteModel inventory, PrinterType printerType) async {
    try {
      final profile = await CapabilityProfile.load();
      final config = await _ref.read(businessInfoProvider).value;
      config!.printerSize = printerType == PrinterType.network
          ? PrinterPaperSize.threeInch
          : PrinterPaperSize.twoInch;

      final generator = Generator(
          config!.printerSize == PrinterPaperSize.twoInch
              ? PaperSize.mm58
              : PaperSize.mm80,
          profile);

      List<int> bytes = [];

      bytes += PrintInventoryConfig(config).receiptHeader(generator, inventory);

      bytes += config.printerSize == PrinterPaperSize.twoInch
          ? PrintInventoryConfig(config)
              .receipt58mm(generator, inventory.inventory)
          : PrintInventoryConfig(config)
              .receipt80mm(generator, inventory.inventory);

      bytes += PrintInventoryConfig(config)
          .recepitFooter(generator, inventory.inventory);

      return bytes;
    } on Exception catch (e) {
      print('Error generating inventory receipt: $e');
      return Future.error(e);
    }
  }

  Future<List<int>> loadLogo(Generator generator) async {
    List<int> bytes = [];
    final config = await _ref.read(appLogoProvider).appLogo().first;
    final imagePath = config.logo ?? 'assets/logo.png';
    final ByteData data = await rootBundle.load(imagePath);
    final Uint8List? byte = data.buffer.asUint8List();
    final Image? image = decodeImage(byte!);
    bytes += generator.image(image!);
    return bytes;
  }
}
