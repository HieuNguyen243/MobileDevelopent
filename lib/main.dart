import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'note_model.dart';
import 'storage_service.dart';
import 'edit_screen.dart';

void main() {
  runApp(const SmartNoteApp());
}

class SmartNoteApp extends StatelessWidget {
  const SmartNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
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
  List<Note> _allNotes = [];
  List<Note> _filteredNotes = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final notes = await StorageService.loadNotes();
    setState(() {
      _allNotes = notes..sort((a, b) => b.dateTime.compareTo(a.dateTime));
      _filteredNotes = _allNotes;
    });
  }

  void _searchNotes(String query) {
    setState(() {
      _filteredNotes =
          _allNotes
              .where((n) => n.title.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  Future<void> _addOrUpdateNote(Note? existingNote) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditScreen(note: existingNote)),
    );

    if (result != null && result is Note) {
      setState(() {
        if (existingNote != null) {
          _allNotes.removeWhere((n) => n.id == existingNote.id);
        }
        _allNotes.insert(0, result);
        _filteredNotes = _allNotes;
      });
      StorageService.saveNotes(_allNotes);
    }
  }

  Future<bool?> _deleteNote(int index) async {
    bool confirm = await showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Xác nhận"),
            content: const Text("Bạn có chắc chắn muốn xóa ghi chú này không?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Hủy"),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Xóa"),
              ),
            ],
          ),
    );

    if (confirm) {
      setState(() {
        _allNotes.removeWhere((n) => n.id == _filteredNotes[index].id);
        _filteredNotes = _allNotes;
      });
      StorageService.saveNotes(_allNotes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // HIẾU CHÚ Ý: Đổi tên và MSSV tại đây
        title: const Text("Smart Note - Nguyễn Ngọc Hiếu - 2351160519"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SearchBar(
              controller: _searchController,
              hintText: "Tìm kiếm ghi chú...",
              leading: const Icon(Icons.search),
              onChanged: _searchNotes,
            ),
          ),
          Expanded(
            child:
                _filteredNotes.isEmpty
                    ? Center(
                      child: Opacity(
                        opacity: 0.5,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.note_alt_outlined, size: 80),
                            const SizedBox(height: 16),
                            const Text(
                              "Bạn chưa có ghi chú nào, hãy tạo mới nhé!",
                            ),
                          ],
                        ),
                      ),
                    )
                    : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: MasonryGridView.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        itemCount: _filteredNotes.length,
                        itemBuilder: (context, index) {
                          final note = _filteredNotes[index];
                          return Dismissible(
                            key: Key(note.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              decoration: BoxDecoration(
                                color: Colors.red.shade400,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (_) => _deleteNote(index),
                            child: GestureDetector(
                              onTap: () => _addOrUpdateNote(note),
                              child: Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        note.content,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        DateFormat(
                                          'dd/MM/yyyy HH:mm',
                                        ).format(note.dateTime),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _addOrUpdateNote(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
