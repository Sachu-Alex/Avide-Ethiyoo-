import '../../domain/entities/location_reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/hive_local_datasource.dart';
import '../models/location_reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final HiveLocalDatasource _datasource;

  ReminderRepositoryImpl(this._datasource);

  @override
  Future<List<LocationReminder>> getAllReminders() =>
      _datasource.getAllReminders();

  @override
  Future<void> saveReminder(LocationReminder reminder) =>
      _datasource.saveReminder(LocationReminderModel.fromEntity(reminder));

  @override
  Future<void> deleteReminder(String id) => _datasource.deleteReminder(id);

  @override
  Future<void> updateLastTriggered(String id, DateTime triggeredAt) =>
      _datasource.updateLastTriggered(id, triggeredAt);
}
