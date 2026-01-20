import 'package:flutter/material.dart';

class DateCard extends StatelessWidget {
  final String month;
  final String day;
  final String weekday;
  final double borderRadius;
  final bool? isfocuse;

  const DateCard({
    super.key,
    required this.month,
    required this.day,
    required this.weekday,
    this.borderRadius = 12,
    this.isfocuse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isfocuse!
              ? Colors.blue
              : const Color.fromARGB(223, 245, 236, 236),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Column(
          // mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              month,
              style: TextStyle(
                fontSize: 14,
                color: isfocuse! ? Colors.white : Colors.grey,
              ),
            ),

            Text(
              day,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: isfocuse! ? Colors.white : Colors.black,
              ),
            ),

            Text(
              weekday,
              style: TextStyle(
                fontSize: 14,
                color: isfocuse! ? Colors.white : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
