import 'package:sqflite/sqflite.dart';

import 'package:BusinessHubPro/features/notes/data/models/note.dart';
import 'package:BusinessHubPro/core/database/database_helper.dart';

class NotesDB {
  NotesDB._();
  static final NotesDB instance = NotesDB._();

  factory NotesDB() => instance;

  Future<Database> get _db async => DatabaseHelper().database;

  Future<List<Note>> getNotes() async {
    final db = await _db;
    final rows = await db.query(
      'notes',
      where: 'deleted_at IS NULL',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Note.fromMap).toList(growable: false);
  }

  Future<int> insertNote(Note note) async {
    final db = await _db;
    return db.insert('notes', note.toMap());
  }

  Future<int> updateNote(Note note) async {
    final db = await _db;
    return db.update(
      'notes',
      note.toMap()..remove('id'),
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await _db;
    return db.update(
      'notes',
      {'deleted_at': DateTime.now().toIso8601String()},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  }
}
