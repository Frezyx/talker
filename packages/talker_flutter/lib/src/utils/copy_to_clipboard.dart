import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> copyToClipboard(
  BuildContext context,
  String text, {
  required String success,
  required String failure,
}) async {
  var message = success;
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } on PlatformException {
    message = failure;
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
