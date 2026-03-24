import '../repositories/reminder_repository.dart';

class DeleteReminderUseCase {
  final ReminderRepository _repository;

  DeleteReminderUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteReminder(id);
}
