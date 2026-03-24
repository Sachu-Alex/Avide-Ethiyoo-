import '../entities/location_reminder.dart';

abstract class ReminderRepository {
  Future<List<LocationReminder>> getAllReminders();
  Future<void> saveReminder(LocationReminder reminder);
  Future<void> deleteReminder(String id);
  Future<void> updateLastTriggered(String id, DateTime triggeredAt);
}
