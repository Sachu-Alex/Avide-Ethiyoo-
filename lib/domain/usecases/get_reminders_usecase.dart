import '../entities/location_reminder.dart';
import '../repositories/reminder_repository.dart';

class GetRemindersUseCase {
  final ReminderRepository _repository;

  GetRemindersUseCase(this._repository);

  Future<List<LocationReminder>> call() => _repository.getAllReminders();
}
