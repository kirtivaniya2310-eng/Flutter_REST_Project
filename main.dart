import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local persistence
  await Hive.initFlutter();

  // Open a box named 'book_box'
  await Hive.openBox('book_box');

  runApp(const BookLibraryApp());
}

class BookLibraryApp extends StatelessWidget {
  const BookLibraryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Book Library',
      theme: ThemeData(primarySwatch: Colors.deepOrange, useMaterial3: true),
      home: const LibraryHome(),
    );
  }
}

class LibraryHome extends StatefulWidget {
  const LibraryHome({Key? key}) : super(key: key);

  @override
  _LibraryHomeState createState() => _LibraryHomeState();
}

class _LibraryHomeState extends State<LibraryHome> {
  final _bookBox = Hive.box('book_box');
  List<Map<String, dynamic>> _books = [];

  @override
  void initState() {
    super.initState();
    _refreshBooks();
  }

  // Read data from Hive
  void _refreshBooks() {
    final data = _bookBox.keys.map((key) {
      final item = _bookBox.get(key);
      return {
        "key": key,
        "title": item["title"] ?? '',
        "author": item["author"] ?? '',
      };
    }).toList();

    setState(() {
      _books = data.reversed.toList();
    });
  }

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();

  // Create & Update UI Form
  void _showBookForm(int? itemKey) {
    if (itemKey != null) {
      final existingBook = _books.firstWhere(
        (element) => element['key'] == itemKey,
      );
      _titleController.text = existingBook['title'];
      _authorController.text = existingBook['author'];
    } else {
      _titleController.clear();
      _authorController.clear();
    }

    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Book Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(labelText: 'Author Name'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final newBook = {
                  "title": _titleController.text,
                  "author": _authorController.text,
                };
                if (itemKey == null) {
                  await _bookBox.add(newBook);
                } else {
                  await _bookBox.put(itemKey, newBook);
                }
                _refreshBooks();
                Navigator.of(context).pop();
              },
              child: Text(itemKey == null ? 'Add to Library' : 'Update Book'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Delete Operation
  void _deleteBook(int itemKey) async {
    await _bookBox.delete(itemKey);
    _refreshBooks();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Book removed from library.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Digital Library'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: _books.isEmpty
          ? const Center(
              child: Text('Your library is empty. Add your first book!'),
            )
          : ListView.builder(
              itemCount: _books.length,
              itemBuilder: (_, index) {
                final currentBook = _books[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.book, color: Colors.deepOrange),
                    title: Text(
                      currentBook['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('by ${currentBook['author']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showBookForm(currentBook['key']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteBook(currentBook['key']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBookForm(null),
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
