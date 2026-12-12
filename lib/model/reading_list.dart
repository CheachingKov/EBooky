enum ReadingListSortOrder {
  alphabetical,
  newest,
  oldest,
}

class ReadingList {
  final String id;
  String name;
  String description;
  final List<String> _bookIds;
  final DateTime createdAt;
  DateTime updatedAt;

  ReadingList({
    required this.id,
    required this.name,
    this.description = '',
    List<String>? bookIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : _bookIds = List.of(bookIds ?? []),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  List<String> get bookIds => List.unmodifiable(_bookIds);

  int get bookCount => _bookIds.length;
  bool get isEmpty => _bookIds.isEmpty;
  bool get isNotEmpty => _bookIds.isNotEmpty;

  bool containsBook(String bookId) {
    return _bookIds.contains(bookId);
  }

  void addBook(String bookId) {
    if (!_bookIds.contains(bookId)) {
      _bookIds.add(bookId);
      updatedAt = DateTime.now();
    }
  }

  bool removeBook(String bookId) {
    var removed = _bookIds.remove(bookId);
    if (removed) {
      updatedAt = DateTime.now();
    }
    return removed;
  }
}
