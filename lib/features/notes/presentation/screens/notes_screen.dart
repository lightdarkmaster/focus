import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/empty_state.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(notesNotifierProvider).query.search;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(notesNotifierProvider);
    final query = state.query;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: <Widget>[
          PopupMenuButton<NoteSort>(
            tooltip: 'Sort notes',
            initialValue: query.sort,
            onSelected: (sort) => ref
                .read(notesNotifierProvider.notifier)
                .setQuery(query.copyWith(sort: sort)),
            itemBuilder: (_) => const <PopupMenuEntry<NoteSort>>[
              PopupMenuItem(
                value: NoteSort.newest,
                child: Text('Newest first'),
              ),
              PopupMenuItem(
                value: NoteSort.oldest,
                child: Text('Oldest first'),
              ),
              PopupMenuItem(
                value: NoteSort.recentlyUpdated,
                child: Text('Recently updated'),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: ref.read(notesNotifierProvider.notifier).load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: <Widget>[
            TextField(
              controller: _searchController,
              onChanged: (value) => ref
                  .read(notesNotifierProvider.notifier)
                  .setQuery(query.copyWith(search: value)),
              decoration: InputDecoration(
                hintText: 'Search notes',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(notesNotifierProvider.notifier)
                              .setQuery(query.copyWith(search: ''));
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: NoteCategory.values.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = index == 0
                      ? null
                      : NoteCategory.values[index - 1];
                  final selected = query.category == category;
                  return ChoiceChip(
                    label: Text(category?.label ?? 'All'),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(notesNotifierProvider.notifier)
                        .setQuery(
                          query.copyWith(
                            category: category,
                            clearCategory: category == null,
                          ),
                        ),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: selected ? theme.colorScheme.primary : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilterChip(
                  label: const Text('Favorites'),
                  selected: query.favoritesOnly,
                  onSelected: (v) => ref
                      .read(notesNotifierProvider.notifier)
                      .setQuery(query.copyWith(favoritesOnly: v)),
                ),
                FilterChip(
                  label: const Text('Archived'),
                  selected: query.showArchived,
                  onSelected: (v) => ref
                      .read(notesNotifierProvider.notifier)
                      .setQuery(query.copyWith(showArchived: v)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (state.loading && state.notes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.notes.isEmpty)
              EmptyState(
                icon: LucideIcons.stickyNote,
                title: 'Your notes live here',
                message: 'Capture thoughts, reflect after a session, or keep a quiet to-do list.',
                actionLabel: 'Write a note',
                onAction: () => context.push('/notes/new'),
              )
            else
              ...state.notes.map(
                (note) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _NoteCard(note: note),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dateLabel = ref.watch(noteDateLabelProvider(note));
    return AppCard(
      onTap: () => context.push('/notes/${note.id}/edit'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  note.category.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              if (note.isArchived) ...<Widget>[
                const SizedBox(width: 8),
                Text('Archived', style: theme.textTheme.labelSmall),
              ],
              const Spacer(),
              IconButton(
                tooltip: note.isFavorite ? 'Unfavorite' : 'Favorite',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  note.isFavorite ? LucideIcons.star : LucideIcons.star,
                  size: 18,
                  color: note.isFavorite
                      ? theme.colorScheme.primary
                      : theme.textTheme.bodySmall?.color,
                  fill: note.isFavorite ? 1.0 : 0.0,
                ),
                onPressed: () => ref
                    .read(notesNotifierProvider.notifier)
                    .toggleFavorite(note.id),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                onSelected: (value) async {
                  final notifier = ref.read(notesNotifierProvider.notifier);
                  if (value == 'archive') {
                    await notifier.toggleArchive(note.id);
                  } else if (value == 'delete') {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Delete note?',
                      message: '“${note.title}” will be permanently removed.',
                    );
                    if (confirmed) await notifier.delete(note.id);
                  }
                },
                itemBuilder: (_) => <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(note.isArchived ? 'Unarchive' : 'Archive'),
                  ),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            note.title,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (note.excerpt.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              note.excerpt,
              style: theme.textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Text(dateLabel, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
