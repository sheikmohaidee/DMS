import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:beez_dms/shared/utils/json_utils.dart';

enum PrinterType { bluetooth, usb, network }

class Printer {
  Printer({
    required this.id,
    required this.name,
    required this.type,
    this.address,
    this.vendorId,
    this.productId,
    this.isDefault = false,
    this.port = 9100,
    this.paperSize = PaperSize.mm58,
  });

  final String id;
  final String name;
  final PrinterType type;
  final String? address;
  final int? vendorId;
  final int? productId;
  final bool isDefault;
  final int? port;
  late final PaperSize paperSize;

  Printer copyWith({
    String? id,
    String? name,
    PrinterType? type,
    String? address,
    int? vendorId,
    int? productId,
    bool? isDefault,
    int? port,
    PaperSize? paperSize,
  }) {
    return Printer(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      address: address ?? this.address,
      vendorId: vendorId ?? this.vendorId,
      productId: productId ?? this.productId,
      isDefault: isDefault ?? this.isDefault,
      port: port ?? this.port,
      paperSize: paperSize ?? this.paperSize,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'address': address,
      'vendorId': vendorId,
      'productId': productId,
      'isDefault': isDefault,
      'port': port,
      'paperSize': paperSize.value,
    };
  }

  factory Printer.fromJsonMap(Map<String, dynamic> map) {
    return Printer(
      id: map.parseValue('id', '')!,
      name: map.parseValue('name', '')!,
      type: PrinterType.values.firstWhere(
          (e) => e.name == map.parseValue('type', '')!,
          orElse: () => PrinterType.network),
      address: map.parseValue('address', ''),
      vendorId: map.parseValue('vendorId', 0),
      productId: map.parseValue('productId', 0),
      isDefault: map.parseValue('isDefault', false),
      port: map.parseValue('port', 9100),
      // Stored as PaperSize.value (int) in toJson(), reconstruct the PaperSize here
      paperSize: (() {
        final stored =
            map.parseValue<dynamic>('paperSize', PaperSize.mm58.value);
        // If stored is already a PaperSize, use it
        if (stored is PaperSize) return stored;
        // Try numeric match (most common: stored as int)
        int? v;
        if (stored is int) v = stored;
        if (stored is String) v = int.tryParse(stored);
        if (v != null) {
          // Compare with known constants
          try {
            if (v == PaperSize.mm80.value) return PaperSize.mm80;
          } catch (_) {}
          try {
            if (v == PaperSize.mm58.value) return PaperSize.mm58;
          } catch (_) {}
        }
        // Fallback
        return PaperSize.mm58;
      })(),
    );
  }
}
