# Fort Control Plane UI Design

## Overview

Build a Flutter UI package (`antinvestor_ui_fort`) for the Fort email deliverability control plane, following the identical patterns used across antinvestor backend service UIs. The package plugs into Thesa's ServiceRegistry as embeddable widgets for configuration and monitoring.

## Artifacts

### 1. Dart SDK (`sdk/dart/deliverability/`)

Buf-generated Dart protobuf + ConnectRPC client code from `deliverability.proto`. Updates `buf.gen.yaml` to add Dart plugin targets matching the pattern in `service-notification/proto/buf.gen.yaml`.

**Package name:** `antinvestor_api_deliverability`

### 2. Flutter UI Package (`ui/`)

**Package name:** `antinvestor_ui_fort`

Follows the exact structure of `antinvestor_ui_notification`:
- RouteModule implementation
- Riverpod providers (transport, search, mutation, derived stats)
- Screens (10 total)
- Domain-specific widgets (9 total)
- Permission manifest
- Barrel export

### 3. Thesa Registration

`fort_service.dart` in `service-thesa/ui/lib/features/fort/` that registers Fort into ServiceRegistry with ServiceDefinition, analytics builder, feature builders, and detail builders.

## Screens

| Screen | Route | Purpose | Core Widget |
|---|---|---|---|
| FortDashboardScreen | `/fort` | KPIs + delivery volume chart + recent alerts | ServiceAnalyticsPage |
| DomainListScreen | `/fort/domains` | Domain list with state badges, search | AdminEntityListPage |
| DomainDetailScreen | `/fort/domains/detail/:id` | Domain config, DNS, DKIM, SPF/DMARC, reputation | Custom detail |
| IPPoolListScreen | `/fort/pools` | Pool list with purpose/state, warmup progress | AdminEntityListPage |
| IPPoolDetailScreen | `/fort/pools/detail/:id` | Pool IPs, warmup plan, per-ISP quotas | Custom detail |
| PolicyListScreen | `/fort/policies` | Policy list with priority, enabled toggle | AdminEntityListPage |
| PolicyEditScreen | `/fort/policies/edit/:id` | Create/edit conditions & actions | Custom form |
| SuppressionListScreen | `/fort/suppression` | Suppressed addresses with reason/source | AdminEntityListPage |
| NodeListScreen | `/fort/nodes` | MTA nodes with heartbeat, last seen | AdminEntityListPage |
| ReputationScreen | `/fort/reputation` | Score history, signal breakdown, blocklist hits | Analytics widgets |

## Widgets

| Widget | Purpose |
|---|---|
| DomainStateBadge | Color-coded badge for DomainState enum |
| DKIMKeyStateBadge | Badge for DKIM key lifecycle state |
| WarmupProgressBar | Visual warmup day/30 progress with state |
| ReputationScoreGauge | Score 0-100 with band color (critical to excellent) |
| ReputationBandBadge | Colored badge for ReputationBand |
| DNSRecordCard | Expected vs actual DNS records with verification status |
| PolicyConditionTree | Read-only view of policy condition JSON tree |
| DeliveryRateChart | Time-series of bounce/deferral/complaint rates |
| SignalBreakdown | Bar chart of reputation scoring signal weights |

## Providers

| Provider | Type | Pattern |
|---|---|---|
| fortTransportProvider | Provider\<Transport\> | FORT_URL compile-time env, createTransport from ui_core |
| deliverabilityServiceClientProvider | Provider\<DeliverabilityServiceClient\> | Watches transport provider |
| tenancyScopeProvider | Provider\<TenancyScope\> | Bridges TenancyContext ChangeNotifier, same as notification |
| domainSearchProvider | FutureProvider.autoDispose.family | ListDomains RPC with tenancy scope |
| domainByIdProvider | FutureProvider.autoDispose.family | GetDomain RPC |
| ipPoolSearchProvider | FutureProvider.autoDispose.family | ListIPPools RPC |
| ipPoolByIdProvider | FutureProvider.autoDispose.family | GetIPPool + ListDKIMKeys |
| policySearchProvider | FutureProvider.autoDispose.family | ListPolicies RPC |
| nodeSearchProvider | FutureProvider.autoDispose.family | ListNodes RPC |
| suppressionSearchProvider | FutureProvider.autoDispose.family | CheckSuppression pattern |
| reputationProvider | FutureProvider.autoDispose.family | GetReputation RPC |
| reputationHistoryProvider | FutureProvider.autoDispose.family | GetReputationHistory RPC |
| domainHealthProvider | FutureProvider.autoDispose.family | GetDomainHealth RPC |
| systemHealthProvider | FutureProvider.autoDispose | GetSystemHealth RPC |
| fortStatsProvider | Provider.autoDispose | Derived KPIs from domain list + system health |
| DomainNotifier | NotifierProvider | Create/verify/pause/resume/delete + invalidation |
| IPPoolNotifier | NotifierProvider | Create pool, add/remove IP + invalidation |
| PolicyNotifier | NotifierProvider | Create/update/delete + invalidation |
| WarmupNotifier | NotifierProvider | Create/pause/resume warmup plans |
| SuppressionNotifier | NotifierProvider | Add/remove suppressions |

## Permission Manifest

Namespace: `service_fort`

| Key | Label | Scope |
|---|---|---|
| fort_domain_manage | Manage Domains | action |
| fort_domain_view | View Domains | service |
| fort_pool_manage | Manage IP Pools | feature |
| fort_policy_manage | Manage Policies | feature |
| fort_reputation_view | View Reputation | feature |
| fort_node_view | View MTA Nodes | feature |
| fort_suppression_manage | Manage Suppression | feature |

## ServiceDefinition

```dart
const fortServiceDef = ServiceDefinition(
  id: 'fort',
  label: 'Email Deliverability',
  icon: Icons.mark_email_read_outlined,
  description: 'Domain authentication, IP warmup, reputation monitoring, and delivery policy management',
  requiredPermissions: {'fort_domain_view'},
  subFeatures: [
    SubFeatureDefinition(id: 'domains',     label: 'Domains',     icon: Icons.dns_outlined,         hasDetailPage: true, requiredPermissions: {'fort_domain_view'}),
    SubFeatureDefinition(id: 'pools',       label: 'IP Pools',    icon: Icons.hub_outlined,         hasDetailPage: true, requiredPermissions: {'fort_pool_manage'}),
    SubFeatureDefinition(id: 'policies',    label: 'Policies',    icon: Icons.policy_outlined,      hasDetailPage: true, requiredPermissions: {'fort_policy_manage'}),
    SubFeatureDefinition(id: 'reputation',  label: 'Reputation',  icon: Icons.trending_up_outlined,                     requiredPermissions: {'fort_reputation_view'}),
    SubFeatureDefinition(id: 'nodes',       label: 'MTA Nodes',   icon: Icons.storage_outlined,                         requiredPermissions: {'fort_node_view'}),
    SubFeatureDefinition(id: 'suppression', label: 'Suppression', icon: Icons.block_outlined,                           requiredPermissions: {'fort_suppression_manage'}),
  ],
);
```

## AnalyticsDashboard Configuration

```dart
AnalyticsDashboard(
  service: 'fort',
  title: 'Email Deliverability',
  metrics: ['reputation_score', 'active_domains', 'bounce_rate', 'healthy_nodes'],
  charts: [
    ChartConfig.timeSeries('delivery_volume', label: 'Delivery Volume'),
    ChartConfig.distribution('delivery_status', groupBy: 'status', label: 'By Status'),
    ChartConfig.distribution('domain_states', groupBy: 'state', label: 'Domain States'),
  ],
  tables: [
    TableConfig.topN('top_bouncing_domains', label: 'Top Bouncing Domains', limit: 10),
  ],
)
```

## File Structure

```
fort/
├── buf.gen.yaml                      ← MODIFIED: add Dart plugin targets
├── sdk/dart/deliverability/          ← NEW
│   ├── pubspec.yaml
│   └── lib/
│       ├── antinvestor_api_deliverability.dart
│       └── src/                      ← buf-generated
├── ui/                               ← NEW
│   ├── pubspec.yaml
│   └── lib/
│       ├── antinvestor_ui_fort.dart
│       └── src/
│           ├── providers/
│           │   ├── fort_transport_provider.dart
│           │   ├── domain_providers.dart
│           │   ├── ip_pool_providers.dart
│           │   ├── policy_providers.dart
│           │   ├── reputation_providers.dart
│           │   ├── node_providers.dart
│           │   ├── suppression_providers.dart
│           │   ├── warmup_providers.dart
│           │   ├── stats_providers.dart
│           │   └── tenancy_aware_providers.dart
│           ├── screens/
│           │   ├── fort_dashboard_screen.dart
│           │   ├── domain_list_screen.dart
│           │   ├── domain_detail_screen.dart
│           │   ├── ip_pool_list_screen.dart
│           │   ├── ip_pool_detail_screen.dart
│           │   ├── policy_list_screen.dart
│           │   ├── policy_edit_screen.dart
│           │   ├── suppression_list_screen.dart
│           │   ├── node_list_screen.dart
│           │   └── reputation_screen.dart
│           ├── widgets/
│           │   ├── domain_state_badge.dart
│           │   ├── dkim_key_state_badge.dart
│           │   ├── warmup_progress_bar.dart
│           │   ├── reputation_score_gauge.dart
│           │   ├── reputation_band_badge.dart
│           │   ├── dns_record_card.dart
│           │   ├── policy_condition_tree.dart
│           │   ├── delivery_rate_chart.dart
│           │   └── signal_breakdown.dart
│           └── routing/
│               └── fort_route_module.dart
```

## Thesa Integration

Add to `service-thesa/ui/`:
- `lib/features/fort/fort_service.dart` — ServiceDefinition + registration
- `pubspec.yaml` — add `antinvestor_ui_fort` dependency

## Dependencies

**sdk/dart/deliverability/pubspec.yaml:**
- protobuf: ^4.2.0
- connectrpc: ^1.0.0

**ui/pubspec.yaml:**
- flutter
- antinvestor_ui_core: ^0.2.0
- antinvestor_api_deliverability (path: ../sdk/dart/deliverability)
- antinvestor_api_common: ^1.52.0
- connectrpc: ^1.0.0
- flutter_riverpod: ^3.3.1
- go_router: ^17.2.0
- protobuf: ^4.2.0
- fl_chart: ^0.70.0 (for custom charts: gauge, radar)
- riverpod_annotation: ^4.0.2
