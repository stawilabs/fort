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
          path: '/services/fort',
          builder: (context, state) => const FortDashboardScreen(),
          routes: [
            GoRoute(
              path: 'domains',
              builder: (context, state) => const DomainListScreen(),
              routes: [
                GoRoute(
                  path: ':id',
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
                  path: ':id',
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
                  path: ':id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    if (id == 'new') {
                      return const PolicyEditScreen();
                    }
                    return PolicyEditScreen(
                      policyId: id,
                      initialPolicy: state.extra as Policy?,
                    );
                  },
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
          route: '/services/fort',
          requiredPermissions: const {'fort_domain_view'},
          children: [
            NavItem(
              id: 'fort-dashboard',
              label: 'Dashboard',
              icon: Icons.dashboard_outlined,
              route: '/services/fort',
              requiredPermissions: const {'fort_domain_view'},
            ),
            NavItem(
              id: 'fort-domains',
              label: 'Domains',
              icon: Icons.dns_outlined,
              route: '/services/fort/domains',
              requiredPermissions: const {'fort_domain_view'},
            ),
            NavItem(
              id: 'fort-pools',
              label: 'IP Pools',
              icon: Icons.hub_outlined,
              route: '/services/fort/pools',
              requiredPermissions: const {'fort_pool_manage'},
            ),
            NavItem(
              id: 'fort-policies',
              label: 'Policies',
              icon: Icons.policy_outlined,
              route: '/services/fort/policies',
              requiredPermissions: const {'fort_policy_manage'},
            ),
            NavItem(
              id: 'fort-reputation',
              label: 'Reputation',
              icon: Icons.trending_up_outlined,
              route: '/services/fort/reputation',
              requiredPermissions: const {'fort_reputation_view'},
            ),
            NavItem(
              id: 'fort-nodes',
              label: 'MTA Nodes',
              icon: Icons.storage_outlined,
              route: '/services/fort/nodes',
              requiredPermissions: const {'fort_node_view'},
            ),
            NavItem(
              id: 'fort-suppression',
              label: 'Suppression',
              icon: Icons.block_outlined,
              route: '/services/fort/suppression',
              requiredPermissions: const {'fort_suppression_manage'},
            ),
          ],
        ),
      ];

  @override
  Map<String, Set<String>> get routePermissions => {
        '/services/fort': {'fort_domain_view'},
        '/services/fort/domains': {'fort_domain_view'},
        '/services/fort/domains/:id': {'fort_domain_view'},
        '/services/fort/pools': {'fort_pool_manage'},
        '/services/fort/pools/:id': {'fort_pool_manage'},
        '/services/fort/policies': {'fort_policy_manage'},
        '/services/fort/policies/:id': {'fort_policy_manage'},
        '/services/fort/reputation': {'fort_reputation_view'},
        '/services/fort/nodes': {'fort_node_view'},
        '/services/fort/suppression': {'fort_suppression_manage'},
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
