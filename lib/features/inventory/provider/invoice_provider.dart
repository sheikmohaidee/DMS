import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:beez_dms/features/settings/provider/printer_service.dart';

final invoiceRepositoryProvider =
    StateNotifierProvider<InvoiceRepository, List<Invoice>>((ref) {
  return InvoiceRepository(
    firestore: ref.read(firestoreProvider),
    printer: ref.read(printingServiceProvider),
  );
});

class InvoiceRepository extends StateNotifier<List<Invoice>> {
  final FirebaseFirestore firestore;
  final PrintingService printer;

  InvoiceRepository({
    required this.firestore,
    required this.printer,
  }) : super([]) {
    _watchInvoices();
  }

  void _watchInvoices() {
    firestore.collection(COLLECTION_INVOICES).snapshots().listen((snapshot) {
      final invoices =
          snapshot.docs.map((doc) => Invoice.fromMap(doc.data())).toList();
      state = invoices;
    });
  }

  Invoice? getById(String id) {
    try {
      return state.firstWhere((invoice) => invoice.invoiceId == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addOrUpdateInvoice(Invoice newInvoice) async {
    final query = await firestore
        .collection(COLLECTION_INVOICES)
        .where('customerId', isEqualTo: newInvoice.customerId)
        .limit(1)
        .get();

    Invoice updated;

    if (query.docs.isNotEmpty) {
      final existing = Invoice.fromMap(query.docs.first.data());
      updated = Invoice(
        invoiceId: existing.invoiceId,
        date: existing.date,
        customerId: existing.customerId,
        salesmanId: existing.salesmanId,
        createdAt: existing.createdAt,
        updatedAt: Timestamp.now(),
        dues: newInvoice.dues,
        paidAmount: newInvoice.paidAmount,
        orderTotal: newInvoice.orderTotal,
        customerName: newInvoice.customerName,
      );

      await firestore
          .collection(COLLECTION_INVOICES)
          .doc(existing.invoiceId)
          .set(updated.toMap());

      state = [
        for (final i in state)
          if (i.invoiceId == updated.invoiceId) updated else i
      ];
    } else {
      final docRef = firestore.collection(COLLECTION_INVOICES).doc();

      updated = Invoice(
        invoiceId: docRef.id,
        date: newInvoice.date,
        customerId: newInvoice.customerId,
        salesmanId: newInvoice.salesmanId,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
        dues: newInvoice.dues,
        paidAmount: newInvoice.paidAmount,
        orderTotal: newInvoice.orderTotal,
        customerName: newInvoice.customerName,
      );

      await docRef.set(updated.toMap());

      state = [...state, updated];
    }
  }

  Future<void> printInvoice(PrintInvoice invoice) async {
    state = [...state, invoice];
    try {
      await printer.printInvoice(invoice);
    } catch (e) {
      log(e.toString());
    }
  }
}

final invoiceByCustomerProvider =
    FutureProvider.family<double, Map<String, String>>((ref, params) async {
  final firestore = ref.read(firestoreProvider);

  final query = await firestore
      .collection(COLLECTION_INVOICES)
      .where('customerId', isEqualTo: params['customerId'])
      .limit(1)
      .get();

  if (query.docs.isNotEmpty) {
    final data = query.docs.first.data();
    return Invoice.fromMap(data).dues;
  }
  return 0.0;
});
