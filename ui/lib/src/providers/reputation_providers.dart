import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';

class ReputationParams {
  const ReputationParams({this.domain = '', this.ip = '', this.isp = ''});

  final String domain;
  final String ip;
  final String isp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReputationParams &&
          domain == other.domain &&
          ip == other.ip &&
          isp == other.isp;

  @override
  int get hashCode => domain.hashCode ^ ip.hashCode ^ isp.hashCode;
}

final reputationProvider = FutureProvider.autoDispose
    .family<ReputationSnapshot?, ReputationParams>((ref, params) async {
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = GetReputationRequest()
        ..domain = params.domain
        ..ip = params.ip
        ..isp = params.isp;
      final response = await client.getReputation(request);
      return response.hasData() ? response.data : null;
    });

class ReputationHistoryParams {
  const ReputationHistoryParams({
    this.domain = '',
    this.ip = '',
    this.isp = '',
    this.start,
    this.end,
  });

  final String domain;
  final String ip;
  final String isp;
  final DateTime? start;
  final DateTime? end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReputationHistoryParams &&
          domain == other.domain &&
          ip == other.ip &&
          isp == other.isp &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode =>
      domain.hashCode ^
      ip.hashCode ^
      isp.hashCode ^
      start.hashCode ^
      end.hashCode;
}

final reputationHistoryProvider = FutureProvider.autoDispose
    .family<List<ReputationSnapshot>, ReputationHistoryParams>((
      ref,
      params,
    ) async {
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = GetReputationHistoryRequest()
        ..domain = params.domain
        ..ip = params.ip
        ..isp = params.isp;
      if (params.start != null) {
        request.start = Timestamp.fromDateTime(params.start!.toUtc());
      }
      if (params.end != null) {
        request.end = Timestamp.fromDateTime(params.end!.toUtc());
      }
      final response = await client.getReputationHistory(request);
      return response.data;
    });
