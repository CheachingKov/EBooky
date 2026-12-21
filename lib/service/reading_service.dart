import '../model/book.dart';
import '../model/reading_history.dart';
import 'book_service.dart';

class ReadingService {
  final BookService bookService;
  final Map<String, ReadingHistory> _historyByBookId = {};
  int _nextHistoryId = 1;
  DateTime? _lastActivityAt;

  ReadingService({required this.bookService});

  List<ReadingHistory> getReadingHistory() {
    final history = List<ReadingHistory>.of(_historyByBookId.values)
      ..sort((a, b) => b.lastReadAt.compareTo(a.lastReadAt));
    return List.unmodifiable(history);
  }

  ReadingHistory recordBookOpened(String bookId) {
    final book = _requireBook(bookId);
    final now = _nextActivityTime();
    final existing = _historyByBookId[bookId];

    if (existing != null) {
      existing.lastReadAt = now;
      return existing;
    }

    final record = ReadingHistory(
      id: 'reading-history-${_nextHistoryId++}',
      book: book,
      lastReadAt: now,
    );
    _historyByBookId[bookId] = record;
    return record;
  }

  void clearReadingHistory() {
    _historyByBookId.clear();
  }

  Book _requireBook(String bookId) {
    final book = bookService.getBookById(bookId);
    if (book == null) {
      throw ArgumentError.value(bookId, 'bookId', 'Book does not exist');
    }
    return book;
  }

  DateTime _nextActivityTime() {
    final now = DateTime.now();
    if (_lastActivityAt == null || now.isAfter(_lastActivityAt!)) {
      _lastActivityAt = now;
    } else {
      _lastActivityAt = _lastActivityAt!.add(const Duration(microseconds: 1));
    }
    return _lastActivityAt!;
  }
}
