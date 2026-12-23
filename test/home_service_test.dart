import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/service/book_service.dart';
import 'package:ebooky/service/home_service.dart';
import 'package:ebooky/service/reading_service.dart';

void main() {
  late ReadingService readingService;
  late HomeService homeService;

  setUp(() {
    var bookService = BookService(books: sampleBooks);
    readingService = ReadingService(bookService: bookService);
    homeService = HomeService(
      bookService: bookService,
      readingService: readingService,
    );
  });

  test('returns opened books in reading history order', () {
    readingService.recordBookOpened('b1');
    readingService.recordBookOpened('b2');

    expect(homeService.getOpenedBooks().map((book) => book.bookId), [
      'b2',
      'b1',
    ]);
  });

  test('recommends books that have not been opened', () {
    readingService.recordBookOpened('b1');

    var recommendations = homeService.getRecommendedBooks();

    expect(recommendations.map((book) => book.bookId), isNot(contains('b1')));
    expect(recommendations, hasLength(sampleBooks.length - 1));
  });

  test('returns trending books ordered by newest publication date', () {
    var books = homeService.getTrendingBooks();

    for (var index = 1; index < books.length; index++) {
      expect(
        books[index - 1].publishDate.isBefore(books[index].publishDate),
        isFalse,
      );
    }
  });
}
