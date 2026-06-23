import 'package:equatable/equatable.dart';

class RecentSearchEntry extends Equatable {
  const RecentSearchEntry({
    required this.query,
    required this.searchedAt,
  });

  factory RecentSearchEntry.fromJson(Map<String, dynamic> json) =>
      RecentSearchEntry(
        query: json['query'] as String? ?? '',
        searchedAt: DateTime.tryParse(json['searchedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  final String query;
  final DateTime searchedAt;

  Map<String, dynamic> toJson() => {
    'query': query,
    'searchedAt': searchedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [query, searchedAt];
}
