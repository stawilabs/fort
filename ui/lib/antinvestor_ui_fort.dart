/// Flutter UI widgets for Fort Email Deliverability control plane.
///
/// Provides screens, widgets, and providers for domain management,
/// IP pool configuration, reputation monitoring, and delivery policy
/// management. Plugs into Thesa via RouteModule and ServiceRegistry.
library;

// Analytics
export 'src/analytics/analytics_states.dart';
export 'src/analytics/fort_activity_section.dart';
export 'src/analytics/fort_analytics_spec.dart';

// Providers
export 'src/providers/fort_transport_provider.dart';
export 'src/providers/tenancy_aware_providers.dart';
export 'src/providers/domain_providers.dart';
export 'src/providers/ip_pool_providers.dart';
export 'src/providers/policy_providers.dart';
export 'src/providers/reputation_providers.dart';
export 'src/providers/node_providers.dart';
export 'src/providers/suppression_providers.dart';
export 'src/providers/warmup_providers.dart';
export 'src/providers/stats_providers.dart';

// Widgets
export 'src/widgets/domain_state_badge.dart';
export 'src/widgets/dkim_key_state_badge.dart';
export 'src/widgets/warmup_progress_bar.dart';
export 'src/widgets/reputation_score_gauge.dart';
export 'src/widgets/reputation_band_badge.dart';
export 'src/widgets/dns_record_card.dart';
export 'src/widgets/policy_condition_tree.dart';
export 'src/widgets/delivery_rate_chart.dart';
export 'src/widgets/signal_breakdown.dart';

// Screens
export 'src/screens/fort_dashboard_screen.dart';
export 'src/screens/domain_list_screen.dart';
export 'src/screens/domain_detail_screen.dart';
export 'src/screens/ip_pool_list_screen.dart';
export 'src/screens/ip_pool_detail_screen.dart';
export 'src/screens/policy_list_screen.dart';
export 'src/screens/policy_edit_screen.dart';
export 'src/screens/suppression_list_screen.dart';
export 'src/screens/node_list_screen.dart';
export 'src/screens/reputation_screen.dart';

// Routing
export 'src/routing/fort_route_module.dart';
