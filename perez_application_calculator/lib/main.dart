import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5267D8),
          brightness: Brightness.light,
        ),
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
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _operator;
  bool _replaceDisplay = true;
  bool _hasError = false;

  void _input(String value) {
    setState(() {
      if (_hasError || _replaceDisplay) {
        if (_operator == null) _expression = '';
        _display = value == '.' ? '0.' : value;
        _replaceDisplay = false;
        _hasError = false;
        return;
      }

      if (value == '.' && _display.contains('.')) return;
      if (_display == '0' && value != '.') {
        _display = value;
      } else {
        _display += value;
      }
    });
  }

  void _chooseOperator(String operator) {
    setState(() {
      if (_hasError) _clear();
      final value = double.tryParse(_display) ?? 0;
      if (_operator != null && !_replaceDisplay) {
        _calculate();
      } else {
        _storedValue = value;
      }
      _operator = operator;
      _expression = '${_format(_storedValue!)} $operator';
      _replaceDisplay = true;
    });
  }

  void _equals() {
    if (_operator == null || _storedValue == null || _hasError) return;
    setState(() {
      final left = _storedValue!;
      final right = double.tryParse(_display) ?? 0;
      final operation = _operator!;
      _expression = '${_format(left)} $operation ${_format(right)} =';
      _calculate();
      _operator = null;
      _storedValue = null;
      _replaceDisplay = true;
    });
  }

  void _calculate() {
    final left = _storedValue!;
    final right = double.tryParse(_display) ?? 0;
    double result;
    switch (_operator) {
      case '+':
        result = left + right;
      case '−':
        result = left - right;
      case '×':
        result = left * right;
      case '÷':
        if (right == 0) {
          _display = 'Cannot divide by zero';
          _hasError = true;
          _operator = null;
          _storedValue = null;
          return;
        }
        result = left / right;
      default:
        return;
    }
    _display = _format(result);
    _storedValue = result;
    _hasError = false;
  }

  void _clear() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _operator = null;
    _replaceDisplay = true;
    _hasError = false;
  }

  void _backspace() {
    setState(() {
      if (_hasError) {
        _clear();
      } else if (!_replaceDisplay) {
        _display = _display.length > 1
            ? _display.substring(0, _display.length - 1)
            : '0';
        if (_display == '-') _display = '0';
      }
    });
  }

  void _toggleSign() {
    setState(() {
      if (!_hasError && _display != '0') {
        _display = _display.startsWith('-')
            ? _display.substring(1)
            : '-$_display';
      }
    });
  }

  void _percent() {
    setState(() {
      if (!_hasError) {
        final value = (double.tryParse(_display) ?? 0) / 100;
        _display = _format(value);
        _replaceDisplay = true;
      }
    });
  }

  String _format(double value) {
    if (!value.isFinite) return 'Error';
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsPrecision(10).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _onKeyPressed(String key) {
    switch (key) {
      case 'AC':
        setState(_clear);
        return;
      case '⌫':
        _backspace();
        return;
      case '+/−':
        _toggleSign();
        return;
      case '%':
        _percent();
        return;
      case '+':
      case '−':
      case '×':
      case '÷':
        _chooseOperator(key);
        return;
      case '=':
        _equals();
        return;
      case '.':
        _input(key);
        return;
      default:
        _input(key);
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[
      ['AC', '+/−', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['0', '.', '⌫', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Calculator',
                        style: TextStyle(
                          color: Color(0xFF252A3A),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.bottomRight,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _expression,
                            key: const ValueKey('calculator-expression'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF8A90A2),
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _display,
                              key: const ValueKey('calculator-display'),
                              style: const TextStyle(
                                color: Color(0xFF252A3A),
                                fontSize: 56,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        for (final row in rows)
                          Expanded(
                            child: Row(
                              children: [
                                for (var index = 0; index < row.length; index++)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(5),
                                      child: _CalculatorButton(
                                        label: row[index],
                                        onPressed: () =>
                                            _onKeyPressed(row[index]),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOperator = const ['÷', '×', '−', '+'].contains(label);
    final isEquals = label == '=';
    final isUtility = const ['AC', '+/−', '%', '⌫'].contains(label);
    final background = isEquals
        ? const Color(0xFF5267D8)
        : isOperator
        ? const Color(0xFFE7EAFE)
        : isUtility
        ? const Color(0xFFE9EBF2)
        : Colors.white;
    final foreground = isEquals
        ? Colors.white
        : isOperator
        ? const Color(0xFF4358C4)
        : const Color(0xFF252A3A);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: label == '⌫'
              ? Icon(Icons.backspace_outlined, color: foreground, size: 23)
              : Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: label.length > 2 ? 17 : 23,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
