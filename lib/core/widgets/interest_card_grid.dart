import 'package:flutter/material.dart';
import '../theme.dart';

/// Replaces the small pill chips on the onboarding "Centres d'intérêt"
/// screen with a 2-column grid of full-photo cards (title + subtitle over
/// a gradient, like a TikTok/Instagram category picker) — direct feedback
/// (2026-12): a senior recognizes a big photo faster than a tiny icon in a
/// pill, and the card itself is a much larger, easier touch target.
class InterestCardGrid extends StatelessWidget {
  const InterestCardGrid({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.iconFor,
    this.imageFor,
    this.subtitleFor,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final IconData? Function(String option)? iconFor;
  final String? Function(String option)? imageFor;
  final String? Function(String option)? subtitleFor;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, i) {
        final option = options[i];
        return _InterestCard(
          label: option,
          subtitle: subtitleFor?.call(option),
          imageUrl: imageFor?.call(option),
          icon: iconFor?.call(option),
          isOn: selected.contains(option),
          onTap: () => onToggle(option),
        );
      },
    );
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.label,
    required this.subtitle,
    required this.imageUrl,
    required this.icon,
    required this.isOn,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final String? imageUrl;
  final IconData? icon;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isOn,
      label: subtitle == null ? label : '$label, $subtitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isOn ? AppColors.primary : Colors.transparent,
                width: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl != null)
                    Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _FallbackTile(icon: icon),
                    )
                  else
                    _FallbackTile(icon: icon),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isOn)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown for an option with no photo yet (Spiritualité, Bénévolat, Jeux de
/// réflexion, Autre) — same icon-on-tint treatment used elsewhere in the
/// app rather than a broken image.
class _FallbackTile extends StatelessWidget {
  const _FallbackTile({required this.icon});
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(icon ?? Icons.category_outlined, size: 40, color: AppColors.mutedText),
      ),
    );
  }
}
