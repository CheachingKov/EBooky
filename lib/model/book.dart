import 'package:ebooky/model/book_page.dart';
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
  final List<BookPage> _pages;

  Book({
    required this.bookId,
    required this.title,
    required this.author,
    required List<BookGenre> genres,
    required this.description,
    required this.coverImg,
    required this.publishDate,
    int? pageCount,
    List<BookPage> pages = const [],
  })  : _genres = List.unmodifiable(genres),
        _pages = List.unmodifiable(pages),
        pageCount = pageCount ?? pages.length;

  List<BookGenre> get genres => _genres;
  List<BookPage> get pages => _pages;

  int get totalPages => _pages.length;
  bool get hasContent => _pages.isNotEmpty;
}
