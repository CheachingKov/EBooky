import 'dart:math';

import 'book_genre.dart';

final Random _random = Random();

class Book {
  final String bookId;
  final String title;
  final String author;
  final List<BookGenre> _genres;
  final String description;
  final String coverImg;
  final DateTime publishDate;
  final int pageCount;
  final double rating;

  Book({
    required this.bookId,
    required this.title,
    required this.author,
    required List<BookGenre> genres,
    required this.description,
    required this.coverImg,
    required this.publishDate,
    this.pageCount = 0,
    double? rating,
  }) : _genres = List.unmodifiable(genres),
       rating = rating ?? (3.5 + _random.nextInt(16) / 10);

  List<BookGenre> get genres => _genres;
}
