import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_network/flutter_esc_pos_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:beez_dms/features/settings/model/printer_model.dart';
import 'package:beez_dms/features/settings/provider/printer_provider.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';

class PrinterSelectionScreen extends ConsumerStatefulWidget {
  const PrinterSelectionScreen({super.key});
  static const routeName = '/printerSetup';

  @override
  ConsumerState<PrinterSelectionScreen> createState() =>
      _PrinterSelectionScreenState();
}

class _PrinterSelectionScreenState
    extends ConsumerState<PrinterSelectionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(printerProvider.notifier).loadPrintersFromUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final printers = ref.watch(printerProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const title = 'Select Printer';
    final sortedPrinters = [
      ...printers.where((p) => p.isDefault),
      ...printers.where((p) => !p.isDefault),
    ];
    return Scaffold(
      appBar: AppBarWidget(
        title: title,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            iconSize: 20,
            onPressed: () async {
              await ref.read(printerProvider.notifier).loadPrintersFromUser();
              await ref
                  .read(printerProvider.notifier)
                  .reconnectToDefaultPrinter();
            },
            color: cs.onPrimary,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            iconSize: 20,
            onPressed: () => _showConfigurePrinterModal(),
            color: cs.onPrimary,
            hoverColor: cs.surfaceVariant,
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: sortedPrinters.length,
        itemBuilder: (context, index) {
          final printer = sortedPrinters[index];

          return Dismissible(
            key: Key(printer.name), // must be unique for each printer
            direction: DismissDirection.endToStart, // swipe left only
            background: Container(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              // Optional: confirmation dialog
              return await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Printer'),
                  content: Text(
                      'Are you sure you want to delete "${printer.name}"?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            onDismissed: (direction) async {
              // Perform delete logic here
              await ref.read(printerProvider.notifier).deletePrinter(printer);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${printer.name} deleted')),
              );
            },
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: cs.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: InkWell(
                  onTap: () => _printReceipt(printer),
                  child: Icon(
                    _getPrinterIcon(printer.type),
                    color: printer.isDefault ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
                title: Text(
                  printer.name,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: cs.onSurface),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getPrinterSubtitle(printer),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    // Paper size selector (beautified toggle)
                    Row(
                      children: [
                        Text('Paper size:',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant)),
                        const SizedBox(width: 8),
                        ToggleButtons(
                          borderRadius: BorderRadius.circular(8),
                          selectedBorderColor: cs.primary,
                          selectedColor: Colors.white,
                          fillColor: cs.primary.withOpacity(0.9),
                          color: cs.onSurfaceVariant,
                          constraints:
                              const BoxConstraints(minWidth: 40, minHeight: 24),
                          children: [
                            Text(paperSizeFromMM(PaperSize.mm58)),
                            Text(paperSizeFromMM(PaperSize.mm80)),
                          ],
                          isSelected: [
                            printer.paperSize == PaperSize.mm58,
                            printer.paperSize == PaperSize.mm80,
                          ],
                          onPressed: (index) async {
                            final newPaperSize =
                                index == 0 ? PaperSize.mm58 : PaperSize.mm80;
                            final updatedPrinter = printer.copyWith(
                              paperSize: newPaperSize,
                            );
                            await ref
                                .read(printerProvider.notifier)
                                .updatePrinter(updatedPrinter);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                    '${printer.name} set to ${paperSizeFromMM(newPaperSize)} paper size!')));
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: printer.isDefault
                    ? Icon(Icons.check_circle, color: Colors.green.shade600)
                    : null,
                onTap: () async {
                  await ref
                      .read(printerProvider.notifier)
                      .setDefaultPrinter(printer);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('${printer.name} selected and saved!')),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _printReceipt(Printer _printer) async {
    try {
      // 1. Create printer connection
      final printer = PrinterNetworkManager(
        _printer.address!,
        port: _printer.port!,
      );

      // 2. Connect
      var result = await printer.connect();
      if (result != PosPrintResult.success) {
        _showError('Connection failed');
        return;
      }

      // 3. Generate print data
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm80, profile);
      List<int> bytes = [];

      // 4. Add content
      bytes += generator.text(
        'MY STORE',
        styles: PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      );

      bytes += generator.hr();
      bytes += generator.text('Item 1  ₹100');
      bytes += generator.text('Item 2  ₹50');
      bytes += generator.hr();
      bytes += generator.text(
        'Total: ₹150',
        styles: PosStyles(bold: true),
      );

      bytes += generator.feed(2);
      bytes += generator.cut();

      // 5. Print
      await printer.printTicket(bytes);
      printer.disconnect();

      _showSuccess('Printed!');
    } catch (e) {
      _showError('Error: $e');
    } finally {
      _showSuccess('Completed');
    }
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  void _showConfigurePrinterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final ipController = TextEditingController();
        final portController = TextEditingController(text: '9100');
        List<Printer> discovered = [];
        bool searching = false;

        return StatefulBuilder(builder: (context, setState) {
          Future<void> doDiscover() async {
            setState(() => searching = true);
            discovered =
                await ref.read(printerProvider.notifier).discoverPrinters();
            setState(() => searching = false);
          }

          final theme = Theme.of(context);
          final cs = theme.colorScheme;

          final btList =
              discovered.where((p) => p.type == PrinterType.bluetooth).toList();
          final usbList =
              discovered.where((p) => p.type == PrinterType.usb).toList();
          final lanList =
              discovered.where((p) => p.type == PrinterType.network).toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SafeArea(
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.75,
                child: DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Configure Printer',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            TextButton.icon(
                              onPressed: doDiscover,
                              icon: Icon(Icons.search,
                                  color: Colors.grey.shade700),
                              label: Text('Search',
                                  style:
                                      TextStyle(color: Colors.grey.shade700)),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.grey.shade700,
                              ),
                            )
                          ],
                        ),
                      ),
                      TabBar(
                        indicatorColor: Colors.grey.shade700,
                        labelColor: Colors.grey.shade700,
                        unselectedLabelColor: Colors.grey.shade400,
                        tabs: const [
                          Tab(icon: Icon(Icons.bluetooth), text: 'Bluetooth'),
                          Tab(icon: Icon(Icons.usb), text: 'USB'),
                          Tab(icon: Icon(Icons.wifi), text: 'LAN'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // Bluetooth Tab
                            searching
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : btList.isEmpty
                                    ? Center(
                                        child: Text(
                                            'No Bluetooth printers found',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                    color:
                                                        cs.onSurfaceVariant)))
                                    : ListView.separated(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8, horizontal: 8),
                                        itemCount: btList.length,
                                        separatorBuilder: (_, __) =>
                                            const Divider(),
                                        itemBuilder: (context, i) {
                                          final p = btList[i];

                                          return ListTile(
                                            leading: Icon(Icons.bluetooth,
                                                color: cs.primary),
                                            title: Text(
                                              p.name,
                                              style: theme.textTheme.bodyLarge
                                                  ?.copyWith(
                                                      color: cs.onSurface),
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  p.address ?? '',
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                          color: cs
                                                              .onSurfaceVariant),
                                                ),
                                                const SizedBox(height: 4),
                                                // ✅ Paper size selector
                                                Row(
                                                  children: [
                                                    Text(
                                                      'Paper size:' +
                                                          ' ${paperSizeFromMM(p.paperSize)}',
                                                      style: theme
                                                          .textTheme.bodySmall
                                                          ?.copyWith(
                                                        color:
                                                            cs.onSurfaceVariant,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            trailing: TextButton(
                                              onPressed: () async {
                                                final printer = Printer(
                                                  id: const Uuid()
                                                      .v4()
                                                      .toString(),
                                                  name: '${p.name}',
                                                  type: PrinterType.bluetooth,
                                                  address: p.address ?? '',
                                                  port: null,
                                                  isDefault: true,
                                                  paperSize: p.paperSize,
                                                );
                                                print(
                                                    'Selected printer: ${printer.name}, Address: ${printer.address}');
                                                await ref
                                                    .read(printerProvider
                                                        .notifier)
                                                    .persistPrinter(printer);
                                                Navigator.of(ctx).pop();
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                      content: Text(
                                                          'Bluetooth printer selected and saved!')),
                                                );
                                              },
                                              child: const Text('Add & Select'),
                                              style: TextButton.styleFrom(
                                                  foregroundColor: cs.primary),
                                            ),
                                          );
                                        },
                                      ),
                            // USB Tab
                            searching
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : usbList.isEmpty
                                    ? Center(
                                        child: Text('No USB printers found',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                    color:
                                                        cs.onSurfaceVariant)))
                                    : ListView.separated(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8, horizontal: 8),
                                        itemCount: usbList.length,
                                        separatorBuilder: (_, __) =>
                                            const Divider(),
                                        itemBuilder: (context, i) {
                                          final p = usbList[i];
                                          return ListTile(
                                            leading: Icon(Icons.usb,
                                                color: cs.primary),
                                            title: Text(p.name,
                                                style: theme.textTheme.bodyLarge
                                                    ?.copyWith(
                                                        color: cs.onSurface)),
                                            subtitle: Text(
                                                'VID: ${p.vendorId ?? '-'} PID: ${p.productId ?? '-'}',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                        color: cs
                                                            .onSurfaceVariant)),
                                            trailing: TextButton(
                                              onPressed: () async {
                                                await ref
                                                    .read(printerProvider
                                                        .notifier)
                                                    .persistPrinter(p);
                                                Navigator.of(ctx).pop();
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(SnackBar(
                                                        content: Text(
                                                            'USB printer selected and saved!')));
                                              },
                                              child: const Text('Select'),
                                              style: TextButton.styleFrom(
                                                  foregroundColor: cs.primary),
                                            ),
                                          );
                                        },
                                      ),
                            // LAN Tab
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: searching
                                        ? const Center(
                                            child: CircularProgressIndicator())
                                        : lanList.isEmpty
                                            ? Center(
                                                child: Text(
                                                    'No network printers found',
                                                    style: theme
                                                        .textTheme.bodyMedium
                                                        ?.copyWith(
                                                            color: cs
                                                                .onSurfaceVariant)))
                                            : ListView.separated(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 8),
                                                itemCount: lanList.length,
                                                separatorBuilder: (_, __) =>
                                                    const Divider(),
                                                itemBuilder: (context, i) {
                                                  final p = lanList[i];
                                                  return ListTile(
                                                    leading: Icon(Icons.wifi,
                                                        color: cs.primary),
                                                    title: Text(p.name,
                                                        style: theme
                                                            .textTheme.bodyLarge
                                                            ?.copyWith(
                                                                color: cs
                                                                    .onSurface)),
                                                    subtitle: Text(
                                                        p.address ?? '',
                                                        style: theme
                                                            .textTheme.bodySmall
                                                            ?.copyWith(
                                                                color: cs
                                                                    .onSurfaceVariant)),
                                                    trailing: TextButton(
                                                      onPressed: () async {
                                                        await ref
                                                            .read(
                                                                printerProvider
                                                                    .notifier)
                                                            .persistPrinter(p);
                                                        Navigator.of(ctx).pop();
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(SnackBar(
                                                                content: Text(
                                                                    'Network printer selected and saved!')));
                                                      },
                                                      child:
                                                          const Text('Select'),
                                                      style:
                                                          TextButton.styleFrom(
                                                              foregroundColor:
                                                                  cs.primary),
                                                    ),
                                                  );
                                                },
                                              ),
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: ipController,
                                          keyboardType: TextInputType.text,
                                          decoration: InputDecoration(
                                            labelText: 'IP address',
                                            border: const OutlineInputBorder(),
                                            labelStyle: TextStyle(
                                                color: cs.onSurfaceVariant),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 100,
                                        child: TextField(
                                          controller: portController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: 'Port',
                                            border: const OutlineInputBorder(),
                                            labelStyle: TextStyle(
                                                color: cs.onSurfaceVariant),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(),
                                        child: const Text('Cancel'),
                                        style: TextButton.styleFrom(
                                            foregroundColor: theme
                                                .colorScheme.onSurfaceVariant),
                                      ),
                                      const SizedBox(width: 8),
                                      ButtonWidget(
                                        context,
                                        isEnabled: true,
                                        text: 'Add & Select',
                                        onPressed: () async {
                                          final ip = ipController.text.trim();
                                          final port = int.tryParse(
                                                  portController.text.trim()) ??
                                              9100;
                                          if (ip.isEmpty) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Enter IP address')));
                                            return;
                                          }
                                          final printer = Printer(
                                            id: const Uuid().v4().toString(),
                                            name: 'LAN $ip',
                                            type: PrinterType.network,
                                            address: ip,
                                            port: port,
                                            isDefault: true,
                                            paperSize: PaperSize.mm80,
                                          );
                                          await ref
                                              .read(printerProvider.notifier)
                                              .persistPrinter(printer);
                                          Navigator.of(ctx).pop();
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Network printer added and saved!')));
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }

  IconData _getPrinterIcon(PrinterType type) {
    switch (type) {
      case PrinterType.bluetooth:
        return Icons.bluetooth;
      case PrinterType.usb:
        return Icons.usb;
      case PrinterType.network:
        return Icons.wifi;
    }
  }

  String _getPrinterSubtitle(Printer printer) {
    switch (printer.type) {
      case PrinterType.bluetooth:
        return 'Bluetooth • ${printer.address}';
      case PrinterType.usb:
        return 'USB • VID: ${printer.vendorId}, PID: ${printer.productId}';
      case PrinterType.network:
        return 'Network • ${printer.address}';
    }
  }
}
