import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';


class ToDoScreen extends StatefulWidget {
  const ToDoScreen({super.key});

  @override
  State<ToDoScreen> createState() => _ToDoScreenState();
}

class _ToDoScreenState extends State<ToDoScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _taskController = TextEditingController();
  List<TaskModel> _tasks = [];
  String _filter = "All";

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('tasks');
    if (saved != null) {
      setState(() {
        _tasks = (json.decode(saved) as List)
            .map((t) => TaskModel.fromJson(t))
            .toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'tasks', json.encode(_tasks.map((t) => t.toJson()).toList()));
  }

  void _addTask() {
    if (_taskController.text.isEmpty) return;
    setState(() {
      _tasks.add(TaskModel(title: _taskController.text));
      _taskController.clear();
    });
    _saveTasks();
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index].isDone = !_tasks[index].isDone;
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  List<TaskModel> get _filteredTasks {
    if (_filter == "Completed") {
      return _tasks.where((t) => t.isDone).toList();
    } else if (_filter == "Pending") {
      return _tasks.where((t) => !t.isDone).toList();
    }
    return _tasks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f8ff),
      appBar: AppBar(
        title: const Text("My To-Do List"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _filter = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: "All", child: Text("All")),
              PopupMenuItem(value: "Completed", child: Text("Completed")),
              PopupMenuItem(value: "Pending", child: Text("Pending")),
            ],
            icon: const Icon(Icons.filter_list),
          )
        ],
      ),
      body: FadeTransition(
        opacity: _animation,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: InputDecoration(
                        hintText: 'Enter a new task...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child:
                        const Icon(Icons.add, color: Colors.white, size: 26),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _filteredTasks.isEmpty
                    ? const Center(
                        child: Text("No tasks found",
                            style: TextStyle(
                                color: Colors.grey, fontSize: 16)),
                      )
                    : ListView.builder(
                        itemCount: _filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = _filteredTasks[index];
                          return TaskTile(
                            title: task.title,
                            isDone: task.isDone,
                            onToggle: () {
                              final realIndex =
                                  _tasks.indexWhere((t) => t == task);
                              _toggleTask(realIndex);
                            },
                            onDelete: () {
                              final realIndex =
                                  _tasks.indexWhere((t) => t == task);
                              _deleteTask(realIndex);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
