import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';

class PresetEditorScreen extends ConsumerStatefulWidget {
  const PresetEditorScreen({super.key, this.presetId});

  final String? presetId;

  @override
  ConsumerState<PresetEditorScreen> createState() => _PresetEditorScreenState();
}

class _PresetEditorScreenState extends ConsumerState<PresetEditorScreen> {
  late final TextEditingController _nameController;
  int _focus = AppConstants.defaultFocusMinutes;
  int _shortBreak = AppConstants.defaultShortBreakMinutes;
  int _longBreak = AppConstants.defaultLongBreakMinutes;
  int _interval = AppConstants.defaultLongBreakInterval;
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    if (widget.presetId != null) {
      final preset = ref
          .read(presetsNotifierProvider)
          .presets
          .where((p) => p.id == widget.presetId)
          .firstOrNull;
      if (preset != null) {
        _nameController.text = preset.name;
        _focus = preset.focusDuration;
        _shortBreak = preset.shortBreakDuration;
        _longBreak = preset.longBreakDuration;
        _interval = preset.longBreakInterval;
        _loaded = true;
      }
    } else {
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  TimerPreset _buildPreset() {
    final now = DateTime.now().toUtc();
    final existing = widget.presetId == null
        ? null
        : ref
              .read(presetsNotifierProvider)
              .presets
              .where((p) => p.id == widget.presetId)
              .firstOrNull;
    return TimerPreset(
      id: existing?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      focusDuration: _focus,
      shortBreakDuration: _shortBreak,
      longBreakDuration: _longBreak,
      longBreakInterval: _interval,
      isDefault: existing?.isDefault ?? false,
      isSystem: existing?.isSystem ?? false,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _save() async {
    final preset = _buildPreset();
    final validation = preset.validate();
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notifier = ref.read(presetsNotifierProvider.notifier);
      if (widget.presetId == null) {
        await notifier.create(preset);
      } else {
        await notifier.update(preset);
      }
      if (mounted) {
        showAppSnackBar(context, 'Preset saved');
        context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(context, 'Could not save preset: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.presetId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Preset' : 'New Preset')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: <Widget>[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Preset name', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nameController,
                        maxLength: AppConstants.maxPresetNameLength,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Morning Writing',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Durations', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      _DurationSlider(
                        label: 'Focus',
                        value: _focus,
                        min: AppConstants.minDurationMinutes,
                        max: 120,
                        onChange: (v) => setState(() => _focus = v),
                      ),
                      _DurationSlider(
                        label: 'Short break',
                        value: _shortBreak,
                        min: 1,
                        max: 45,
                        onChange: (v) => setState(() => _shortBreak = v),
                      ),
                      _DurationSlider(
                        label: 'Long break',
                        value: _longBreak,
                        min: 1,
                        max: 60,
                        onChange: (v) => setState(() => _longBreak = v),
                      ),
                      _DurationSlider(
                        label: 'Long break every',
                        value: _interval,
                        min: AppConstants.minLongBreakInterval,
                        max: AppConstants.maxLongBreakInterval,
                        suffix: 'sessions',
                        onChange: (v) => setState(() => _interval = v),
                      ),
                    ],
                  ),
                ),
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
                      : Text(isEditing ? 'Save changes' : 'Create preset'),
                ),
              ],
            ),
    );
  }
}

class _DurationSlider extends StatelessWidget {
  const _DurationSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChange,
    this.suffix = 'min',
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChange;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$value $suffix',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: math.max(max, value).toDouble(),
          divisions: math.max(max, value) - min,
          onChanged: (v) => onChange(v.round()),
        ),
      ],
    );
  }
}
