import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

const _ink = Color(0xFF252A3A);
const _accent = Color(0xFF5267D8);
const _ops = ['÷', '×', '−', '+'];
const _utils = ['AC', '+/−', '%', '⌫'];
const _rows = [
  ['AC', '+/−', '%', '÷'],
  ['7', '8', '9', '×'],
  ['4', '5', '6', '−'],
  ['1', '2', '3', '+'],
  ['0', '.', '⌫', '='],
];

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Calculator',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      colorScheme: ColorScheme.fromSeed(seedColor: _accent),
    ),
    home: const CalculatorPage(),
  );
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0', _expression = '';
  String? _op;
  double? _stored;
  bool _replace = true, _error = false;

  double get _current => double.tryParse(_display) ?? 0;

  String _fmt(double v) {
    if (!v.isFinite) return 'Error';
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsPrecision(10).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _clear() {
    _display = '0';
    _expression = '';
    _stored = _op = null;
    _replace = true;
    _error = false;
  }

  void _calculate() {
    final l = _stored!, r = _current;
    if (_op == '÷' && r == 0) {
      _display = 'Cannot divide by zero';
      _error = true;
      _stored = _op = null;
      return;
    }
    _stored = switch (_op) {
      '+' => l + r,
      '−' => l - r,
      '×' => l * r,
      _ => l / r,
    };
    _display = _fmt(_stored!);
  }

  void _press(String k) => setState(() {
    switch (k) {
      case 'AC':
        _clear();
      case '⌫':
        if (_error) {
          _clear();
        } else if (!_replace) {
          _display = _display.length > 1
              ? _display.substring(0, _display.length - 1)
              : '0';
          if (_display == '-') _display = '0';
        }
      case '+/−':
        if (!_error && _display != '0') {
          _display = _display.startsWith('-')
              ? _display.substring(1)
              : '-$_display';
        }
      case '%':
        if (!_error) {
          _display = _fmt(_current / 100);
          _replace = true;
        }
      case '+' || '−' || '×' || '÷':
        if (_error) _clear();
        if (_op != null && !_replace) {
          _calculate();
          if (_error) return;
        } else {
          _stored = _current;
        }
        _op = k;
        _expression = '${_fmt(_stored!)} $k';
        _replace = true;
      case '=':
        if (_op == null || _stored == null || _error) return;
        _expression = '${_fmt(_stored!)} $_op ${_fmt(_current)} =';
        _calculate();
        _op = _stored = null;
        _replace = true;
      default: // digits and '.'
        if (_error || _replace) {
          if (_op == null) _expression = '';
          _display = k == '.' ? '0.' : k;
          _replace = _error = false;
        } else if (k != '.' || !_display.contains('.')) {
          _display = _display == '0' && k != '.' ? k : _display + k;
        }
    }
  });

  @override
  Widget build(BuildContext context) => Scaffold(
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
                        color: _ink,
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
                              color: _ink,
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
                      for (final row in _rows)
                        Expanded(
                          child: Row(
                            children: [
                              for (final key in row)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: _Key(key, () => _press(key)),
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

class _Key extends StatelessWidget {
  const _Key(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final equals = label == '=', op = _ops.contains(label);
    final bg = equals
        ? _accent
        : op
        ? const Color(0xFFE7EAFE)
        : _utils.contains(label)
        ? const Color(0xFFE9EBF2)
        : Colors.white;
    final fg = equals
        ? Colors.white
        : op
        ? const Color(0xFF4358C4)
        : _ink;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: label == '⌫'
              ? Icon(Icons.backspace_outlined, color: fg, size: 23)
              : Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: label.length > 2 ? 17 : 23,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}