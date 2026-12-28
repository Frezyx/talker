import 'dart:io';

final _colorCodes = RegExp(r'\x1B\[[0-9;]*m');

void outputLog(String message) {
  final text = Platform.isIOS ? removeColorCodes(message) : message;
  // ignore: avoid_print
  text.split('\n').forEach(print);
}

/// The iOS system log shows color codes as text.
String removeColorCodes(String message) => message.replaceAll(_colorCodes, '');
