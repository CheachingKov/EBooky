import 'book.dart';

class LibraryItem {
  final Book book;
  final DateTime addedAt;

  LibraryItem({
    required this.book,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();
}
