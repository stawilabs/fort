import 'dart:convert';

import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:antinvestor_ui_fort/antinvestor_ui_fort.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// A transport call recorded with its decoded JSON body.
class RecordedRequest {
  RecordedRequest(this.path, this.body);
  final String path;
  final Map<String, dynamic> body;
}

/// Records every request and answers via a per-test handler.
class MockTransport {
  MockTransport(this.handler);

  final http.Response Function(String path, Map<String, dynamic> body) handler;
  final List<RecordedRequest> requests = [];

  Future<http.Response> call(String path, {Object? body}) async {
    final decoded = json.decode(body! as String) as Map<String, dynamic>;
    requests.add(RecordedRequest(path, decoded));
    return handler(path, decoded);
  }
}

http.Response ok(Object payload) => http.Response(
  json.encode(payload),
  200,
  headers: {'content-type': 'application/json'},
);

final fixedRange = AnalyticsTimeRange(
  start: DateTime.utc(2026, 6, 1),
  end: DateTime.utc(2026, 6, 8),
  granularity: TimeGranularity.day,
);

const fixedRangeJson = {
  'start': '2026-06-01T00:00:00.000Z',
  'end': '2026-06-08T00:00:00.000Z',
};

void main() {
  group('fort KPI scalar contract', () {
    test('getMetrics posts one exact scalar body per fort KPI', () async {
      final transport = MockTransport((_, _) => ok({'value': 5}));
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      final metrics = await source.getMetrics('fort', timeRange: fixedRange);

      expect(transport.requests, hasLength(4));
      expect(transport.requests.map((r) => r.path).toSet(), {
        '/api/analytics/query/scalar',
      });
      const expectedMetrics = [
        'fort_delivery_events_total',
        'fort_complaints_total',
        'fort_domains_verified_total',
        'fort_dkim_rotations_total',
      ];
      for (var i = 0; i < expectedMetrics.length; i++) {
        expect(transport.requests[i].body, {
          'metric': expectedMetrics[i],
          'aggregation': 'sum',
          'time_range': fixedRangeJson,
        });
      }

      expect(metrics.map((m) => m.key), [
        'delivery_events',
        'complaints',
        'domains_verified',
        'dkim_rotations',
      ]);
      expect(metrics.map((m) => m.value), everyElement(5.0));
    });

    test('never sends tenant_id or partition_id', () async {
      final transport = MockTransport((_, _) => ok({'value': 1}));
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      await source.getMetrics('fort', timeRange: fixedRange);
      await source.getTimeSeries(
        'fort',
        'fort_delivery_events_total',
        timeRange: fixedRange,
      );

      for (final request in transport.requests) {
        final filters =
            request.body['filters'] as Map<String, dynamic>? ?? const {};
        expect(filters.keys, isNot(contains('tenant_id')));
        expect(filters.keys, isNot(contains('partition_id')));
      }
    });
  });

  group('fort chart contracts', () {
    test('delivery events time series posts exact body', () async {
      final transport = MockTransport(
        (_, _) => ok({
          'points': [
            {'timestamp': '2026-06-01T00:00:00Z', 'value': 12},
          ],
        }),
      );
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      final series = await source.getTimeSeries(
        'fort',
        'fort_delivery_events_total',
        timeRange: fixedRange,
      );

      expect(transport.requests.single.path, '/api/analytics/query/timeseries');
      expect(transport.requests.single.body, {
        'metric': 'fort_delivery_events_total',
        'aggregation': 'sum',
        'time_range': fixedRangeJson,
        'step': 'day',
      });
      expect(series.single.label, 'Delivery Events');
      expect(series.single.points.single.value, 12.0);
    });

    test('complaints trend posts exact body', () async {
      final transport = MockTransport((_, _) => ok({'points': []}));
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      final series = await source.getTimeSeries(
        'fort',
        'fort_complaints_total',
        timeRange: fixedRange,
      );

      expect(transport.requests.single.body, {
        'metric': 'fort_complaints_total',
        'aggregation': 'sum',
        'time_range': fixedRangeJson,
        'step': 'day',
      });
      expect(series.single.label, 'Complaints Trend');
    });

    test('delivery events distribution groups by event_type', () async {
      final transport = MockTransport(
        (_, _) => ok({
          'segments': [
            {'label': 'sent', 'value': 90},
            {'label': 'bounced', 'value': 10},
          ],
        }),
      );
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      final segments = await source.getDistribution(
        'fort',
        'fort_delivery_events_total',
        'event_type',
        timeRange: fixedRange,
      );

      expect(transport.requests.single.path, '/api/analytics/query/grouped');
      expect(transport.requests.single.body, {
        'metric': 'fort_delivery_events_total',
        'aggregation': 'sum',
        'group_by': 'event_type',
        'time_range': fixedRangeJson,
      });
      expect(segments.map((s) => s.label), ['sent', 'bounced']);
    });

    test('policy decisions distribution groups by decision', () async {
      final transport = MockTransport((_, _) => ok({'segments': []}));
      final source = ThesaAnalyticsDataSource(
        transport.call,
        specs: const [fortAnalyticsSpec],
      );

      await source.getDistribution(
        'fort',
        'fort_policy_decisions_total',
        'decision',
        timeRange: fixedRange,
      );

      expect(transport.requests.single.body, {
        'metric': 'fort_policy_decisions_total',
        'aggregation': 'sum',
        'group_by': 'decision',
        'time_range': fixedRangeJson,
      });
    });
  });

  group('spec declaration', () {
    test('declares every required activity metric exactly once', () {
      expect(fortAnalyticsSpec.service, 'fort');
      expect(fortAnalyticsSpec.metricKeys, [
        'delivery_events',
        'complaints',
        'domains_verified',
        'dkim_rotations',
      ]);
      expect(
        fortAnalyticsSpec
            .chartFor('fort_delivery_events_total', type: ChartType.timeSeries)
            ?.label,
        'Delivery Events',
      );
      expect(
        fortAnalyticsSpec
            .chartFor(
              'fort_delivery_events_total',
              type: ChartType.distribution,
            )
            ?.groupBy,
        'event_type',
      );
      expect(
        fortAnalyticsSpec.chartFor('fort_policy_decisions_total')?.groupBy,
        'decision',
      );
      expect(
        fortAnalyticsSpec.chartFor('fort_complaints_total')?.type,
        ChartType.timeSeries,
      );
    });

    test('declares no tenancy filters anywhere', () {
      expect(fortAnalyticsSpec.baseFilters, isEmpty);
      for (final kpi in fortAnalyticsSpec.kpis) {
        expect(kpi.filters, isNull);
      }
      for (final chart in fortAnalyticsSpec.charts) {
        expect(chart.filters, isNull);
      }
    });
  });
}
