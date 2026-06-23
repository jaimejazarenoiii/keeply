enum SearchFilter { all, spaces, containers, items }

extension SearchFilterApi on SearchFilter {
  String? get apiType => switch (this) {
    SearchFilter.all => null,
    SearchFilter.spaces => 'SPACE',
    SearchFilter.containers => 'CONTAINER',
    SearchFilter.items => 'ITEM',
  };

  String get label => switch (this) {
    SearchFilter.all => 'All',
    SearchFilter.spaces => 'Spaces',
    SearchFilter.containers => 'Containers',
    SearchFilter.items => 'Items',
  };
}
