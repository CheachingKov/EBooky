import 'package:flutter/material.dart';

import '../../service/reading_list_service.dart';

class CreateReadingListScreen extends StatefulWidget {
  final ReadingListService readingListService;

  const CreateReadingListScreen({super.key, required this.readingListService});

  @override
  State<CreateReadingListScreen> createState() =>
      _CreateReadingListScreenState();
}

class _CreateReadingListScreenState extends State<CreateReadingListScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color.fromARGB(255, 117, 110, 211),
                        side: const BorderSide(color: Color.fromARGB(255, 208, 203, 255)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Create list',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Make a little space for your next great reads.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF858998)),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE8EAF0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'List name *',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _nameController,
                            maxLength: 50,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Weekend reads',
                              counterText: '',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Description (optional)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _descriptionController,
                            maxLines: 4,
                            maxLength: 200,
                            decoration: const InputDecoration(
                              hintText: 'What’s this list about?',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.all(12),
                            ),
                          ),
                          if (_errorText != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _errorText!,
                              style: const TextStyle(
                                color: Color(0xFFB65364),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'After creating your list, you can add books from your saved collection or find something new.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: Color(0xFF858998),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _createList,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5144E8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                          elevation: 0,
                        ),
                        child: const Text('Create list'),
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

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(18, 10, 18, 6),
      child: Row(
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
      ),
    );
  }

  void _createList() {
    try {
      widget.readingListService.createReadingList(
        _nameController.text,
        _descriptionController.text,
      );
      Navigator.pop(context, true);
    } on ArgumentError catch (error) {
      setState(() {
        _errorText = error.message.toString();
      });
    }
  }
}
