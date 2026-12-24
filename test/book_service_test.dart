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
    test('returns all books from the catalog', () {
      expect(bookService.getAllBooks(), hasLength(sampleBooks.length));
    });

    test('returns book details when book exists', () {
      final book = bookService.getBookById('b1');

      expect(book, isNotNull);
      expect(book!.title, 'The Mayor of Casterbridge');
      expect(book.author, 'Thomas Hardy');
    });

    test('returns null when book does not exist', () {
      expect(bookService.getBookById('non_existent_id'), isNull);
    });

    test('searches books by title, author, and genre', () {
      expect(bookService.searchBooks('deerslayer').single.bookId, 'b9');
      expect(bookService.searchBooks('ballantyne').single.bookId, 'b11');
      expect(bookService.searchBooks('horror').single.bookId, 'b36');
    });

    test('returns all books when query is empty or whitespace', () {
      expect(bookService.searchBooks(''), hasLength(sampleBooks.length));
      expect(bookService.searchBooks('   '), hasLength(sampleBooks.length));
    });

    test('filters books matching the genre', () {
      final mysteryBooks = bookService.getBooksByGenre(BookGenre.mystery);

      expect(mysteryBooks, isNotEmpty);
      expect(
        mysteryBooks.every((book) => book.genres.contains(BookGenre.mystery)),
        isTrue,
      );
      expect(mysteryBooks.any((book) => book.bookId == 'b38'), isTrue);
    });
  });
}
