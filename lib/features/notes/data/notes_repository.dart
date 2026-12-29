import 'package:uuid/uuid.dart';

import 'package:focus/core/database/app_database.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/notes/domain/note.dart';

class NoteQuery {
  const NoteQuery({
    this.search = '',
    this.category,
    this.showArchived = false,
    this.favoritesOnly = false,
    this.sort = NoteSort.newest,
  });

  final String search;
  final NoteCategory? category;
  final bool showArchived;
  final bool favoritesOnly;
  final NoteSort sort;

  NoteQuery copyWith({
    String? search,
    NoteCategory? category,
    bool? showArchived,
    bool? favoritesOnly,
    NoteSort? sort,
    bool clearCategory = false,
  }) {
    return NoteQuery(
      search: search ?? this.search,
      category: clearCategory ? null : (category ?? this.category),
      showArchived: showArchived ?? this.showArchived,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      sort: sort ?? this.sort,
    );
  }
}

/// SQLite CRUD, search, filtering, and sorting for notes.
class NotesRepository {
  NotesRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<Note>> getAll(NoteQuery query) async {
    final conditions = <String>[];
    final args = <Object?>[];

    if (!query.showArchived) {
      conditions.add('is_archived = 0');
    }

    if (query.category != null) {
      conditions.add('category = ?');
      args.add(query.category!.label);
    }
    if (query.favoritesOnly) {
      conditions.add('is_favorite = 1');
    }
    final trimmed = query.search.trim();
    if (trimmed.isNotEmpty) {
      conditions.add(r"(title LIKE ? ESCAPE '\' OR content LIKE ? ESCAPE '\')");
      final pattern = '%${_escapeLike(trimmed)}%';
      args.add(pattern);
      args.add(pattern);
    }

    String orderBy;
    switch (query.sort) {
      case NoteSort.oldest:
        orderBy = 'created_at ASC';
      case NoteSort.recentlyUpdated:
        orderBy = 'updated_at DESC';
      case NoteSort.newest:
        orderBy = 'created_at DESC';
    }

    final rows = await _db.query(
      'notes',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: orderBy,
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<Note?> getById(String id) async {
    final rows = await _db.query(
      'notes',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : Note.fromMap(rows.first);
  }

  Future<List<Note>> getForSession(String sessionId) async {
    final rows = await _db.query(
      'notes',
      where: 'session_id = ?',
      whereArgs: <Object?>[sessionId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<Note> create(Note note) async {
    final error = note.validate();
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now().toUtc();
    final candidate = note.copyWith(
      id: note.id.isEmpty ? _uuid.v4() : note.id,
      createdAt: now,
      updatedAt: now,
    );
    await _db.insert('notes', candidate.toMap());
    return candidate;
  }

  Future<Note> update(Note note) async {
    final error = note.validate();
    if (error != null) throw ArgumentError(error);
    final candidate = note.copyWith(updatedAt: DateTime.now().toUtc());
    final count = await _db.update(
      'notes',
      candidate.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[candidate.id],
    );
    if (count == 0) throw StateError('Note not found: ${candidate.id}');
    return candidate;
  }

  Future<void> delete(String id) async {
    await _db.delete('notes', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<Note?> toggleFavorite(String id) async {
    final note = await getById(id);
    if (note == null) return null;
    return update(note.copyWith(isFavorite: !note.isFavorite));
  }

  Future<Note?> toggleArchive(String id) async {
    final note = await getById(id);
    if (note == null) return null;
    return update(note.copyWith(isArchived: !note.isArchived));
  }

  Future<void> deleteAll() => _db.delete('notes');

  String _escapeLike(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  /// Validates an imported note, rejecting malformed records.
  static Note parseImported(Map<String, Object?> map) {
    final now = DateUtilsX.utcIso(DateTime.now().toUtc());
    final note = Note(
      id: map['id'] as String? ?? const Uuid().v4(),
      title: (map['title'] as String? ?? '').trim(),
      content: map['content'] as String? ?? '',
      category: NoteCategory.fromString(map['category'] as String?),
      isFavorite:
          (map['is_favorite'] as num?)?.toInt() == 1 ||
          map['is_favorite'] == true,
      isArchived:
          (map['is_archived'] as num?)?.toInt() == 1 ||
          map['is_archived'] == true,
      sessionId: map['session_id'] as String?,
      createdAt: DateUtilsX.parseUtc((map['created_at'] as String?) ?? now),
      updatedAt: DateUtilsX.parseUtc((map['updated_at'] as String?) ?? now),
    );
    final error = note.validate();
    if (error != null) throw ArgumentError('Invalid note ${note.id}: $error');
    return note;
  }
}
