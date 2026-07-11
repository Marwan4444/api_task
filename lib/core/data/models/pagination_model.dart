class PaginationModel<T> {
  int limit;
  int page;
  bool _hasMore = true;
  final List<T> _list = [];

  PaginationModel({this.limit = 10, this.page = 1});

  void add(List<T> items) {
    _list.addAll(items);
    _hasMore = items.length >= limit;
    page++;
  }

  void reset({int limit = 10}) {
    this.limit = limit;
    page = 1;
    _hasMore = true;
    _list.clear();
  }

  bool get hasMore => _hasMore;
  List<T> get list => _list;
}
