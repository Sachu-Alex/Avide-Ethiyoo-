import '../../domain/entities/location_reminder.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/message_config.dart';
import 'task_model.dart';
import 'message_config_model.dart';

class LocationReminderModel extends LocationReminder {
  const LocationReminderModel({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    super.radiusMeters,
    super.isActive,
    super.tasks,
    super.messageConfig,
    super.startHour,
    super.startMinute,
    super.endHour,
    super.endMinute,
    super.isRecurring,
    super.lastTriggeredAt,
    required super.createdAt,
  });

  factory LocationReminderModel.fromEntity(LocationReminder r) =>
      LocationReminderModel(
        id: r.id,
        name: r.name,
        latitude: r.latitude,
        longitude: r.longitude,
        radiusMeters: r.radiusMeters,
        isActive: r.isActive,
        tasks: r.tasks,
        messageConfig: r.messageConfig,
        startHour: r.startHour,
        startMinute: r.startMinute,
        endHour: r.endHour,
        endMinute: r.endMinute,
        isRecurring: r.isRecurring,
        lastTriggeredAt: r.lastTriggeredAt,
        createdAt: r.createdAt,
      );

  factory LocationReminderModel.fromMap(Map<String, dynamic> map) {
    final tasksList = (map['tasks'] as List<dynamic>?)
            ?.map((t) => TaskModel.fromMap(t as Map<String, dynamic>)
                as TaskItem)
            .toList() ??
        [];

    MessageConfig? msgConfig;
    if (map['messageConfig'] != null) {
      msgConfig = MessageConfigModel.fromMap(
          map['messageConfig'] as Map<String, dynamic>);
    }

    return LocationReminderModel(
      id: map['id'] as String,
      name: map['name'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      radiusMeters: (map['radiusMeters'] as num?)?.toDouble() ?? 200.0,
      isActive: map['isActive'] as bool? ?? true,
      tasks: tasksList,
      messageConfig: msgConfig,
      startHour: map['startHour'] as int?,
      startMinute: map['startMinute'] as int?,
      endHour: map['endHour'] as int?,
      endMinute: map['endMinute'] as int?,
      isRecurring: map['isRecurring'] as bool? ?? true,
      lastTriggeredAt: map['lastTriggeredAt'] != null
          ? DateTime.parse(map['lastTriggeredAt'] as String)
          : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    final taskMaps =
        tasks.map((t) => TaskModel.fromEntity(t).toMap()).toList();

    final msgMap = messageConfig != null
        ? MessageConfigModel.fromEntity(messageConfig!).toMap()
        : null;

    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'isActive': isActive,
      'tasks': taskMaps,
      'messageConfig': msgMap,
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
      'isRecurring': isRecurring,
      'lastTriggeredAt': lastTriggeredAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
