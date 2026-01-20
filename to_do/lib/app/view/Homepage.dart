import 'package:flutter/material.dart';
import 'package:to_do/app/view/CalendarScreen.dart';
import 'package:to_do/app/view/CreateTask.dart';
import 'package:to_do/app/view/ListTask/list_task_view.dart';
import 'package:to_do/app/view/category_screen.dart';
import 'package:to_do/app/widget/CustomBottomNavBar.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  // 1. Keep track of the current index locally
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 250, 248, 248),
      extendBody: true,
      // 2. You might eventually want a PageView or indexed stack here
      body: const ListTask(), 

      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => _handleNavTap(index),
      ),
    );
  }

  void _handleNavTap(int index) async {
    // If tapping the current active tab, do nothing
    if (index == _currentIndex && index != 4) return;

    switch (index) {
      case 0: // Home
        setState(() => _currentIndex = 0);
        break;

      case 1: // Calendar
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CalendarScreen()),
        );
        break;

      case 2: // Category
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CategoryScreen()),
        );
        break;

      case 3: // Settings (Assuming index 3 is settings based on your NavBar)
        // Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        break;

      case 4: // Floating Action Button (Create Task)
        // We 'await' the result. If CreateTask returns 'true', we refresh the home list.
        final bool? refresh = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const CreateTask()),
        );
        
        if (refresh == true) {
          setState(() {}); // Trigger rebuild to refresh the ListTask()
        }
        break;
    }
  }
}