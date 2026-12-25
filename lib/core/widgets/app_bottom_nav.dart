import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

enum AppTab { home, groups, activities, help }

/// The 4-tab bar on Accueil / Activités / Discuter / Aide. "Groups" maps
/// to /forum (the community/peer-exchange screen, labeled "Discuter").
/// Profil is no longer a tab — it's reached from the icon on Accueil's
/// header — so [current] is nullable: pass null to highlight nothing
/// (external UX review, 2026-12: free up a tab for "Aide", keep the bar
/// 4-wide but ready to grow to 5 once Espace Famille ships).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, this.current});

  final AppTab? current;

  void _go(BuildContext context, AppTab tab) {
    switch (tab) {
      case AppTab.home:
        context.go('/home');
      case AppTab.activities:
        context.go('/activities');
      case AppTab.groups:
        context.go('/forum');
      case AppTab.help:
        context.go('/aide');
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
                // "Forum" parlait peu aux seniors ; "Grand-Place" reprend
                // le nom déjà utilisé pour cet espace d'échange dans la
                // stratégie produit (revue UX externe, 2026-12).
                label: 'Grand-Place',
                isOn: current == AppTab.groups,
                onTap: () => _go(context, AppTab.groups),
              ),
              _NavItem(
                iconOutlined: Icons.help_outline,
                iconFilled: Icons.help,
                label: 'Aide',
                isOn: current == AppTab.help,
                onTap: () => _go(context, AppTab.help),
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
    // The active tab used to turn solid black (AppColors.ink) — a third
    // color (after the green CTA and the violet activity icon) fighting
    // for attention on screen. One action color now: the active state
    // reuses the same green as every button/link (external UX review,
    // 2026-12).
    final color = isOn ? AppColors.primary : AppColors.mutedText;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            // Un fond teinté (pas juste un gris à peine différent du
            // fond) pour que l'onglet actif se distingue vraiment au
            // premier coup d'œil (revue UX, 2026-12 : "rendre l'onglet
            // actif encore plus distinct").
            color: isOn ? AppColors.tagBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isOn ? iconFilled : iconOutlined, size: 22, color: color),
              const SizedBox(height: 3),
              // Scales down instead of wrapping/clipping on a 4-wide bar —
              // the reviewer's 18px legibility target as the ideal size,
              // shrunk only as far as "Activités" actually needs.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isOn ? FontWeight.w700 : FontWeight.w400,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
