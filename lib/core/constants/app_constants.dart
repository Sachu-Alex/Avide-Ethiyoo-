class AppConstants {
  AppConstants._();

  static const String appName = 'Avide Ethiyoo';
  static const String appTagline = 'Smart Location Alerts & Auto Check-ins';

  // Hive boxes
  static const String remindersBox = 'reminders_box';
  static const String settingsBox = 'settings_box';

  // Notification channel
  static const String notificationChannelId = 'avide_geofence_alerts';
  static const String notificationChannelName = 'Location Alerts';
  static const String notificationChannelDesc =
      'Alerts when you arrive at a saved location';

  // Geofencing defaults
  static const double defaultRadius = 200.0;
  static const double minRadius = 50.0;
  static const double maxRadius = 1000.0;
  static const int geofenceCooldownMinutes = 30;
  static const int locationDistanceFilter = 30; // metres before new GPS read

  // Nominatim
  static const String nominatimBaseUrl =
      'https://nominatim.openstreetmap.org/search';
  static const String nominatimUserAgent = 'AvideEthiyoo/1.0';

  // Settings keys
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyGeofencingEnabled = 'geofencing_enabled';

  // Default message templates
  static const List<String> defaultMessageTemplates = [
    'I reached {location} safely.',
    'Just arrived at {location}.',
    'I am at {location} now.',
    'Reached {location}. All good!',
  ];
}
