import 'package:flutter/widgets.dart';

import 'models/packing.dart';

class PackingScope extends InheritedNotifier<PackingData> {
  const PackingScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static PackingData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PackingScope>();
    assert(scope != null, 'PackingScope must be above this context');
    return scope!.notifier!;
  }
}
