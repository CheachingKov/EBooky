import 'package:flutter/material.dart';

import '../../model/book.dart';
import '../../model/reading_list.dart';
import '../../service/book_service.dart';
import '../../service/reading_list_service.dart';
import '../../service/reading_service.dart';
import '../widgets/book_tile.dart';
import 'create_reading_list_screen.dart';
import 'reading_list_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  final BookService bookService;
  final ReadingListService readingListService;
  final ReadingService readingService;
  final int initialTab;
  final ValueChanged<Book> onBookTap;

  const LibraryScreen({
    super.key,
    required this.bookService,
    required this.readingListService,
    required this.readingService,
    this.initialTab = 0,
    required this.onBookTap,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                const Text(
                  'My Library',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'A little order for your next great read.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF858998)),
                ),
                const SizedBox(height: 18),
                _buildTabs(),
                const SizedBox(height: 18),
                if (_selectedTab == 0) _buildLists() else _buildHistory(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return const Row(
      children: [
        Expanded(
          child: Text(
            'eBooky',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        Icon(Icons.notifications_none, size: 21),
        SizedBox(width: 12),
        CircleAvatar(
          radius: 15,
          backgroundColor: Color(0xFFE9ECF4),
          child: Icon(Icons.person, size: 18, color: Color(0xFF7B8090)),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [_buildTab('Lists', 0), _buildTab('History', 1)]),
    );
  }

  Widget _buildTab(String label, int index) {
    var selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5144E8) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF686C78),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLists() {
    var lists = widget.readingListService.searchReadingLists(
      _searchController.text,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your lists',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            SizedBox(
              height: 40,
              child: ElevatedButton.icon(
                onPressed: _createList,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5144E8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.add, size: 15),
                label: const Text(
                  'Create list',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search your lists',
            prefixIcon: const Icon(Icons.search, size: 18),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (lists.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Center(
              child: Text(
                _searchController.text.isEmpty
                    ? 'Create a list to save books together.'
                    : 'No lists found',
                style: const TextStyle(color: Color(0xFF858998)),
              ),
            ),
          )
        else
          for (var list in lists) _buildListCard(list),
      ],
    );
  }

  Widget _buildListCard(ReadingList list) {
    var books = widget.readingListService.getListBooks(list.id);
    var visibleBooks = books.take(2).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  list.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${books.length} ${books.length == 1 ? 'book' : 'books'}',
                style: const TextStyle(fontSize: 10, color: Color(0xFF777C88)),
              ),
            ],
          ),
          if (list.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              list.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF858998)),
            ),
          ],
          const SizedBox(height: 10),
          if (visibleBooks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No books in this list yet',
                style: TextStyle(fontSize: 12, color: Color(0xFF858998)),
              ),
            )
          else
            for (var book in visibleBooks) _buildListBookRow(list, book),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: TextButton(
              onPressed: () => _openList(list),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF3F2FF),
                foregroundColor: const Color(0xFF5144E8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(books.length > 2 ? 'Expand list' : 'Open list'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListBookRow(ReadingList list, Book book) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Image.asset(
              book.coverImg,
              width: 42,
              height: 58,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: () => widget.onBookTap(book),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    book.author,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF777C88),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                widget.readingListService.removeBookFromList(
                  list.id,
                  book.bookId,
                );
              });
            },
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.remove_circle_outline,
              size: 18,
              color: Color(0xFFB65364),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    var history = widget.readingService.getReadingHistory();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Timeline & Sessions',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(
              child: Text(
                'Books you start reading will appear here.',
                style: TextStyle(color: Color(0xFF858998)),
              ),
            ),
          )
        else
          for (var record in history)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 8,
                        color: Color(0xFF5144E8),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _formatActivityTime(record.lastReadAt),
                        style: const TextStyle(
                          color: Color(0xFF5144E8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BookTile(
                    book: record.book,
                    onTap: () => widget.onBookTap(record.book),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  String _formatActivityTime(DateTime time) {
    var now = DateTime.now();
    var today = DateTime(now.year, now.month, now.day);
    var date = DateTime(time.year, time.month, time.day);
    var difference = today.difference(date).inDays;
    var hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    var minute = time.minute.toString().padLeft(2, '0');
    var period = time.hour >= 12 ? 'PM' : 'AM';
    var formattedTime = '$hour:$minute $period';

    if (difference == 0) {
      return 'Today at $formattedTime';
    }
    if (difference == 1) {
      return 'Yesterday at $formattedTime';
    }
    return '${time.month}/${time.day}/${time.year} at $formattedTime';
  }

  Future<void> _createList() async {
    var created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateReadingListScreen(
          readingListService: widget.readingListService,
        ),
      ),
    );
    if (created == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _openList(ReadingList list) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => ReadingListDetailScreen(
          bookService: widget.bookService,
          readingListService: widget.readingListService,
          list: list,
          onBookTap: widget.onBookTap,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }
}
