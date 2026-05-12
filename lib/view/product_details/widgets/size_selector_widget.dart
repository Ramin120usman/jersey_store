import 'package:flutter/material.dart';

class SizeSelectorWidget
    extends StatelessWidget {
  final List<String> sizes;
  final String selectedSize;
  final Function(String)
      onSizeSelected;

  const SizeSelectorWidget({
    super.key,
    required this.sizes,
    required this.selectedSize,
    required this.onSizeSelected,
  });

  static const Color cardDark =
      Color(0xFF1C1C1E);

  static const Color accentRed =
      Color(0xFFE30613);

  static const Color textWhite =
      Colors.white;

  static const Color textMuted =
      Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: sizes.map((size) {
        final isSelected =
            selectedSize == size;

        return GestureDetector(
          onTap: () {
            onSizeSelected(size);
          },
          child: Container(
            margin:
                const EdgeInsets.only(
              right: 12,
            ),
            padding:
                const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? accentRed
                  : cardDark,
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
              border: isSelected
                  ? null
                  : Border.all(
                      color: textMuted
                          .withOpacity(
                        0.3,
                      ),
                    ),
            ),
            child: Text(
              size,
              style: TextStyle(
                color: textWhite,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}