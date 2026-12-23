import '../model/book.dart';
import '../model/book_genre.dart';
import 'book_service.dart';
import 'reading_service.dart';

class HomeService {
  final BookService bookService;
  final ReadingService readingService;

  HomeService({required this.bookService, required this.readingService});

  List<Book> getOpenedBooks() {
    return List.unmodifiable([
      for (var record in readingService.getReadingHistory()) record.book,
    ]);
  }

  List<Book> getRecommendedBooks() {
    var history = readingService.getReadingHistory();
    var openedIds = {for (var record in history) record.bookId};
    var genreCounts = <BookGenre, int>{};
    for (var record in history) {
      for (var genre in record.book.genres) {
        genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
      }
    }

    var books = bookService.getAllBooks().where((book) {
      return !openedIds.contains(book.bookId);
    }).toList();

    books.sort((a, b) {
      var aScore = 0;
      var bScore = 0;
      for (var genre in a.genres) {
        aScore += genreCounts[genre] ?? 0;
      }
      for (var genre in b.genres) {
        bScore += genreCounts[genre] ?? 0;
      }
      return bScore.compareTo(aScore);
    });
    return List.unmodifiable(books);
  }

  List<Book> getTrendingBooks() {
    var books = bookService.getAllBooks().toList();
    books.sort((a, b) => b.publishDate.compareTo(a.publishDate));
    return List.unmodifiable(books);
  }
}
