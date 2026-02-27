import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'note_model.dart';

class StorageService {
  static const String _key = 'smart_notes_data';

  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> jsonList = notes.map((note) => note.toJson()).toList();
    await prefs.setStringList(_key, jsonList);
  }

  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? jsonList = prefs.getStringList(_key);
    if (jsonList == null) return [];
    return jsonList.map((item) => Note.fromMap(json.decode(item))).toList();
  }
}
