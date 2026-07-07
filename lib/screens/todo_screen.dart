// lib/screens/todo_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/todo_service.dart';

class TodoList extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const TodoList({super.key, this.isDark = false, required this.onThemeChanged});

  @override
  State<TodoList> createState() => TodoListState();
}

class TodoListState extends State<TodoList> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _editController = TextEditingController();

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // CREATE
  void _addTodo() async {
    if (_controller.text.trim().isNotEmpty) {
      try {
        await TodoService.addTodo(_controller.text.trim());

        if (!mounted) return;
        _controller.clear();
        _showSnackBar('Todo added successfully!');
      } catch (e) {
        _showSnackBar('Error adding todo: $e');
      }
    }
  }

  // UPDATE - toggle completion
  void _toggleTodo(String id, bool currentStatus) async {
    try {
      await TodoService.toggleTodo(id, currentStatus);
    } catch (e) {
      _showSnackBar('Error updating todo: $e');
    }
  }

  // DELETE
  void _deleteTodo(String id) async {
    try {
      await TodoService.deleteTodo(id);

      _showSnackBar('Todo deleted!');
    } catch (e) {
      _showSnackBar('Error deleting todo: $e');
    }
  }

  // UPDATE - edit text
  void _editTodo(DocumentSnapshot todo) {
    _editController.text = todo['task'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Todo'),
        content: TextField(
          controller: _editController,
          decoration: InputDecoration(hintText: 'Enter new task'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (_editController.text.trim().isNotEmpty) {
                try {
                  final navigator = Navigator.of(context);

                  await TodoService.updateTodo(
                      todo.id, _editController.text.trim());

                  if (!mounted) return;
                  navigator.pop();
                  _showSnackBar('Todo updated!');
                } catch (e) {
                  _showSnackBar('Error updating todo: $e');
                }
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  // BONUS - clear all completed
  void _deleteCompletedTodos() async {
    try {
      await TodoService.deleteCompletedTodos();

      _showSnackBar('Completed todos cleared!');
    } catch (e) {
      _showSnackBar('Error clearing completed todos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Firestore Todo App'),
        actions: [
          Row(
            children: [
              Icon(Icons.brightness_6),
              Switch(
                value: widget.isDark,
                onChanged: (val) {
                  widget.onThemeChanged(val);
                },
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: _deleteCompletedTodos,
            tooltip: 'Clear Completed',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Enter new task',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addTodo(),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTodo,
                  child: Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: TodoService.getTodosStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final todos = snapshot.data!.docs;

                if (todos.isEmpty) {
                  return Center(
                    child: Text('No todos yet! Add a new todo to get started.'),
                  );
                }

                return ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: Checkbox(
                          value: todo['completed'] ?? false,
                          onChanged: (_) =>
                              _toggleTodo(todo.id, todo['completed'] ?? false),
                        ),
                        title: Text(
                          todo['task'],
                          style: TextStyle(
                            decoration: (todo['completed'] ?? false)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editTodo(todo),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteTodo(todo.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
