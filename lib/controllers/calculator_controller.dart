// lib/controllers/calculator_controller.dart
import '../models/calculator_model.dart';
import 'history_controller.dart';

class CalculatorController {
  final CalculatorModel model;
  final HistoryController historyController;
  bool _isTypingSecondOperand = false;

  CalculatorController(this.model, this.historyController);

  String get display => model.display;

  void input(String value) {
    if (value == 'AC') {
      _clear();
    } else if (value == '.') {
      _appendDecimal();
    } else if (_isDigit(value)) {
      _appendDigit(value);
    } else if (_isOperator(value)) {
      _setOperator(value);
    } else if (value == '=') {
      _calculate();
    }
  }

  bool _isDigit(String v) => RegExp(r'^[0-9]$').hasMatch(v);

  bool _isOperator(String v) =>
      v == '+' || v == '−' || v == '×' || v == '÷';

  void _clear() {
    model.display = '0';
    model.firstOperand = null;
    model.operatorSymbol = null;
    _isTypingSecondOperand = false;
  }

  void _appendDigit(String digit) {
    if (model.display == '0' || _isTypingSecondOperand && model.display == '0') {
      model.display = digit;
    } else {
      model.display += digit;
    }
  }

  void _appendDecimal() {
    if (!model.display.contains('.')) {
      model.display += '.';
    }
  }

  void _setOperator(String op) {
    model.firstOperand = double.tryParse(model.display) ?? 0;
    model.operatorSymbol = op;
    _isTypingSecondOperand = true;
    model.display = '0';
  }

  void _calculate() {
    if (!_isTypingSecondOperand ||
        model.firstOperand == null ||
        model.operatorSymbol == null) {
      return;
    }

    final second = double.tryParse(model.display) ?? 0;
    final first = model.firstOperand!;
    final op = model.operatorSymbol!;
    double result;

    switch (op) {
      case '+':
        result = first + second;
        break;
      case '−':
        result = first - second;
        break;
      case '×':
        result = first * second;
        break;
      case '÷':
        if (second == 0) {
          model.display = 'Error';
          _resetState();
          return;
        }
        result = first / second;
        break;
      default:
        return;
    }

    final resultText = _formatResult(result);

    final line =
        '${_formatOperand(first)} ${op} ${_formatOperand(second)} = $resultText';

    model.display = resultText;          // ✅ jääb alles (kuvab tulemuse)
    historyController.addLine(line);     // ✅ salvestab history-sse

    _resetState();                       // ✅ resetib operatori jne

  }

  void _resetState() {
    model.firstOperand = null;
    model.operatorSymbol = null;
    _isTypingSecondOperand = false;
  }

  String _formatResult(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  String _formatOperand(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }

}
