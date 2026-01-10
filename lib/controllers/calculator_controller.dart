import '../models/calculator_model.dart';
import 'history_controller.dart';

class CalculatorController {
  final CalculatorModel model;
  final HistoryController historyController;

  CalculatorController(this.model, this.historyController);

  String get display => model.display;

  /// NB! nüüd async, sest Firestore write on async
  Future<void> input(String value) async {
    if (value == 'AC') {
      _clear();
    } else if (value == '=') {
      await _evaluate();
    } else {
      _append(value);
    }
  }

  void _clear() {
    model.expression = '';
    model.display = '0';
  }

  void _append(String value) {
    if (_isOperator(value)) {
      if (model.expression.isEmpty) return;

      final last = model.expression[model.expression.length - 1];
      if (_isOperator(last)) return;
    }

    model.expression += value;
    model.display = model.expression;
  }

  bool _isOperator(String v) =>
      v == '+' || v == '−' || v == '×' || v == '÷';

  /// -------------------------
  /// EVALUATE + SAVE TO FIRESTORE
  /// -------------------------
  Future<void> _evaluate() async {
    if (model.expression.isEmpty) return;

    try {
      final originalExpr = model.expression;

      final expr = originalExpr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-');

      final result = _calculate(expr);
      final resultText = _format(result);

      // 🔥 SALVESTUS FIRESTORE'I
      await historyController.add(
        '$originalExpr = $resultText',
      );

      model.expression = resultText;
      model.display = resultText;
    } catch (e) {
      model.display = 'Error';
      model.expression = '';
    }
  }

  // -------------------------
  // Expression evaluator
  // -------------------------

  double _calculate(String expr) {
    final tokens = _tokenize(expr);
    final rpn = _toRpn(tokens);
    return _evalRpn(rpn);
  }

  List<String> _tokenize(String expr) {
    final tokens = <String>[];
    var buffer = '';

    for (final c in expr.split('')) {
      if ('+-*/'.contains(c)) {
        if (buffer.isNotEmpty) {
          tokens.add(buffer);
          buffer = '';
        }
        tokens.add(c);
      } else {
        buffer += c;
      }
    }

    if (buffer.isNotEmpty) tokens.add(buffer);
    return tokens;
  }

  List<String> _toRpn(List<String> tokens) {
    final output = <String>[];
    final ops = <String>[];

    int prec(String op) => (op == '+' || op == '-') ? 1 : 2;

    for (final t in tokens) {
      if (!_isMathOperator(t)) {
        output.add(t);
      } else {
        while (ops.isNotEmpty && prec(ops.last) >= prec(t)) {
          output.add(ops.removeLast());
        }
        ops.add(t);
      }
    }

    while (ops.isNotEmpty) {
      output.add(ops.removeLast());
    }

    return output;
  }

  double _evalRpn(List<String> rpn) {
    final stack = <double>[];

    for (final t in rpn) {
      if (!_isMathOperator(t)) {
        stack.add(double.parse(t));
      } else {
        final b = stack.removeLast();
        final a = stack.removeLast();

        switch (t) {
          case '+':
            stack.add(a + b);
            break;
          case '-':
            stack.add(a - b);
            break;
          case '*':
            stack.add(a * b);
            break;
          case '/':
            stack.add(a / b);
            break;
        }
      }
    }

    return stack.single;
  }

  bool _isMathOperator(String v) =>
      v == '+' || v == '-' || v == '*' || v == '/';

  String _format(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }
}
