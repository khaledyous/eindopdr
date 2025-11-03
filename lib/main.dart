import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class Task {
  String text;
  bool isDone;
  Task({required this.text, this.isDone = false});

  Map<String, dynamic> toMap() => {'text': text, 'isDone': isDone};

  factory Task.fromMap(Map<String, dynamic> map) =>
      Task(text: map['text'], isDone: map['isDone']);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tasks App',
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: const Color(0xFFF5F1E8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F1E8),
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const TaskPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<Task> tasks = [];
  final TextEditingController _controller = TextEditingController();
  bool showInput = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('tasks');
    if (tasksString != null) {
      final List decoded = jsonDecode(tasksString);
      setState(() {
        tasks = decoded.map((e) => Task.fromMap(e)).toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      tasks.map((task) => task.toMap()).toList(),
    );
    await prefs.setString('tasks', encoded);
  }

  void _addTask(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      tasks.add(Task(text: text));
      _controller.clear();
      showInput = false;
    });
    _saveTasks();
  }

  void _toggleDone(int index) {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
    });
    _saveTasks();
  }

  void _clearDone() {
    setState(() {
      tasks.removeWhere((task) => task.isDone);
    });
    _saveTasks();
  }

  double _textWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const redColor = Color(0xFFB33A3A);

    return Scaffold(
      appBar: AppBar(title: const Text('Mijn Takenlijst'), centerTitle: true),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                leading: Transform.scale(
                  scale: 1.5,
                  child: Checkbox(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    value: task.isDone,
                    onChanged: (_) => _toggleDone(index),
                    fillColor: MaterialStateProperty.resolveWith<Color?>((
                      states,
                    ) {
                      if (states.contains(MaterialState.selected)) {
                        return redColor;
                      }
                      return isDark ? Colors.grey[700] : Colors.white;
                    }),
                    checkColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                title: Text(
                  task.text,
                  style: TextStyle(
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                    decorationColor: task.isDone ? Colors.grey : null,
                    decorationThickness: task.isDone ? 3 : 1,
                    fontSize: 18,
                    color: isDark
                        ? (task.isDone ? Colors.grey : Colors.white)
                        : (task.isDone ? Colors.grey : Colors.black),
                  ),
                ),
              );
            },
          ),

          if (tasks.any((task) => task.isDone))
            Positioned(
              left: 16,
              bottom: 80,
              child: GestureDetector(
                onTap: _clearDone,
                child: Builder(
                  builder: (context) {
                    const text = 'Wis afgevinkte taken';
                    final style = const TextStyle(
                      color: redColor,
                      fontWeight: FontWeight.bold,
                    );
                    final width = _textWidth(text, style);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text, style: style),
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          height: 2,
                          width: width,
                          color: redColor,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

          if (showInput)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  top: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Nieuwe taak...',
                          border: InputBorder.none,
                        ),
                        onSubmitted: _addTask,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: redColor),
                      onPressed: () => _addTask(_controller.text),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            showInput = !showInput;
          });
        },
        backgroundColor: redColor,
        shape: const CircleBorder(),
        child: Icon(showInput ? Icons.close : Icons.add, color: Colors.white),
      ),
    );
  }
}
