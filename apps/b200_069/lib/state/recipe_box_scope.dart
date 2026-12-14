import 'package:flutter/widgets.dart';

import 'recipe_box.dart';

class RecipeBoxScope extends InheritedNotifier<RecipeBox> {
  const RecipeBoxScope({
    super.key,
    required RecipeBox notifier,
    required super.child,
  }) : super(notifier: notifier);

  static RecipeBox of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<RecipeBoxScope>();
    assert(scope != null, 'RecipeBoxScope is missing above this widget.');
    return scope!.notifier!;
  }
}
