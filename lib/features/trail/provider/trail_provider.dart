import 'package:beez_dms/features/trail/service/trial_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/const.dart';

final trialServiceProvider = Provider<TrialService>((ref) {
  return TrialService(fireStore!);
});

final trialStatusProvider = StreamProvider<bool>((ref) {
  final trialService = ref.read(trialServiceProvider);
  return trialService.isTrialActiveStream();
});
