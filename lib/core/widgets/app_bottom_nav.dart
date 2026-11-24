import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

enum AppTab { home, groups, activities, profile }

/// The 4-tab bar on Accueil / Activités / Forum / Profil. "Groupes"
/// maps to /forum (the community/peer-exchange screen).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current});

  final AppTab current;

  void _go(BuildContext context, AppTab tab) {
    switch (tab) {
      case AppTab.home:
        context.go('/home');
      case AppTab.activities:
        context.go('/activities');
      case AppTab.groups:
        context.go('/forum');
      case AppTab.profile:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderStrong)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Accueil',
                isOn: current == AppTab.home,
                onTap: () => _go(context, AppTab.home),
              ),
              _NavItem(
                icon: Icons.groups_outlined,
                label: 'Groupes',
                isOn: current == AppTab.groups,
                onTap: () => _go(context, AppTab.groups),
              ),
              _NavItem(
                icon: Icons.calendar_today_outlined,
                label: 'Activités',
                isOn: current == AppTab.activities,
                onTap: () => _go(context, AppTab.activities),
              ),
              _NavItem(
                icon: Icons.person_outline,
                label: 'Profil',
                isOn: current == AppTab.profile,
                onTap: () => _go(context, AppTab.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isOn,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? AppColors.primary : AppColors.mutedText;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }
}
