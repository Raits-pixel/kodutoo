import 'package:flutter/material.dart';
import 'models/calculator_model.dart';
import 'controllers/calculator_controller.dart';


void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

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
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CalculatorController(CalculatorModel());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                onPressed: () {
                  setState(() {
                    _controller.input(label);
                  });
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
