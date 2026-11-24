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
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  /// Optional per-option icon (see interests_screen.dart's `_interestIcon`) —
  /// a quick visual anchor so each choice reads at a glance, not just by
  /// its word, on a grid this dense.
  final IconData? Function(String option)? iconFor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isOn = selected.contains(option);
        final icon = iconFor?.call(option);
        final color = isOn ? Colors.white : const Color(0xFF3A443E);
        return FilterChip(
          avatar: icon != null ? Icon(icon, size: 17, color: color) : null,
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
