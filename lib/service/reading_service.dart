import '../model/book.dart';
import '../model/reading_history.dart';
import 'book_service.dart';

class ReadingService {
  final BookService bookService;
  final Map<String, ReadingHistory> _recordsByBookId = {};
  int _nextHistoryId = 1;
  DateTime? _lastActivityAt;

  ReadingService({required this.bookService});

  ReadingHistory? getReadingProgress(String bookId) {
    var record = _recordsByBookId[bookId];
    if (record == null || !record.hasProgress) {
      return null;
    }
    return record;
  }

  ReadingHistory updateProgress(String bookId, int page) {
    var book = _requireBook(bookId);
    if (!book.hasContent) {
      throw StateError('Book "$bookId" has no reading content');
    }
    if (page < 1 || page > book.totalPages) {
      throw RangeError.range(page, 1, book.totalPages, 'page');
    }

    var now = _nextActivityTime();
    var record = _recordsByBookId[bookId];

    if (record == null) {
      record = ReadingHistory(
        id: 'reading-history-${_nextHistoryId++}',
        book: book,
        currentPage: page,
        lastReadAt: now,
        hasProgress: true,
        isInHistory: false,
      );
      _recordsByBookId[bookId] = record;
    } else {
      record.currentPage = page;
      record.lastReadAt = now;
      record.hasProgress = true;
    }

    return record;
  }

  List<ReadingHistory> getReadingHistory() {
    List<ReadingHistory> history = [];
    for (var record in _recordsByBookId.values) {
      if (record.isInHistory) {
        history.add(record);
      }
    }
    history.sort((a, b) => b.lastReadAt.compareTo(a.lastReadAt));
    return List.unmodifiable(history);
  }

  ReadingHistory recordBookOpened(String bookId) {
    var book = _requireBook(bookId);
    var now = _nextActivityTime();
    var record = _recordsByBookId[bookId];

    if (record == null) {
      record = ReadingHistory(
        id: 'reading-history-${_nextHistoryId++}',
        book: book,
        currentPage: 1,
        lastReadAt: now,
        hasProgress: false,
        isInHistory: true,
      );
      _recordsByBookId[bookId] = record;
    } else {
      record.lastReadAt = now;
      record.isInHistory = true;
    }

    return record;
  }

  void clearReadingHistory() {
    _recordsByBookId.removeWhere((_, record) {
      record.isInHistory = false;
      return !record.hasProgress;
    });
  }

  List<Book> getContinueReadingBooks() {
    List<ReadingHistory> inProgress = [];
    for (var record in _recordsByBookId.values) {
      if (record.hasProgress && !record.isCompleted) {
        inProgress.add(record);
      }
    }

    inProgress.sort((a, b) => b.lastReadAt.compareTo(a.lastReadAt));

    List<Book> books = [];
    for (var record in inProgress) {
      books.add(record.book);
    }
    return List.unmodifiable(books);
  }

  double calculateProgress(String bookId) {
    _requireBook(bookId);
    var record = getReadingProgress(bookId);
    if (record == null) {
      return 0.0;
    }
    return record.percentage;
  }

  Book _requireBook(String bookId) {
    var book = bookService.getBookById(bookId);
    if (book == null) {
      throw ArgumentError.value(bookId, 'bookId', 'Book does not exist');
    }
    return book;
  }

  DateTime _nextActivityTime() {
    var now = DateTime.now();
    if (_lastActivityAt == null || now.isAfter(_lastActivityAt!)) {
      _lastActivityAt = now;
    } else {
      _lastActivityAt = _lastActivityAt!.add(const Duration(microseconds: 1));
    }
    return _lastActivityAt!;
  }
}
