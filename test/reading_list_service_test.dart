import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/service/book_service.dart';
import 'package:ebooky/service/reading_list_service.dart';

void main() {
  late BookService bookService;
  late ReadingListService readingListService;

  setUp(() {
    bookService = BookService(books: sampleBooks);
    readingListService = ReadingListService(bookService: bookService);
  });

  group('ReadingListService', () {
    test('creates a reading list with a valid name and description', () {
      final list = readingListService.createReadingList(
        'Personal Favorites',
        'Novels I love to re-read.',
      );

      expect(list.id, equals('rl-1'));
      expect(list.name, equals('Personal Favorites'));
      expect(list.description, equals('Novels I love to re-read.'));
      expect(list.isEmpty, isTrue);
    });

    test('throws ArgumentError if name is empty or exceeds 50 characters', () {
      expect(
        () => readingListService.createReadingList(''),
        throwsArgumentError,
      );
      expect(
        () => readingListService.createReadingList('   '),
        throwsArgumentError,
      );
      expect(
        () => readingListService.createReadingList('A' * 51),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError if duplicate name exists (case-insensitive)', () {
      readingListService.createReadingList('Mystery Novels');

      expect(
        () => readingListService.createReadingList('mystery novels'),
        throwsArgumentError,
      );
    });

    test('deletes a reading list without deleting catalog books', () {
      final list = readingListService.createReadingList('Novel Club');
      readingListService.addBookToList(list.id, 'b1');

      expect(readingListService.deleteReadingList(list.id), isTrue);
      expect(readingListService.getAllReadingLists(), isEmpty);
      expect(bookService.getBookById('b1'), isNotNull);
    });

    test('adds an existing book to a list', () {
      final list = readingListService.createReadingList('Favorites');

      expect(readingListService.addBookToList(list.id, 'b1'), isTrue);
      expect(list.bookCount, equals(1));
      expect(list.containsBook('b1'), isTrue);
    });

    test('prevents adding the same book twice to the same list', () {
      final list = readingListService.createReadingList('Favorites');

      expect(readingListService.addBookToList(list.id, 'b1'), isTrue);
      expect(readingListService.addBookToList(list.id, 'b1'), isFalse);
      expect(list.bookCount, equals(1));
    });

    test('removes a book from a list', () {
      final list = readingListService.createReadingList('Favorites');
      readingListService.addBookToList(list.id, 'b1');

      expect(readingListService.removeBookFromList(list.id, 'b1'), isTrue);
      expect(list.bookCount, equals(0));
      expect(list.containsBook('b1'), isFalse);
    });

    test('returns list books sorted alphabetically (A-Z)', () {
      final list = readingListService.createReadingList('Mixed List');
      readingListService.addBookToList(list.id, 'b1');
      readingListService.addBookToList(list.id, 'b2');
      readingListService.addBookToList(list.id, 'b3');
      readingListService.addBookToList(list.id, 'b4');

      final books = readingListService.getListBooks(list.id);

      expect(books.map((book) => book.title).toList(), [
        'The Last of the Mohicans',
        'The Mayor of Casterbridge',
        'The Mill on the Floss',
        'The Return of the Native',
      ]);
    });
  });
}
