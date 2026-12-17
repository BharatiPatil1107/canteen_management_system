import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';

class NavDestinationItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;

  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });
}

class AdaptiveScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<NavDestinationItem> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? sidebarHeader;
  final Widget? sidebarFooter;

  const AdaptiveScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.sidebarHeader,
    this.sidebarFooter,
  });

  Widget _buildIcon(IconData icon, int badgeCount) {
    if (badgeCount <= 0) return Icon(icon);
    return Badge(
      label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceType = Responsive.deviceType(context);

    if (deviceType == DeviceType.mobile) {
      // BottomNavigationBar supports up to 5 items comfortably; if more, use Drawer + primary 4-5
      final useBottomNav = destinations.length <= 5;
      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          actions: actions,
        ),
        drawer: useBottomNav
            ? null
            : Drawer(
                child: SafeArea(
                  child: Column(
                    children: [
                      if (sidebarHeader != null) sidebarHeader!,
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          itemCount: destinations.length,
                          itemBuilder: (context, index) {
                            final item = destinations[index];
                            final selected = index == selectedIndex;
                            return ListTile(
                              selected: selected,
                              selectedTileColor: AppColors.primaryLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              leading: _buildIcon(
                                selected ? item.selectedIcon : item.icon,
                                item.badgeCount,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                onDestinationSelected(index);
                              },
                            );
                          },
                        ),
                      ),
                      if (sidebarFooter != null) sidebarFooter!,
                    ],
                  ),
                ),
              ),
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: useBottomNav
            ? NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.primaryLight,
                destinations: destinations
                    .map(
                      (d) => NavigationDestination(
                        icon: _buildIcon(d.icon, d.badgeCount),
                        selectedIcon: _buildIcon(d.selectedIcon, d.badgeCount),
                        label: d.label,
                      ),
                    )
                    .toList(),
              )
            : null,
      );
    }

    if (deviceType == DeviceType.tablet) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: actions,
        ),
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.primaryLight,
              leading: sidebarHeader,
              trailing: sidebarFooter,
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: _buildIcon(d.icon, d.badgeCount),
                      selectedIcon: _buildIcon(d.selectedIcon, d.badgeCount),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxWidth: AppConstants.maxContentWidth),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Desktop layout: persistent sidebar + top bar
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Row(
        children: [
          Container(
            width: 256,
            color: AppColors.surface,
            child: Column(
              children: [
                if (sidebarHeader != null) sidebarHeader!,
                const Divider(),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: destinations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = destinations[index];
                      final selected = index == selectedIndex;
                      return Material(
                        color: selected
                            ? AppColors.primaryLight
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => onDestinationSelected(index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? item.selectedIcon : item.icon,
                                  size: 20,
                                  color: selected
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.primaryDark
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (item.badgeCount > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${item.badgeCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (sidebarFooter != null) ...[
                  const Divider(),
                  sidebarFooter!,
                ],
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      bottom: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (actions != null) ...actions!,
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                          maxWidth: AppConstants.maxContentWidth),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
