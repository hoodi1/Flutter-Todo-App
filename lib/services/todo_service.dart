import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/models/todo.dart';

class TodoService {
  TodoService._();
  static final TodoService instance = TodoService._();

  String _keyFor(String email) => 'todo_app_todos_$email';

  Future<List<Todo>> loadTodos(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(email));
    if (raw == null) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((item) => Todo.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveTodos(String email, List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(todos.map((todo) => todo.toJson()).toList());
    await prefs.setString(_keyFor(email), encoded);
  }
}
