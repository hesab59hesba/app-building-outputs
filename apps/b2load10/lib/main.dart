import 'package:flutter/material.dart';

import 'model.dart';

void main() {
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const ConverterPage(),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final ConverterModel _model = ConverterModel();
  final TextEditingController _controller = TextEditingController(text: '1');

  @override
  void dispose() {
    _controller.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unit Converter')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _model,
          builder: (context, _) {
            final model = _model;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  SegmentedButton<Category>(
                    segments: const [
                      ButtonSegment(
                        value: Category.length,
                        label: Text('Length'),
                        icon: Icon(Icons.straighten),
                      ),
                      ButtonSegment(
                        value: Category.weight,
                        label: Text('Weight'),
                        icon: Icon(Icons.fitness_center),
                      ),
                    ],
                    selected: {model.category},
                    onSelectionChanged: (selection) =>
                        model.setCategory(selection.first),
                  ),
                  TextField(
                    controller: _controller,
                    onChanged: model.setInput,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Value',
                      prefixIcon: const Icon(Icons.edit_outlined),
                      border: const OutlineInputBorder(),
                      errorText: model.hasError ? 'Enter a valid number' : null,
                    ),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<Unit>(
                          initialValue: model.from,
                          decoration: const InputDecoration(
                            labelText: 'From',
                            border: OutlineInputBorder(),
                          ),
                          items: _items(model.units),
                          onChanged: model.setFrom,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: model.swap,
                        tooltip: 'Swap units',
                        icon: const Icon(Icons.swap_horiz),
                      ),
                      Expanded(
                        child: DropdownButtonFormField<Unit>(
                          initialValue: model.to,
                          decoration: const InputDecoration(
                            labelText: 'To',
                            border: OutlineInputBorder(),
                          ),
                          items: _items(model.units),
                          onChanged: model.setTo,
                        ),
                      ),
                    ],
                  ),
                  _ResultCard(model: model),
                  _AllUnitsCard(model: model),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static List<DropdownMenuItem<Unit>> _items(List<Unit> units) {
    return units
        .map(
          (unit) => DropdownMenuItem<Unit>(value: unit, child: Text(unit.name)),
        )
        .toList();
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.model});

  final ConverterModel model;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = model.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 4,
          children: [
            Text(
              'RESULT',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            Text(
              value == null
                  ? '—'
                  : '${formatNumber(model.result)} ${model.to.symbol}',
              key: const ValueKey('result-text'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (value != null)
              Text(
                '${formatNumber(value)} ${model.from.symbol}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AllUnitsCard extends StatelessWidget {
  const _AllUnitsCard({required this.model});

  final ConverterModel model;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = model.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'All ${model.category.name} units',
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final unit in model.units)
              ListTile(
                dense: true,
                title: Text(unit.name),
                trailing: Text(
                  value == null
                      ? '—'
                      : '${formatNumber(value * model.from.factor / unit.factor)} '
                          '${unit.symbol}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
