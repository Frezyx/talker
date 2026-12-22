import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Parse only the text exposed by the logger, including its redactions.
class HttpLog {
  HttpLog(this.method, this.url, this.status, this.time, this.sections);

  final String method;
  final String url;
  final String? status;
  final String? time;
  final List<(String, String)> sections;

  static final _heading = RegExp(
    r'^\[([A-Z-]+)\] ([^\r\n]+)(?:\r?\nStatus: (\d{3}))?(?:\r?\nTime: (\d+ ms))?(?=\r?\n|$)',
  );
  static final _fields = RegExp(
    r'^(Message:|Headers:|Data:|Extra:|Redirects?:|\[cURL\]) *',
    multiLine: true,
  );

  static HttpLog? parse(String? key, String text) {
    if (key != TalkerKey.httpRequest &&
        key != TalkerKey.httpResponse &&
        key != TalkerKey.httpError) {
      return null;
    }
    final match = _heading.firstMatch(text);
    if (match == null) return null;

    final rest = text.substring(match.end).trim();
    final fields = _fields.allMatches(rest).toList();
    if (rest.isNotEmpty && (fields.isEmpty || fields.first.start != 0)) {
      return null;
    }
    final sections = <(String, String)>[];
    for (final (i, field) in fields.indexed) {
      final end = i + 1 < fields.length ? fields[i + 1].start : rest.length;
      final value = rest.substring(field.end, end).trim();
      if (value.isEmpty) continue;
      final label = switch (field[1]) {
        'Data:' => key == TalkerKey.httpRequest ? 'Body' : 'Response',
        '[cURL]' => 'cURL',
        _ => field[1]!.replaceAll(':', ''),
      };
      sections.add((label, value));
    }
    return HttpLog(match[1]!, match[2]!, match[3], match[4], sections);
  }

  Color get methodColor => switch (method) {
    'GET' => Colors.blue,
    'POST' => Colors.green,
    'DELETE' => Colors.red,
    _ => Colors.orange,
  };

  Color get statusColor => switch (status?[0]) {
    '2' => Colors.green,
    '3' => Colors.blue,
    '4' => Colors.orange,
    _ => Colors.red,
  };

  static final _token = RegExp(
    r'"(?:\\.|[^"\\])*"|\b(?:true|false|null)\b|-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?',
  );

  static TextSpan formatted(String value, Color foreground) {
    if (!value.startsWith('{') && !value.startsWith('[')) {
      return TextSpan(text: value);
    }
    try {
      value = const JsonEncoder.withIndent('  ').convert(jsonDecode(value));
    } on FormatException {
      return TextSpan(text: value);
    }
    final spans = <TextSpan>[];
    var start = 0;
    for (final token in _token.allMatches(value)) {
      final color = value.startsWith(':', token.end)
          ? Colors.blue
          : token[0]!.startsWith('"')
          ? Colors.green
          : Colors.orange;
      spans.add(TextSpan(text: value.substring(start, token.start)));
      spans.add(
        TextSpan(
          text: token[0],
          style: TextStyle(color: Color.lerp(color, foreground, 0.45)),
        ),
      );
      start = token.end;
    }
    spans.add(TextSpan(text: value.substring(start)));
    return TextSpan(children: spans);
  }
}
