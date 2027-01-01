import 'package:flutter/material.dart';

/// Opens a tall bottom sheet. It moves above the keyboard and shows its own snack bars,
/// which would otherwise appear behind it.
Future<T?> showTallSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  double height = 0.65,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: height,
      child: ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              SheetTitle(title),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Opens a bottom sheet that is only as tall as its content.
Future<T?> showShortSheet<T>(BuildContext context, {required String title, required Widget child}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [SheetTitle(title), child]),
      ),
    ),
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
