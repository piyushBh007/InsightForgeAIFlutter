import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../state/navigation_provider.dart';

class ShellSidebar extends ConsumerWidget {
  const ShellSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(navigationProvider);

    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AppColors.backgroundSurface,
        border: Border(
          right: BorderSide(color: Color(0x1A00F0FF)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cyber Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Row(
              children: [
                const Icon(
                  Icons.bolt,
                  color: AppColors.neonCyan,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  'InsightForge AI',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                ),
              ],
            ),
          ),
          const Divider(),
          const SizedBox(height: 16),
          
          // Sidebar menu items
          _buildSidebarItem(
            context,
            ref,
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Overview',
            tab: DashboardTab.overview,
            currentActive: activeTab,
          ),
          const SizedBox(height: 8),
          _buildSidebarItem(
            context,
            ref,
            icon: Icons.psychology_outlined,
            activeIcon: Icons.psychology,
            label: 'AI Analytics',
            tab: DashboardTab.aiAnalytics,
            currentActive: activeTab,
          ),
          const SizedBox(height: 8),
          _buildSidebarItem(
            context,
            ref,
            icon: Icons.analytics_outlined,
            activeIcon: Icons.analytics,
            label: 'Reports',
            tab: DashboardTab.reports,
            currentActive: activeTab,
          ),

          const Spacer(),
          
          // Premium Version Banner
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: AppColors.darkCardGradient,
                border: Border.all(color: AppColors.electricBlue.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified, color: AppColors.neonCyan, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'ENTERPRISE PRO',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Futuristic AI cluster active. High accuracy matrix loaded.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required DashboardTab tab,
    required DashboardTab currentActive,
  }) {
    final isActive = tab == currentActive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () => ref.read(navigationProvider.notifier).setTab(tab),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: isActive
                ? LinearGradient(
                    colors: [
                      AppColors.neonCyan.withOpacity(0.15),
                      AppColors.electricBlue.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: isActive
                ? Border.all(color: AppColors.neonCyan.withOpacity(0.3))
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? AppColors.neonCyan : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
              ),
              if (isActive) ...[
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.neonCyan,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonCyan,
                        blurRadius: 4,
                      )
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
