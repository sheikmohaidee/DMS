import 'package:beez_dms/shared/utils/json_utils.dart';

class AppLogo {
  String logo;

  AppLogo({
    required this.logo,
  });

  factory AppLogo.fromMap(Map<String, dynamic> map) {
    return AppLogo(
      logo: map.parseValue<String>('logo', ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'logo': logo,
    };
  }

  factory AppLogo.defaults() => AppLogo(logo: '');
}

class BusinessInfoConfig {
  PrinterPaperSize printerSize;
  String businessName;
  String address;
  String city;
  String state;
  String pinCode;
  String phoneNumber;

  BusinessInfoConfig({
    required this.printerSize,
    required this.businessName,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.phoneNumber,
  });

  factory BusinessInfoConfig.fromMap(Map<String, dynamic> map) {
    return BusinessInfoConfig(
        businessName: map.parseValue<String>('businessName', ''),
        address: map.parseValue<String>('address', ''),
        city: map.parseValue<String>('city', ''),
        state: map.parseValue<String>('state', ''),
        pinCode: map.parseValue<String>('pinCode', ''),
        phoneNumber: map.parseValue<String>('phoneNumber', ''),
        printerSize: PrinterPaperSize.values[map.parseValue<int>(
            'printerSize', PrinterPaperSize.twoInch.index)]);
  }

  Map<String, dynamic> toMap() {
    return {
      'printerSize': printerSize.index,
      'businessName': businessName,
      'address': address,
      'city': city,
      'state': state,
      'pinCode': pinCode,
      'phoneNumber': phoneNumber,
    };
  }

  factory BusinessInfoConfig.defaults() => BusinessInfoConfig(
        phoneNumber: '+91763ZEALARC',
        businessName: 'Beez DMS',
        address: 'Muchudar Illam',
        city: 'Rajagambiram',
        state: 'Tamilnadu',
        pinCode: '629609',
        printerSize: PrinterPaperSize.twoInch,
      );
}

class TrialConfig {
  DateTime startDate;
  int trialDurationDays;
  bool trialEnabled;

  TrialConfig({
    required this.startDate,
    required this.trialDurationDays,
    required this.trialEnabled,
  });

  factory TrialConfig.fromMap(Map<String, dynamic> map) {
    return TrialConfig(
      startDate: map.parseValue('startDate', DateTime.now()),
      trialDurationDays: map.parseValue('trialDurationDays', 7),
      trialEnabled: map.parseValue('trialEnabled', true),
    );
  }

  factory TrialConfig.fromJson(Map<String, dynamic> json) {
    return TrialConfig.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {
      'startDate': startDate.toIso8601String(),
      'trialDurationDays': trialDurationDays,
      'trialEnabled': trialEnabled,
    };
  }

  factory TrialConfig.defaults() => TrialConfig(
        startDate: DateTime.now(),
        trialDurationDays: 7,
        trialEnabled: true,
      );
}

enum PrinterPaperSize { twoInch, threeInch }
