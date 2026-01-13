import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:uuid/uuid.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(
    firestore: ref.read(firestoreProvider),
  );
});

class CustomerRepository {
  final FirebaseFirestore firestore;
  final Uuid _uuid = const Uuid();

  CustomerRepository({
    required this.firestore,
  });

  Stream<List<Customer>> watchCustomers() {
    return firestore
        .collection(COLLECTION_CUSTOMERS)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Customer.fromMap(doc.data())).toList();
    });
  }

  Future<Customer?> getCustomerById(String id) async {
    final doc = await firestore.collection(COLLECTION_CUSTOMERS).doc(id).get();
    return doc.exists ? Customer.fromMap(doc.data()!) : null;
  }

  Future<void> addCustomer({
    required String name,
    required String email,
    required String phoneNo,
    required String image,
    required String address,
    required String city,
    required String landmark,
    required String shopName,
    required String gst,
    required int visitingOrder,
    required String routeId,
    required LocationModel location,
  }) async {
    final customer = Customer(
      id: _uuid.v4(),
      name: name,
      email: email,
      phoneNo: phoneNo,
      address: address,
      city: city,
      landmark: landmark,
      shopName: shopName,
      gst: gst,
      visitingOrder: visitingOrder,
      createdAt: Timestamp.fromDate(DateTime.now()),
      image: image,
      location: location,
      routeId: routeId,
    );

    await firestore
        .collection(COLLECTION_CUSTOMERS)
        .doc(customer.id)
        .set(customer.toMap());
  }

  Future<void> updateCustomer(Customer customer) async {
    await firestore
        .collection(COLLECTION_CUSTOMERS)
        .doc(customer.id)
        .set(customer.toMap());
  }

  Future<void> deleteCustomer(String customerId) async {
    await firestore.collection(COLLECTION_CUSTOMERS).doc(customerId).delete();
  }
}

// Stream provider for accessing customers list
final customerProvider = StreamProvider<List<Customer>>((ref) {
  final repository = ref.watch(customerRepositoryProvider);
  return repository.watchCustomers();
});

final selectedCustomer = StateProvider<Customer>((ref) {
  return Customer.emptyModel;
});

final selectedCustomerNotifier =
    StateNotifierProvider<CustomerSelectedNotifier, Customer>((ref) {
  return CustomerSelectedNotifier(ref.watch(selectedCustomer));
});

class CustomerSelectedNotifier extends StateNotifier<Customer> {
  CustomerSelectedNotifier(super.isCustomerSelected);

  void setCustomer(Customer value) {
    state = value;
  }
}
