import 'task_item.dart';
import 'message_config.dart';

class LocationReminder {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool isActive;
  final List<TaskItem> tasks;
  final MessageConfig? messageConfig;

  /// Optional time-of-day filter (hour 0-23). Null = all day.
  final int? startHour;
  final int? startMinute;
  final int? endHour;
  final int? endMinute;

  final bool isRecurring;
  final DateTime? lastTriggeredAt;
  final DateTime createdAt;

  const LocationReminder({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 200.0,
    this.isActive = true,
    this.tasks = const [],
    this.messageConfig,
    this.startHour,
    this.startMinute,
    this.endHour,
    this.endMinute,
    this.isRecurring = true,
    this.lastTriggeredAt,
    required this.createdAt,
  });

  bool get hasTimeFilter => startHour != null && endHour != null;

  bool get hasMessage =>
      messageConfig != null && messageConfig!.isEnabled;

  int get completedTaskCount => tasks.where((t) => t.isCompleted).length;

  bool isWithinTimeWindow() {
    if (!hasTimeFilter) return true;
    final now = DateTime.now();
    final current = now.hour * 60 + now.minute;
    final start = startHour! * 60 + (startMinute ?? 0);
    final end = endHour! * 60 + (endMinute ?? 0);
    return current >= start && current <= end;
  }

  bool canTrigger({Duration cooldown = const Duration(minutes: 30)}) {
    if (!isRecurring && lastTriggeredAt != null) return false;
    if (lastTriggeredAt == null) return true;
    return DateTime.now().difference(lastTriggeredAt!) >= cooldown;
  }

  LocationReminder copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    bool? isActive,
    List<TaskItem>? tasks,
    Object? messageConfig = _sentinel,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    bool? isRecurring,
    Object? lastTriggeredAt = _sentinel,
    DateTime? createdAt,
  }) {
    return LocationReminder(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      isActive: isActive ?? this.isActive,
      tasks: tasks ?? this.tasks,
      messageConfig: messageConfig == _sentinel
          ? this.messageConfig
          : messageConfig as MessageConfig?,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
      isRecurring: isRecurring ?? this.isRecurring,
      lastTriggeredAt: lastTriggeredAt == _sentinel
          ? this.lastTriggeredAt
          : lastTriggeredAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationReminder &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// Sentinel object to distinguish "not passed" from "explicitly null"
const Object _sentinel = Object();
