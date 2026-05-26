import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';

final suppressionCheckProvider = FutureProvider.autoDispose
    .family<CheckSuppressionResponse, String>((ref, email) async {
  final client = ref.watch(deliverabilityServiceClientProvider);
  final request = CheckSuppressionRequest()..email = email;
  return client.checkSuppression(null, request);
});
