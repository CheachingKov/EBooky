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

void main() {
  runApp(const EbookyApp());
}

class EbookyApp extends StatelessWidget {
  const EbookyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EBooky',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FD),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3153F4)),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BookService _bookService;
  late final ReadingListService _readingListService;
  late final ReadingService _readingService;
  final TextEditingController _searchController = TextEditingController();
  final Set<BookGenre> _selectedGenres = {};
  final Set<String> _searchFields = {'title'};
  final Set<String> _openedBookIds = {};
  int _selectedNav = 0;
  bool _searchMode = false;
  bool _libraryMode = false;

  @override
  void initState() {
    super.initState();
    _bookService = BookService(books: sampleBooks);
    _readingListService = ReadingListService(bookService: _bookService);
    _readingService = ReadingService(bookService: _bookService);
    var defaultList = _readingListService.createReadingList('Up next');
    _readingListService.addBookToList(defaultList.id, 'b1');
    _readingListService.addBookToList(defaultList.id, 'b3');
    _openedBookIds.addAll(['b1', 'b3']);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _libraryMode
            ? _buildLibraryScreen()
            : _searchMode
            ? _buildSearchScreen()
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
                onPressed: () {},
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
                onPressed: () {},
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

  Widget _buildSearchScreen() {
    var results = _getSearchResults();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'eBooky',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8EAEE)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: Color(0xFF777C88),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Search novels or authors',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Browse novels by genre',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildGenreChip('All Genre', null),
                    const SizedBox(width: 6),
                    _buildGenreChip('Adventure', BookGenre.adventure),
                    const SizedBox(width: 6),
                    _buildGenreChip('Comedy', BookGenre.comedy),
                    const SizedBox(width: 6),
                    _buildGenreChip('Fantasy', BookGenre.fantasy),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildSearchFieldChip('By Title', 'title'),
                  const SizedBox(width: 7),
                  _buildSearchFieldChip('By Author', 'author'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Text(
                    'No Book Found',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                  itemCount: results.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _buildSearchResultTile(results[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGenreChip(String label, BookGenre? genre) {
    var selected = genre == null
        ? _selectedGenres.isEmpty
        : _selectedGenres.contains(genre);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (genre == null) {
            if (_selectedGenres.isEmpty) {
              _showAllGenres();
            } else {
              _selectedGenres.clear();
            }
          } else {
            if (_selectedGenres.contains(genre)) {
              _selectedGenres.remove(genre);
            } else {
              _selectedGenres.add(genre);
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3153F4) : const Color(0xFFEDEFF3),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF565A66),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchFieldChip(String label, String field) {
    var selected = _searchFields.contains(field);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            if (_searchFields.length > 1) {
              _searchFields.remove(field);
            }
          } else {
            _searchFields.add(field);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3153F4) : const Color(0xFFEDEFF3),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF565A66),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultTile(Book book) {
    return InkWell(
      onTap: () => _openBook(book),
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                book.coverImg,
                width: 64,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    book.author,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6D7280),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      _SearchTag(
                        '★ 4.8',
                        const Color(0xFFFFF1D7),
                        const Color(0xFFCC7800),
                      ),
                      for (var genre in book.genres.take(3))
                        _SearchTag(
                          _genreName(genre),
                          const Color(0xFFF2F3F7),
                          const Color(0xFF686C78),
                        ),
                    ],
                  ),
                ],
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

  void _showAllGenres() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'All Genres',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var genre in BookGenre.values)
                          GestureDetector(
                            onTap: () {
                              setSheetState(() {});
                              setState(() {
                                if (_selectedGenres.contains(genre)) {
                                  _selectedGenres.remove(genre);
                                } else {
                                  _selectedGenres.add(genre);
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedGenres.contains(genre)
                                    ? const Color(0xFF3153F4)
                                    : const Color(0xFFEDEFF3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                _genreName(genre),
                                style: TextStyle(
                                  color: _selectedGenres.contains(genre)
                                      ? Colors.white
                                      : const Color(0xFF565A66),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Book> _getSearchResults() {
    var query = _searchController.text.trim().toLowerCase();
    var results = <Book>[];

    for (var book in _bookService.getAllBooks()) {
      var genreMatches = true;
      if (_selectedGenres.isNotEmpty) {
        genreMatches = false;
        for (var genre in _selectedGenres) {
          if (book.genres.contains(genre)) {
            genreMatches = true;
          }
        }
      }
      if (!genreMatches) {
        continue;
      }

      if (query.isEmpty) {
        results.add(book);
      } else {
        var titleMatches =
            _searchFields.contains('title') &&
            book.title.toLowerCase().contains(query);
        var authorMatches =
            _searchFields.contains('author') &&
            book.author.toLowerCase().contains(query);
        if (titleMatches || authorMatches) {
          results.add(book);
        }
      }
    }
    return results;
  }

  List<Book> _getOpenedBooks() {
    var books = <Book>[];
    for (var bookId in _openedBookIds) {
      var book = _bookService.getBookById(bookId);
      if (book != null) {
        books.add(book);
      }
    }
    return books;
  }

  List<Book> _getRecommendedBooks() {
    var genreCounts = <BookGenre, int>{};
    for (var bookId in _openedBookIds) {
      var book = _bookService.getBookById(bookId);
      if (book != null) {
        for (var genre in book.genres) {
          genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
        }
      }
    }

    var books = _bookService.getAllBooks().where((book) {
      return !_openedBookIds.contains(book.bookId);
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
    setState(() {
      _openedBookIds.add(book.bookId);
    });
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
      onBookTap: _openBook,
    );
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
}

class _SearchTag extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _SearchTag(this.label, this.background, this.foreground);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label, style: TextStyle(color: foreground, fontSize: 10)),
    );
  }
}
