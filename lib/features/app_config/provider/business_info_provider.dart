import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/app_config/service/business_info_service.dart';

import '../../../core/utils/const.dart';

final appConfigProvider = Provider<AppConfigService>((ref) {
  return AppConfigService(fireStore!);
});

final businessInfoProvider = StreamProvider<BusinessInfoConfig>((ref) {
  final appConfigService = ref.read(appConfigProvider);
  return appConfigService.businessInfoConfig();
});

// final printerSizeProvider = StreamProvider<PrinterType>((ref) {
//   final businessInfo = ref.watch(businessInfoProvider);
//   return Stream.value(businessInfo?.printerType ?? PrinterType.twoInch);
// });
