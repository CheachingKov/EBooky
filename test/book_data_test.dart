import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ebooky/data/book_data.dart';

void main() {
  group('sampleBooks', () {
    test('contains books with unique IDs and complete metadata', () {
      final ids = sampleBooks.map((book) => book.bookId).toSet();

      expect(sampleBooks, isNotEmpty);
      expect(ids, hasLength(sampleBooks.length));

      for (final book in sampleBooks) {
        expect(book.bookId.trim(), isNotEmpty, reason: 'Book ID: ${book.bookId}');
        expect(book.title.trim(), isNotEmpty, reason: 'Book ID: ${book.bookId}');
        expect(book.author.trim(), isNotEmpty, reason: 'Book ID: ${book.bookId}');
        expect(
          book.description.trim(),
          isNotEmpty,
          reason: 'Book ID: ${book.bookId}',
        );
        expect(book.genres, isNotEmpty, reason: 'Book ID: ${book.bookId}');
        expect(book.pageCount, greaterThan(0), reason: 'Book ID: ${book.bookId}');
      }
    });

    test('every cover image points to an existing banner asset', () {
      for (final book in sampleBooks) {
        expect(
          File(book.coverImg).existsSync(),
          isTrue,
          reason: 'Missing cover for ${book.bookId}: ${book.coverImg}',
        );
      }
    });
  });
}
