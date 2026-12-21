import 'package:flutter/material.dart';

import '../../model/book.dart';
import '../../model/book_genre.dart';
import '../../service/reading_list_service.dart';

class BookDetailsScreen extends StatelessWidget {
  final Book book;
  final VoidCallback onStartReading;
  final ReadingListService readingListService;
  final VoidCallback onListsChanged;

  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.onStartReading,
    required this.readingListService,
    required this.onListsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Book Details',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  Positioned(
                    right: 16,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: const Color(0xFFE9ECF4),
                      child: const Icon(
                        Icons.person,
                        size: 18,
                        color: Color(0xFF7B8090),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.arrow_back, size: 22),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18000000),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset(
                            book.coverImg,
                            width: 145,
                            height: 210,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 145,
                                height: 210,
                                color: const Color(0xFFE8EAF0),
                                child: const Icon(
                                  Icons.menu_book,
                                  size: 48,
                                  color: Color(0xFF7B8090),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        book.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        book.author,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF686C78),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        'Publication Date: ${_formatDate(book.publishDate)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF454957),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildStats(),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 7,
                      children: [
                        for (var genre in book.genres)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EEFF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _genreName(genre),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildListSection(context),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: onStartReading,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5144E8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.menu_book, size: 17),
                        label: const Text(
                          'Start Reading',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Synopsis',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      book.description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: Color(0xFF555967),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListSection(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setSectionState) {
        var bookLists = readingListService.getReadingListsForBook(book.bookId);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8EAF0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your lists',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                bookLists.isEmpty
                    ? 'Save this book to one or more lists.'
                    : 'Added to ${bookLists.length} ${bookLists.length == 1 ? 'list' : 'lists'}.',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF777C88),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: () => _showListPicker(context, setSectionState),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5144E8),
                    side: const BorderSide(color: Color(0xFF5144E8)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: const Icon(Icons.playlist_add, size: 19),
                  label: const Text('Add to list'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showListPicker(
    BuildContext context,
    StateSetter refreshSection,
  ) async {
    var lists = readingListService.getAllReadingLists();
    var selectedListIds = <String>{
      for (var list in readingListService.getReadingListsForBook(book.bookId))
        list.id,
    };

    var saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.62,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add to list',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF777C88),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: lists.isEmpty
                            ? const Center(
                                child: Text(
                                  'Create a list in My Library first.',
                                  style: TextStyle(
                                    color: Color(0xFF777C88),
                                  ),
                                ),
                              )
                            : ListView(
                                children: [
                                  for (var list in lists)
                                    CheckboxListTile(
                                      value: selectedListIds.contains(list.id),
                                      title: Text(list.name),
                                      subtitle: Text(
                                        '${list.bookCount} ${list.bookCount == 1 ? 'book' : 'books'}',
                                      ),
                                      activeColor: const Color(0xFF5144E8),
                                      contentPadding: EdgeInsets.zero,
                                      onChanged: (selected) {
                                        setSheetState(() {
                                          if (selected == true) {
                                            selectedListIds.add(list.id);
                                          } else {
                                            selectedListIds.remove(list.id);
                                          }
                                        });
                                      },
                                    ),
                                ],
                              ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5144E8),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            elevation: 0,
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true) {
      for (var list in lists) {
        if (selectedListIds.contains(list.id)) {
          readingListService.addBookToList(list.id, book.bookId);
        } else if (list.containsBook(book.bookId)) {
          readingListService.removeBookFromList(list.id, book.bookId);
        }
      }
      onListsChanged();
      refreshSection(() {});
    }
  }

  Widget _buildStats() {
    var readTime = book.pageCount > 0
        ? '${(book.pageCount / 50).toStringAsFixed(1)} hrs'
        : '—';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _BookStat(
            value: book.pageCount > 0 ? '${book.pageCount}' : '—',
            label: 'pages',
          ),
          _BookStat(value: readTime, label: 'est. read time'),
          _BookStat(value: '${book.publishDate.year}', label: 'published'),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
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

class _BookStat extends StatelessWidget {
  final String value;
  final String label;

  const _BookStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Color(0xFF686C78)),
          ),
        ],
      ),
    );
  }
}
