import 'package:talker/talker.dart';
import 'package:talker_http_logger/talker_http_logger_interceptor.dart';

mixin ResponseTime on TalkerLog {
  int? getResponseTime(Map<String, String>? headers) {
    final int? triggerTime =
        int.tryParse(headers?[TalkerHttpLogger.kLogsTimeStamp] ?? '');

    if (triggerTime != null && triggerTime > 0) {
      return time.millisecondsSinceEpoch - triggerTime;
    }

    return null;
  }
}
