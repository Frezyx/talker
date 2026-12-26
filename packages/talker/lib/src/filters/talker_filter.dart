import '../models/talker_data.dart';
import '../talker_key.dart';

/// Selects log entries by key, search text, or a custom rule.
///
/// Use [TalkerFilter.where] for a callback or [TalkerFilter.allOf] to reuse
/// several filters together.
class TalkerFilter implements _Filter<TalkerData> {
  const TalkerFilter({
    this.enabledKeys = const [],
    this.disabledKeys = const [],
    this.searchQuery,
  });

  /// Keeps entries that match the key and search settings and pass [condition].
  ///
  /// Talker calls [condition] only for entries that match those settings.
  const factory TalkerFilter.where(
    bool Function(TalkerData item) condition, {
    List<String> enabledKeys,
    List<String> disabledKeys,
    String? searchQuery,
  }) = _WhereFilter;

  /// Keeps entries that match the key and search settings and pass every filter.
  ///
  /// Checks [filters] in order and stops at the first rejection.
  /// If [filters] is empty, only the key and search settings apply.
  const factory TalkerFilter.allOf(
    List<TalkerFilter> filters, {
    List<String> enabledKeys,
    List<String> disabledKeys,
    String? searchQuery,
  }) = _AllOfFilter;

  /// Keys to include. An empty list allows all keys. See [TalkerKey].
  final List<String> enabledKeys;

  /// Keys to exclude, even if they also appear in [enabledKeys].
  final List<String> disabledKeys;

  /// Text to match in the formatted entry, ignoring case.
  final String? searchQuery;

  @override
  bool filter(TalkerData item) {
    var searchMatch = true;
    var enabledKeysMatch = true;
    var disabledKeysMatch = true;

    final query = searchQuery?.toLowerCase();
    if (query != null && query.isNotEmpty) {
      final message = item.generateTextMessage().toLowerCase();
      searchMatch = message.contains(query);
    }

    if (enabledKeys.isNotEmpty) {
      enabledKeysMatch = enabledKeys.contains(item.key);
    }

    if (disabledKeys.isNotEmpty) {
      disabledKeysMatch = !disabledKeys.contains(item.key);
    }

    return searchMatch && enabledKeysMatch && disabledKeysMatch;
  }

  TalkerFilter copyWith({
    List<String>? enabledKeys,
    List<String>? disabledKeys,
    String? searchQuery,
  }) {
    return TalkerFilter(
      enabledKeys: enabledKeys ?? this.enabledKeys,
      disabledKeys: disabledKeys ?? this.disabledKeys,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class _WhereFilter extends TalkerFilter {
  const _WhereFilter(
    this._condition, {
    super.enabledKeys,
    super.disabledKeys,
    super.searchQuery,
  });

  final bool Function(TalkerData item) _condition;

  @override
  bool filter(TalkerData item) => super.filter(item) && _condition(item);

  @override
  TalkerFilter copyWith({
    List<String>? enabledKeys,
    List<String>? disabledKeys,
    String? searchQuery,
  }) =>
      TalkerFilter.where(
        _condition,
        enabledKeys: enabledKeys ?? this.enabledKeys,
        disabledKeys: disabledKeys ?? this.disabledKeys,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

class _AllOfFilter extends TalkerFilter {
  const _AllOfFilter(
    this._filters, {
    super.enabledKeys,
    super.disabledKeys,
    super.searchQuery,
  });

  final List<TalkerFilter> _filters;

  @override
  bool filter(TalkerData item) =>
      super.filter(item) && _filters.every((filter) => filter.filter(item));

  @override
  TalkerFilter copyWith({
    List<String>? enabledKeys,
    List<String>? disabledKeys,
    String? searchQuery,
  }) =>
      TalkerFilter.allOf(
        _filters,
        enabledKeys: enabledKeys ?? this.enabledKeys,
        disabledKeys: disabledKeys ?? this.disabledKeys,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

abstract class _Filter<T> {
  bool filter(T item);
}
