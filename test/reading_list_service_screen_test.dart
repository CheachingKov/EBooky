import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/service/book_service.dart';
import 'package:ebooky/service/reading_list_service.dart';

void main() {
  late ReadingListService readingListService;

  setUp(() {
    readingListService = ReadingListService(
      bookService: BookService(books: sampleBooks),
    );
  });

  test('searches books in a list by title or author', () {
    var list = readingListService.createReadingList('Favorites');
    readingListService.addBookToList(list.id, 'b1');
    readingListService.addBookToList(list.id, 'b3');

    expect(
      readingListService.searchBooksInList(list.id, 'george'),
      hasLength(1),
    );
    expect(
      readingListService
          .searchBooksInList(list.id, 'casterbridge')
          .single
          .bookId,
      'b1',
    );
    expect(readingListService.searchBooksInList(list.id, 'missing'), isEmpty);
  });

  test('updates selected lists without changing unrelated list membership', () {
    var firstList = readingListService.createReadingList('First');
    var secondList = readingListService.createReadingList('Second');
    var unrelatedList = readingListService.createReadingList('Unrelated');
    readingListService.addBookToList(firstList.id, 'b1');
    readingListService.addBookToList(unrelatedList.id, 'b2');

    readingListService.updateBookReadingLists('b1', {secondList.id});

    expect(firstList.containsBook('b1'), isFalse);
    expect(secondList.containsBook('b1'), isTrue);
    expect(unrelatedList.containsBook('b2'), isTrue);
  });
}
