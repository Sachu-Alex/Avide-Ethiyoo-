import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/geofence_manager.dart';
import '../../data/datasources/hive_local_datasource.dart';
import '../../data/repositories/reminder_repository_impl.dart';
import '../../domain/entities/location_reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/usecases/delete_reminder_usecase.dart';
import '../../domain/usecases/get_reminders_usecase.dart';
import '../../domain/usecases/save_reminder_usecase.dart';

// ── Infrastructure providers ─────────────────────────────────────────────────

final hiveDatasourceProvider = Provider<HiveLocalDatasource>((ref) {
  return HiveLocalDatasource();
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepositoryImpl(ref.read(hiveDatasourceProvider));
});

// ── Use-case providers ───────────────────────────────────────────────────────

final getRemindersUseCaseProvider = Provider(
  (ref) => GetRemindersUseCase(ref.read(reminderRepositoryProvider)),
);

final saveReminderUseCaseProvider = Provider(
  (ref) => SaveReminderUseCase(ref.read(reminderRepositoryProvider)),
);

final deleteReminderUseCaseProvider = Provider(
  (ref) => DeleteReminderUseCase(ref.read(reminderRepositoryProvider)),
);

// ── Main notifier ────────────────────────────────────────────────────────────

class RemindersNotifier extends AsyncNotifier<List<LocationReminder>> {
  @override
  Future<List<LocationReminder>> build() async {
    final reminders =
        await ref.read(getRemindersUseCaseProvider).call();
    _syncGeofenceManager(reminders);
    return reminders;
  }

  Future<void> addReminder(LocationReminder reminder) async {
    await ref.read(saveReminderUseCaseProvider).call(reminder);
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateReminder(LocationReminder reminder) async {
    await ref.read(saveReminderUseCaseProvider).call(reminder);
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteReminder(String id) async {
    await ref.read(deleteReminderUseCaseProvider).call(id);
    ref.invalidateSelf();
    await future;
  }

  Future<void> toggleActive(String id) async {
    final current = state.valueOrNull ?? [];
    final reminder = current.firstWhere((r) => r.id == id);
    await updateReminder(reminder.copyWith(isActive: !reminder.isActive));
  }

  Future<void> markTriggered(String id) async {
    await ref
        .read(reminderRepositoryProvider)
        .updateLastTriggered(id, DateTime.now());
    ref.invalidateSelf();
    await future;
  }

  void _syncGeofenceManager(List<LocationReminder> reminders) {
    GeofenceManager.instance.updateReminders(reminders);
  }
}

final remindersProvider =
    AsyncNotifierProvider<RemindersNotifier, List<LocationReminder>>(
  RemindersNotifier.new,
);
