import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/api_services.dart';

class TaskProvider extends ChangeNotifier {
  final ApiServices _apiServices = ApiServices();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String _errorMessage = '';

  TaskModel? _selectedTask;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // getter for selectedTask
  TaskModel? get selectedTask => _selectedTask;

  // GET /api/tasks
  Future<void> fetchTasks() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _tasks = await _apiServices.getAllTasks();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // POST /api/tasks
  Future<bool> addTask(TaskModel newTask) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      TaskModel createdTask = await _apiServices.createTask(newTask);
      _tasks.insert(0, createdTask);

      await fetchTaskCounts();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // GET /api/tasks/:id
  Future<void> showTask(int id) async {
    _isLoading = true;
    _errorMessage = '';
    _selectedTask = null;
    notifyListeners();

    try {
      _selectedTask = await _apiServices.getTaskById(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // PUT /api/tasks/:id
  Future<bool> updateTask(int id, TaskModel updatedTask) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      TaskModel result = await _apiServices.updateTask(id, updatedTask);

      int index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = result;
      }

      _selectedTask = result;

      await fetchTaskCounts();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // DELETE /api/tasks/:id
  Future<void> deleteTask(int id) async {
    try {
      await _apiServices.deleteTask(id);
      _tasks.removeWhere((task) => task.id == id);
      
      await fetchTaskCounts();

      notifyListeners();
    } catch (e) {
      throw Exception('Error to delete task: $e');
    }
  }

  // GET /api/tasks/count
  Map<String, int> _taskCounts = {'pending': 0, 'in_progress': 0, 'done': 0};
  Map<String, int> get taskCounts => _taskCounts;

  Future<void> fetchTaskCounts() async {
    try {
      _taskCounts = await _apiServices.getTaskCounts();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
