import 'book.dart';

class ReadingHistory {
  final String id;
  final Book book;
  int currentPage;
  DateTime lastReadAt;
  bool hasProgress;
  bool isInHistory;

  ReadingHistory({
    required this.id,
    required this.book,
    this.currentPage = 1,
    DateTime? lastReadAt,
    this.hasProgress = false,
    this.isInHistory = true,
  }) : lastReadAt = lastReadAt ?? DateTime.now();

  String get bookId => book.bookId;
  int get totalPages => book.totalPages;
  int get lastPageRead => currentPage;

  double get percentage =>
      totalPages > 0 ? (currentPage / totalPages) * 100 : 0.0;

  bool get isCompleted => totalPages > 0 && currentPage >= totalPages;
}
