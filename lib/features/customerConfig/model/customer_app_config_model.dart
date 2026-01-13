import 'dart:convert';
import 'package:beez_dms/shared/utils/json_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

List<CustomerAppConfig> CustomerAppConfigFromJson(String str) =>
    List<CustomerAppConfig>.from(
        json.decode(str).map((x) => CustomerAppConfig.fromJsonMap(x)));

String CustomerAppConfigToJson(List<CustomerAppConfig> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CustomerAppConfig {
  String apiKey;
  String authDomain;
  String projectId;
  String storageBucket;
  String messagingSenderId;
  String appId;
  String measurementId;
  String appName;
  String appVersion;
  List<dynamic> deviceIds;
  String authCode;
  bool allowMultipleDevice;

  CustomerAppConfig({
    required this.apiKey,
    required this.authDomain,
    required this.projectId,
    required this.storageBucket,
    required this.messagingSenderId,
    required this.appId,
    required this.measurementId,
    required this.appName,
    required this.appVersion,
    required this.deviceIds,
    required this.authCode,
    required this.allowMultipleDevice,
  });

  factory CustomerAppConfig.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};
    return CustomerAppConfig.fromJsonMap(data);
  }

  factory CustomerAppConfig.fromJsonMap(Map<String, dynamic> json) =>
      CustomerAppConfig(
        apiKey: json.parseValue<String>("apiKey", ''),
        authDomain: json.parseValue<String>("authDomain", ''),
        projectId: json.parseValue<String>("projectId", ''),
        storageBucket: json.parseValue<String>("storageBucket", ''),
        messagingSenderId: json.parseValue<String>("messagingSenderId", ''),
        appId: json.parseValue<String>("appId", ''),
        measurementId: json.parseValue<String>("measurementId", ''),
        appName: json.parseValue<String>("appName", ''),
        appVersion: json.parseValue<String>("appVersion", ''),
        deviceIds: json.parseList<dynamic>("deviceIds", (x) => x),
        authCode: json.parseValue<String>("authCode", ''),
        allowMultipleDevice:
            json.parseValue<bool>("allowMultipleDevice", false),
      );

  Map<String, dynamic> toJson() => {
        "apiKey": apiKey,
        "authDomain": authDomain,
        "projectId": projectId,
        "storageBucket": storageBucket,
        "messagingSenderId": messagingSenderId,
        "appId": appId,
        "measurementId": measurementId,
        "appName": appName,
        "appVersion": appVersion,
        "deviceIds": List<dynamic>.from(deviceIds.map((x) => x)),
        "authCode": authCode,
        "allowMultipleDevice": allowMultipleDevice,
      };
  static List<CustomerAppConfig> allCustomerList =
      List<CustomerAppConfig>.empty(growable: true);
}
