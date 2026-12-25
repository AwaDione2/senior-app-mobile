import 'package:flutter/material.dart';
import '../theme.dart';

/// Multi-select pill group — same look as [ChipSelector] but toggles
/// membership in a set instead of picking one value.
class MultiChipSelector extends StatelessWidget {
  const MultiChipSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.iconFor,
    this.imageFor,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  /// Optional per-option icon (see interests_screen.dart's `_interestIcon`) —
  /// a quick visual anchor so each choice reads at a glance, not just by
  /// its word, on a grid this dense. Used as-is when [imageFor] has nothing
  /// for that option, and as the fallback if the photo fails to load.
  final IconData? Function(String option)? iconFor;

  /// Optional per-option photo (the same one shown on the home screen's
  /// content cards, see category_images.dart) — a real picture reads faster
  /// than an icon for this audience, per direct feedback (2026-12).
  final String? Function(String option)? imageFor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isOn = selected.contains(option);
        final icon = iconFor?.call(option);
        final imageUrl = imageFor?.call(option);
        final color = isOn ? Colors.white : AppColors.ink;
        final fallbackIcon = icon != null ? Icon(icon, size: 17, color: color) : null;
        final avatar = imageUrl != null
            ? ClipOval(
                child: Image.network(
                  imageUrl,
                  width: 22,
                  height: 22,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallbackIcon ?? const SizedBox.shrink(),
                ),
              )
            : fallbackIcon;
        return FilterChip(
          avatar: avatar,
          label: Text(option),
          selected: isOn,
          onSelected: (_) => onToggle(option),
          showCheckmark: false,
          backgroundColor: AppColors.surface,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(color: color, fontWeight: FontWeight.w500),
          side: BorderSide(color: isOn ? AppColors.primary : AppColors.border),
          shape: const StadiumBorder(),
        );
      }).toList(),
    );
  }
}
