import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/model/book_genre.dart';
import 'package:ebooky/service/book_service.dart';

void main() {
  late BookService bookService;

  setUp(() {
    bookService = BookService(books: sampleBooks);
  });

  group('BookService', () {
    // Browse All Books
    group('getAllBooks', () {
      test('returns all books from the catalog', () {
        final books = bookService.getAllBooks();
        expect(books, hasLength(sampleBooks.length));
      });

      test('returns an unmodifiable list', () {
        expect(
          () => bookService.getAllBooks().clear(),
          throwsUnsupportedError,
        );
      });
    });

    // View Book Details (getBookById)
    group('getBookById', () {
      test('returns book details when book exists', () {
        final book = bookService.getBookById('b1');

        expect(book, isNotNull);
        expect(book!.title, 'The Mayor of Casterbridge');
        expect(book.author, 'Thomas Hardy');
        expect(book.genres, contains(BookGenre.historical));
        expect(book.publishDate, equals(DateTime(1886)));
        expect(book.description, isNotEmpty);
      });

      test('returns null when book does not exist (book not found)', () {
        final book = bookService.getBookById('non_existent_id');
        expect(book, isNull);
      });

      test('returns null for empty or whitespace bookId', () {
        expect(bookService.getBookById(''), isNull);
        expect(bookService.getBookById('   '), isNull);
      });
    });

    // View Book Details by Title (getBookByTitle)
    group('getBookByTitle', () {
      test('returns book details when title matches', () {
        final book = bookService.getBookByTitle('The Mayor of Casterbridge');

        expect(book, isNotNull);
        expect(book!.bookId, 'b1');
        expect(book.author, 'Thomas Hardy');
      });

      test('matching is case-insensitive and trims whitespace', () {
        final book = bookService.getBookByTitle(
          '  the mayor of casterbridge  ',
        );

        expect(book, isNotNull);
        expect(book!.bookId, 'b1');
      });

      test('returns null when book title does not exist (book not found)', () {
        final book = bookService.getBookByTitle('Non Existent Title');
        expect(book, isNull);
      });

      test('returns null for empty or whitespace title', () {
        expect(bookService.getBookByTitle(''), isNull);
        expect(bookService.getBookByTitle('   '), isNull);
      });
    });

    // Search Books
    group('searchBooks', () {
      test('searches books by title (case-insensitive substring)', () {
        final results = bookService.searchBooks('CASTERBRIDGE');
        expect(results.map((book) => book.bookId), containsAll(['b1', 'b5']));
        expect(results, hasLength(2));
        expect(results.first.bookId, 'b1');
      });

      test('searches books by author (case-insensitive substring)', () {
        final results = bookService.searchBooks('leroux');
        expect(results.map((book) => book.bookId), contains('b38'));
      });

      test('searches books by genre name', () {
        final expected = sampleBooks
            .where(
              (book) => book.genres.any(
                (genre) => genre.name.toLowerCase().contains('psychological'),
              ),
            )
            .map((book) => book.bookId);
        final results = bookService.searchBooks('PSYCHOLOGICAL');

        expect(results.map((book) => book.bookId), unorderedEquals(expected));
        expect(results, isNotEmpty);
      });

      test('returns empty list when no book matches query (book not found)', () {
        final results = bookService.searchBooks('unknown query 12345');
        expect(results, isEmpty);
      });

      test('returns all books when query is empty or whitespace', () {
        expect(bookService.searchBooks(''), hasLength(sampleBooks.length));
        expect(bookService.searchBooks('   '), hasLength(sampleBooks.length));
      });
    });

    // Filter by Genre
    group('getBooksByGenre', () {
      test('filters books matching the genre', () {
        final mysteryBooks = bookService.getBooksByGenre(BookGenre.mystery);
        final expected = sampleBooks
            .where((book) => book.genres.contains(BookGenre.mystery))
            .map((book) => book.bookId);

        expect(mysteryBooks.map((book) => book.bookId), unorderedEquals(expected));
        expect(mysteryBooks, isNotEmpty);
      });

      test('filters another genre correctly', () {
        final fantasyBooks = bookService.getBooksByGenre(BookGenre.fantasy);
        final expected = sampleBooks
            .where((book) => book.genres.contains(BookGenre.fantasy))
            .map((book) => book.bookId);

        expect(fantasyBooks.map((book) => book.bookId), unorderedEquals(expected));
      });

      test('returns empty list if genre has no books', () {
        final horrorBooks = bookService.getBooksByGenre(BookGenre.horror);
        expect(horrorBooks, isEmpty);
      });

      test('returns an unmodifiable list', () {
        expect(
          () => bookService.getBooksByGenre(BookGenre.mystery).clear(),
          throwsUnsupportedError,
        );
      });
    });

    // Browse All Genres
    group('getAllGenres', () {
      test('returns all predefined BookGenre enum values', () {
        final genres = bookService.getAllGenres();
        expect(genres, equals(BookGenre.values));
        expect(genres, contains(BookGenre.action));
        expect(genres, contains(BookGenre.fantasy));
        expect(genres, contains(BookGenre.mystery));
        expect(genres, contains(BookGenre.romance));
        expect(genres, contains(BookGenre.sciFi));
      });
    });
  });
}
