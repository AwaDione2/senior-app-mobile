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
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
          child: Row(
            children: [
              _NavItem(
                iconOutlined: Icons.home_outlined,
                iconFilled: Icons.home,
                label: 'Accueil',
                isOn: current == AppTab.home,
                onTap: () => _go(context, AppTab.home),
              ),
              _NavItem(
                iconOutlined: Icons.calendar_today_outlined,
                iconFilled: Icons.calendar_today,
                label: 'Activités',
                isOn: current == AppTab.activities,
                onTap: () => _go(context, AppTab.activities),
              ),
              _NavItem(
                // Same bubble-with-tail glyph WhatsApp uses for its own
                // "Discussions" tab — matches the approved canvas exactly.
                iconOutlined: Icons.chat_bubble_outline,
                iconFilled: Icons.chat_bubble,
                label: 'Forum',
                isOn: current == AppTab.groups,
                onTap: () => _go(context, AppTab.groups),
              ),
              _NavItem(
                iconOutlined: Icons.person_outline,
                iconFilled: Icons.person,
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
    required this.iconOutlined,
    required this.iconFilled,
    required this.label,
    required this.isOn,
    required this.onTap,
  });

  final IconData iconOutlined;
  final IconData iconFilled;
  final String label;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? AppColors.ink : AppColors.mutedText;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isOn ? AppColors.surfaceMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isOn ? iconFilled : iconOutlined, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isOn ? FontWeight.w700 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
