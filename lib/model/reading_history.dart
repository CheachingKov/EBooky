import 'book.dart';

class ReadingHistory {
  final String id;
  final Book book;
  DateTime lastReadAt;

  ReadingHistory({
    required this.id,
    required this.book,
    DateTime? lastReadAt,
  }) : lastReadAt = lastReadAt ?? DateTime.now();

  String get bookId => book.bookId;
}
