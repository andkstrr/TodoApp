import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/task_model.dart';

class ApiServices {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BASE_URL'] ?? 'http://localhost::8000/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  // GET /api/tasks
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final response = await _dio.get('/tasks');

      if (response.statusCode == 200) {
        final List data = response.data['data'];

        return data.map((json) => TaskModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error to get tasks: $e');
    }
  }

  // POST /api/tasks
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final response = await _dio.post('/tasks', data: task.toJson());

      if (response.statusCode == 201 || response.statusCode == 200) {
        return TaskModel.fromJson(response.data['data']);
      }
      throw Exception('Failed to create task');
    } catch (e) {
      throw Exception('Error to create task: $e');
    }
  }

  // GET /api/tasks/{id}
  Future<TaskModel> getTaskById(int id) async {
    try {
      final response = await _dio.get('/tasks/$id');

      if (response.statusCode == 200) {
        return TaskModel.fromJson(response.data['data']);
      }
      throw Exception('Failed to get task');
    } catch (e) {
      throw Exception('Error to get task: $e');
    }
  }

  // PUT /api/tasks/{id}
  Future<TaskModel> updateTask(int id, TaskModel task) async {
    try {
      final response = await _dio.put(
        '/tasks/$id',
        data: task.toJson(),
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200) {
        return TaskModel.fromJson(response.data['data']);
      }
      throw Exception('Failed to update task');
    } catch (e) {
      throw Exception('Error to get task: $e');
    }
  }

  // DELETE /api/tasks/{id}
  Future<void> deleteTask(int id) async {
    try {
      await _dio.delete('/tasks/$id');
    } catch (e) {
      throw Exception('Error to delete task: $e');
    }
  }

  // GET /api/tasks/count
  Future<Map<String, int>> getTaskCounts() async {
    try {
      final response = await _dio.get('/tasks/count');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;

        return {
          'pending': data['pending'] ?? 0,
          'in_progress': data['in_progress'] ?? 0,
          'done': data['done'] ?? 0,
        };
      }

      return {'pending': 0, 'in_progress': 0, 'done': 0};
    } catch (e) {
      throw Exception('Error to get task counts: $e');
    }
  }
}
