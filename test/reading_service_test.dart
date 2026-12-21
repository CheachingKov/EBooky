import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/service/book_service.dart';
import 'package:ebooky/service/reading_service.dart';

void main() {
  late ReadingService readingService;

  setUp(() {
    readingService = ReadingService(
      bookService: BookService(books: sampleBooks),
    );
  });

  group('reading history', () {
    test('returns empty list initially', () {
      expect(readingService.getReadingHistory(), isEmpty);
    });

    test('records book openings and returns recent records first', () {
      final first = readingService.recordBookOpened('b1');
      final second = readingService.recordBookOpened('b2');

      expect(readingService.getReadingHistory(), hasLength(2));
      expect(readingService.getReadingHistory().first.bookId, second.bookId);

      final reopened = readingService.recordBookOpened('b1');
      expect(readingService.getReadingHistory(), hasLength(2));
      expect(readingService.getReadingHistory().first.bookId, 'b1');
      expect(identical(first, reopened), isTrue);
    });

    test('rejects unknown books', () {
      expect(
        () => readingService.recordBookOpened('missing'),
        throwsArgumentError,
      );
    });

    test('returns history as an unmodifiable list', () {
      readingService.recordBookOpened('b1');

      expect(
        () => readingService.getReadingHistory().clear(),
        throwsUnsupportedError,
      );
    });

    test('clears reading history', () {
      readingService.recordBookOpened('b1');
      readingService.recordBookOpened('b2');

      expect(readingService.getReadingHistory(), hasLength(2));

      readingService.clearReadingHistory();

      expect(readingService.getReadingHistory(), isEmpty);
    });
  });
}
