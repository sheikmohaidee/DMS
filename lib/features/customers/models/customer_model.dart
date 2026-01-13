import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  String id;
  String name;
  String email;
  String address;
  String city;
  String phoneNo;
  String image;
  String landmark;
  String shopName;
  String gst;
  Timestamp createdAt;
  int visitingOrder;
  LocationModel location;
  String routeId;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    required this.city,
    required this.phoneNo,
    required this.image,
    required this.landmark,
    required this.shopName,
    required this.gst,
    required this.createdAt,
    required this.visitingOrder,
    required this.location,
    required this.routeId,
  });

  factory Customer.fromMap(Map<String, dynamic> data) {
    return Customer(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      phoneNo: data['phoneNo'] ?? '',
      image: data['image'] ?? '',
      landmark: data['landmark'] ?? '',
      shopName: data['shopName'] ?? '',
      gst: data.containsKey('gst') ? data['gst'] ?? '' : '',
      createdAt: data['createdAt'] as Timestamp,
      visitingOrder: data['visitingOrder'] ?? 0,
      location: data['location'] != null &&
              data['location'].containsKey('latitude') &&
              data['location'].containsKey('longitude')
          ? LocationModel.fromJson(data['location'])
          : LocationModel.emptyModel,
      routeId: data['routeId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'address': address,
      'city': city,
      'phoneNo': phoneNo,
      'image': image,
      'landmark': landmark,
      'shopName': shopName,
      'gst': gst,
      'createdAt': createdAt,
      'visitingOrder': visitingOrder,
      'location': location.toJson(),
      'routeId': routeId,
    };
  }

  static Customer emptyModel = Customer(
    id: '',
    name: '',
    email: '',
    address: '',
    city: '',
    phoneNo: '',
    image: '',
    landmark: '',
    shopName: '',
    gst: '',
    createdAt: Timestamp.fromDate(DateTime.now()),
    visitingOrder: 0,
    location: LocationModel.emptyModel,
    routeId: '',
  );
}

class LocationModel {
  double latitude;
  double longitude;
  LocationModel({required this.latitude, required this.longitude});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  static LocationModel emptyModel =
      LocationModel(latitude: 0.0, longitude: 0.0);
}
