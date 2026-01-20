import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Increase this height so the FAB has room to "float" above the white bar
    return SizedBox(
      height: 100, 
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none, // Allows FAB to sit outside the box if needed
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 70, // Height of the white bar
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(Icons.home_outlined, "Home", 0),
                  _buildNavItem(Icons.calendar_today_outlined, "Calendar", 1),
                  const SizedBox(width: 72), 
                  _buildNavItem(Icons.category_sharp, "Category", 2),
                  _buildNavItem(Icons.settings, "Settings", 3),
                ],
              ),
            ),
          ),
          Positioned(
            // Positioned higher than the white bar to create the "under" effect
            bottom: 35, 
            child: GestureDetector( // Use GestureDetector to avoid square splash
              onTap: () => onTap(4),
              child: Container(
                height: 65,
                width: 65,
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 36),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final bool isActive = currentIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onTap(index),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 26,
              color: isActive ? Colors.blueAccent : Colors.grey,
            ),
            const SizedBox(height: 4),
            // Text(
            //   label,
            //   style: TextStyle(
            //     fontSize: 11,
            //     color: isActive ? const Color(0xFF9C27B0) : Colors.grey,
            //     fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            //   ),
            // ),
            // Underline only for normal tabs (never for FAB)
            if (isActive && index != 4)
              Container(
                margin: const EdgeInsets.only(top: 6),
                height: 3,
                width: 24,
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  borderRadius: BorderRadius.all(Radius.circular(1.5)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}