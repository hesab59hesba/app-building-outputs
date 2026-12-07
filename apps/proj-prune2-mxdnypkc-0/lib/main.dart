import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TipSplitterApp());
}

const Color _seedColor = Color(0xFF006A60);

class TipSplitterApp extends StatelessWidget {
  const TipSplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tip Splitter Two',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seedColor,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const SplitterScreen(),
    );
  }
}

class SplitterScreen extends StatefulWidget {
  const SplitterScreen({super.key});

  @override
  State<SplitterScreen> createState() => _SplitterScreenState();
}

class _SplitterScreenState extends State<SplitterScreen> {
  static const int _maxTipPercent = 50;
  static const int _maxPeople = 20;
  static const List<int> _tipPresets = [10, 15, 18, 20];
  static final RegExp _allowedBillChars = RegExp(r'[0-9.,]');

  final TextEditingController _billController = TextEditingController();
  int _tipPercent = 15;
  int _people = 2;

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  double get _bill =>
      double.tryParse(_billController.text.trim().replaceAll(',', '.')) ?? 0;
  double get _tipAmount => _bill * _tipPercent / 100;
  double get _total => _bill + _tipAmount;
  double get _perPerson => _total / _people;

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  void _setPeople(int delta) {
    setState(() {
      final next = _people + delta;
      if (next >= 1 && next <= _maxPeople) _people = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tip Splitter'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _billController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(_allowedBillChars),
                ],
                decoration: const InputDecoration(
                  labelText: 'Bill amount',
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tip percentage',
                              style: textTheme.titleMedium),
                          Text(
                            '$_tipPercent%',
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _tipPercent.toDouble(),
                        min: 0,
                        max: _maxTipPercent.toDouble(),
                        divisions: _maxTipPercent,
                        label: '$_tipPercent%',
                        onChanged: (value) =>
                            setState(() => _tipPercent = value.round()),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final preset in _tipPresets)
                            ChoiceChip(
                              label: Text('$preset%'),
                              selected: _tipPercent == preset,
                              onSelected: (_) =>
                                  setState(() => _tipPercent = preset),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                margin: const EdgeInsets.only(top: 12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text('People', style: textTheme.titleMedium),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Fewer people',
                            onPressed:
                                _people > 1 ? () => _setPeople(-1) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '$_people',
                              style: textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            tooltip: 'More people',
                            onPressed: _people < _maxPeople
                                ? () => _setPeople(1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    _SummaryRow(label: 'Tip', value: _money(_tipAmount)),
                    const Divider(),
                    _SummaryRow(label: 'Total', value: _money(_total)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Per person', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        _money(_perPerson),
                        style: textTheme.displaySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_people people · $_tipPercent% tip',
                        style: textTheme.bodySmall
                            ?.copyWith(color: colorScheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodyLarge),
          Text(
            value,
            style:
                textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
