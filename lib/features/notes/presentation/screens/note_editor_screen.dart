import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId, this.sessionId});

  final String? noteId;
  final String? sessionId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  NoteCategory _category = NoteCategory.general;
  String? _sessionId;
  Note? _original;
  bool _loaded = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loaded = widget.noteId == null;
    _sessionId = widget.sessionId;
    if (widget.noteId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final note = await ref
            .read(notesRepositoryProvider)
            .getById(widget.noteId!);
        if (!mounted) return;
        if (note == null) {
          context.pop();
          return;
        }
        setState(() {
          _original = note;
          _titleController.text = note.title;
          _contentController.text = note.content;
          _category = note.category;
          _sessionId = note.sessionId;
          _loaded = true;
        });
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final now = DateTime.now().toUtc();
    final candidate = Note(
      id: _original?.id ?? '',
      title: _titleController.text,
      content: _contentController.text,
      category: _category,
      isFavorite: _original?.isFavorite ?? false,
      isArchived: _original?.isArchived ?? false,
      sessionId: _sessionId,
      createdAt: _original?.createdAt ?? now,
      updatedAt: now,
    );
    final validation = candidate.validate();
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notifier = ref.read(notesNotifierProvider.notifier);
      if (_original == null) {
        await notifier.create(
          title: candidate.title,
          content: candidate.content,
          category: candidate.category,
          sessionId: candidate.sessionId,
        );
      } else {
        await notifier.update(candidate);
      }
      if (mounted) {
        showAppSnackBar(context, 'Note saved');
        context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(context, 'Could not save note: $error', isError: true);
    }
  }

  Future<void> _delete() async {
    final original = _original;
    if (original == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete note?',
      message: '“${original.title}” will be permanently removed.',
    );
    if (!confirmed || !mounted) return;
    await ref.read(notesNotifierProvider.notifier).delete(original.id);
    if (mounted) {
      showAppSnackBar(context, 'Note deleted');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sessions =
        ref.watch(allSessionsProvider).value?.take(25).toList() ??
        const <TimerSession>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(_original == null ? 'New Note' : 'Edit Note'),
        actions: <Widget>[
          if (_original != null)
            IconButton(
              tooltip: 'Delete note',
              icon: Icon(
                LucideIcons.trash2,
                color: AppPalette.of(context).error,
              ),
              onPressed: _delete,
            ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: <Widget>[
                TextField(
                  controller: _titleController,
                  maxLength: AppConstants.maxNoteTitleLength,
                  textInputAction: TextInputAction.next,
                  style: theme.textTheme.titleLarge,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _contentController,
                  maxLength: AppConstants.maxNoteContentLength,
                  maxLines: 12,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    hintText: 'Write freely…',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Category', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: NoteCategory.values.map((category) {
                          return ChoiceChip(
                            label: Text(category.label),
                            selected: _category == category,
                            onSelected: (_) =>
                                setState(() => _category = category),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                if (sessions.isNotEmpty || _sessionId != null) ...<Widget>[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              LucideIcons.link,
                              size: 17,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Attach to session',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String?>(
                          isExpanded: true,
                          initialValue: _sessionId,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Optional session',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('No session'),
                            ),
                            if (_sessionId != null &&
                                !sessions.any((s) => s.id == _sessionId))
                              DropdownMenuItem<String?>(
                                value: _sessionId,
                                child: Text('Selected session'),
                              ),
                            ...sessions.map((TimerSession s) {
                              final label =
                                  '${DateUtilsX.formatShortDate(s.localStart!)} '
                                  '${DateUtilsX.formatTime(s.localStart!)} · '
                                  '${s.sessionType.shortLabel}';
                              return DropdownMenuItem<String?>(
                                value: s.id,
                                child: Text(
                                  label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }),
                          ],
                          onChanged: (value) =>
                              setState(() => _sessionId = value),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppPalette.of(context).error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_original == null ? 'Save note' : 'Save changes'),
                ),
              ],
            ),
    );
  }
}
