import 'dart:typed_data';
import 'dart:io';

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/settings/model/printer_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';

final printerProvider =
    StateNotifierProvider<PrinterNotifier, List<Printer>>((ref) {
  return PrinterNotifier(ref);
});

class PrinterNotifier extends StateNotifier<List<Printer>> {
  final Ref ref;
  PrinterNotifier(this.ref) : super([]);
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  Future<List<Printer>> discoverPrinters() async {
    final bluetoothPrinters = await _discoverBluetoothPrinters();
    final usbPrinters = await _discoverUsbPrinters();
    final networkPrinters = await _discoverNetworkPrinters();
    return [
      ...bluetoothPrinters,
      ...usbPrinters,
      ...networkPrinters,
    ];
  }

  Future<List<Printer>> _discoverBluetoothPrinters() async {
    var devices = await BlueThermalPrinter.instance.getBondedDevices();
    return devices
        .map((device) => Printer(
              id: device.address!,
              name: device.name!,
              type: PrinterType.bluetooth,
              address: device.address,
            ))
        .toList();
  }

  Future<List<Printer>> _discoverUsbPrinters() async {
    // final usbDevices = await FlutterUsbPrinter.getUSBDeviceList();

    return [];
    // usbDevices
    //     .map((device) => Printer(
    //           id: '${device['vendorId']}:${device['productId']}',
    //           name: "device.deviceName",
    //           type: PrinterType.usb,
    //           vendorId: device['vendorId'],
    //           productId: device['productId'],
    //         ))
    //     .toList();
  }

  /// Discover network (LAN) printers.
  /// NOTE: automatic discovery (mDNS/SSDP) is not implemented here — return saved/manual entries or implement discovery plugin.
  Future<List<Printer>> _discoverNetworkPrinters() async {
    // TODO: implement mDNS/SSDP or load saved network printers from local storage/settings.
    // For now return an empty list to avoid breaking discovery flow.
    return [];
  }

  Future<void> persistPrinter(Printer printer) async {
    final updated = [
      ...state
          .where((p) => p.id != printer.id)
          .map((p) => p.copyWith(isDefault: false)),
      printer.copyWith(isDefault: true),
    ];
    state = updated;
    await _savePrintersToUser();
  }

  /// Update an existing printer (e.g., change paper size) and persist the list.
  Future<void> updatePrinter(Printer printer) async {
    state = state.map((p) => p.id == printer.id ? printer : p).toList();
    await _savePrintersToUser();
  }

  Future<void> removePrinterById(String id) async {
    state = state.where((p) => p.id != id).toList();
    await _savePrintersToUser();
  }

  Future<void> setDefaultPrinter(Printer printer) async {
    state =
        state.map((p) => p.copyWith(isDefault: p.id == printer.id)).toList();
    await _savePrintersToUser();
  }

  Future<bool> printReceipt(Printer printer, List<int> bytes) async {
    try {
      switch (printer.type) {
        case PrinterType.bluetooth:
          final isConnected = await bluetooth.isConnected;
          if (isConnected ?? false) await bluetooth.disconnect();
          await bluetooth
              .connect(BluetoothDevice(printer.name, printer.address!));
          await bluetooth.writeBytes(Uint8List.fromList(bytes));
          break;
        case PrinterType.usb:
          // Add USB print logic if needed
          break;
        case PrinterType.network:
          final host = printer.address;
          final port = printer.port ?? 9100;
          if (host == null || host.isEmpty)
            throw Exception('Printer host is null');
          final socket = await Socket.connect(host, port,
              timeout: const Duration(seconds: 5));
          socket.add(Uint8List.fromList(bytes));
          await socket.flush();
          await socket.close();
          break;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> loadPrintersFromUser() async {
    final user = ref.read(userProvider);
    if (user == null || user.userId.isEmpty) return;
    try {
      final firestore = ref.read(userProvider.notifier).firestore;
      final doc =
          await firestore.collection(COLLECTION_USERS).doc(user.userId).get();
      if (!doc.exists) return;
      final data = doc.data();
      if (data != null && data['printers'] != null) {
        final printers = (data['printers'] as List)
            .map((p) => Printer.fromJsonMap(Map<String, dynamic>.from(p)))
            .toList();
        state = printers;
        await ref.read(userProvider.notifier).setUserPrinters(printers);
        await reconnectToDefaultPrinter();
      }
    } catch (e) {
      // Optionally handle error
    }
  }

  Future<void> reconnectToDefaultPrinter() async {
    try {
      final defaultPrinter = state.firstWhere(
        (p) => p.isDefault,
        orElse: () => throw Exception('No default printer found'),
      );
      if (defaultPrinter.type == PrinterType.bluetooth &&
          defaultPrinter.address != null) {
        final isConnected = await bluetooth.isConnected;
        if (!(isConnected ?? false)) {
          try {
            await bluetooth.connect(
              BluetoothDevice(defaultPrinter.name, defaultPrinter.address!),
            );
          } catch (_) {}
        }
      } else if (defaultPrinter.type == PrinterType.network &&
          defaultPrinter.address != null &&
          defaultPrinter.address!.isNotEmpty) {
        final host = defaultPrinter.address!;
        final port = defaultPrinter.port ?? 9100;
        try {
          final socket = await Socket.connect(host, port,
              timeout: const Duration(seconds: 5));
          await socket.close();
        } catch (_) {}
      }
    } catch (_) {
      // No default printer or reconnection error, silently ignore
    }
  }

  Future<void> _savePrintersToUser() async {
    final user = ref.read(userProvider);
    if (user != null) {
      final firestore = ref.read(userProvider.notifier).firestore;
      try {
        await firestore
            .collection(COLLECTION_USERS)
            .doc(user.userId)
            .update({'printers': state.map((p) => p.toJson()).toList()});
      } catch (e) {
        // Optionally handle error
        print('Error updating printers: $e');
      }
    }
  }

  Future<void> deletePrinter(Printer printer) async {
    state = state.where((p) => p.id != printer.id).toList();
    await _savePrintersToUser();
  }
}
