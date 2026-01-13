import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:beez_dms/features/app_logo/service/app_logo_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/const.dart';

final appLogoProvider = Provider<AppLogoService>((ref) {
  return AppLogoService(fireStore!);
});

final appLogoStreamProvider = StreamProvider<AppLogo>((ref) {
  final appLogoService = ref.read(appLogoProvider);
  return appLogoService.appLogo();
});
