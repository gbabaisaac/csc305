import 'package:expressions/expressions.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Isaac Gbaba Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expression = '';
  String _display = '0';
  bool _hasResult = false;

  void _press(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '';
        _display = '0';
        _hasResult = false;
      } else if (value == '=') {
        _evaluate();
      } else {
        if (_hasResult) {
          _expression = '';
          _hasResult = false;
        }
        if (_expression.length >= 100) {
          _display = 'Error';
          return;
        }
        _expression += value;
        _display = _expression;
      }
    });
  }

  void _evaluate() {
    final isIncomplete =
        _expression.isEmpty ||
        RegExp(r'[+\-*/.]$').hasMatch(_expression) ||
        RegExp(r'[+\-*/]{2}').hasMatch(_expression);
    if (isIncomplete) {
      _display = 'Error';
      _hasResult = true;
      return;
    }

    try {
      final expression = Expression.parse(_expression);
      final result = const ExpressionEvaluator().eval(expression, {});
      if (result is! num || !result.isFinite) {
        throw const FormatException('Invalid result');
      }
      final formattedResult = result % 1 == 0
          ? result.toInt().toString()
          : result.toString();
      _display = '$_expression = $formattedResult';
      _hasResult = true;
    } catch (_) {
      _display = 'Error';
      _hasResult = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Isaac Gbaba'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 5,
                child: GridView.count(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: [
                    for (final label in [
                      '7',
                      '8',
                      '9',
                      '/',
                      '4',
                      '5',
                      '6',
                      '*',
                      '1',
                      '2',
                      '3',
                      '-',
                      'C',
                      '0',
                      '=',
                      '+',
                    ])
                      CalculatorButton(
                        label: label,
                        onPressed: () => _press(label),
                        isOperator: '+-*/='.contains(label),
                        isClear: label == 'C',
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    required this.label,
    required this.onPressed,
    this.isOperator = false,
    this.isClear = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isOperator;
  final bool isClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isClear
            ? colorScheme.errorContainer
            : isOperator
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest,
        foregroundColor: isClear
            ? colorScheme.onErrorContainer
            : colorScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
      ),
    );
  }
}
