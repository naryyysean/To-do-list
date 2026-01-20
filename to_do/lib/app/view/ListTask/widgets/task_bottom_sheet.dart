import 'package:flutter/material.dart';
import 'package:to_do/app/model/task_model.dart';
import 'package:to_do/app/controller/task_controller.dart';
import 'package:to_do/app/view/CreateTask.dart';
// These are the missing imports causing your error:
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'status_action_tile.dart';

class TaskBottomSheet extends StatelessWidget {
  final Task task;
  final TaskController taskController;
  final VoidCallback onRefresh;

  const TaskBottomSheet({
    Key? key,
    required this.task,
    required this.taskController,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 25),
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
          ),
          
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF4776E6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.settings_suggest_rounded, color: Color(0xFF4776E6)),
              ),
              const SizedBox(width: 15),
              const Text("Task Actions", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 25),
          
          // Action: Mark Completed
          StatusActionTile(
            title: "Mark as Completed",
            subtitle: "Move task to finished list",
            icon: Icons.check_circle_outline_rounded,
            color: Colors.green,
            onTap: () async {
              bool success = await taskController.updateTaskStatus(task.id, 1);
              if (success && context.mounted) {
                Navigator.pop(context);
                onRefresh();
                showTopSnackBar(
                  Overlay.of(context),
                  const CustomSnackBar.success(message: "Task completed successfully!"),
                );
              }
            },
          ),
          
          // Action: Edit
          StatusActionTile(
            title: "Edit Details",
            subtitle: "Change title or date",
            icon: Icons.edit_note_rounded,
            color: const Color(0xFF4776E6),
            onTap: () async {
              Navigator.pop(context); // Close the bottom sheet first
              
              // Navigate to Edit Screen and wait for a result
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateTask(task: task),
                ),
              );

              // If the task was updated successfully, refresh the main list
              if (result == true) {
                onRefresh();
              }
            },
          ),
          
          const Divider(height: 30),
          
          // Action: Delete
          StatusActionTile(
            title: "Delete Task",
            subtitle: "Remove this task forever",
            icon: Icons.delete_outline_rounded,
            color: Colors.redAccent,
            onTap: () async {
              final confirm = await _showModernDeleteDialog(context);

              if (confirm == true) {
                bool success = await taskController.deleteTask(task.id);

                if (success && context.mounted) {
                  Navigator.pop(context); // close bottom sheet
                  onRefresh();            // refresh list
                  
                  showTopSnackBar(
                    Overlay.of(context),
                    const CustomSnackBar.success(message: "Task deleted successfully"),
                  );
                } else if (context.mounted) {
                  showTopSnackBar(
                    Overlay.of(context),
                    const CustomSnackBar.error(message: "Failed to delete task"),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // Modern Styled Dialog
  Future<bool?> _showModernDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red[50], shape: BoxShape.circle),
                child: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 40),
              ),
              const SizedBox(height: 20),
              const Text("Delete Task?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                "This action is permanent and cannot be undone.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text("Cancel", style: TextStyle(color: Colors.grey[700])),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Delete"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}