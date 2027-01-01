import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thesocial/data/photo_picker.dart';

/// Stands in for the system photo picker, which a test cannot tap. It draws its own picture.
class DrawnPhotoPicker implements PhotoPicker {
  @override
  Future<File?> pick(ImageSource source) async {
    const size = 720.0;
    const area = Rect.fromLTWH(0, 0, size, size);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final sky = ui.Gradient.linear(Offset.zero, const Offset(0, size), const [
      Color(0xFF1E88A8),
      Color(0xFFFFD9A0),
    ]);
    canvas.drawRect(area, Paint()..shader = sky);
    canvas.drawCircle(const Offset(500, 210), 75, Paint()..color = const Color(0xFFFFF6D5));
    for (final (top, color) in const [
      (430.0, Color(0xFF4F8A7B)),
      (510.0, Color(0xFF2F6460)),
      (600.0, Color(0xFF163E45)),
    ]) {
      final hill = Path()
        ..moveTo(0, top)
        ..cubicTo(200, top - 110, 330, top + 80, 480, top - 20)
        ..cubicTo(580, top - 80, 660, top - 30, size, top + 10)
        ..lineTo(size, size)
        ..lineTo(0, size);
      canvas.drawPath(hill, Paint()..color = color);
    }
    final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(
      '${Directory.systemTemp.path}/drawn-${DateTime.now().microsecondsSinceEpoch}.png',
    );
    return file.writeAsBytes(bytes!.buffer.asUint8List());
  }
}

/// Helpers for an app with live data, where the screen never has to "settle".
extension LiveApp on WidgetTester {
  Future<void> waitFor(Finder finder, {Duration timeout = const Duration(seconds: 20)}) =>
      _pumpUntil(() => any(finder), 'Did not find $finder', timeout);

  Future<void> waitUntilGone(Finder finder, {Duration timeout = const Duration(seconds: 20)}) =>
      _pumpUntil(() => !any(finder), 'Still found $finder', timeout);

  Future<void> _pumpUntil(bool Function() isDone, String problem, Duration timeout) async {
    final end = DateTime.now().add(timeout);
    while (!isDone()) {
      if (DateTime.now().isAfter(end)) throw TestFailure(problem);
      await pump(const Duration(milliseconds: 50));
    }
    await pumpFor(const Duration(milliseconds: 500));
  }

  Future<void> pumpFor(Duration duration) async {
    final end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await pump(const Duration(milliseconds: 50));
    }
  }

  /// The keyboard covers buttons on small screens.
  Future<void> hideKeyboard() async {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() == null) return;
    focus!.unfocus();
    await pumpFor(const Duration(milliseconds: 800));
  }

  Future<void> tapWhenReady(Finder finder) async {
    await hideKeyboard();
    await waitFor(finder);
    await tap(finder.first);
    await pumpFor(const Duration(milliseconds: 600));
  }

  /// Sends a form with a password, without the "Save Password?" question iOS would ask.
  Future<void> submitPassword(String label) async {
    await hideKeyboard();
    TextInput.finishAutofillContext(shouldSave: false);
    await tapWhenReady(find.widgetWithText(FilledButton, label).hitTestable());
  }

  Future<void> tapText(String text) => tapWhenReady(find.text(text).hitTestable());

  Future<void> tapTooltip(String tooltip) => tapWhenReady(find.byTooltip(tooltip).hitTestable());

  Future<void> typeIn(String label, String text) async {
    await hideKeyboard();
    final field = find.widgetWithText(TextField, label);
    // Tapping first gives the keyboard back to a field that was used before.
    await tap(field.hitTestable());
    await pumpFor(const Duration(milliseconds: 300));
    await enterText(field, text);
  }

  /// Gives pictures time to load, then takes a screenshot.
  Future<void> capture(String name) async {
    await hideKeyboard();
    await pumpFor(const Duration(seconds: 2));
    await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(name);
  }
}
