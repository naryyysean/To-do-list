import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:to_do/app/controller/task_controller.dart';
import 'package:to_do/app/model/task_model.dart';
import 'package:to_do/app/widget/TodoCard.dart';

// Import local widgets 
import 'widgets/modern_app_bar.dart';
import 'widgets/category_header.dart';
import 'widgets/task_bottom_sheet.dart';

class ListTask extends StatefulWidget {
  const ListTask({Key? key}) : super(key: key);

  @override
  State<ListTask> createState() => _ListTaskState();
}

class _ListTaskState extends State<ListTask> {
  late Future<List<Task>> futureTasks;
  final TaskController _taskController = TaskController();
  final TextEditingController _searchController = TextEditingController();
  String selectedCategoryTitle = "All";

  @override
  void initState() {
    super.initState();
    _refreshTasks();
  }

  void _refreshTasks() {
    setState(() {
      futureTasks = _taskController.fetchTasks(
        status: _getStatusFromTitle(selectedCategoryTitle),
      );
    });
  }

  String? _getStatusFromTitle(String title) {
    switch (title) {
      case "In Progress":
        return "0";
      case "Completed":
        return "1";
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),

      // ✅ NORMAL APPBAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF8F9FE),
        title: const Text(
          "Daily Tasks",
          style: TextStyle(
            color: Color(0xFF1D1D1F),
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async => _refreshTasks(),
        color: const Color(0xFF4776E6),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 120),
          children: [

            // 🔍 SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search your tasks...",
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 📌 CATEGORY HEADER
            CategoryHeader(
              selectedCategory: selectedCategoryTitle,
              onCategorySelected: (title) {
                setState(() => selectedCategoryTitle = title);
                _refreshTasks();
              },
            ),

            const SizedBox(height: 10),

            // 📋 TASK LIST
            _buildTaskList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return FutureBuilder<List<Task>>(
      future: futureTasks,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildTaskSkeleton();
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(top: 100),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.cloud_off, size: 60, color: Colors.red[200]),
                  const SizedBox(height: 16),
                  const Text("Failed to load tasks"),
                  TextButton(onPressed: _refreshTasks, child: const Text("Retry"))
                ],
              ),
            ),
          );
        }

        final tasks = snapshot.data ?? [];
        final query = _searchController.text.toLowerCase();
        final filteredTasks =
            tasks.where((t) => t.title.toLowerCase().contains(query)).toList();

        if (filteredTasks.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.assignment_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "No $selectedCategoryTitle tasks found",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: filteredTasks.map((task) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: GestureDetector(
                onTap: () => _openTaskOptions(task),
                child: Todocard(
                  title: task.title,
                  subtitle: task.categoryTitle ?? "General",
                  start: task.startDate,
                  end: task.endDate,
                  status: task.status,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTaskSkeleton() {
    return Column(
      children: List.generate(
        5,
        (_) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 85,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openTaskOptions(Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskBottomSheet(
        task: task,
        taskController: _taskController,
        onRefresh: _refreshTasks,
      ),
    );
  }
}
