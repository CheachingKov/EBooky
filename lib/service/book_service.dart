import '../data/book_data.dart';
import '../model/book.dart';
import '../model/book_genre.dart';

class BookService {
  final List<Book> _books;

  BookService({List<Book>? books}) : _books = List.of(books ?? sampleBooks);

  List<Book> getAllBooks() {
    return List.unmodifiable(_books);
  }

  Book? getBookById(String bookId) {
    var trimmedId = bookId.trim();
    if (trimmedId.isEmpty) {
      return null;
    }

    for (var book in _books) {
      if (book.bookId == trimmedId) {
        return book;
      }
    }
    return null;
  }

  Book? getBookByTitle(String title) {
    var trimmedTitle = title.trim().toLowerCase();
    if (trimmedTitle.isEmpty) {
      return null;
    }

    for (var book in _books) {
      if (book.title.toLowerCase() == trimmedTitle) {
        return book;
      }
    }
    return null;
  }

  List<Book> searchBooks(
    String query, {
    bool byTitle = true,
    bool byAuthor = true,
    bool byGenre = true,
    Set<BookGenre>? genres,
  }) {
    var trimmedQuery = query.trim().toLowerCase();

    List<Book> results = [];
    for (var book in _books) {
      if (genres != null && genres.isNotEmpty) {
        var matchesSelectedGenre = book.genres.any(
          (genre) => genres.contains(genre),
        );
        if (!matchesSelectedGenre) {
          continue;
        }
      }

      if (trimmedQuery.isEmpty) {
        results.add(book);
        continue;
      }

      var titleMatches =
          byTitle && book.title.toLowerCase().contains(trimmedQuery);
      var authorMatches =
          byAuthor && book.author.toLowerCase().contains(trimmedQuery);
      var genreMatches =
          byGenre &&
          book.genres.any(
            (genre) =>
                genre.name.toLowerCase().contains(trimmedQuery) ||
                _genreName(genre).toLowerCase().contains(trimmedQuery),
          );

      if (titleMatches || authorMatches || genreMatches) {
        results.add(book);
      }
    }

    return List.unmodifiable(results);
  }

  String _genreName(BookGenre genre) {
    if (genre == BookGenre.darkFantasy) {
      return 'Dark Fantasy';
    }
    if (genre == BookGenre.sliceOfLife) {
      return 'Slice of Life';
    }
    if (genre == BookGenre.sciFi) {
      return 'Sci-Fi';
    }
    return genre.name[0].toUpperCase() + genre.name.substring(1);
  }

  List<Book> getBooksByGenre(BookGenre genre) {
    List<Book> results = [];
    for (var book in _books) {
      if (book.genres.contains(genre)) {
        results.add(book);
      }
    }

    return List.unmodifiable(results);
  }

  List<BookGenre> getAllGenres() {
    return BookGenre.values;
  }
}
