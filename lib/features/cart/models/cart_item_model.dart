import 'package:beez_dms/features/products/models/product_model.dart';

class CartItem {
  final String productId;
  final String categoryName;
  final String name;
  final double price;
  final String image;
  int quantity;
  int availableStock;
  int soldQty;
  CartItemStatus status;
  List<Taxes>? taxes;

  CartItem({
    required this.productId,
    required this.categoryName,
    required this.name,
    required this.price,
    required this.image,
    this.quantity = 1,
    this.availableStock = 0,
    this.status = CartItemStatus.added,
    this.soldQty = 0,
    this.taxes,
  });

  double get totalPrice => price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      categoryName: categoryName,
      name: name,
      price: price,
      image: image,
      quantity: quantity ?? this.quantity,
      availableStock: availableStock,
      soldQty: soldQty,
      status: status,
      taxes: taxes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'image': '',
      'quantity': quantity,
      'categoryName': categoryName,
      'status': status.name.toString(),
      'taxes': taxes
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['productId'],
      categoryName: map['categoryName'],
      name: map['name'],
      price: double.parse(map['price'].toString()),
      image: map['image'],
      quantity: map['quantity'],
      availableStock: map['availableStock'],
      soldQty: map['soldQty'],
      status: map.containsKey('status')
          ? CartItemStatus.values.firstWhere(
              (e) => e.name == map['status'],
              orElse: () => CartItemStatus.added,
            )
          : CartItemStatus.added,
      taxes: map['taxes'],
    );
  }

  static final emptyCartModel = CartItem(
      productId: '',
      categoryName: '',
      name: '',
      price: 0.0,
      image: '',
      quantity: 0,
      availableStock: 0,
      status: CartItemStatus.added,
      soldQty: 0);
}

enum CartItemStatus { added, sold, cancelled }
