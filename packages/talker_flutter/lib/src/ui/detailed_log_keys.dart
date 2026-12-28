import 'package:talker/talker.dart';

// These logs can have different payloads even when their messages match.
const detailedLogKeys = {
  TalkerKey.httpRequest,
  TalkerKey.httpResponse,
  TalkerKey.httpError,
  TalkerKey.graphqlRequest,
  TalkerKey.graphqlResponse,
  TalkerKey.graphqlError,
  TalkerKey.graphqlSubscription,
};
