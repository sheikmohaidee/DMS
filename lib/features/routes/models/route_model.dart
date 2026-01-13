import 'package:beez_dms/core/utils/const.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RouteData {
  final String name;
  final String routeId;

  const RouteData({
    required this.name,
    required this.routeId,
  });
}

enum RouteStatus { loaded, closed, onSales, active }

class RouteModel extends RouteData {
  final Timestamp createdAt;
  final String vehicleId;
  final String salesmanId;
  RouteStatus status;
  final List<WeekDay> visitDays;
  final List<RouteInventory> inventory;

  RouteModel({
    required super.routeId,
    required super.name,
    required this.createdAt,
    required this.vehicleId,
    required this.salesmanId,
    required this.status,
    required this.visitDays,
    required this.inventory,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      routeId: json.containsKey('routeId') ? json['routeId'] : '',
      name: json.containsKey('name') ? json['name'] : '',
      createdAt:
          json.containsKey('createdAt') ? json['createdAt'] : Timestamp.now(),
      vehicleId: json.containsKey('vehicleId') ? json['vehicleId'] : '',
      salesmanId: json.containsKey('salesmanId') ? json['salesmanId'] : '',
      status: json.containsKey('status')
          ? RouteStatus.values.firstWhere((e) => e.name == json['status'],
              orElse: () => RouteStatus.loaded)
          : RouteStatus.loaded,
      visitDays: json.containsKey('visitDays')
          ? List<WeekDay>.from(
              json['visitDays'].map<WeekDay>((e) => WeekDay.values[e]),
            )
          : [],
      inventory: json.containsKey('inventory')
          ? (json['inventory'] as List<dynamic>)
              .map((e) => RouteInventory.fromJson(e))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJsonRouteInventory() {
    return {
      'routeId': routeId,
      'name': name,
      'createdAt': createdAt,
      'vehicleId': vehicleId,
      'salesmanId': salesmanId,
      'status': status.name,
      'inventory': inventory.map((e) => e.toJson()).toList(),
    };
  }

  Map<String, dynamic> toJsonRoute() {
    return {
      'routeId': routeId,
      'name': name,
      'createdAt': createdAt,
      'vehicleId': vehicleId,
      'salesmanId': salesmanId,
      'status': status.name,
      'visitDays': visitDays.map((e) => WeekDay.values.indexOf(e)).toList(),
    };
  }

  Map<String, dynamic> toJsonUpdateInventory() {
    return {
      'inventory': inventory.map((e) => e.toJson()).toList(),
      'status': status.name,
    };
  }

  copyWith({required List<WeekDay> visitDays, bool? isDayClosed}) {
    return RouteModel(
      routeId: routeId,
      name: name,
      createdAt: createdAt,
      vehicleId: vehicleId,
      salesmanId: salesmanId,
      status: status,
      visitDays: visitDays,
      inventory: inventory,
    );
  }
}

class RouteInventory {
  String productId;
  String categoryName;
  String productName;
  double productPrice;
  int loadedQty;
  int soldQty;
  int closingQty;
  int damagedQty;

  RouteInventory({
    required this.productId,
    required this.categoryName,
    required this.productName,
    required this.productPrice,
    required this.loadedQty,
    required this.soldQty,
    required this.closingQty,
    required this.damagedQty,
  });

  factory RouteInventory.fromJson(Map<String, dynamic> json) {
    return RouteInventory(
      productId: json['productId'],
      productName: json['productName'],
      categoryName: json['categoryName'],
      productPrice: double.parse(json['productPrice'].toString()),
      loadedQty: json['loadedQty'],
      soldQty: json['soldQty'],
      closingQty: json['closingQty'],
      damagedQty: json.containsKey('damagedQty') ? json['damagedQty'] : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'categoryName': categoryName,
      'productPrice': productPrice,
      'loadedQty': loadedQty,
      'soldQty': soldQty,
      'closingQty': closingQty,
      'damagedQty': damagedQty,
    };
  }
}
