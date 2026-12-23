import 'package:flutter/material.dart';

import '../../model/book.dart';
import '../../model/book_genre.dart';
import '../../service/book_service.dart';

class SearchScreen extends StatefulWidget {
  final BookService bookService;
  final ValueChanged<Book> onBookTap;

  const SearchScreen({
    super.key,
    required this.bookService,
    required this.onBookTap,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<BookGenre> _selectedGenres = {};
  final Set<String> _searchFields = {'title'};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                          hintText: 'Search novels, authors, or genres',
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
      onTap: () => widget.onBookTap(book),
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
                        '★ ${book.rating.toStringAsFixed(1)}',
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
    return widget.bookService.searchBooks(
      _searchController.text,
      byTitle: _searchFields.contains('title'),
      byAuthor: _searchFields.contains('author'),
      byGenre: true,
      genres: _selectedGenres,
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
