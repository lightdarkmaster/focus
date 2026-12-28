import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/shared/providers/app_providers.dart';

class PresetsState {
  const PresetsState({
    this.presets = const <TimerPreset>[],
    this.loading = true,
    this.error,
  });

  final List<TimerPreset> presets;
  final bool loading;
  final Object? error;
}

class PresetsNotifier extends Notifier<PresetsState> {
  @override
  PresetsState build() {
    Future<void>.microtask(load);
    return const PresetsState();
  }

  Future<void> load() async {
    state = state.copyWithFields(loading: true, error: null);
    try {
      final repo = ref.read(presetsRepositoryProvider);
      await repo.ensureSystemPresets();
      state = PresetsState(
        presets: await repo.getAll(),
        loading: false,
      );
    } catch (error) {
      state = PresetsState(presets: state.presets, loading: false, error: error);
    }
  }

  Future<TimerPreset> create(TimerPreset preset) async {
    final created = await ref.read(presetsRepositoryProvider).create(preset);
    await load();
    return created;
  }

  Future<TimerPreset> update(TimerPreset preset) async {
    final updated = await ref.read(presetsRepositoryProvider).update(preset);
    await load();
    if (updated.id == ref.read(appSettingsProvider).defaultPresetId) {
      await ref.read(appSettingsProvider.notifier).applyPreset(updated);
    }
    return updated;
  }

  Future<void> delete(String id) async {
    final repo = ref.read(presetsRepositoryProvider);
    await repo.delete(id);
    if (id == ref.read(appSettingsProvider).defaultPresetId) {
      final fallback = await repo.getById(AppConstants.presetClassicId);
      if (fallback != null) {
        await ref.read(appSettingsProvider.notifier).applyPreset(fallback);
      }
    }
    await load();
  }

  Future<void> setDefault(String id) async {
    await ref.read(presetsRepositoryProvider).setDefault(id);
    final preset = await ref.read(presetsRepositoryProvider).getById(id);
    if (preset != null) {
      await ref.read(appSettingsProvider.notifier).applyPreset(preset);
    }
    await load();
  }
}

extension on PresetsState {
  PresetsState copyWithFields({bool? loading, Object? error}) => PresetsState(
        presets: presets,
        loading: loading ?? this.loading,
        error: error,
      );
}

final presetsNotifierProvider =
    NotifierProvider<PresetsNotifier, PresetsState>(PresetsNotifier.new);

final presetsListProvider = Provider<List<TimerPreset>>((ref) =>
    ref.watch(presetsNotifierProvider).presets);
