import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focus/features/analytics/domain/productivity_service.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

final productivityStatsProvider = FutureProvider<ProductivityStats>((
  ref,
) async {
  ref.watch(sessionHistoryProvider);
  final sessions = await ref.read(sessionRepositoryProvider).getAll();
  return ProductivityService.compute(
    sessions,
    startOfWeek: ref.watch(appSettingsProvider).startOfWeek.weekday,
  );
});
