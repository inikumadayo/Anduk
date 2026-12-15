import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/beranda/beranda_screen.dart';
import '../../features/keluarga_mutasi/keluarga_mutasi_screen.dart';
import '../../features/keluarga_mutasi/kk_detail_screen.dart';
import '../../features/pbb/pbb_detail_screen.dart';
import '../../features/pbb/pbb_form_screen.dart';
import '../../features/pbb/pbb_screen.dart';
import '../../features/pengaturan/backup_security_screen.dart';
import '../../features/pengaturan/pengaturan_screen.dart';
import '../../features/pengaturan/profil_wilayah_screen.dart';
import '../../features/pengaturan/tag_master_screen.dart';
import '../../features/report/report_center_screen.dart';
import '../../features/statistik/statistik_screen.dart';
import '../../features/surat/surat_center_screen.dart';
import '../../features/warga/warga_detail_screen.dart';
import '../../features/warga/warga_form_screen.dart';
import '../../features/warga/warga_list_screen.dart';
import '../models/report_models.dart';
import '../theme/app_theme.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/beranda',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AndukShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beranda',
                builder: (_, _) => const BerandaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/warga',
                builder: (_, _) => const WargaListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/keluarga',
                builder: (_, _) => const KeluargaMutasiScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pengaturan',
                builder: (_, _) => const PengaturanScreen(),
              ),
            ],
          ),
        ],
      ),

      // Layar detail & form di atas Bottom Navigation Bar
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/warga/add',
        builder: (context, state) {
          final modeStr = state.uri.queryParameters['mode'];
          final noKk = state.uri.queryParameters['noKk'];
          final mode = switch (modeStr) {
            'lahir' => WargaInputMode.lahir,
            'masuk' => WargaInputMode.masuk,
            _ => WargaInputMode.reguler,
          };
          return WargaFormScreen(
            initialMode: mode,
            preFilledNoKk: noKk,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/warga/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return WargaDetailScreen(wargaId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/warga/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return WargaFormScreen(wargaId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/kk/:noKk',
        builder: (context, state) {
          final noKk = state.pathParameters['noKk'] ?? '';
          return KkDetailScreen(noKk: noKk);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/statistik',
        builder: (_, _) => const StatistikScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/report',
        builder: (_, state) {
          final typeName = state.uri.queryParameters['type'];
          final type = ReportType.values.firstWhere(
            (t) => t.name == typeName,
            orElse: () => ReportType.daftarWarga,
          );
          return ReportCenterScreen(initialType: type);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/surat',
        builder: (_, _) => const SuratCenterScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pbb',
        builder: (_, _) => const PbbScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pbb/add',
        builder: (_, _) => const PbbFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pbb/:id',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return PbbDetailScreen(objekId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pbb/:id/edit',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return PbbFormScreen(objekId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pengaturan/wilayah',
        builder: (_, _) => const ProfilWilayahScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pengaturan/tags',
        builder: (_, _) => const TagMasterScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/pengaturan/keamanan',
        builder: (_, _) => const BackupSecurityScreen(),
      ),
    ],
  );
});

class _AndukShellScaffold extends StatelessWidget {
  const _AndukShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Warga',
            ),
            NavigationDestination(
              icon: Icon(Icons.family_restroom_outlined),
              selectedIcon: Icon(Icons.family_restroom_rounded),
              label: 'Keluarga',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_rounded),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
