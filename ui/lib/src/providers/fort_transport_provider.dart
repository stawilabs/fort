import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _fortUrl = String.fromEnvironment(
  'FORT_URL',
  defaultValue: 'https://api.antinvestor.com/fort',
);

final fortTransportProvider = Provider<Transport>((ref) {
  final tokenProvider = ref.watch(authTokenProviderProvider);
  return createTransport(tokenProvider, baseUrl: _fortUrl);
});

final deliverabilityServiceClientProvider =
    Provider<DeliverabilityServiceClient>((ref) {
  final transport = ref.watch(fortTransportProvider);
  return DeliverabilityServiceClient(transport);
});
