import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';
import 'package:ebooky/service/book_service.dart';
import 'package:ebooky/service/library_service.dart';

void main() {
  late LibraryService libraryService;

  const bookId = 'b1';

  setUp(() {
    libraryService = LibraryService(
      bookService: BookService(books: sampleBooks),
    );
  });

  group('LibraryService', () {

    // Get Library Items
    group('getLibraryItems', () {
      test('returns an empty list initially', () {
        expect(libraryService.getLibraryItems(), isEmpty);
      });

      test('returns an unmodifiable list', () {
        expect(
          () => libraryService.getLibraryItems().clear(),
          throwsUnsupportedError,
        );
      });
    });


    // Contains Book
    group('containsBook', () {
      test('returns false when book is not in library', () {
        expect(libraryService.containsBook(bookId), isFalse);
      });

      test('returns true when book is added to library', () {
        libraryService.addBook(bookId);
        expect(libraryService.containsBook(bookId), isTrue);
      });
    });

    // Add to Library
    group('addToLibrary', () {
      test('adds an existing book successfully', () {
        final item = libraryService.addToLibrary(bookId);

        expect(libraryService.getLibraryItems(), hasLength(1));
        expect(item.book.bookId, bookId);
      });

      test('does not add the same book twice', () {
        final first = libraryService.addToLibrary(bookId);
        final second = libraryService.addToLibrary(bookId);

        expect(libraryService.getLibraryItems(), hasLength(1));
        expect(identical(first, second), isTrue);
      });

      test('throws ArgumentError for nonexistent book', () {
        expect(
          () => libraryService.addToLibrary('INVALID'),
          throwsArgumentError,
        );

        expect(libraryService.getLibraryItems(), isEmpty);
      });
    });

    // Remove from Library
    group('removeFromLibrary', () {
      test('removes an existing book', () {
        libraryService.addToLibrary(bookId);

        final result = libraryService.removeFromLibrary(bookId);

        expect(result, isTrue);
        expect(libraryService.getLibraryItems(), isEmpty);
      });

      test('returns false for nonexistent book', () {
        final result = libraryService.removeFromLibrary('INVALID');

        expect(result, isFalse);
      });
    });
  });
}
