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
