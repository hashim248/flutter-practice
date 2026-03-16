import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(TaskApp());
}

class TaskApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskHome(),
    );
  }
}

class TaskHome extends StatefulWidget {
  @override
  _TaskHomeState createState() => _TaskHomeState();
}

class _TaskHomeState extends State<TaskHome> {

  List<Map<String, dynamic>> tasks = [];
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // ADD TASK
  void addTask(String title) {
    if (title.trim().isEmpty) return;

    setState(() {
      tasks.add({
        "title": title,
        "done": false
      });
    });

    controller.clear();
    saveTasks();
  }

  // DELETE TASK
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });

    saveTasks();
  }

  // TOGGLE COMPLETE
  void toggleTask(int index) {
    setState(() {
      tasks[index]["done"] = !tasks[index]["done"];
    });

    saveTasks();
  }

  // SAVE TASKS
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> taskList =
    tasks.map((task) => jsonEncode(task)).toList();
    prefs.setStringList("tasks", taskList);
  }

  // LOAD TASKS
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    List<String>? taskList = prefs.getStringList("tasks");

    if (taskList != null) {
      setState(() {
        tasks = taskList
            .map((task) => jsonDecode(task))
            .toList()
            .cast<Map<String, dynamic>>();
      });
    }
  }

  // SHOW ADD TASK DIALOG
  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Task"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: "Enter task",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                addTask(controller.text);
                Navigator.pop(context);
              },
              child: Text("Add"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Task Manager"),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: showAddDialog,
          )
        ],
      ),

      body: tasks.isEmpty
          ? Center(child: Text("No Tasks Yet"))
          : ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {

          return ListTile(

            leading: Checkbox(
              value: tasks[index]["done"],
              onChanged: (value) {
                toggleTask(index);
              },
            ),

            title: Text(
              tasks[index]["title"],
              style: TextStyle(
                decoration: tasks[index]["done"]
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),

            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                deleteTask(index);
              },
            ),

          );
        },
      ),
    );
  }
}