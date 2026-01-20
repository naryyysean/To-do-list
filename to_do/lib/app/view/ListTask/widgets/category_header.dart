import 'package:flutter/material.dart';
import 'package:to_do/app/widget/Category_card.dart';

class CategoryHeader extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryHeader({
    Key? key,
    required this.selectedCategory,
    required this.onCategorySelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> statusFilters = ["All", "In Progress", "Completed"];

    return Container(
      height: 70,
      color: const Color(0xFFF8F9FE),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: statusFilters.map((title) {
            final bool isSelected = selectedCategory == title;

            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => onCategorySelected(title),
                child: CategoryCard(
                  title: title,
                  isfocuse: isSelected,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
