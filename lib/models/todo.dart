class Todo {
  final String id;
  String name;
  bool completed;

  Todo({required this.id, required this.name, this.completed = false});

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as String,
        name: json['name'] as String,
        completed: json['completed'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'completed': completed,
      };
}
