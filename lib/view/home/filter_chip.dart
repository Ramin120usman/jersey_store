import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_constants.dart' as HomeColors;

class FilterChipWidget extends StatelessWidget {
  final String label;
  final String group;
  final Function(String) onSelect;

  const FilterChipWidget({
    super.key,
    required this.label,
    required this.group,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    bool isSelected = label == group;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (s) => onSelect(s ? label : ""),
        selectedColor: HomeColors.accentGold,
        backgroundColor: HomeColors.cardDark2,
        labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white70),
      ),
    );
  }
}