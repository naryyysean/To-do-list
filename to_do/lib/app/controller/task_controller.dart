import '../model/task_model.dart';
import '../utils/api_service.dart';

class TaskController {
  Future<List<Task>> fetchTasks({String? startDate, String? status}) async {
    final params = <String>[];
    if (startDate != null) params.add('start_date=$startDate');
    if (status != null) params.add('status=$status');

    final endpoint = params.isEmpty ? 'tasks' : 'tasks?${params.join('&')}';
    final data = await ApiService.get(endpoint);
    return data.map<Task>((json) => Task.fromJson(json)).toList();
  }

  Future<Task> createTask(Map<String, dynamic> body) async {
    final data = await ApiService.post('create/tasks', body);
    final taskData = data['data'] ?? data;
    return Task.fromJson(taskData);
  }

  // Updated generic update method for Task details
  Future<bool> updateTask(int taskId, Map<String, dynamic> body) async {
    try {
      final response = await ApiService.post('update/tasks/$taskId', body);
      // Validates success based on common API response patterns
      return response != null && (response['status'] == 'OK' || response['status_code'] == 200 || response['message'] != null);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateTaskStatus(int taskId, dynamic newStatus) async {
    try {
      final response = await ApiService.post(
        'update-status/tasks/$taskId', 
        {'status': newStatus.toString()},
      );
      return response != null && (response['status'] == 'OK' || response['status_code'] == 200);
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      await ApiService.post('delete/tasks/$taskId', {});
      return true;
    } catch (e) {
      return false;
    }
  }
}