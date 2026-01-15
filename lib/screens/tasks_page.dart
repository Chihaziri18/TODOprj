import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import 'month.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  double? _deviceHeight, _deviceWidth;
  String? content;
  Box? _box;

  // Green theme colors
  final Color primaryGreen = const Color.fromARGB(255, 0, 150, 30);
  final Color accentGreen = const Color.fromARGB(255, 76, 175, 80);

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        toolbarHeight: _deviceHeight! * 0.08,
        backgroundColor: primaryGreen,
        elevation: 3,
        leading: const BackButton(color: Colors.white),
        title: const Text(
          "To Do List",
          style: TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: _tasksWidget(),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 10, bottom: 10),
        child: FloatingActionButton.extended(
          onPressed: showAddBottomSheet,
          backgroundColor: accentGreen,
          label: const Text("Add Task"),
          icon: const Icon(Icons.create),
        ),
      ),
    );
  }

  Widget _todoList() {
    List tasks = _box!.values.toList();
    List fullMonth = months().values.toList();

    return ListView.builder(
      itemCount: tasks.length,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      itemBuilder: (BuildContext context, int index) {
        var task = Task.fromMap(tasks[index]);

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: task.done ? 0.6 : 1,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              onTap: () {
                task.done = !task.done;
                _box!.putAt(index, task.toMap());
                setState(() {});
              },
              leading: Checkbox(
                value: task.done,
                onChanged: (value) {
                  task.done = !task.done;
                  _box!.putAt(index, task.toMap());
                  setState(() {});
                },
                activeColor: accentGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              title: Text(
                task.todo,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: task.done ? Colors.grey : Colors.black87,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                "${fullMonth.elementAt(task.timeStamp.month - 1)} "
                "${task.timeStamp.day}, ${task.timeStamp.year} • "
                "${task.timeStamp.hour > 12 ? task.timeStamp.hour - 12 : task.timeStamp.hour}:"
                "${task.timeStamp.minute.toString().padLeft(2, '0')} "
                "${task.timeStamp.hour >= 12 ? 'PM' : 'AM'}",
                style: TextStyle(
                  color: primaryGreen.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              trailing: PopupMenuButton(
                icon: Icon(Icons.more_vert, color: primaryGreen),
                onSelected: (value) {
                  if (value == "remove") {
                    _box!.deleteAt(index);
                    setState(() {});
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: "modify", child: Text("Modify")),
                  const PopupMenuItem(
                    value: "reschedule",
                    child: Text("Reschedule"),
                  ),
                  const PopupMenuItem(
                    value: "remove",
                    child: Text(
                      "Remove",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tasksWidget() {
    return FutureBuilder(
      future: Hive.openBox("tasks"),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          _box = snapshot.data;
          return _todoList();
        } else {
          return Center(child: CircularProgressIndicator(color: accentGreen));
        }
      },
    );
  }

  void showAddBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "New Task",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                autofocus: true,
                onChanged: (value) => content = value,
                decoration: InputDecoration(
                  hintText: "Enter your task...",
                  filled: true,
                  fillColor: Colors.green.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: saveTask,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size.fromHeight(45),
                ),
                onPressed: () => saveTask(content ?? ""),
                child: const Text(
                  "Add Task",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      isScrollControlled: true,
    );
  }

  void saveTask(String value) {
    if (value.trim().isEmpty) return;
    var task = Task(todo: value.trim(), timeStamp: DateTime.now(), done: false);
    _box!.add(task.toMap());
    setState(() {});
    Navigator.pop(context);
  }
}
