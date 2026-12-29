import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

class NotesState {
  const NotesState({
    this.notes = const <Note>[],
    this.query = const NoteQuery(),
    this.loading = true,
    this.error,
  });

  final List<Note> notes;
  final NoteQuery query;
  final bool loading;
  final Object? error;
}

class NotesNotifier extends Notifier<NotesState> {
  int _loadGeneration = 0;

  @override
  NotesState build() {
    Future<void>.microtask(load);
    return const NotesState();
  }

  Future<void> load({NoteQuery? query}) async {
    final activeQuery = query ?? state.query;
    state = NotesState(notes: state.notes, query: activeQuery, loading: true);
    final generation = ++_loadGeneration;
    try {
      final notes = await ref.read(notesRepositoryProvider).getAll(activeQuery);
      if (generation != _loadGeneration) return;
      state = NotesState(notes: notes, query: activeQuery, loading: false);
    } catch (error) {
      if (generation != _loadGeneration) return;
      state = NotesState(
        notes: state.notes,
        query: activeQuery,
        loading: false,
        error: error,
      );
    }
  }

  Future<void> setQuery(NoteQuery query) => load(query: query);

  Future<Note> create({
    required String title,
    required String content,
    required NoteCategory category,
    String? sessionId,
  }) async {
    final now = DateTime.now().toUtc();
    final note = Note(
      id: const Uuid().v4(),
      title: title.trim(),
      content: content,
      category: category,
      isFavorite: false,
      isArchived: false,
      sessionId: sessionId,
      createdAt: now,
      updatedAt: now,
    );
    final created = await ref.read(notesRepositoryProvider).create(note);
    await load();
    await ref.read(sessionHistoryProvider.notifier).load();
    return created;
  }

  Future<Note> update(Note note) async {
    final updated = await ref.read(notesRepositoryProvider).update(note);
    await load();
    await ref.read(sessionHistoryProvider.notifier).load();
    return updated;
  }

  Future<void> delete(String id) async {
    await ref.read(notesRepositoryProvider).delete(id);
    await load();
    await ref.read(sessionHistoryProvider.notifier).load();
  }

  Future<void> toggleFavorite(String id) async {
    await ref.read(notesRepositoryProvider).toggleFavorite(id);
    await load();
  }

  Future<void> toggleArchive(String id) async {
    await ref.read(notesRepositoryProvider).toggleArchive(id);
    await load();
  }
}

final notesNotifierProvider = NotifierProvider<NotesNotifier, NotesState>(
  NotesNotifier.new,
);

final notesListProvider = Provider<List<Note>>(
  (ref) => ref.watch(notesNotifierProvider).notes,
);

/// Single note lookup used by the editor screens.
final noteByIdProvider = FutureProvider.family<Note?, String>((ref, id) async {
  ref.watch(notesNotifierProvider);
  return ref.read(notesRepositoryProvider).getById(id);
});

/// Notes attached to a specific focus session.
final sessionNotesProvider = FutureProvider.family<List<Note>, String>((
  ref,
  sessionId,
) async {
  ref.watch(notesNotifierProvider);
  return ref.read(notesRepositoryProvider).getForSession(sessionId);
});

final noteDateLabelProvider = Provider.family<String, Note>((ref, note) {
  final created = DateUtilsX.formatShortDate(note.createdAt.toLocal());
  final updated = DateUtilsX.formatShortDate(note.updatedAt.toLocal());
  return created == updated ? 'Created $created' : 'Updated $updated';
});
