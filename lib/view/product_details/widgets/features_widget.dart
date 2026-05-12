import 'package:flutter/material.dart';

class FeaturesWidget
    extends StatelessWidget {
  final List<String> features;

  const FeaturesWidget({
    super.key,
    required this.features,
  });

  static const Color goldAccent =
      Color(0xFFD4AF37);

  static const Color textMuted =
      Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: features.map((feature) {
        return Padding(
          padding:
              const EdgeInsets.only(
            bottom: 12,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check,
                color: goldAccent,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  feature,
                  style: const TextStyle(
                    color: textMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}