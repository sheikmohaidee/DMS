import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String image;
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final Timestamp? createdAt;
  final int? bulkQuantity;
  final ProductUnit unit; // Replaces `unitType` and `itemsPerUnit`
  final List<Taxes>? taxes;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.createdAt,
    required this.image,
    this.bulkQuantity,
    required this.unit,
    this.taxes,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    List<Taxes> taxesList = [];
    if (map.containsKey('taxes') && map['taxes'] is List) {
      final taxesData = map['taxes'] as List;
      taxesList = taxesData.map((taxMap) {
        if (taxMap is Map<String, dynamic>) {
          return Taxes.fromJson(taxMap);
        }
        return Taxes(taxType: '', percentage: 0.0); // Fallback
      }).toList();
    }
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      price: double.parse(map['price'].toString()),
      stock: map['stock'] as int,
      category: map['category'] as String,
      createdAt: map['createdAt'] as Timestamp?,
      image: map.containsKey('image') ? map['image'] as String : '',
      bulkQuantity:
          map.containsKey('bulkQuantity') ? map['bulkQuantity'] as int : 5,
      unit: map.containsKey('unit')
          ? ProductUnit.fromMap(map['unit'] as Map<String, dynamic>)
          : ProductUnit(type: UnitType.pieces),
      taxes: taxesList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'createdAt': createdAt,
      'image': image,
      'bulkQuantity': bulkQuantity,
      'unit': unit.toMap(),
      'taxes': taxes?.map((tax) => tax.toMap()).toList() ?? [],
    };
  }

  static Product emptyProductModel = Product(
    id: '',
    name: '',
    description: '',
    price: 0.0,
    stock: 0,
    category: '',
    createdAt: Timestamp.fromDate(DateTime.now()),
    image: '',
    bulkQuantity: 5,
    unit: ProductUnit(type: UnitType.pieces),
    taxes: [],
  );
}

enum UnitType { pieces, gram, milligram, kilogram, liter, milliLiter, caseUnit }

class ProductUnit {
  final UnitType type;
  final int? itemsPerUnit; // Null for non-bundled units, set for bundles/cases

  ProductUnit({
    required this.type,
    this.itemsPerUnit,
  });

  factory ProductUnit.fromMap(Map<String, dynamic> map) {
    return ProductUnit(
      type: UnitType.values.firstWhere(
        (e) => e.toString() == 'UnitType.${map['type']}',
        orElse: () => UnitType.pieces,
      ),
      itemsPerUnit: map['itemsPerUnit'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.toString().split('.').last,
      'itemsPerUnit': itemsPerUnit ?? 1,
    };
  }
}

class Taxes {
  final String taxType;
  final double percentage;

  Taxes({
    required this.taxType,
    required this.percentage,
  });

  factory Taxes.fromJson(Map<String, dynamic> json) {
    return Taxes(
      taxType: json['taxType'],
      percentage: double.parse(json['percentage'].toString()),
    );
  }

  factory Taxes.fromMap(Map<String, dynamic> map) {
    return Taxes(
      taxType: map['taxType'],
      percentage: double.parse(map['percentage'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'taxType': taxType,
      'percentage': percentage,
    };
  }

  @override
  String toString() {
    return 'Taxes(taxType: $taxType, percentage: $percentage)';
  }
}
