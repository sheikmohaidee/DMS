import 'package:beez_dms/features/settings/model/printer_model.dart';

class UserModel {
  String userId;
  String name;
  String role;
  String phoneNo;
  String deviceId;
  List<Printer> printers;

  UserModel({
    required this.userId,
    required this.name,
    required this.role,
    required this.phoneNo,
    required this.deviceId,
    this.printers = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'],
      name: map['name'],
      role: map['role'],
      phoneNo: map['phoneNo'],
      deviceId: map['deviceId'],
      printers: map['printers'] == null
          ? []
          : List<Printer>.from(
              (map['printers'] as List).map((p) => Printer.fromJsonMap(p))),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'role': role,
      'phoneNo': phoneNo,
      'deviceId': deviceId,
      'printers': printers.map((p) => p.toJson()).toList(),
    };
  }

  UserModel copyWith({
    String? userId,
    String? name,
    String? role,
    String? phoneNo,
    String? deviceId,
    List<Printer>? printers,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      role: role ?? this.role,
      phoneNo: phoneNo ?? this.phoneNo,
      deviceId: deviceId ?? this.deviceId,
      printers: printers ?? this.printers,
    );
  }
}
