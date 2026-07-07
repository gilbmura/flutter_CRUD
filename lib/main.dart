import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'firebase_options.dart';
import 'screens/todo_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final ok = await prefs.setInt('num', 10);
  debugPrint('setInt success: $ok, num=${prefs.getInt('num')}');
  final isDark = prefs.getBool('isDark') ?? false;
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(TodoApp(prefs: prefs, initialIsDark: isDark));
}

class TodoApp extends StatefulWidget {
  final SharedPreferences prefs;
  final bool initialIsDark;

  const TodoApp({super.key, required this.prefs, required this.initialIsDark});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialIsDark ?? false;
  }

  void _toggleTheme(bool value) async {
    setState(() => _isDark = value);
    await widget.prefs.setBool('isDark', value);
    debugPrint('Theme saved: isDark=$value');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firestore Todo App',
      theme: ThemeData(primarySwatch: Colors.blue, brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: TodoList(isDark: _isDark, onThemeChanged: _toggleTheme),
    );
  }
}
