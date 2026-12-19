import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';

/// Analytics catalog for the Fort control plane, served by the Thesa
/// analytics gate.
///
/// Metric names match the OTel instruments emitted by
/// `apps/control-plane/service/business/metrics`:
///
///   - `fort_delivery_events_total{event_type}` — MTA delivery events
///   - `fort_complaints_total` — ISP feedback-loop complaints
///   - `fort_policy_decisions_total{decision}` — recorded policy decisions
///   - `fort_domains_verified_total` — domains that completed verification
///   - `fort_dkim_rotations_total` — DKIM key rotations started
///
/// Tenant scoping is injected server-side from the caller's JWT; no
/// tenant filters are (or may be) declared here.
const fortAnalyticsSpec = ServiceAnalyticsSpec(
  service: 'fort',
  kpis: [
    KpiSpec(
      'delivery_events',
      label: 'Delivery Events',
      metric: 'fort_delivery_events_total',
      unit: 'count',
      icon: Icons.outbox_outlined,
    ),
    KpiSpec(
      'complaints',
      label: 'Complaints',
      metric: 'fort_complaints_total',
      unit: 'count',
      icon: Icons.report_gmailerrorred_outlined,
    ),
    KpiSpec(
      'domains_verified',
      label: 'Domains Verified',
      metric: 'fort_domains_verified_total',
      unit: 'count',
      icon: Icons.verified_outlined,
    ),
    KpiSpec(
      'dkim_rotations',
      label: 'DKIM Rotations',
      metric: 'fort_dkim_rotations_total',
      unit: 'count',
      icon: Icons.key_outlined,
    ),
  ],
  charts: [
    ChartConfig.timeSeries(
      'fort_delivery_events_total',
      label: 'Delivery Events',
    ),
    ChartConfig.distribution(
      'fort_delivery_events_total',
      label: 'Delivery Events by Type',
      groupBy: 'event_type',
    ),
    ChartConfig.timeSeries('fort_complaints_total', label: 'Complaints Trend'),
    ChartConfig.distribution(
      'fort_policy_decisions_total',
      label: 'Policy Decisions by Outcome',
      groupBy: 'decision',
    ),
  ],
);
