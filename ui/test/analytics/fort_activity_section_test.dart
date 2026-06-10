import 'dart:convert';

import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:antinvestor_ui_fort/antinvestor_ui_fort.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

http.Response ok(Object payload) => http.Response(
  json.encode(payload),
  200,
  headers: {'content-type': 'application/json'},
);

http.Response apiError(int status, String message) => http.Response(
  json.encode({'error': message}),
  status,
  headers: {'content-type': 'application/json'},
);

/// Wires the section into a ProviderScope with a stubbed gate transport.
Widget harness(
  http.Response Function(String path, Map<String, dynamic> body) handler,
) {
  Future<http.Response> transport(String path, {Object? body}) async {
    final decoded = json.decode(body! as String) as Map<String, dynamic>;
    return handler(path, decoded);
  }

  return ProviderScope(
    overrides: [
      analyticsDataSourceProvider.overrideWithValue(
        ThesaAnalyticsDataSource(transport, specs: const [fortAnalyticsSpec]),
      ),
    ],
    child: const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: FortActivitySection())),
    ),
  );
}

void main() {
  testWidgets('renders KPI cards and chart titles from live data', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness((path, body) {
        if (path.endsWith('/scalar')) return ok({'value': 42});
        if (path.endsWith('/timeseries')) {
          return ok({
            'points': [
              {'timestamp': '2026-06-01T00:00:00Z', 'value': 10},
              {'timestamp': '2026-06-02T00:00:00Z', 'value': 14},
            ],
          });
        }
        return ok({
          'segments': [
            {'label': 'sent', 'value': 90},
            {'label': 'bounced', 'value': 10},
          ],
        });
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email Activity'), findsOneWidget);
    expect(find.text('Delivery Events'), findsWidgets);
    expect(find.text('Complaints'), findsOneWidget);
    expect(find.text('Domains Verified'), findsOneWidget);
    expect(find.text('DKIM Rotations'), findsOneWidget);
    expect(find.text('42'), findsNWidgets(4));
    expect(find.text('Delivery Events by Type'), findsOneWidget);
    // Chart card title plus the series legend label.
    expect(find.text('Complaints Trend'), findsWidgets);
    expect(find.text('Policy Decisions by Outcome'), findsOneWidget);
    expect(find.byType(TimeSeriesChart), findsNWidgets(2));
    expect(find.byType(DistributionChart), findsNWidgets(2));
  });

  testWidgets('shows access message on 403 instead of raw error', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness((_, _) => apiError(403, 'tenant scope required')),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('You do not have access to analytics'),
      findsWidgets,
    );
    expect(find.textContaining('AnalyticsQueryException'), findsNothing);
    expect(find.textContaining('tenant scope required'), findsNothing);
  });

  testWidgets('shows temporary outage message on 503', (tester) async {
    await tester.pumpWidget(
      harness((_, _) => apiError(503, 'backend unavailable')),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Analytics is temporarily unavailable'),
      findsWidgets,
    );
    expect(find.text('Retry'), findsWidgets);
  });

  testWidgets('shows unsupported-metric message on 400', (tester) async {
    await tester.pumpWidget(
      harness((_, _) => apiError(400, 'metric not allowed')),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('not supported by the analytics service'),
      findsWidgets,
    );
    expect(find.textContaining('metric not allowed'), findsNothing);
  });

  testWidgets('renders empty chart states when the gate returns no data', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness((path, _) {
        if (path.endsWith('/scalar')) return ok({'value': 0});
        if (path.endsWith('/timeseries')) return ok({'points': []});
        return ok({'segments': []});
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('No data'), findsNWidgets(4));
    expect(find.text('0'), findsNWidgets(4));
  });
}
