import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget { // create this for call to use other where
  final String title;
  final bool isfocuse;

  const CategoryCard({
    super.key,
    required this.title,
    this.isfocuse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Container(
        decoration: BoxDecoration(
          color: isfocuse
              ? Colors.blue
              : const Color.fromARGB(223, 245, 236, 236),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            color: isfocuse
                ? Colors.white // focused text color
                : Colors.grey, // normal text color
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
