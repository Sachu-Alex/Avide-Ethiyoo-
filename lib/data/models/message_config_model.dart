import '../../domain/entities/message_config.dart';

class MessageConfigModel extends MessageConfig {
  const MessageConfigModel({
    required super.contactName,
    required super.contactNumber,
    required super.messageTemplate,
    super.useWhatsApp,
    super.isEnabled,
  });

  factory MessageConfigModel.fromEntity(MessageConfig config) =>
      MessageConfigModel(
        contactName: config.contactName,
        contactNumber: config.contactNumber,
        messageTemplate: config.messageTemplate,
        useWhatsApp: config.useWhatsApp,
        isEnabled: config.isEnabled,
      );

  factory MessageConfigModel.fromMap(Map<String, dynamic> map) =>
      MessageConfigModel(
        contactName: map['contactName'] as String,
        contactNumber: map['contactNumber'] as String,
        messageTemplate: map['messageTemplate'] as String,
        useWhatsApp: map['useWhatsApp'] as bool? ?? false,
        isEnabled: map['isEnabled'] as bool? ?? true,
      );

  Map<String, dynamic> toMap() => {
        'contactName': contactName,
        'contactNumber': contactNumber,
        'messageTemplate': messageTemplate,
        'useWhatsApp': useWhatsApp,
        'isEnabled': isEnabled,
      };
}
