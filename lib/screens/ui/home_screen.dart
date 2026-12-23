import 'package:flutter/material.dart';

import '../../data/book_data.dart';
import '../../model/book.dart';
import '../../model/book_genre.dart';
import '../../service/book_service.dart';
import '../../service/reading_list_service.dart';
import '../../service/reading_service.dart';
import '../widgets/book_tile.dart';
import 'book_details_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BookService _bookService;
  late final ReadingListService _readingListService;
  late final ReadingService _readingService;
  int _selectedNav = 0;
  int _libraryTab = 0;
  bool _searchMode = false;
  bool _libraryMode = false;

  @override
  void initState() {
    super.initState();
    _bookService = BookService(books: sampleBooks);
    _readingListService = ReadingListService(bookService: _bookService);
    _readingService = ReadingService(bookService: _bookService);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _libraryMode
            ? _buildLibraryScreen()
            : _searchMode
            ? SearchScreen(
                bookService: _bookService,
                onBookTap: _openBook,
              )
            : _buildHomeScreen(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeScreen() {
    var recommended = _getRecommendedBooks();
    var trending = _getTrendingBooks();
    var openedBooks = _getOpenedBooks();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'eBooky',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              Icon(Icons.notifications_none),
              SizedBox(width: 10),
              CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFE9ECF4),
                child: Icon(Icons.person, size: 19, color: Color(0xFF7B8090)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Good morning, Ching',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildSearchField(),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Continue Reading',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedNav = 2;
                    _libraryTab = 1;
                    _searchMode = false;
                    _libraryMode = true;
                  });
                },
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('History', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (openedBooks.isEmpty)
            const Text('No books opened yet')
          else
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.92),
                padEnds: false,
                itemCount: openedBooks.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _buildContinueCard(openedBooks[index]),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Recommended For You',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'Novels picked for your reading taste',
            style: TextStyle(fontSize: 11, color: Color(0xFF898C95)),
          ),
          const SizedBox(height: 10),
          _buildBookPages(recommended),
          const SizedBox(height: 10),
          const Text(
            'Trending Releases',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'Popular by release week',
            style: TextStyle(fontSize: 11, color: Color(0xFF898C95)),
          ),
          const SizedBox(height: 10),
          _buildBookPages(trending),
        ],
      ),
    );
  }

  Widget _buildBookPages(List<Book> books) {
    return SizedBox(
      height: 208,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.88),
        padEnds: false,
        itemCount: (books.length / 2).ceil(),
        itemBuilder: (context, index) {
          var start = index * 2;
          var end = start + 2;
          if (end > books.length) {
            end = books.length;
          }
          var pageBooks = books.sublist(start, end);
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Column(
              children: [
                for (var book in pageBooks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BookTile(book: book, onTap: () => _openBook(book)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _searchMode = true;
          _selectedNav = 1;
        });
      },
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8)],
        ),
        child: const Row(
          children: [
            Icon(Icons.search, size: 20, color: Color(0xFF777C88)),
            SizedBox(width: 9),
            Text(
              'Search novels or authors',
              style: TextStyle(color: Color(0xFF777C88), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueCard(Book book) {
    return InkWell(
      onTap: () => _openBook(book),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x10000000), blurRadius: 10),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      book.coverImg,
                      width: 74,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          book.author,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF777C88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () => _openBook(book),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3153F4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.play_arrow, size: 16),
                label: const Text('Continue Reading'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedNav,
      selectedItemColor: const Color(0xFF3153F4),
      unselectedItemColor: const Color(0xFF696D77),
      selectedLabelStyle: const TextStyle(fontSize: 11),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      onTap: (index) {
        setState(() {
          _selectedNav = index;
          _searchMode = index == 1;
          _libraryMode = index == 2;
          if (index == 2) {
            _libraryTab = 0;
          }
        });
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search),
          activeIcon: Icon(Icons.search),
          label: 'Search',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: 'My Library',
        ),
      ],
    );
  }

  List<Book> _getOpenedBooks() {
    return [
      for (var record in _readingService.getReadingHistory()) record.book,
    ];
  }

  List<Book> _getRecommendedBooks() {
    var history = _readingService.getReadingHistory();
    var openedIds = {for (var record in history) record.bookId};
    var genreCounts = <BookGenre, int>{};
    for (var record in history) {
      for (var genre in record.book.genres) {
        genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
      }
    }

    var books = _bookService.getAllBooks().where((book) {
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
    return books;
  }

  List<Book> _getTrendingBooks() {
    var books = _bookService.getAllBooks().toList();
    books.sort((a, b) => b.publishDate.compareTo(a.publishDate));
    return books;
  }

  void _openBook(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailsScreen(
          book: book,
          readingListService: _readingListService,
          onListsChanged: () {
            setState(() {});
          },
          onStartReading: () {
            setState(() {
              _readingService.recordBookOpened(book.bookId);
            });
          },
        ),
      ),
    );
  }

  Widget _buildLibraryScreen() {
    return LibraryScreen(
      bookService: _bookService,
      readingListService: _readingListService,
      readingService: _readingService,
      initialTab: _libraryTab,
      onBookTap: _openBook,
    );
  }
}
