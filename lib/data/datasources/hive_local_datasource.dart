import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/location_reminder_model.dart';

class HiveLocalDatasource {
  late Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(AppConstants.remindersBox);
  }

  Future<List<LocationReminderModel>> getAllReminders() async {
    return _box.values.map((jsonStr) {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return LocationReminderModel.fromMap(map);
    }).toList();
  }

  Future<void> saveReminder(LocationReminderModel reminder) async {
    await _box.put(reminder.id, jsonEncode(reminder.toMap()));
  }

  Future<void> deleteReminder(String id) async {
    await _box.delete(id);
  }

  Future<void> updateLastTriggered(String id, DateTime triggeredAt) async {
    final jsonStr = _box.get(id);
    if (jsonStr == null) return;
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    map['lastTriggeredAt'] = triggeredAt.toIso8601String();
    await _box.put(id, jsonEncode(map));
  }
}
