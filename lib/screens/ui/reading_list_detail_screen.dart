import 'package:flutter/material.dart';

import '../../model/book.dart';
import '../../model/reading_list.dart';
import '../../service/book_service.dart';
import '../../service/reading_list_service.dart';
import '../widgets/book_tile.dart';

class ReadingListDetailScreen extends StatefulWidget {
  final BookService bookService;
  final ReadingListService readingListService;
  final ReadingList list;
  final ValueChanged<Book> onBookTap;

  const ReadingListDetailScreen({
    super.key,
    required this.bookService,
    required this.readingListService,
    required this.list,
    required this.onBookTap,
  });

  @override
  State<ReadingListDetailScreen> createState() =>
      _ReadingListDetailScreenState();
}

class _ReadingListDetailScreenState extends State<ReadingListDetailScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var query = _searchController.text.trim().toLowerCase();
    var books = widget.readingListService.getListBooks(widget.list.id).where((
      book,
    ) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FD),
        title: Text(
          widget.list.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _deleteList,
            tooltip: 'Delete list',
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFB65364),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search books in this list',
                prefixIcon: const Icon(Icons.search, size: 19),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: books.isEmpty
                ? const Center(
                    child: Text(
                      'No books found in this list.',
                      style: TextStyle(color: Color(0xFF858998)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    itemCount: books.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      var book = books[index];
                      return Row(
                        children: [
                          Expanded(
                            child: BookTile(
                              book: book,
                              onTap: () => widget.onBookTap(book),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                widget.readingListService.removeBookFromList(
                                  widget.list.id,
                                  book.bookId,
                                );
                              });
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Color(0xFFB65364),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showBookPicker,
        backgroundColor: const Color(0xFF5144E8),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add books'),
      ),
    );
  }

  Future<void> _showBookPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        var books = widget.bookService.getAllBooks();
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: books.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    var book = books[index];
                    var isAdded = widget.list.containsBook(book.bookId);
                    return Row(
                      children: [
                        Expanded(
                          child: BookTile(
                            book: book,
                            onTap: () {
                              widget.onBookTap(book);
                            },
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (isAdded) {
                                widget.readingListService.removeBookFromList(
                                  widget.list.id,
                                  book.bookId,
                                );
                              } else {
                                widget.readingListService.addBookToList(
                                  widget.list.id,
                                  book.bookId,
                                );
                              }
                            });
                            setSheetState(() {});
                          },
                          icon: Icon(
                            isAdded
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                            color: const Color(0xFF5144E8),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _deleteList() async {
    var shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete list?'),
        content: Text('Delete "${widget.list.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB65364),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      widget.readingListService.deleteReadingList(widget.list.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
