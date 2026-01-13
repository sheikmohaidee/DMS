import 'package:beez_dms/core/utils/const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:beez_dms/app/providers.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    firestore: ref.read(firestoreProvider),
  );
});

class ProductRepository extends StateNotifier<List<Product>> {
  final FirebaseFirestore firestore;
  final Uuid _uuid = const Uuid();

  ProductRepository({
    required this.firestore,
  }) : super([]) {
    watchProducts().listen((products) {
      state = products;
    });
  }

  Stream<List<Product>> watchProducts() {
    return firestore
        .collection(COLLECTION_PRODUCTS)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromMap(doc.data())).toList();
    });
  }

  Product getProductById(String id, WidgetRef ref) {
    final products = ref.watch(productProvider);
    return products.firstWhere(
      (product) => product.id == id,
      orElse: () => Product.emptyProductModel,
    );
  }

  Future<void> addProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required String category,
    required String image,
    required int bulkQuantity,
    required ProductUnit unit,
    List<Taxes>? taxes,
  }) async {
    final product = Product(
      id: _uuid.v4(),
      name: name,
      description: description,
      price: price,
      stock: stock,
      category: category,
      image: image,
      createdAt: Timestamp.fromDate(DateTime.now()),
      bulkQuantity: bulkQuantity,
      unit: unit,
      taxes: taxes ?? [],
    );

    await firestore
        .collection(COLLECTION_PRODUCTS)
        .doc(product.id)
        .set(product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    await firestore
        .collection(COLLECTION_PRODUCTS)
        .doc(product.id)
        .set(product.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await firestore.collection(COLLECTION_PRODUCTS).doc(productId).delete();
  }
}

// Provider
final productProvider = StateNotifierProvider<ProductRepository, List<Product>>(
  (ref) => ProductRepository(firestore: ref.read(firestoreProvider)),
);

// product category list provider
final allProducts = Provider<List<Product>>((ref) {
  try {
    final products = ref.watch(productProvider)
      ..sort((a, b) => a.category.compareTo(b.category));
    return products;
  } catch (e) {
    return [];
  }
});

final getProductById = Provider.family<Product, String>((ref, id) {
  final products = ref.watch(productProvider);
  return products.firstWhere((product) => product.id == id);
});
