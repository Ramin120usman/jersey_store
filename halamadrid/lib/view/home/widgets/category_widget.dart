
import 'package:flutter/material.dart';

class CategoryWidget extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback? onTap; 

  const CategoryWidget({
    super.key,
    required this.text,
    required this.selected,
    this.onTap, 
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector( 
      onTap: onTap, 
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0B3D91) : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}