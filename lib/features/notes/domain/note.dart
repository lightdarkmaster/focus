import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/validators.dart';

enum NoteCategory {
  personal,
  work,
  study,
  ideas,
  tasks,
  general;

  String get label {
    switch (this) {
      case NoteCategory.personal:
        return 'Personal';
      case NoteCategory.work:
        return 'Work';
      case NoteCategory.study:
        return 'Study';
      case NoteCategory.ideas:
        return 'Ideas';
      case NoteCategory.tasks:
        return 'Tasks';
      case NoteCategory.general:
        return 'General';
    }
  }

  static NoteCategory fromString(String? value) {
    for (final category in values) {
      if (category.name.toLowerCase() == (value ?? '').toLowerCase() ||
          category.label.toLowerCase() == (value ?? '').toLowerCase()) {
        return category;
      }
    }
    return NoteCategory.general;
  }
}

enum NoteSort { newest, oldest, recentlyUpdated }

/// A personal note optionally attached to a focus session.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.isFavorite,
    required this.isArchived,
    required this.sessionId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final NoteCategory category;
  final bool isFavorite;
  final bool isArchived;
  final String? sessionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get excerpt {
    final clean = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.length <= 110) return clean;
    return '${clean.substring(0, 110).trimRight()}…';
  }

  Note copyWith({
    String? id,
    String? title,
    String? content,
    NoteCategory? category,
    bool? isFavorite,
    bool? isArchived,
    String? sessionId,
    bool clearSessionId = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String? validate() {
    final titleError = ValidatorsX.noteTitle(title);
    if (titleError != null) return titleError;
    return ValidatorsX.noteContent(content);
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'title': title.trim(),
        'content': content,
        'category': category.label,
        'is_favorite': isFavorite ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'session_id': sessionId,
        'created_at': DateUtilsX.utcIso(createdAt),
        'updated_at': DateUtilsX.utcIso(updatedAt),
      };

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      category: NoteCategory.fromString(map['category'] as String?),
      isFavorite: (map['is_favorite'] as num?)?.toInt() == 1,
      isArchived: (map['is_archived'] as num?)?.toInt() == 1,
      sessionId: map['session_id'] as String?,
      createdAt: DateUtilsX.parseUtc(
          map['created_at'] as String? ?? DateTime.now().toUtc().toIso8601String()),
      updatedAt: DateUtilsX.parseUtc(
          map['updated_at'] as String? ?? DateTime.now().toUtc().toIso8601String()),
    );
  }
}
