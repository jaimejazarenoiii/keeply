import 'package:equatable/equatable.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchResultPage extends Equatable {
  const SearchResultPage({
    required this.results,
    required this.offset,
    required this.limit,
  });

  final List<StorageNode> results;
  final int offset;
  final int limit;

  bool get hasMore => results.length == limit;

  @override
  List<Object?> get props => [results, offset, limit];
}
