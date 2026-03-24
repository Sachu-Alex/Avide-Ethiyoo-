import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../domain/entities/location_reminder.dart';
import '../constants/app_constants.dart';
import 'notification_service.dart';
import 'messaging_service.dart';

typedef OnReminderTriggered = Future<void> Function(LocationReminder reminder);

class GeofenceManager {
  GeofenceManager._();
  static final GeofenceManager instance = GeofenceManager._();

  StreamSubscription<Position>? _positionSubscription;
  OnReminderTriggered? _onTriggered;
  List<LocationReminder> _reminders = [];
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  void updateReminders(List<LocationReminder> reminders) {
    _reminders = reminders.where((r) => r.isActive).toList();
  }

  Future<void> start({
    required List<LocationReminder> reminders,
    required OnReminderTriggered onTriggered,
  }) async {
    if (_isRunning) await stop();

    _reminders = reminders.where((r) => r.isActive).toList();
    _onTriggered = onTriggered;

    // Check permission before starting stream
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // fire every 10 m for better detection
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen(_onPositionUpdate, onError: (_) {});

    _isRunning = true;

    // Immediately check current position so a user already inside a zone
    // gets an alert without having to move first.
    _checkCurrentPosition();
  }

  Future<void> _checkCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _onPositionUpdate(position);
    } catch (_) {
      // Ignore – stream will catch future positions
    }
  }

  Future<void> stop() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _isRunning = false;
  }

  void _onPositionUpdate(Position position) {
    for (final reminder in _reminders) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        reminder.latitude,
        reminder.longitude,
      );

      if (distance <= reminder.radiusMeters) {
        const cooldown =
            Duration(minutes: AppConstants.geofenceCooldownMinutes);
        if (reminder.canTrigger(cooldown: cooldown) &&
            reminder.isWithinTimeWindow()) {
          _triggerReminder(reminder);
        }
      }
    }
  }

  void _triggerReminder(LocationReminder reminder) {
    // Update lastTriggeredAt before firing so rapid duplicate position
    // events don't trigger multiple alerts while the async call is in-flight.
    final triggered = reminder.copyWith(lastTriggeredAt: DateTime.now());
    final idx = _reminders.indexOf(reminder);
    if (idx != -1) _reminders[idx] = triggered;

    _onTriggered?.call(reminder).catchError((_) {});

    // Show notification
    final taskTitles = reminder.tasks
        .where((t) => !t.isCompleted)
        .map((t) => t.title)
        .toList();

    NotificationService.instance.showGeofenceAlert(
      id: reminder.id.hashCode,
      locationName: reminder.name,
      taskTitles: taskTitles,
    );

    // Auto check-in message
    if (reminder.hasMessage) {
      final config = reminder.messageConfig!;
      final msg = config.buildMessage(reminder.name);
      if (config.useWhatsApp) {
        MessagingService.instance.sendWhatsApp(
          phoneNumber: config.contactNumber,
          message: msg,
        );
      } else {
        MessagingService.instance.sendSms(
          phoneNumber: config.contactNumber,
          message: msg,
        );
      }
    }
  }
}
