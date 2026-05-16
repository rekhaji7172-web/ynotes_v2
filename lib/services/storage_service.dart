import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/note.dart';

class StorageService {
  static const String _tasksKey = 'ynotes_tasks';
  static const String _notesKey = 'ynotes_notes';
  static const String _flashcardsKey = 'ynotes_flashcards';

  static Future<List<Task>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString(_tasksKey);
    if (tasksJson == null) return [];
    final List<dynamic> decoded = jsonDecode(tasksJson);
    return decoded.map((item) => Task.fromJson(item)).toList();
  }

  static Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => t.toJson()).toList()));
  }

  static Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString(_notesKey);
    if (notesJson == null) return [];
    final List<dynamic> decoded = jsonDecode(notesJson);
    return decoded.map((item) => Note.fromJson(item)).toList();
  }

  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, jsonEncode(notes.map((n) => n.toJson()).toList()));
  }

  static Future<List<Map<String, String>>> getFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final String? json = prefs.getString(_flashcardsKey);
    if (json == null) return _defaultFlashcards();
    final List<dynamic> decoded = jsonDecode(json);
    return decoded.map((item) => Map<String, String>.from(item)).toList();
  }

  static Future<void> saveFlashcards(List<Map<String, String>> cards) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_flashcardsKey, jsonEncode(cards));
  }

  static List<Map<String, String>> _defaultFlashcards() {
    return [
      {'question': 'What is the capital of France?', 'answer': 'Paris'},
      {'question': 'Who wrote "Romeo and Juliet"?', 'answer': 'William Shakespeare'},
      {'question': 'What is the chemical symbol for Gold?', 'answer': 'Au'},
      {'question': 'What is 15 × 15?', 'answer': '225'},
      {'question': 'What is the speed of light?', 'answer': '299,792,458 m/s'},
    ];
  }
}
