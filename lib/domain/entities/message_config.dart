class MessageConfig {
  final String contactName;
  final String contactNumber;
  final String messageTemplate;
  final bool useWhatsApp;
  final bool isEnabled;

  const MessageConfig({
    required this.contactName,
    required this.contactNumber,
    required this.messageTemplate,
    this.useWhatsApp = false,
    this.isEnabled = true,
  });

  MessageConfig copyWith({
    String? contactName,
    String? contactNumber,
    String? messageTemplate,
    bool? useWhatsApp,
    bool? isEnabled,
  }) {
    return MessageConfig(
      contactName: contactName ?? this.contactName,
      contactNumber: contactNumber ?? this.contactNumber,
      messageTemplate: messageTemplate ?? this.messageTemplate,
      useWhatsApp: useWhatsApp ?? this.useWhatsApp,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  String buildMessage(String locationName) =>
      messageTemplate.replaceAll('{location}', locationName);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageConfig &&
          contactNumber == other.contactNumber &&
          messageTemplate == other.messageTemplate;

  @override
  int get hashCode => Object.hash(contactNumber, messageTemplate);
}
