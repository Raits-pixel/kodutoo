import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'models/calculator_model.dart';
import 'controllers/calculator_controller.dart';
import 'controllers/history_controller.dart';
import 'views/converter_screen.dart';
import 'views/history_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // anon login (reeglite + uid jaoks)
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  runApp(CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  CalculatorApp({super.key});

  final HistoryController historyController = HistoryController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4CAF50),
          secondary: Color(0xFF1E1E1E),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      routes: {
        '/converter': (_) => const ConverterScreen(),
        '/history': (_) => HistoryScreen(historyController: historyController),
      },
      home: CalculatorScreen(historyController: historyController),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final HistoryController historyController;

  const CalculatorScreen({super.key, required this.historyController});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CalculatorController(
      CalculatorModel(),
      widget.historyController,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        actions: [
          IconButton(
            tooltip: 'Km → Mile',
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => Navigator.pushNamed(context, '/converter'),
          ),
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: Column(
        children: [
          // DISPLAY
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Text(
                _controller.display,
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // BUTTON GRID
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                children: [
                  _buildRow(["AC", "(", ")", "%"]),
                  _buildRow(["7", "8", "9", "÷"]),
                  _buildRow(["4", "5", "6", "×"]),
                  _buildRow(["1", "2", "3", "−"]),
                  _buildRow(["0", ".", "=", "+"]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> values) {
    return Expanded(
      child: Row(
        children: List.generate(values.length, (index) {
          final label = values[index];
          final bool isOperator = ["÷", "×", "−", "+", "="].contains(label);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: isOperator
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFF1E1E1E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                  onPressed: () async {
                    await _controller.input(label);
                    setState(() {});
                  },

                child: Text(
                  label,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
