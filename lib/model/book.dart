import 'book_genre.dart';

class Book {
  final String bookId;
  final String title;
  final String author;
  final List<BookGenre> _genres;
  final String description;
  final String coverImg;
  final DateTime publishDate;
  final int pageCount;

  Book({
    required this.bookId,
    required this.title,
    required this.author,
    required List<BookGenre> genres,
    required this.description,
    required this.coverImg,
    required this.publishDate,
    this.pageCount = 0,
  }) : _genres = List.unmodifiable(genres);

  List<BookGenre> get genres => _genres;
}
