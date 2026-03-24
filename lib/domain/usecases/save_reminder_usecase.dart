import '../entities/location_reminder.dart';
import '../repositories/reminder_repository.dart';

class SaveReminderUseCase {
  final ReminderRepository _repository;

  SaveReminderUseCase(this._repository);

  Future<void> call(LocationReminder reminder) =>
      _repository.saveReminder(reminder);
}
