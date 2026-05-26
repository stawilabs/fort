# Fort Control Plane UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build `antinvestor_ui_fort`, a Flutter UI package for the Fort email deliverability control plane, embeddable in Thesa via ServiceRegistry.

**Architecture:** Dart SDK generated from `deliverability.proto` via buf, Flutter UI package with Riverpod providers wrapping Connect RPC clients, screens composed from `antinvestor_ui_core` widgets (ServiceAnalyticsPage, AdminEntityListPage), and a Thesa registration module. Follows the identical pattern used by `antinvestor_ui_notification`.

**Tech Stack:** Flutter 3.11+, Riverpod 3.3, Connect RPC, go_router 17, fl_chart, antinvestor_ui_core

---

## File Map

### Dart SDK (`sdk/dart/deliverability/`)
| File | Responsibility |
|---|---|
| `pubspec.yaml` | Package metadata + deps (protobuf, connectrpc, fixnum) |
| `lib/antinvestor_api_deliverability.dart` | Barrel export of generated code |
| `lib/src/` | buf-generated Dart protobuf + Connect client code |

### Flutter UI (`ui/`)
| File | Responsibility |
|---|---|
| `pubspec.yaml` | Package metadata + deps |
| `lib/antinvestor_ui_fort.dart` | Barrel export |
| `lib/src/providers/fort_transport_provider.dart` | Transport + DeliverabilityServiceClient |
| `lib/src/providers/tenancy_aware_providers.dart` | TenancyScope bridging |
| `lib/src/providers/domain_providers.dart` | Domain search, by-id, mutation |
| `lib/src/providers/ip_pool_providers.dart` | Pool search, by-id, mutation |
| `lib/src/providers/policy_providers.dart` | Policy search, mutation |
| `lib/src/providers/reputation_providers.dart` | Reputation snapshot + history |
| `lib/src/providers/node_providers.dart` | Node list |
| `lib/src/providers/suppression_providers.dart` | Suppression check |
| `lib/src/providers/warmup_providers.dart` | Warmup plan CRUD |
| `lib/src/providers/stats_providers.dart` | Derived dashboard KPIs |
| `lib/src/widgets/domain_state_badge.dart` | DomainState → StatusBadge |
| `lib/src/widgets/dkim_key_state_badge.dart` | DKIMKeyState → StatusBadge |
| `lib/src/widgets/warmup_progress_bar.dart` | WarmupState + day → LinearProgressIndicator |
| `lib/src/widgets/reputation_score_gauge.dart` | Score 0-100 arc gauge |
| `lib/src/widgets/reputation_band_badge.dart` | ReputationBand → StatusBadge |
| `lib/src/widgets/dns_record_card.dart` | SPF/DKIM/DMARC verification cards |
| `lib/src/widgets/policy_condition_tree.dart` | JSON condition tree viewer |
| `lib/src/widgets/delivery_rate_chart.dart` | Bounce/deferral/complaint time-series |
| `lib/src/widgets/signal_breakdown.dart` | Reputation signal bar chart |
| `lib/src/screens/fort_dashboard_screen.dart` | Main dashboard with ServiceAnalyticsPage |
| `lib/src/screens/domain_list_screen.dart` | Domain list with AdminEntityListPage |
| `lib/src/screens/domain_detail_screen.dart` | Domain detail + DKIM + health |
| `lib/src/screens/ip_pool_list_screen.dart` | Pool list |
| `lib/src/screens/ip_pool_detail_screen.dart` | Pool detail + IPs + warmup |
| `lib/src/screens/policy_list_screen.dart` | Policy list with enable toggle |
| `lib/src/screens/policy_edit_screen.dart` | Policy create/edit form |
| `lib/src/screens/suppression_list_screen.dart` | Suppression search |
| `lib/src/screens/node_list_screen.dart` | MTA node list |
| `lib/src/screens/reputation_screen.dart` | Reputation deep-dive |
| `lib/src/routing/fort_route_module.dart` | RouteModule + NavItems + permissions |

### buf config (modified)
| File | Change |
|---|---|
| `buf.gen.yaml` | Add Dart protobuf + Connect RPC plugin targets |

---

## Task 1: Update buf.gen.yaml for Dart SDK generation

**Files:**
- Modify: `buf.gen.yaml`

- [ ] **Step 1: Update buf.gen.yaml to add Dart targets**

```yaml
version: v2
plugins:
  - remote: buf.build/protocolbuffers/go
    out: gen
    opt:
      - module=github.com/stawilabs/fort/gen
  - remote: buf.build/connectrpc/go
    out: gen
    opt:
      - module=github.com/stawilabs/fort/gen

  # Dart protobuf generation
  - remote: buf.build/protocolbuffers/dart:v21.1.2
    out: sdk/dart/deliverability/lib/src
    include_imports: true
    include_wkt: true

  # Dart ConnectRPC generation
  - remote: buf.build/connectrpc/dart
    out: sdk/dart/deliverability/lib/src
    include_imports: true
    include_wkt: true
```

- [ ] **Step 2: Commit**

```bash
git add buf.gen.yaml
git commit -m "build: add Dart protobuf and ConnectRPC generation targets"
```

---

## Task 2: Create Dart SDK package scaffold

**Files:**
- Create: `sdk/dart/deliverability/pubspec.yaml`
- Create: `sdk/dart/deliverability/lib/antinvestor_api_deliverability.dart`
- Create: `sdk/dart/deliverability/analysis_options.yaml`

- [ ] **Step 1: Create pubspec.yaml**

```yaml
name: antinvestor_api_deliverability
description: Dart client library for Fort Email Deliverability Service
version: 0.1.0
repository: https://github.com/stawilabs/fort
homepage: https://github.com/stawilabs/fort

environment:
  sdk: ^3.3.0

dependencies:
  protobuf: ^4.2.0
  connectrpc: ^1.0.0
  fixnum: ^1.1.0

dev_dependencies:
  lints: ^6.0.0
  test: ^1.28.0

topics:
  - grpc
  - protobuf
  - api-client
  - email-deliverability
```

- [ ] **Step 2: Create analysis_options.yaml**

```yaml
include: package:lints/recommended.yaml
```

- [ ] **Step 3: Create barrel export**

```dart
/// Dart client library for Fort Email Deliverability Service.
///
/// Provides DeliverabilityService and AgentService clients using Connect RPC.
library;

// Deliverability service
export 'src/deliverability/v1/deliverability.pb.dart';
export 'src/deliverability/v1/deliverability.pbenum.dart';
export 'src/deliverability/v1/deliverability.pbjson.dart';
export 'src/deliverability/v1/deliverability.connect.client.dart';
export 'src/deliverability/v1/deliverability.connect.spec.dart';

// Well-known types
export 'src/google/protobuf/struct.pb.dart';
export 'src/google/protobuf/timestamp.pb.dart';
```

- [ ] **Step 4: Generate Dart code with buf**

```bash
cd /home/j/code/stawilabs/fort
buf generate
```

Verify generated files exist:
```bash
ls sdk/dart/deliverability/lib/src/deliverability/v1/
```

Expected: `deliverability.pb.dart`, `deliverability.pbenum.dart`, `deliverability.pbjson.dart`, `deliverability.connect.client.dart`, `deliverability.connect.spec.dart`

- [ ] **Step 5: Verify the Dart package resolves**

```bash
cd /home/j/code/stawilabs/fort/sdk/dart/deliverability
dart pub get
```

Expected: resolves without errors.

- [ ] **Step 6: Commit**

```bash
cd /home/j/code/stawilabs/fort
git add sdk/dart/deliverability/ buf.gen.yaml
git commit -m "feat: add Dart SDK package with buf-generated deliverability client"
```

---

## Task 3: Create Flutter UI package scaffold

**Files:**
- Create: `ui/pubspec.yaml`
- Create: `ui/analysis_options.yaml`
- Create: `ui/lib/antinvestor_ui_fort.dart`

- [ ] **Step 1: Create pubspec.yaml**

```yaml
name: antinvestor_ui_fort
description: Flutter UI widgets for Fort Email Deliverability control plane
version: 0.1.0
repository: https://github.com/stawilabs/fort

environment:
  sdk: ^3.3.0
  flutter: ">=3.11.0"

dependencies:
  flutter:
    sdk: flutter
  antinvestor_ui_core: ^0.2.0
  antinvestor_api_deliverability:
    path: ../sdk/dart/deliverability
  connectrpc: ^1.0.0
  flutter_riverpod: ^3.3.1
  go_router: ^17.2.0
  protobuf: ^4.2.0
  fl_chart: ^0.70.0
  riverpod_annotation: ^4.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
```

- [ ] **Step 2: Create analysis_options.yaml**

```yaml
include: package:flutter_lints/flutter.yaml
```

- [ ] **Step 3: Create empty barrel export (placeholder — filled as we add files)**

```dart
/// Flutter UI widgets for Fort Email Deliverability control plane.
///
/// Provides screens, widgets, and providers for domain management,
/// IP pool configuration, reputation monitoring, and delivery policy
/// management. Plugs into Thesa via RouteModule and ServiceRegistry.
library;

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
```

- [ ] **Step 4: Create directory structure**

```bash
mkdir -p ui/lib/src/{providers,widgets,screens,routing}
```

- [ ] **Step 5: Commit**

```bash
git add ui/
git commit -m "feat: scaffold antinvestor_ui_fort Flutter package"
```

---

## Task 4: Transport and tenancy providers

**Files:**
- Create: `ui/lib/src/providers/fort_transport_provider.dart`
- Create: `ui/lib/src/providers/tenancy_aware_providers.dart`

- [ ] **Step 1: Create transport provider**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/api/api_base.dart';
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
```

- [ ] **Step 2: Create tenancy-aware providers**

```dart
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void _bridgeChangeNotifier(Ref ref, TenancyContext tenancy) {
  void onChange() => ref.invalidateSelf();
  tenancy.addListener(onChange);
  ref.onDispose(() => tenancy.removeListener(onChange));
}

class TenancyScope {
  const TenancyScope({
    required this.partitionId,
    required this.organizationId,
    required this.branchId,
  });

  final String partitionId;
  final String organizationId;
  final String branchId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TenancyScope &&
          partitionId == other.partitionId &&
          organizationId == other.organizationId &&
          branchId == other.branchId;

  @override
  int get hashCode =>
      partitionId.hashCode ^ organizationId.hashCode ^ branchId.hashCode;
}

final tenancyScopeProvider = Provider<TenancyScope>((ref) {
  final tenancy = ref.watch(tenancyContextProvider);
  _bridgeChangeNotifier(ref, tenancy);
  return TenancyScope(
    partitionId: tenancy.partitionId,
    organizationId: tenancy.organizationId,
    branchId: tenancy.branchId,
  );
});
```

- [ ] **Step 3: Commit**

```bash
git add ui/lib/src/providers/fort_transport_provider.dart ui/lib/src/providers/tenancy_aware_providers.dart
git commit -m "feat: add Fort transport and tenancy providers"
```

---

## Task 5: Domain providers

**Files:**
- Create: `ui/lib/src/providers/domain_providers.dart`

- [ ] **Step 1: Create domain providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class DomainSearchParams {
  const DomainSearchParams({this.query = ''});

  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DomainSearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final domainSearchProvider = FutureProvider.autoDispose
    .family<List<SendingDomain>, DomainSearchParams>((ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);

  final request = ListDomainsRequest()
    ..query = params.query
    ..pageSize = 100;

  final response = await client.listDomains(request);
  return response.data;
});

final domainByIdProvider = FutureProvider.autoDispose
    .family<SendingDomain?, String>((ref, id) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.getDomain(GetDomainRequest()..id = id);
  return response.data;
});

final domainHealthProvider = FutureProvider.autoDispose
    .family<GetDomainHealthResponse, String>((ref, domainId) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  return client
      .getDomainHealth(GetDomainHealthRequest()..domainId = domainId);
});

final dkimKeysProvider = FutureProvider.autoDispose
    .family<List<DKIMKey>, String>((ref, domainId) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response =
      await client.listDKIMKeys(ListDKIMKeysRequest()..domainId = domainId);
  return response.data;
});

class DomainNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  DeliverabilityServiceClient get _client =>
      ref.read(deliverabilityServiceClientProvider);

  Future<SendingDomain> create({
    required String domain,
    String? dnsProviderId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = CreateDomainRequest()..domain = domain;
      if (dnsProviderId != null) request.dnsProviderId = dnsProviderId;
      final response = await _client.createDomain(request);
      ref.invalidate(domainSearchProvider);
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<VerifyDomainResponse> verify(String id) async {
    state = const AsyncValue.loading();
    try {
      final response =
          await _client.verifyDomain(VerifyDomainRequest()..id = id);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(id));
      state = const AsyncValue.data(null);
      return response;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> pause(String domainId, String reason) async {
    state = const AsyncValue.loading();
    try {
      await _client.pauseDomain(
          PauseDomainRequest()
            ..domainId = domainId
            ..reason = reason);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(domainId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> resume(String domainId) async {
    state = const AsyncValue.loading();
    try {
      await _client.resumeDomain(
          ResumeDomainRequest()..domainId = domainId);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(domainId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await _client.deleteDomain(DeleteDomainRequest()..id = id);
      ref.invalidate(domainSearchProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<DKIMKey> rotateDKIM(String domainId, {String algorithm = 'rsa'}) async {
    state = const AsyncValue.loading();
    try {
      final response = await _client.rotateDKIM(
          RotateDKIMRequest()
            ..domainId = domainId
            ..algorithm = algorithm);
      ref.invalidate(dkimKeysProvider(domainId));
      ref.invalidate(domainHealthProvider(domainId));
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final domainNotifierProvider =
    NotifierProvider<DomainNotifier, AsyncValue<void>>(DomainNotifier.new);
```

- [ ] **Step 2: Commit**

```bash
git add ui/lib/src/providers/domain_providers.dart
git commit -m "feat: add domain CRUD and DKIM providers"
```

---

## Task 6: IP pool, policy, reputation, node, suppression, and warmup providers

**Files:**
- Create: `ui/lib/src/providers/ip_pool_providers.dart`
- Create: `ui/lib/src/providers/policy_providers.dart`
- Create: `ui/lib/src/providers/reputation_providers.dart`
- Create: `ui/lib/src/providers/node_providers.dart`
- Create: `ui/lib/src/providers/suppression_providers.dart`
- Create: `ui/lib/src/providers/warmup_providers.dart`

- [ ] **Step 1: Create IP pool providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google/protobuf/struct.pb.dart' as pb;

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class PoolSearchParams {
  const PoolSearchParams({this.query = ''});
  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PoolSearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final ipPoolSearchProvider = FutureProvider.autoDispose
    .family<List<IPPool>, PoolSearchParams>((ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.listIPPools(
      ListIPPoolsRequest()
        ..query = params.query
        ..pageSize = 100);
  return response.data;
});

final ipPoolByIdProvider = FutureProvider.autoDispose
    .family<IPPool?, String>((ref, id) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.getIPPool(GetIPPoolRequest()..id = id);
  return response.data;
});

class IPPoolNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  DeliverabilityServiceClient get _client =>
      ref.read(deliverabilityServiceClientProvider);

  Future<IPPool> create({required String name, required String purpose}) async {
    state = const AsyncValue.loading();
    try {
      final response = await _client.createIPPool(
          CreateIPPoolRequest()
            ..name = name
            ..purpose = purpose);
      ref.invalidate(ipPoolSearchProvider);
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<IPAddress> addIP(String poolId, String ip, {String? ptrRecord}) async {
    state = const AsyncValue.loading();
    try {
      final request = AddIPToPoolRequest()
        ..poolId = poolId
        ..ip = ip;
      if (ptrRecord != null) request.ptrRecord = ptrRecord;
      final response = await _client.addIPToPool(request);
      ref.invalidate(ipPoolByIdProvider(poolId));
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeIP(String poolId, String ipId) async {
    state = const AsyncValue.loading();
    try {
      await _client.removeIPFromPool(
          RemoveIPFromPoolRequest()
            ..poolId = poolId
            ..ipId = ipId);
      ref.invalidate(ipPoolByIdProvider(poolId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> pause(String poolId, String reason) async {
    state = const AsyncValue.loading();
    try {
      await _client.pausePool(
          PausePoolRequest()
            ..poolId = poolId
            ..reason = reason);
      ref.invalidate(ipPoolSearchProvider);
      ref.invalidate(ipPoolByIdProvider(poolId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> resume(String poolId) async {
    state = const AsyncValue.loading();
    try {
      await _client.resumePool(ResumePoolRequest()..poolId = poolId);
      ref.invalidate(ipPoolSearchProvider);
      ref.invalidate(ipPoolByIdProvider(poolId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final ipPoolNotifierProvider =
    NotifierProvider<IPPoolNotifier, AsyncValue<void>>(IPPoolNotifier.new);
```

- [ ] **Step 2: Create policy providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google/protobuf/struct.pb.dart' as pb;

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class PolicySearchParams {
  const PolicySearchParams({this.query = ''});
  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PolicySearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final policySearchProvider = FutureProvider.autoDispose
    .family<List<Policy>, PolicySearchParams>((ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.listPolicies(
      ListPoliciesRequest()
        ..query = params.query
        ..pageSize = 100);
  return response.data;
});

class PolicyNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  DeliverabilityServiceClient get _client =>
      ref.read(deliverabilityServiceClientProvider);

  Future<Policy> create({
    required String name,
    required String description,
    required int priority,
    required pb.Struct conditions,
    required pb.Struct actions,
    int cooldownSeconds = 300,
  }) async {
    state = const AsyncValue.loading();
    try {
      final response = await _client.createPolicy(
          CreatePolicyRequest()
            ..name = name
            ..description = description
            ..priority = priority
            ..conditions = conditions
            ..actions = actions
            ..cooldownSeconds = cooldownSeconds);
      ref.invalidate(policySearchProvider);
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<Policy> update({
    required String id,
    String? name,
    String? description,
    int? priority,
    bool? enabled,
    pb.Struct? conditions,
    pb.Struct? actions,
    int? cooldownSeconds,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = UpdatePolicyRequest()..id = id;
      if (name != null) request.name = name;
      if (description != null) request.description = description;
      if (priority != null) request.priority = priority;
      if (enabled != null) request.enabled = enabled;
      if (conditions != null) request.conditions = conditions;
      if (actions != null) request.actions = actions;
      if (cooldownSeconds != null) request.cooldownSeconds = cooldownSeconds;
      final response = await _client.updatePolicy(request);
      ref.invalidate(policySearchProvider);
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await _client.deletePolicy(DeletePolicyRequest()..id = id);
      ref.invalidate(policySearchProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final policyNotifierProvider =
    NotifierProvider<PolicyNotifier, AsyncValue<void>>(PolicyNotifier.new);
```

- [ ] **Step 3: Create reputation providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google/protobuf/timestamp.pb.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class ReputationParams {
  const ReputationParams({required this.domain, this.ip = '', this.isp = ''});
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
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.getReputation(
      GetReputationRequest()
        ..domain = params.domain
        ..ip = params.ip
        ..isp = params.isp);
  return response.data;
});

class ReputationHistoryParams {
  const ReputationHistoryParams({
    required this.domain,
    required this.start,
    required this.end,
    this.ip = '',
    this.isp = '',
  });
  final String domain;
  final DateTime start;
  final DateTime end;
  final String ip;
  final String isp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReputationHistoryParams &&
          domain == other.domain &&
          start == other.start &&
          end == other.end &&
          ip == other.ip &&
          isp == other.isp;

  @override
  int get hashCode =>
      domain.hashCode ^
      start.hashCode ^
      end.hashCode ^
      ip.hashCode ^
      isp.hashCode;
}

Timestamp _toProtoTimestamp(DateTime dt) =>
    Timestamp.fromDateTime(dt.toUtc());

final reputationHistoryProvider = FutureProvider.autoDispose
    .family<List<ReputationSnapshot>, ReputationHistoryParams>(
        (ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response = await client.getReputationHistory(
      GetReputationHistoryRequest()
        ..domain = params.domain
        ..ip = params.ip
        ..isp = params.isp
        ..start = _toProtoTimestamp(params.start)
        ..end_11 = _toProtoTimestamp(params.end));
  return response.data;
});
```

- [ ] **Step 4: Create node providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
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
  final response = await client.listNodes(
      ListNodesRequest()
        ..query = params.query
        ..pageSize = 100);
  return response.data;
});
```

- [ ] **Step 5: Create suppression providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

final suppressionCheckProvider = FutureProvider.autoDispose
    .family<CheckSuppressionResponse, String>((ref, email) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  return client
      .checkSuppression(CheckSuppressionRequest()..email = email);
});
```

- [ ] **Step 6: Create warmup providers**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google/protobuf/struct.pb.dart' as pb;

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

final warmupPlanByIdProvider = FutureProvider.autoDispose
    .family<WarmupPlan?, String>((ref, id) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final response =
      await client.getWarmupPlan(GetWarmupPlanRequest()..id = id);
  return response.data;
});

class WarmupNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  DeliverabilityServiceClient get _client =>
      ref.read(deliverabilityServiceClientProvider);

  Future<WarmupPlan> create({
    required String poolId,
    required String domainId,
    pb.Struct? schedule,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = CreateWarmupPlanRequest()
        ..poolId = poolId
        ..domainId = domainId;
      if (schedule != null) request.schedule = schedule;
      final response = await _client.createWarmupPlan(request);
      state = const AsyncValue.data(null);
      return response.data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> pause(String id) async {
    state = const AsyncValue.loading();
    try {
      await _client.pauseWarmup(PauseWarmupRequest()..id = id);
      ref.invalidate(warmupPlanByIdProvider(id));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> resume(String id) async {
    state = const AsyncValue.loading();
    try {
      await _client.resumeWarmup(ResumeWarmupRequest()..id = id);
      ref.invalidate(warmupPlanByIdProvider(id));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final warmupNotifierProvider =
    NotifierProvider<WarmupNotifier, AsyncValue<void>>(WarmupNotifier.new);
```

- [ ] **Step 7: Commit**

```bash
git add ui/lib/src/providers/
git commit -m "feat: add IP pool, policy, reputation, node, suppression, and warmup providers"
```

---

## Task 7: Stats provider and system health

**Files:**
- Create: `ui/lib/src/providers/stats_providers.dart`

- [ ] **Step 1: Create stats provider**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain_providers.dart';
import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

final systemHealthProvider = FutureProvider.autoDispose<
    GetSystemHealthResponse>((ref) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  return client.getSystemHealth(GetSystemHealthRequest());
});

class FortStats {
  const FortStats({
    required this.totalDomains,
    required this.activeDomains,
    required this.suspendedDomains,
    required this.totalNodes,
    required this.healthyNodes,
    required this.totalIPs,
    required this.warmingIPs,
    required this.activePolicies,
    required this.alerts,
    required this.avgReputationScore,
  });

  factory FortStats.empty() => const FortStats(
        totalDomains: 0,
        activeDomains: 0,
        suspendedDomains: 0,
        totalNodes: 0,
        healthyNodes: 0,
        totalIPs: 0,
        warmingIPs: 0,
        activePolicies: 0,
        alerts: [],
        avgReputationScore: 0,
      );

  factory FortStats.fromHealth(
      GetSystemHealthResponse health, List<SendingDomain> domains) {
    double avgScore = 0;
    if (domains.isNotEmpty) {
      avgScore = domains
              .where((d) => d.healthScore > 0)
              .fold<double>(0, (sum, d) => sum + d.healthScore) /
          domains.where((d) => d.healthScore > 0).length.clamp(1, 999999);
    }
    return FortStats(
      totalDomains: health.totalDomains,
      activeDomains: health.activeDomains,
      suspendedDomains: health.suspendedDomains,
      totalNodes: health.totalMtaNodes,
      healthyNodes: health.healthyMtaNodes,
      totalIPs: health.totalIpAddresses,
      warmingIPs: health.warmingIpAddresses,
      activePolicies: health.activePolicies,
      alerts: health.alerts.toList(),
      avgReputationScore: avgScore,
    );
  }

  final int totalDomains;
  final int activeDomains;
  final int suspendedDomains;
  final int totalNodes;
  final int healthyNodes;
  final int totalIPs;
  final int warmingIPs;
  final int activePolicies;
  final List<String> alerts;
  final double avgReputationScore;
}

final fortStatsProvider = Provider.autoDispose<FortStats>((ref) {
  final asyncHealth = ref.watch(systemHealthProvider);
  final asyncDomains = ref.watch(
      domainSearchProvider(const DomainSearchParams()));

  return asyncHealth.maybeWhen(
    data: (health) => asyncDomains.maybeWhen(
      data: (domains) => FortStats.fromHealth(health, domains),
      orElse: FortStats.empty,
    ),
    orElse: FortStats.empty,
  );
});
```

- [ ] **Step 2: Commit**

```bash
git add ui/lib/src/providers/stats_providers.dart
git commit -m "feat: add system health and dashboard stats providers"
```

---

## Task 8: Domain-specific badge widgets

**Files:**
- Create: `ui/lib/src/widgets/domain_state_badge.dart`
- Create: `ui/lib/src/widgets/dkim_key_state_badge.dart`
- Create: `ui/lib/src/widgets/reputation_band_badge.dart`

- [ ] **Step 1: Create domain state badge**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';

class DomainStateBadge extends StatelessWidget {
  const DomainStateBadge({super.key, required this.state});

  final DomainState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      DomainState.DOMAIN_STATE_CREATED => ('Created', Colors.blue),
      DomainState.DOMAIN_STATE_PENDING_VERIFICATION =>
        ('Pending', Colors.orange),
      DomainState.DOMAIN_STATE_ACTIVE => ('Active', Colors.green),
      DomainState.DOMAIN_STATE_SUSPENDED => ('Suspended', Colors.red),
      DomainState.DOMAIN_STATE_VERIFICATION_FAILED =>
        ('Failed', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
```

- [ ] **Step 2: Create DKIM key state badge**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';

class DKIMKeyStateBadge extends StatelessWidget {
  const DKIMKeyStateBadge({super.key, required this.state});

  final DKIMKeyState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      DKIMKeyState.DKIM_KEY_STATE_GENERATED => ('Generated', Colors.blue),
      DKIMKeyState.DKIM_KEY_STATE_PROPAGATING =>
        ('Propagating', Colors.orange),
      DKIMKeyState.DKIM_KEY_STATE_ACTIVE => ('Active', Colors.green),
      DKIMKeyState.DKIM_KEY_STATE_RETIRING => ('Retiring', Colors.amber),
      DKIMKeyState.DKIM_KEY_STATE_RETIRED => ('Retired', Colors.grey),
      DKIMKeyState.DKIM_KEY_STATE_REVOKED => ('Revoked', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
```

- [ ] **Step 3: Create reputation band badge**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';

class ReputationBandBadge extends StatelessWidget {
  const ReputationBandBadge({super.key, required this.band});

  final ReputationBand band;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (band) {
      ReputationBand.REPUTATION_BAND_EXCELLENT =>
        ('Excellent', Colors.green),
      ReputationBand.REPUTATION_BAND_GOOD =>
        ('Good', Colors.lightGreen),
      ReputationBand.REPUTATION_BAND_FAIR => ('Fair', Colors.orange),
      ReputationBand.REPUTATION_BAND_BAD => ('Bad', Colors.deepOrange),
      ReputationBand.REPUTATION_BAND_CRITICAL =>
        ('Critical', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add ui/lib/src/widgets/domain_state_badge.dart ui/lib/src/widgets/dkim_key_state_badge.dart ui/lib/src/widgets/reputation_band_badge.dart
git commit -m "feat: add domain, DKIM, and reputation badge widgets"
```

---

## Task 9: Warmup progress bar and reputation score gauge

**Files:**
- Create: `ui/lib/src/widgets/warmup_progress_bar.dart`
- Create: `ui/lib/src/widgets/reputation_score_gauge.dart`

- [ ] **Step 1: Create warmup progress bar**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter/material.dart';

class WarmupProgressBar extends StatelessWidget {
  const WarmupProgressBar({
    super.key,
    required this.warmupState,
    required this.currentDay,
    this.totalDays = 30,
  });

  final WarmupState warmupState;
  final int currentDay;
  final int totalDays;

  @override
  Widget build(BuildContext context) {
    final progress = (currentDay / totalDays).clamp(0.0, 1.0);
    final theme = Theme.of(context);

    final (color, label) = switch (warmupState) {
      WarmupState.WARMUP_STATE_NEW => (Colors.blue, 'New'),
      WarmupState.WARMUP_STATE_WARMING => (Colors.orange, 'Warming'),
      WarmupState.WARMUP_STATE_PAUSED => (Colors.grey, 'Paused'),
      WarmupState.WARMUP_STATE_WARM => (Colors.green, 'Warm'),
      WarmupState.WARMUP_STATE_COOLING => (Colors.amber, 'Cooling'),
      _ => (Colors.grey, 'Unknown'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
            Text('Day $currentDay/$totalDays',
                style: theme.textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Create reputation score gauge**

```dart
import 'dart:math' as math;

import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter/material.dart';

class ReputationScoreGauge extends StatelessWidget {
  const ReputationScoreGauge({
    super.key,
    required this.score,
    required this.band,
    this.size = 120,
  });

  final double score;
  final ReputationBand band;
  final double size;

  Color get _color => switch (band) {
        ReputationBand.REPUTATION_BAND_EXCELLENT => Colors.green,
        ReputationBand.REPUTATION_BAND_GOOD => Colors.lightGreen,
        ReputationBand.REPUTATION_BAND_FAIR => Colors.orange,
        ReputationBand.REPUTATION_BAND_BAD => Colors.deepOrange,
        ReputationBand.REPUTATION_BAND_CRITICAL => Colors.red,
        _ => Colors.grey,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          score: score,
          color: _color,
          trackColor: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold, color: _color),
              ),
              Text('/ 100', style: theme.textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.score,
    required this.color,
    required this.trackColor,
  });

  final double score;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;
    final sweepValue = sweepTotal * (score / 100).clamp(0.0, 1.0);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    final valuePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      trackPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepValue,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      score != old.score || color != old.color;
}
```

- [ ] **Step 3: Commit**

```bash
git add ui/lib/src/widgets/warmup_progress_bar.dart ui/lib/src/widgets/reputation_score_gauge.dart
git commit -m "feat: add warmup progress bar and reputation score gauge widgets"
```

---

## Task 10: DNS record card, policy condition tree, and chart widgets

**Files:**
- Create: `ui/lib/src/widgets/dns_record_card.dart`
- Create: `ui/lib/src/widgets/policy_condition_tree.dart`
- Create: `ui/lib/src/widgets/delivery_rate_chart.dart`
- Create: `ui/lib/src/widgets/signal_breakdown.dart`

- [ ] **Step 1: Create DNS record card**

```dart
import 'package:flutter/material.dart';

class DNSRecordCard extends StatelessWidget {
  const DNSRecordCard({
    super.key,
    required this.label,
    required this.verified,
    this.details,
  });

  final String label;
  final bool verified;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = verified ? Colors.green : Colors.orange;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              verified ? Icons.check_circle : Icons.warning_amber_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (details != null)
                    Text(details!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            Text(
              verified ? 'Verified' : 'Pending',
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Create policy condition tree**

```dart
import 'package:flutter/material.dart';
import 'package:google/protobuf/struct.pb.dart' as pb;

class PolicyConditionTree extends StatelessWidget {
  const PolicyConditionTree({super.key, required this.conditions});

  final pb.Struct? conditions;

  @override
  Widget build(BuildContext context) {
    if (conditions == null || conditions!.fields.isEmpty) {
      return const Text('No conditions defined');
    }
    return _buildNode(context, conditions!.fields, 0);
  }

  Widget _buildNode(
      BuildContext context, Map<String, pb.Value> fields, int depth) {
    final theme = Theme.of(context);
    final entries = <Widget>[];

    final op = fields['op']?.stringValue ?? '';
    if (op.isNotEmpty) {
      entries.add(Padding(
        padding: EdgeInsets.only(left: depth * 16.0),
        child: Text(op.toUpperCase(),
            style: theme.textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.indigo)),
      ));
    }

    if (fields.containsKey('signal')) {
      final signal = fields['signal']?.stringValue ?? '';
      final operator = fields['operator']?.stringValue ?? '';
      final value = fields['value']?.stringValue ??
          fields['value']?.numberValue.toString() ??
          '';
      entries.add(Padding(
        padding: EdgeInsets.only(left: depth * 16.0),
        child: Text('$signal $operator $value',
            style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: theme.colorScheme.onSurfaceVariant)),
      ));
    }

    final conditionsField = fields['conditions'];
    if (conditionsField != null &&
        conditionsField.hasListValue()) {
      for (final child in conditionsField.listValue.values) {
        if (child.hasStructValue()) {
          entries.add(_buildNode(context, child.structValue.fields, depth + 1));
        }
      }
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: entries);
  }
}
```

- [ ] **Step 3: Create delivery rate chart**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DeliveryRateChart extends StatelessWidget {
  const DeliveryRateChart({super.key, required this.snapshots});

  final List<ReputationSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final theme = Theme.of(context);
    final sorted = [...snapshots]
      ..sort((a, b) =>
          a.computedAt.toDateTime().compareTo(b.computedAt.toDateTime()));

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            _line(sorted, (s) => s.bounceRate * 100, Colors.red, 'Bounce'),
            _line(sorted, (s) => s.deferralRate * 100, Colors.orange, 'Deferral'),
            _line(sorted, (s) => s.complaintRate * 100, Colors.deepPurple, 'Complaint'),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.surfaceContainer,
            ),
          ),
        ),
      ),
    );
  }

  LineChartBarData _line(
    List<ReputationSnapshot> data,
    double Function(ReputationSnapshot) getValue,
    Color color,
    String label,
  ) {
    return LineChartBarData(
      spots: data
          .asMap()
          .entries
          .map((e) => FlSpot(e.key.toDouble(), getValue(e.value)))
          .toList(),
      isCurved: true,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.08),
      ),
    );
  }
}
```

- [ ] **Step 4: Create signal breakdown chart**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SignalBreakdown extends StatelessWidget {
  const SignalBreakdown({super.key, required this.snapshot});

  final ReputationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final signals = [
      _Signal('DKIM', snapshot.dkimPassRate * 100, Colors.green),
      _Signal('SPF', snapshot.spfPassRate * 100, Colors.blue),
      _Signal('Bounce', (1 - snapshot.bounceRate) * 100, Colors.red),
      _Signal('Complaint', (1 - snapshot.complaintRate) * 100, Colors.purple),
      _Signal('Deferral', (1 - snapshot.deferralRate) * 100, Colors.orange),
    ];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= signals.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(signals[idx].label,
                      style: theme.textTheme.labelSmall);
                },
              ),
            ),
          ),
          barGroups: signals
              .asMap()
              .entries
              .map((e) => BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value,
                        color: e.value.color,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                      ),
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _Signal {
  const _Signal(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}
```

- [ ] **Step 5: Commit**

```bash
git add ui/lib/src/widgets/
git commit -m "feat: add DNS record card, policy tree, delivery chart, and signal breakdown widgets"
```

---

## Task 11: Fort dashboard screen

**Files:**
- Create: `ui/lib/src/screens/fort_dashboard_screen.dart`

- [ ] **Step 1: Create dashboard screen**

```dart
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/domain_providers.dart';
import '../providers/stats_providers.dart';
import '../widgets/reputation_band_badge.dart';

class FortDashboardScreen extends ConsumerWidget {
  const FortDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(domainSearchProvider(const DomainSearchParams()));
    ref.watch(systemHealthProvider);
    final stats = ref.watch(fortStatsProvider);

    final kpis = <ServiceKpi>[
      ServiceKpi(
        label: 'Active Domains',
        value: '${stats.activeDomains}',
        icon: Icons.dns_outlined,
      ),
      ServiceKpi(
        label: 'Reputation',
        value: stats.avgReputationScore > 0
            ? stats.avgReputationScore.toStringAsFixed(0)
            : '--',
        icon: Icons.trending_up,
      ),
      ServiceKpi(
        label: 'Healthy Nodes',
        value: '${stats.healthyNodes}/${stats.totalNodes}',
        icon: Icons.storage_outlined,
      ),
      ServiceKpi(
        label: 'Warming IPs',
        value: '${stats.warmingIPs}',
        icon: Icons.whatshot_outlined,
      ),
    ];

    final events = stats.alerts
        .take(10)
        .map((a) => ServiceEvent(
              title: a,
              timeAgo: 'now',
              severity: a.toLowerCase().contains('critical') ||
                      a.toLowerCase().contains('suspended')
                  ? EventSeverity.error
                  : a.toLowerCase().contains('warning')
                      ? EventSeverity.warning
                      : EventSeverity.info,
            ))
        .toList();

    return ServiceAnalyticsPage(
      title: 'Email Deliverability',
      breadcrumbs: const [
        Breadcrumb(label: 'Fort', route: '/fort'),
      ],
      kpis: kpis,
      chartTitle: 'Domain States',
      chartWidget: _DomainStatesSummary(stats: stats),
      events: events,
    );
  }
}

class _DomainStatesSummary extends StatelessWidget {
  const _DomainStatesSummary({required this.stats});
  final FortStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      ('Active', stats.activeDomains, Colors.green),
      ('Suspended', stats.suspendedDomains, Colors.red),
      ('Other', stats.totalDomains - stats.activeDomains - stats.suspendedDomains, Colors.grey),
    ].where((e) => e.$2 > 0).toList();

    if (items.isEmpty) {
      return const Center(child: Text('No domains configured'));
    }

    final total = items.fold<int>(0, (sum, e) => sum + e.$2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, count, color) in items) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Text(label, style: theme.textTheme.bodySmall),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: count / total,
                    backgroundColor: color.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text('$count', style: theme.textTheme.labelMedium),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add ui/lib/src/screens/fort_dashboard_screen.dart
git commit -m "feat: add Fort dashboard screen with KPIs and domain state summary"
```

---

## Task 12: Domain list and detail screens

**Files:**
- Create: `ui/lib/src/screens/domain_list_screen.dart`
- Create: `ui/lib/src/screens/domain_detail_screen.dart`

- [ ] **Step 1: Create domain list screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/domain_providers.dart';
import '../widgets/domain_state_badge.dart';
import '../widgets/reputation_band_badge.dart';

class DomainListScreen extends ConsumerStatefulWidget {
  const DomainListScreen({super.key});

  @override
  ConsumerState<DomainListScreen> createState() => _DomainListScreenState();
}

class _DomainListScreenState extends ConsumerState<DomainListScreen> {
  String _searchQuery = '';

  DomainSearchParams get _params => DomainSearchParams(query: _searchQuery);

  @override
  Widget build(BuildContext context) {
    final asyncDomains = ref.watch(domainSearchProvider(_params));

    return AdminEntityListPage<SendingDomain>(
      title: 'Sending Domains',
      breadcrumbs: const [
        Breadcrumb(label: 'Fort', route: '/fort'),
        Breadcrumb(label: 'Domains', route: '/fort/domains'),
      ],
      asyncData: asyncDomains,
      searchHint: 'Search domains...',
      onSearchChanged: (q) => setState(() => _searchQuery = q),
      onRefresh: () => ref.invalidate(domainSearchProvider(_params)),
      actions: [
        FilledButton.icon(
          onPressed: () => _showCreateDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Add Domain'),
        ),
      ],
      columns: const [
        DataColumn(label: Text('Domain')),
        DataColumn(label: Text('State')),
        DataColumn(label: Text('SPF')),
        DataColumn(label: Text('DKIM')),
        DataColumn(label: Text('DMARC')),
        DataColumn(label: Text('Reputation')),
      ],
      rowBuilder: (domain) => DataRow(
        cells: [
          DataCell(
            Text(domain.domain),
            onTap: () =>
                context.go('/fort/domains/detail/${domain.id}', extra: domain),
          ),
          DataCell(DomainStateBadge(state: domain.state)),
          DataCell(Icon(
            domain.spfVerified ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: domain.spfVerified ? Colors.green : Colors.grey,
          )),
          DataCell(Icon(
            domain.dkimVerified ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: domain.dkimVerified ? Colors.green : Colors.grey,
          )),
          DataCell(Icon(
            domain.dmarcVerified ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: domain.dmarcVerified ? Colors.green : Colors.grey,
          )),
          DataCell(ReputationBandBadge(band: domain.reputationBand)),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Sending Domain'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Domain name',
            hintText: 'e.g. mail.example.com',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (confirmed == true && controller.text.isNotEmpty) {
      await ref
          .read(domainNotifierProvider.notifier)
          .create(domain: controller.text);
    }
    controller.dispose();
  }
}
```

- [ ] **Step 2: Create domain detail screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/domain_providers.dart';
import '../widgets/dkim_key_state_badge.dart';
import '../widgets/dns_record_card.dart';
import '../widgets/domain_state_badge.dart';
import '../widgets/reputation_score_gauge.dart';

class DomainDetailScreen extends ConsumerWidget {
  const DomainDetailScreen({
    super.key,
    required this.domainId,
    this.initialDomain,
  });

  final String domainId;
  final SendingDomain? initialDomain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDomain = ref.watch(domainByIdProvider(domainId));
    final asyncHealth = ref.watch(domainHealthProvider(domainId));
    final asyncDKIM = ref.watch(dkimKeysProvider(domainId));
    final theme = Theme.of(context);

    final domain = asyncDomain.valueOrNull ?? initialDomain;
    if (domain == null) {
      return asyncDomain.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (_) => const Center(child: Text('Domain not found')),
      );
    }

    final health = asyncHealth.valueOrNull;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb(items: [
              BreadcrumbItem(label: 'Fort', route: '/fort'),
              BreadcrumbItem(label: 'Domains', route: '/fort/domains'),
              BreadcrumbItem(label: domain.domain),
            ]),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(domain.domain,
                          style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      DomainStateBadge(state: domain.state),
                    ],
                  ),
                ),
                if (domain.healthScore > 0)
                  ReputationScoreGauge(
                    score: domain.healthScore.toDouble(),
                    band: domain.reputationBand,
                    size: 100,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Actions
            Wrap(
              spacing: 8,
              children: [
                if (domain.state == DomainState.DOMAIN_STATE_PENDING_VERIFICATION ||
                    domain.state == DomainState.DOMAIN_STATE_VERIFICATION_FAILED)
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(domainNotifierProvider.notifier)
                        .verify(domain.id),
                    icon: const Icon(Icons.verified),
                    label: const Text('Verify DNS'),
                  ),
                if (domain.state == DomainState.DOMAIN_STATE_ACTIVE)
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(domainNotifierProvider.notifier)
                        .pause(domain.id, 'Manual pause'),
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                  ),
                if (domain.state == DomainState.DOMAIN_STATE_SUSPENDED)
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(domainNotifierProvider.notifier)
                        .resume(domain.id),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Resume'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => ref
                      .read(domainNotifierProvider.notifier)
                      .rotateDKIM(domain.id),
                  icon: const Icon(Icons.autorenew),
                  label: const Text('Rotate DKIM'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // DNS Verification
            Text('DNS Records', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DNSRecordCard(
              label: 'SPF',
              verified: domain.spfVerified,
              details: domain.spfRecord.isNotEmpty
                  ? domain.spfRecord
                  : 'Not configured',
            ),
            DNSRecordCard(
              label: 'DKIM',
              verified: domain.dkimVerified,
            ),
            DNSRecordCard(
              label: 'DMARC',
              verified: domain.dmarcVerified,
              details: domain.dmarcPolicy.isNotEmpty
                  ? 'Policy: ${domain.dmarcPolicy} (${domain.dmarcPct}%)'
                  : 'Not configured',
            ),
            const SizedBox(height: 24),

            // Health warnings
            if (health != null && health.warnings.isNotEmpty) ...[
              Text('Warnings', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final w in health.warnings)
                Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    title: Text(w),
                  ),
                ),
              const SizedBox(height: 24),
            ],

            // DKIM Keys
            Text('DKIM Keys', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            asyncDKIM.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error loading keys: $e'),
              data: (keys) => keys.isEmpty
                  ? const Text('No DKIM keys')
                  : DataTable(
                      columns: const [
                        DataColumn(label: Text('Selector')),
                        DataColumn(label: Text('Algorithm')),
                        DataColumn(label: Text('State')),
                        DataColumn(label: Text('Activated')),
                      ],
                      rows: keys
                          .map((k) => DataRow(cells: [
                                DataCell(Text(k.selector)),
                                DataCell(Text(k.algorithm)),
                                DataCell(DKIMKeyStateBadge(state: k.state)),
                                DataCell(Text(
                                    k.hasActivatedAt()
                                        ? k.activatedAt
                                            .toDateTime()
                                            .toLocal()
                                            .toString()
                                            .split('.')
                                            .first
                                        : '--')),
                              ]))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add ui/lib/src/screens/domain_list_screen.dart ui/lib/src/screens/domain_detail_screen.dart
git commit -m "feat: add domain list and detail screens"
```

---

## Task 13: IP pool list and detail screens

**Files:**
- Create: `ui/lib/src/screens/ip_pool_list_screen.dart`
- Create: `ui/lib/src/screens/ip_pool_detail_screen.dart`

- [ ] **Step 1: Create IP pool list screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/ip_pool_providers.dart';

class IPPoolListScreen extends ConsumerStatefulWidget {
  const IPPoolListScreen({super.key});

  @override
  ConsumerState<IPPoolListScreen> createState() => _IPPoolListScreenState();
}

class _IPPoolListScreenState extends ConsumerState<IPPoolListScreen> {
  String _searchQuery = '';

  PoolSearchParams get _params => PoolSearchParams(query: _searchQuery);

  @override
  Widget build(BuildContext context) {
    final asyncPools = ref.watch(ipPoolSearchProvider(_params));

    return AdminEntityListPage<IPPool>(
      title: 'IP Pools',
      breadcrumbs: const [
        Breadcrumb(label: 'Fort', route: '/fort'),
        Breadcrumb(label: 'IP Pools', route: '/fort/pools'),
      ],
      asyncData: asyncPools,
      searchHint: 'Search pools...',
      onSearchChanged: (q) => setState(() => _searchQuery = q),
      onRefresh: () => ref.invalidate(ipPoolSearchProvider(_params)),
      actions: [
        FilledButton.icon(
          onPressed: () => _showCreateDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Create Pool'),
        ),
      ],
      columns: const [
        DataColumn(label: Text('Name')),
        DataColumn(label: Text('Purpose')),
        DataColumn(label: Text('State')),
        DataColumn(label: Text('IPs')),
      ],
      rowBuilder: (pool) => DataRow(
        cells: [
          DataCell(
            Text(pool.name),
            onTap: () =>
                context.go('/fort/pools/detail/${pool.id}', extra: pool),
          ),
          DataCell(Text(pool.purpose)),
          DataCell(StatusBadge(label: pool.state, color: pool.state == 'active' ? Colors.green : Colors.grey)),
          DataCell(Text('${pool.addresses.length}')),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final nameController = TextEditingController();
    String purpose = 'transactional';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create IP Pool'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Pool name'),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: purpose,
                decoration: const InputDecoration(labelText: 'Purpose'),
                items: const [
                  DropdownMenuItem(value: 'transactional', child: Text('Transactional')),
                  DropdownMenuItem(value: 'marketing', child: Text('Marketing')),
                  DropdownMenuItem(value: 'warmup', child: Text('Warmup')),
                ],
                onChanged: (v) => setDialogState(() => purpose = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Create')),
          ],
        ),
      ),
    );
    if (confirmed == true && nameController.text.isNotEmpty) {
      await ref
          .read(ipPoolNotifierProvider.notifier)
          .create(name: nameController.text, purpose: purpose);
    }
    nameController.dispose();
  }
}
```

- [ ] **Step 2: Create IP pool detail screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ip_pool_providers.dart';
import '../widgets/warmup_progress_bar.dart';

class IPPoolDetailScreen extends ConsumerWidget {
  const IPPoolDetailScreen({
    super.key,
    required this.poolId,
    this.initialPool,
  });

  final String poolId;
  final IPPool? initialPool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPool = ref.watch(ipPoolByIdProvider(poolId));
    final theme = Theme.of(context);

    final pool = asyncPool.valueOrNull ?? initialPool;
    if (pool == null) {
      return asyncPool.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (_) => const Center(child: Text('Pool not found')),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb(items: [
              BreadcrumbItem(label: 'Fort', route: '/fort'),
              BreadcrumbItem(label: 'IP Pools', route: '/fort/pools'),
              BreadcrumbItem(label: pool.name),
            ]),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pool.name, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text('Purpose: ${pool.purpose}',
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                StatusBadge(
                  label: pool.state,
                  color: pool.state == 'active' ? Colors.green : Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Actions
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _showAddIPDialog(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Add IP'),
                ),
                if (pool.state == 'active')
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(ipPoolNotifierProvider.notifier)
                        .pause(pool.id, 'Manual pause'),
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                  ),
                if (pool.state != 'active')
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(ipPoolNotifierProvider.notifier)
                        .resume(pool.id),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Resume'),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // IP Addresses
            Text('IP Addresses', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (pool.addresses.isEmpty)
              const Text('No IP addresses in this pool')
            else
              DataTable(
                columns: const [
                  DataColumn(label: Text('IP')),
                  DataColumn(label: Text('PTR')),
                  DataColumn(label: Text('Warmup')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: pool.addresses
                    .map((ip) => DataRow(cells: [
                          DataCell(Text(ip.ip)),
                          DataCell(Text(ip.ptrRecord.isNotEmpty
                              ? ip.ptrRecord
                              : '--')),
                          DataCell(SizedBox(
                            width: 140,
                            child: WarmupProgressBar(
                              warmupState: ip.warmupState,
                              currentDay: ip.warmupDay,
                            ),
                          )),
                          DataCell(IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                size: 18),
                            onPressed: () => ref
                                .read(ipPoolNotifierProvider.notifier)
                                .removeIP(pool.id, ip.id),
                          )),
                        ]))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddIPDialog(BuildContext context, WidgetRef ref) async {
    final ipController = TextEditingController();
    final ptrController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add IP Address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipController,
              decoration: const InputDecoration(
                  labelText: 'IP address', hintText: '192.168.1.100'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ptrController,
              decoration: const InputDecoration(
                  labelText: 'PTR Record (optional)',
                  hintText: 'mail.example.com'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (confirmed == true && ipController.text.isNotEmpty) {
      await ref.read(ipPoolNotifierProvider.notifier).addIP(
            poolId,
            ipController.text,
            ptrRecord: ptrController.text.isNotEmpty
                ? ptrController.text
                : null,
          );
    }
    ipController.dispose();
    ptrController.dispose();
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add ui/lib/src/screens/ip_pool_list_screen.dart ui/lib/src/screens/ip_pool_detail_screen.dart
git commit -m "feat: add IP pool list and detail screens"
```

---

## Task 14: Policy list and edit screens

**Files:**
- Create: `ui/lib/src/screens/policy_list_screen.dart`
- Create: `ui/lib/src/screens/policy_edit_screen.dart`

- [ ] **Step 1: Create policy list screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/policy_providers.dart';
import '../widgets/policy_condition_tree.dart';

class PolicyListScreen extends ConsumerStatefulWidget {
  const PolicyListScreen({super.key});

  @override
  ConsumerState<PolicyListScreen> createState() => _PolicyListScreenState();
}

class _PolicyListScreenState extends ConsumerState<PolicyListScreen> {
  String _searchQuery = '';

  PolicySearchParams get _params => PolicySearchParams(query: _searchQuery);

  @override
  Widget build(BuildContext context) {
    final asyncPolicies = ref.watch(policySearchProvider(_params));

    return AdminEntityListPage<Policy>(
      title: 'Delivery Policies',
      breadcrumbs: const [
        Breadcrumb(label: 'Fort', route: '/fort'),
        Breadcrumb(label: 'Policies', route: '/fort/policies'),
      ],
      asyncData: asyncPolicies,
      searchHint: 'Search policies...',
      onSearchChanged: (q) => setState(() => _searchQuery = q),
      onRefresh: () => ref.invalidate(policySearchProvider(_params)),
      actions: [
        FilledButton.icon(
          onPressed: () => context.go('/fort/policies/edit'),
          icon: const Icon(Icons.add),
          label: const Text('New Policy'),
        ),
      ],
      columns: const [
        DataColumn(label: Text('Name')),
        DataColumn(label: Text('Priority'), numeric: true),
        DataColumn(label: Text('Enabled')),
        DataColumn(label: Text('Cooldown')),
        DataColumn(label: Text('Last Fired')),
      ],
      rowBuilder: (policy) => DataRow(
        cells: [
          DataCell(
            Text(policy.name),
            onTap: () => context.go('/fort/policies/edit/${policy.id}',
                extra: policy),
          ),
          DataCell(Text('${policy.priority}')),
          DataCell(Switch(
            value: policy.enabled,
            onChanged: (v) => ref
                .read(policyNotifierProvider.notifier)
                .update(id: policy.id, enabled: v),
          )),
          DataCell(Text('${policy.cooldownSeconds}s')),
          DataCell(Text(policy.hasLastFired()
              ? policy.lastFired
                  .toDateTime()
                  .toLocal()
                  .toString()
                  .split('.')
                  .first
              : 'Never')),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Create policy edit screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/policy_providers.dart';
import '../widgets/policy_condition_tree.dart';

class PolicyEditScreen extends ConsumerStatefulWidget {
  const PolicyEditScreen({super.key, this.policyId, this.initialPolicy});

  final String? policyId;
  final Policy? initialPolicy;

  @override
  ConsumerState<PolicyEditScreen> createState() => _PolicyEditScreenState();
}

class _PolicyEditScreenState extends ConsumerState<PolicyEditScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priorityController;
  late final TextEditingController _cooldownController;
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.policyId == null;
  Policy? get _policy => widget.initialPolicy;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _policy?.name ?? '');
    _descriptionController =
        TextEditingController(text: _policy?.description ?? '');
    _priorityController =
        TextEditingController(text: '${_policy?.priority ?? 100}');
    _cooldownController =
        TextEditingController(text: '${_policy?.cooldownSeconds ?? 300}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priorityController.dispose();
    _cooldownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb(items: [
              BreadcrumbItem(label: 'Fort', route: '/fort'),
              BreadcrumbItem(label: 'Policies', route: '/fort/policies'),
              BreadcrumbItem(label: _isNew ? 'New Policy' : _policy!.name),
            ]),
            const SizedBox(height: 16),
            Text(
              _isNew ? 'Create Policy' : 'Edit Policy',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            if (_error != null) ...[
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            FormFieldCard(
              label: 'Name',
              child: TextField(
                controller: _nameController,
                decoration:
                    const InputDecoration(hintText: 'e.g. High Bounce Throttle'),
              ),
            ),
            FormFieldCard(
              label: 'Description',
              child: TextField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                    hintText: 'What this policy does...'),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: FormFieldCard(
                    label: 'Priority (lower = fires first)',
                    child: TextField(
                      controller: _priorityController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FormFieldCard(
                    label: 'Cooldown (seconds)',
                    child: TextField(
                      controller: _cooldownController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
              ],
            ),

            if (!_isNew && _policy != null) ...[
              const SizedBox(height: 16),
              Text('Current Conditions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: PolicyConditionTree(
                      conditions: _policy!.hasConditions()
                          ? _policy!.conditions
                          : null),
                ),
              ),
            ],

            const SizedBox(height: 24),
            Row(
              children: [
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_isNew ? 'Create' : 'Save'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => context.go('/fort/policies'),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notifier = ref.read(policyNotifierProvider.notifier);
      if (_isNew) {
        await notifier.create(
          name: _nameController.text,
          description: _descriptionController.text,
          priority: int.tryParse(_priorityController.text) ?? 100,
          conditions: _policy?.conditions ?? Struct(),
          actions: _policy?.actions ?? Struct(),
          cooldownSeconds: int.tryParse(_cooldownController.text) ?? 300,
        );
      } else {
        await notifier.update(
          id: widget.policyId!,
          name: _nameController.text,
          description: _descriptionController.text,
          priority: int.tryParse(_priorityController.text),
          cooldownSeconds: int.tryParse(_cooldownController.text),
        );
      }
      if (mounted) context.go('/fort/policies');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add ui/lib/src/screens/policy_list_screen.dart ui/lib/src/screens/policy_edit_screen.dart
git commit -m "feat: add policy list and edit screens"
```

---

## Task 15: Suppression, node, and reputation screens

**Files:**
- Create: `ui/lib/src/screens/suppression_list_screen.dart`
- Create: `ui/lib/src/screens/node_list_screen.dart`
- Create: `ui/lib/src/screens/reputation_screen.dart`

- [ ] **Step 1: Create suppression list screen**

```dart
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/suppression_providers.dart';

class SuppressionListScreen extends ConsumerStatefulWidget {
  const SuppressionListScreen({super.key});

  @override
  ConsumerState<SuppressionListScreen> createState() =>
      _SuppressionListScreenState();
}

class _SuppressionListScreenState
    extends ConsumerState<SuppressionListScreen> {
  final _emailController = TextEditingController();
  String? _lastCheckedEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb(items: [
              BreadcrumbItem(label: 'Fort', route: '/fort'),
              BreadcrumbItem(label: 'Suppression'),
            ]),
            const SizedBox(height: 16),
            Text('Suppression Check',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      hintText: 'user@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    onSubmitted: (_) => _check(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _check,
                  child: const Text('Check'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_lastCheckedEmail != null)
              Consumer(
                builder: (context, ref, _) {
                  final result =
                      ref.watch(suppressionCheckProvider(_lastCheckedEmail!));
                  return result.when(
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text('Error: $e'),
                    data: (resp) => Card(
                      color: resp.suppressed
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      child: ListTile(
                        leading: Icon(
                          resp.suppressed
                              ? Icons.block
                              : Icons.check_circle,
                          color:
                              resp.suppressed ? Colors.red : Colors.green,
                        ),
                        title: Text(
                          resp.suppressed
                              ? 'Suppressed'
                              : 'Not suppressed',
                        ),
                        subtitle: resp.reason.isNotEmpty
                            ? Text('Reason: ${resp.reason}')
                            : null,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _check() {
    if (_emailController.text.isNotEmpty) {
      setState(() => _lastCheckedEmail = _emailController.text);
    }
  }
}
```

- [ ] **Step 2: Create node list screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/node_providers.dart';

class NodeListScreen extends ConsumerStatefulWidget {
  const NodeListScreen({super.key});

  @override
  ConsumerState<NodeListScreen> createState() => _NodeListScreenState();
}

class _NodeListScreenState extends ConsumerState<NodeListScreen> {
  String _searchQuery = '';

  NodeSearchParams get _params => NodeSearchParams(query: _searchQuery);

  @override
  Widget build(BuildContext context) {
    final asyncNodes = ref.watch(nodeSearchProvider(_params));

    return AdminEntityListPage<MTANode>(
      title: 'MTA Nodes',
      breadcrumbs: const [
        Breadcrumb(label: 'Fort', route: '/fort'),
        Breadcrumb(label: 'MTA Nodes', route: '/fort/nodes'),
      ],
      asyncData: asyncNodes,
      searchHint: 'Search nodes...',
      onSearchChanged: (q) => setState(() => _searchQuery = q),
      onRefresh: () => ref.invalidate(nodeSearchProvider(_params)),
      columns: const [
        DataColumn(label: Text('Hostname')),
        DataColumn(label: Text('Type')),
        DataColumn(label: Text('State')),
        DataColumn(label: Text('Last Seen')),
      ],
      rowBuilder: (node) {
        final isHealthy = node.state == 'active' || node.state == 'healthy';
        return DataRow(
          cells: [
            DataCell(Text(node.hostname)),
            DataCell(Text(node.nodeType)),
            DataCell(StatusBadge(
              label: node.state,
              color: isHealthy ? Colors.green : Colors.orange,
            )),
            DataCell(Text(node.hasLastSeen()
                ? node.lastSeen
                    .toDateTime()
                    .toLocal()
                    .toString()
                    .split('.')
                    .first
                : 'Never')),
          ],
        );
      },
    );
  }
}
```

- [ ] **Step 3: Create reputation screen**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/domain_providers.dart';
import '../providers/reputation_providers.dart';
import '../widgets/delivery_rate_chart.dart';
import '../widgets/reputation_score_gauge.dart';
import '../widgets/signal_breakdown.dart';

class ReputationScreen extends ConsumerStatefulWidget {
  const ReputationScreen({super.key});

  @override
  ConsumerState<ReputationScreen> createState() => _ReputationScreenState();
}

class _ReputationScreenState extends ConsumerState<ReputationScreen> {
  String? _selectedDomain;

  @override
  Widget build(BuildContext context) {
    final asyncDomains =
        ref.watch(domainSearchProvider(const DomainSearchParams()));
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Breadcrumb(items: [
              BreadcrumbItem(label: 'Fort', route: '/fort'),
              BreadcrumbItem(label: 'Reputation'),
            ]),
            const SizedBox(height: 16),
            Text('Reputation Monitor', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),

            // Domain selector
            asyncDomains.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
              data: (domains) {
                if (_selectedDomain == null && domains.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() => _selectedDomain = domains.first.domain);
                  });
                }
                return DropdownButtonFormField<String>(
                  value: _selectedDomain,
                  decoration:
                      const InputDecoration(labelText: 'Select domain'),
                  items: domains
                      .map((d) => DropdownMenuItem(
                          value: d.domain, child: Text(d.domain)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedDomain = v),
                );
              },
            ),
            const SizedBox(height: 24),

            if (_selectedDomain != null) _ReputationDetail(domain: _selectedDomain!),
          ],
        ),
      ),
    );
  }
}

class _ReputationDetail extends ConsumerWidget {
  const _ReputationDetail({required this.domain});
  final String domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final asyncRep = ref.watch(
        reputationProvider(ReputationParams(domain: domain)));
    final now = DateTime.now();
    final asyncHistory = ref.watch(reputationHistoryProvider(
        ReputationHistoryParams(
          domain: domain,
          start: now.subtract(const Duration(days: 30)),
          end: now,
        )));

    return asyncRep.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
      data: (snapshot) {
        if (snapshot == null) return const Text('No reputation data');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score + signals side by side
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReputationScoreGauge(
                  score: snapshot.score.toDouble(),
                  band: snapshot.band,
                  size: 140,
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Signal Breakdown',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SignalBreakdown(snapshot: snapshot),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Rate metrics
            Text('Key Metrics', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _MetricChip('Bounce', '${(snapshot.bounceRate * 100).toStringAsFixed(2)}%', Colors.red),
                _MetricChip('Deferral', '${(snapshot.deferralRate * 100).toStringAsFixed(2)}%', Colors.orange),
                _MetricChip('Complaint', '${(snapshot.complaintRate * 100).toStringAsFixed(2)}%', Colors.purple),
                _MetricChip('DKIM Pass', '${(snapshot.dkimPassRate * 100).toStringAsFixed(1)}%', Colors.green),
                _MetricChip('SPF Pass', '${(snapshot.spfPassRate * 100).toStringAsFixed(1)}%', Colors.blue),
                _MetricChip('Blocklist Hits', '${snapshot.blocklistCount}', Colors.red),
              ],
            ),
            const SizedBox(height: 24),

            // History chart
            Text('30-Day Trend', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            asyncHistory.when(
              loading: () => const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) => Text('Error loading history: $e'),
              data: (history) => DeliveryRateChart(snapshots: history),
            ),
          ],
        );
      },
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.2),
        child: Text(value,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: color, fontSize: 9)),
      ),
      label: Text('$label: $value'),
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add ui/lib/src/screens/suppression_list_screen.dart ui/lib/src/screens/node_list_screen.dart ui/lib/src/screens/reputation_screen.dart
git commit -m "feat: add suppression, node, and reputation screens"
```

---

## Task 16: Route module

**Files:**
- Create: `ui/lib/src/routing/fort_route_module.dart`

- [ ] **Step 1: Create route module**

```dart
import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/domain_detail_screen.dart';
import '../screens/domain_list_screen.dart';
import '../screens/fort_dashboard_screen.dart';
import '../screens/ip_pool_detail_screen.dart';
import '../screens/ip_pool_list_screen.dart';
import '../screens/node_list_screen.dart';
import '../screens/policy_edit_screen.dart';
import '../screens/policy_list_screen.dart';
import '../screens/reputation_screen.dart';
import '../screens/suppression_list_screen.dart';

class FortRouteModule extends RouteModule {
  @override
  String get moduleId => 'fort';

  @override
  List<RouteBase> buildRoutes() => [
        GoRoute(
          path: '/fort',
          builder: (context, state) => const FortDashboardScreen(),
          routes: [
            GoRoute(
              path: 'domains',
              builder: (context, state) => const DomainListScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => DomainDetailScreen(
                    domainId: state.pathParameters['id']!,
                    initialDomain: state.extra as SendingDomain?,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'pools',
              builder: (context, state) => const IPPoolListScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => IPPoolDetailScreen(
                    poolId: state.pathParameters['id']!,
                    initialPool: state.extra as IPPool?,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'policies',
              builder: (context, state) => const PolicyListScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const PolicyEditScreen(),
                ),
                GoRoute(
                  path: 'edit/:id',
                  builder: (context, state) => PolicyEditScreen(
                    policyId: state.pathParameters['id']!,
                    initialPolicy: state.extra as Policy?,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'reputation',
              builder: (context, state) => const ReputationScreen(),
            ),
            GoRoute(
              path: 'nodes',
              builder: (context, state) => const NodeListScreen(),
            ),
            GoRoute(
              path: 'suppression',
              builder: (context, state) => const SuppressionListScreen(),
            ),
          ],
        ),
      ];

  @override
  List<NavItem> buildNavItems() => [
        NavItem(
          id: 'fort',
          label: 'Deliverability',
          icon: Icons.mark_email_read_outlined,
          activeIcon: Icons.mark_email_read,
          route: '/fort',
          requiredPermissions: const {'fort_domain_view'},
          children: [
            NavItem(
              id: 'fort-dashboard',
              label: 'Dashboard',
              icon: Icons.dashboard_outlined,
              route: '/fort',
              requiredPermissions: const {'fort_domain_view'},
            ),
            NavItem(
              id: 'fort-domains',
              label: 'Domains',
              icon: Icons.dns_outlined,
              route: '/fort/domains',
              requiredPermissions: const {'fort_domain_view'},
            ),
            NavItem(
              id: 'fort-pools',
              label: 'IP Pools',
              icon: Icons.hub_outlined,
              route: '/fort/pools',
              requiredPermissions: const {'fort_pool_manage'},
            ),
            NavItem(
              id: 'fort-policies',
              label: 'Policies',
              icon: Icons.policy_outlined,
              route: '/fort/policies',
              requiredPermissions: const {'fort_policy_manage'},
            ),
            NavItem(
              id: 'fort-reputation',
              label: 'Reputation',
              icon: Icons.trending_up_outlined,
              route: '/fort/reputation',
              requiredPermissions: const {'fort_reputation_view'},
            ),
            NavItem(
              id: 'fort-nodes',
              label: 'MTA Nodes',
              icon: Icons.storage_outlined,
              route: '/fort/nodes',
              requiredPermissions: const {'fort_node_view'},
            ),
            NavItem(
              id: 'fort-suppression',
              label: 'Suppression',
              icon: Icons.block_outlined,
              route: '/fort/suppression',
              requiredPermissions: const {'fort_suppression_manage'},
            ),
          ],
        ),
      ];

  @override
  Map<String, Set<String>> get routePermissions => {
        '/fort': {'fort_domain_view'},
        '/fort/domains': {'fort_domain_view'},
        '/fort/domains/detail/:id': {'fort_domain_view'},
        '/fort/pools': {'fort_pool_manage'},
        '/fort/pools/detail/:id': {'fort_pool_manage'},
        '/fort/policies': {'fort_policy_manage'},
        '/fort/policies/edit': {'fort_policy_manage'},
        '/fort/policies/edit/:id': {'fort_policy_manage'},
        '/fort/reputation': {'fort_reputation_view'},
        '/fort/nodes': {'fort_node_view'},
        '/fort/suppression': {'fort_suppression_manage'},
      };

  @override
  PermissionManifest? get permissionManifest => PermissionManifest(
        namespace: 'service_fort',
        permissions: [
          PermissionEntry(
            key: 'fort_domain_manage',
            label: 'Manage Domains',
            description:
                'Create, verify, pause, resume, and delete sending domains',
            scope: PermissionScope.action,
          ),
          PermissionEntry(
            key: 'fort_domain_view',
            label: 'View Domains',
            description: 'View sending domain configuration and status',
            scope: PermissionScope.service,
          ),
          PermissionEntry(
            key: 'fort_pool_manage',
            label: 'Manage IP Pools',
            description: 'Create, modify, and manage IP address pools',
            scope: PermissionScope.feature,
          ),
          PermissionEntry(
            key: 'fort_policy_manage',
            label: 'Manage Policies',
            description: 'Create, edit, and delete delivery policies',
            scope: PermissionScope.feature,
          ),
          PermissionEntry(
            key: 'fort_reputation_view',
            label: 'View Reputation',
            description: 'View reputation scores and history',
            scope: PermissionScope.feature,
          ),
          PermissionEntry(
            key: 'fort_node_view',
            label: 'View MTA Nodes',
            description: 'View MTA node status and heartbeats',
            scope: PermissionScope.feature,
          ),
          PermissionEntry(
            key: 'fort_suppression_manage',
            label: 'Manage Suppression',
            description: 'Check and manage email suppression list',
            scope: PermissionScope.feature,
          ),
        ],
      );
}
```

- [ ] **Step 2: Commit**

```bash
git add ui/lib/src/routing/fort_route_module.dart
git commit -m "feat: add Fort route module with nav items and permission manifest"
```

---

## Task 17: Thesa service registration

**Files:**
- Create: `service-thesa` registration file (in the antinvestor repo, path: `~/code/antinvestor/service-thesa/ui/lib/features/fort/fort_service.dart`)
- Modify: `~/code/antinvestor/service-thesa/ui/pubspec.yaml` (add dependency)
- Modify: `~/code/antinvestor/service-thesa/ui/lib/main.dart` (call registration)

Note: This task touches the service-thesa repo at `~/code/antinvestor/service-thesa/`. Verify the exact structure before modifying.

- [ ] **Step 1: Verify Thesa directory structure**

```bash
ls ~/code/antinvestor/service-thesa/ui/lib/features/
ls ~/code/antinvestor/service-thesa/ui/lib/main.dart
```

- [ ] **Step 2: Create fort_service.dart registration**

Create `~/code/antinvestor/service-thesa/ui/lib/features/fort/fort_service.dart`:

```dart
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:antinvestor_ui_fort/antinvestor_ui_fort.dart' as fort_lib;
import 'package:flutter/material.dart';

const fortServiceDef = ServiceDefinition(
  id: 'fort',
  label: 'Email Deliverability',
  icon: Icons.mark_email_read_outlined,
  description:
      'Domain authentication, IP warmup, reputation monitoring, and delivery policy management',
  requiredPermissions: {'fort_domain_view'},
  subFeatures: [
    SubFeatureDefinition(
      id: 'domains',
      label: 'Domains',
      icon: Icons.dns_outlined,
      description: 'Manage sending domains and DNS authentication',
      hasDetailPage: true,
      requiredPermissions: {'fort_domain_view'},
    ),
    SubFeatureDefinition(
      id: 'pools',
      label: 'IP Pools',
      icon: Icons.hub_outlined,
      description: 'Manage IP address pools and warmup',
      hasDetailPage: true,
      requiredPermissions: {'fort_pool_manage'},
    ),
    SubFeatureDefinition(
      id: 'policies',
      label: 'Policies',
      icon: Icons.policy_outlined,
      description: 'Configure automated delivery policies',
      hasDetailPage: true,
      requiredPermissions: {'fort_policy_manage'},
    ),
    SubFeatureDefinition(
      id: 'reputation',
      label: 'Reputation',
      icon: Icons.trending_up_outlined,
      description: 'Monitor domain and IP reputation',
      requiredPermissions: {'fort_reputation_view'},
    ),
    SubFeatureDefinition(
      id: 'nodes',
      label: 'MTA Nodes',
      icon: Icons.storage_outlined,
      description: 'View registered MTA node status',
      requiredPermissions: {'fort_node_view'},
    ),
    SubFeatureDefinition(
      id: 'suppression',
      label: 'Suppression',
      icon: Icons.block_outlined,
      description: 'Check and manage email suppression list',
      requiredPermissions: {'fort_suppression_manage'},
    ),
  ],
);

void registerFortService() {
  ServiceRegistry.instance.register(
    ServiceRegistration(
      definition: fortServiceDef,
      analyticsBuilder: (context, service) => const AnalyticsDashboard(
        service: 'fort',
        title: 'Email Deliverability',
        metrics: [
          'reputation_score',
          'active_domains',
          'bounce_rate',
          'healthy_nodes',
        ],
        charts: [
          ChartConfig.timeSeries('delivery_volume',
              label: 'Delivery Volume'),
          ChartConfig.distribution('delivery_status',
              groupBy: 'status', label: 'By Status'),
          ChartConfig.distribution('domain_states',
              groupBy: 'state', label: 'Domain States'),
        ],
        tables: [
          TableConfig.topN('top_bouncing_domains',
              label: 'Top Bouncing Domains', limit: 10),
        ],
      ),
      featureBuilders: {
        'domains': (context, service, feature) =>
            const fort_lib.DomainListScreen(),
        'pools': (context, service, feature) =>
            const fort_lib.IPPoolListScreen(),
        'policies': (context, service, feature) =>
            const fort_lib.PolicyListScreen(),
        'reputation': (context, service, feature) =>
            const fort_lib.ReputationScreen(),
        'nodes': (context, service, feature) =>
            const fort_lib.NodeListScreen(),
        'suppression': (context, service, feature) =>
            const fort_lib.SuppressionListScreen(),
      },
      detailBuilders: {
        'domains': (context, service, feature, entityId) =>
            fort_lib.DomainDetailScreen(domainId: entityId),
        'pools': (context, service, feature, entityId) =>
            fort_lib.IPPoolDetailScreen(poolId: entityId),
        'policies': (context, service, feature, entityId) =>
            fort_lib.PolicyEditScreen(policyId: entityId),
      },
    ),
  );
}
```

- [ ] **Step 3: Add antinvestor_ui_fort dependency to Thesa pubspec.yaml**

Add to the dependencies section of `~/code/antinvestor/service-thesa/ui/pubspec.yaml`:

```yaml
  antinvestor_ui_fort:
    path: ../../../../stawilabs/fort/ui
```

Note: Use relative path during development. Replace with published version (`antinvestor_ui_fort: ^0.1.0`) before release.

- [ ] **Step 4: Register Fort service in Thesa main.dart**

Add the import and call `registerFortService()` alongside the other service registrations in `~/code/antinvestor/service-thesa/ui/lib/main.dart`:

```dart
import 'features/fort/fort_service.dart';
```

Then in the initialization section (near other `register*Service()` calls):

```dart
registerFortService();
```

- [ ] **Step 5: Commit in service-thesa repo**

```bash
cd ~/code/antinvestor/service-thesa
git add ui/lib/features/fort/fort_service.dart ui/pubspec.yaml ui/lib/main.dart
git commit -m "feat: register Fort deliverability service in Thesa UI"
```

---

## Task 18: Verify Flutter package builds

- [ ] **Step 1: Resolve Dart SDK dependencies**

```bash
cd /home/j/code/stawilabs/fort/sdk/dart/deliverability
dart pub get
```

- [ ] **Step 2: Resolve UI package dependencies**

```bash
cd /home/j/code/stawilabs/fort/ui
flutter pub get
```

- [ ] **Step 3: Run Flutter analyze on UI package**

```bash
cd /home/j/code/stawilabs/fort/ui
flutter analyze
```

Fix any analysis errors.

- [ ] **Step 4: Verify Thesa resolves with Fort dependency**

```bash
cd ~/code/antinvestor/service-thesa/ui
flutter pub get
flutter analyze
```

- [ ] **Step 5: Commit any fixes**

```bash
cd /home/j/code/stawilabs/fort
git add -A
git commit -m "fix: resolve analysis errors in UI package"
```
