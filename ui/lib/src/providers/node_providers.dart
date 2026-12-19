import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class NodeSearchParams {
  const NodeSearchParams({this.query = ''});

  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NodeSearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final nodeSearchProvider = FutureProvider.autoDispose
    .family<List<MTANode>, NodeSearchParams>((ref, params) async {
      ref.watch(tenancyScopeProvider);
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = ListNodesRequest()
        ..query = params.query
        ..pageSize = 100;
      final response = await client.listNodes(request);
      return response.data;
    });
