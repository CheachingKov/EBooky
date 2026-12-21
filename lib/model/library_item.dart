import 'book.dart';
import 'reading_status.dart';

class LibraryItem {
  final Book book;
  ReadingStatus status;
  final DateTime addedAt;

  LibraryItem({
    required this.book,
    this.status = ReadingStatus.unread,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();
}
