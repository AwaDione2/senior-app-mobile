import 'package:flutter/material.dart';
import '../theme.dart';

/// Single-select pill group — matches the `.chip` / `.chip-on` style used
/// throughout the mockups (profession, tranche d'âge, centres d'intérêt…).
class ChipSelector extends StatelessWidget {
  const ChipSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isOn = option == selected;
        return ChoiceChip(
          label: Text(option),
          selected: isOn,
          onSelected: (_) => onSelected(option),
          showCheckmark: false,
          backgroundColor: AppColors.surface,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: isOn ? Colors.white : const Color(0xFF3A443E),
            fontWeight: FontWeight.w500,
          ),
          side: BorderSide(color: isOn ? AppColors.primary : AppColors.border),
          shape: const StadiumBorder(),
        );
      }).toList(),
    );
  }
}
