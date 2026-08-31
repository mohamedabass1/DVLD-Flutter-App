import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Unified Scaffold used by every screen: AppBar + Drawer + (Material 3)
/// NavigationBar. Optionally hosts a sticky [bottomBar] for primary actions on
/// detail/form screens.
///
/// The NavigationBar only appears on the four primary destinations
/// (dashboard / applications / licenses / people). Pushed detail and form
/// screens pass `showBottomNav: false` and typically supply a [bottomBar]
/// instead, which is both cleaner and fixes the old "-1 index defaults to
/// dashboard" mis-highlight on drawer-reached screens.
class AppScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? floatingActionButton;
  final Widget? bottomBar;
  final bool showBottomNav;

  AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.floatingActionButton,
    this.bottomBar,
    this.showBottomNav = true,
  });

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _navRoutes = ['/dashboard', '/applications', '/licenses', '/people'];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (var i = 0; i < _navRoutes.length; i++) {
      if (location.startsWith(_navRoutes[i])) return i;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _currentIndex(context);
    final showNav = showBottomNav && currentIndex >= 0;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: Text(title), actions: actions, bottom: bottom),
      drawer: const _AppDrawer(),
      body: SafeArea(
        child: bottomBar == null
            ? body
            : Column(
                children: [
                  Expanded(child: body),
                  bottomBar!,
                ],
              ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: showNav
          ? NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) {
                if (index == 4) {
                  _scaffoldKey.currentState?.openDrawer();
                  return;
                }
                HapticFeedback.selectionClick();
                context.go(_navRoutes[index]);
              },
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: 'الرئيسية'),
                NavigationDestination(
                    icon: Icon(Icons.description_outlined),
                    selectedIcon: Icon(Icons.description),
                    label: 'الطلبات'),
                NavigationDestination(
                    icon: Icon(Icons.badge_outlined),
                    selectedIcon: Icon(Icons.badge),
                    label: 'الرخص'),
                NavigationDestination(
                    icon: Icon(Icons.people_outline),
                    selectedIcon: Icon(Icons.people),
                    label: 'الأشخاص'),
                NavigationDestination(icon: Icon(Icons.menu), label: 'المزيد'),
              ],
            )
          : null,
    );
  }
}

/// Sticky action bar for detail/form screens. Pass it to
/// [AppScaffold.bottomBar]; it renders a blurred-surface footer that keeps
/// primary actions reachable without scrolling.
class AppBottomActionBar extends StatelessWidget {
  final List<Widget> children;
  const AppBottomActionBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.hairline)),
        boxShadow: AppShadows.e2,
      ),
      child: children.length == 1
          ? children.first
          : Row(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: children[i]),
                ],
              ],
            ),
    );
  }
}

class _AppDrawer extends ConsumerWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).valueOrNull;
    final location = GoRouterState.of(context).uri.toString();

    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.lg),
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    session?.fullName ?? 'المستخدم',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800),
                  ),
                  if (session != null)
                    Text('@${session.username}',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              children: [
                _DrawerItem(
                    icon: Icons.dashboard_outlined,
                    label: 'لوحة التحكم',
                    route: '/dashboard',
                    location: location),
                _DrawerItem(
                    icon: Icons.people_outline,
                    label: 'الأشخاص',
                    route: '/people',
                    location: location),
                _DrawerItem(
                    icon: Icons.description_outlined,
                    label: 'الطلبات',
                    route: '/applications',
                    location: location),
                _DrawerItem(
                    icon: Icons.badge_outlined,
                    label: 'الرخص',
                    route: '/licenses',
                    location: location),
                _DrawerItem(
                    icon: Icons.drive_eta_outlined,
                    label: 'السائقون',
                    route: '/drivers',
                    location: location),
                _DrawerItem(
                    icon: Icons.category_outlined,
                    label: 'فئات الرخص',
                    route: '/license-classes',
                    location: location),
                _DrawerItem(
                    icon: Icons.public,
                    label: 'الدول',
                    route: '/countries',
                    location: location),
                _DrawerItem(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'المستخدمون',
                    route: '/users',
                    location: location),
              ],
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('تسجيل الخروج',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.of(context).pop();
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String location;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final active =
        route == '/dashboard' ? location == route : location.startsWith(route);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        selected: active,
        selectedTileColor: AppColors.primaryContainer,
        selectedColor: AppColors.primary,
        iconColor: active ? AppColors.primary : AppColors.textSecondary,
        textColor: active ? AppColors.primary : AppColors.textPrimary,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        leading: Icon(icon),
        title: Text(label,
            style: TextStyle(
                fontWeight: active ? FontWeight.w700 : FontWeight.w600)),
        onTap: () {
          Navigator.of(context).pop();
          context.go(route);
        },
      ),
    );
  }
}
