import 'package:flutter/widgets.dart';

/// Lets any descendant switch the bottom-navigation tab (e.g. the Overview
/// screen jumping to Settings or the SDK lab).
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.switchTab, required super.child});

  final void Function(int index) switchTab;

  static ShellScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ShellScope>();
    assert(scope != null, 'ShellScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

/// Stable tab indices.
class Tabs {
  Tabs._();
  static const overview = 0;
  static const people = 1;
  static const identify = 2;
  static const lab = 3;
  static const settings = 4;
}
