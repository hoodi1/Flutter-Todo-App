import 'package:flutter/material.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/pages/login_page.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/services/todo_service.dart';
import 'package:todo_app/utils/todo_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.userEmail});

  final String userEmail;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController();
  List<Todo> toDoList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await TodoService.instance.loadTodos(widget.userEmail);
    if (!mounted) return;
    setState(() {
      toDoList = todos;
      _loading = false;
    });
  }

  Future<void> _persistTodos() async {
    await TodoService.instance.saveTodos(widget.userEmail, toDoList);
  }

  void checkBoxChanged(int index) {
    setState(() {
      toDoList[index].completed = !toDoList[index].completed;
    });
    _persistTodos();
  }

  void saveNewTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      toDoList.add(Todo(id: DateTime.now().microsecondsSinceEpoch.toString(), name: text));
      _controller.clear();
    });
    _persistTodos();
  }

  void deleteTask(int index) {
    setState(() {
      toDoList.removeAt(index);
    });
    _persistTodos();
  }

  Future<void> _logout() async {
    await AuthService.instance.logOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade300,
      appBar: AppBar(
        title: const Text('Simple Todo App'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : ListView.builder(
              itemCount: toDoList.length,
              itemBuilder: (context, index) {
                return TodoList(
                  taskName: toDoList[index].name,
                  taskCompleted: toDoList[index].completed,
                  onChanged: (value) => checkBoxChanged(index),
                  deleteFunction: (context) => deleteTask(index),
                );
              },
            ),
      floatingActionButton: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Add new todo task!',
                  filled: true,
                  fillColor: Colors.deepPurple.shade200,
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ),
          FloatingActionButton(
            onPressed: saveNewTask,
            child: Icon(Icons.add)
          ),
        ],
      ),
    );
  }
}
