import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/location_reminder.dart';
import '../../../domain/entities/message_config.dart';
import '../../../core/services/messaging_service.dart';
import '../../providers/reminders_provider.dart';

class MessageSetupScreen extends ConsumerStatefulWidget {
  final String reminderId;

  const MessageSetupScreen({super.key, required this.reminderId});

  @override
  ConsumerState<MessageSetupScreen> createState() =>
      _MessageSetupScreenState();
}

class _MessageSetupScreenState extends ConsumerState<MessageSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _messageController = TextEditingController();
  bool _useWhatsApp = false;
  bool _isEnabled = true;
  bool _isSaving = false;

  LocationReminder? _reminder;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadReminder();
  }

  void _loadReminder() {
    final reminders = ref.read(remindersProvider).valueOrNull ?? [];
    try {
      _reminder = reminders.firstWhere((r) => r.id == widget.reminderId);
    } catch (_) {
      return;
    }
    final config = _reminder?.messageConfig;
    if (config != null) {
      _nameController.text = config.contactName;
      _numberController.text = config.contactNumber;
      _messageController.text = config.messageTemplate;
      _useWhatsApp = config.useWhatsApp;
      _isEnabled = config.isEnabled;
    } else {
      _messageController.text =
          AppConstants.defaultMessageTemplates.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final config = MessageConfig(
      contactName: _nameController.text.trim(),
      contactNumber: _numberController.text.trim(),
      messageTemplate: _messageController.text.trim(),
      useWhatsApp: _useWhatsApp,
      isEnabled: _isEnabled,
    );

    final reminder = _reminder;
    if (reminder == null) return;

    await ref.read(remindersProvider.notifier).updateReminder(
          reminder.copyWith(messageConfig: config),
        );

    if (mounted) context.pop();
  }

  Future<void> _testMessage() async {
    final number = _numberController.text.trim();
    final template = _messageController.text.trim();
    final locationName = _reminder?.name ?? 'Location';
    final message = template.replaceAll('{location}', locationName);

    if (_useWhatsApp) {
      await MessagingService.instance
          .sendWhatsApp(phoneNumber: number, message: message);
    } else {
      await MessagingService.instance
          .sendSms(phoneNumber: number, message: message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Check-in Message'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Enabled toggle
            Card(
              child: SwitchListTile(
                value: _isEnabled,
                onChanged: (v) => setState(() => _isEnabled = v),
                title: const Text('Enable auto message',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text(
                    'Send a message automatically when you arrive'),
              ),
            ),
            const SizedBox(height: 16),

            // Contact fields
            TextFormField(
              controller: _nameController,
              enabled: _isEnabled,
              decoration: const InputDecoration(
                labelText: 'Contact name',
                hintText: 'e.g. Mom, Friend',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: _isEnabled
                  ? (v) => v == null || v.trim().isEmpty
                      ? 'Required'
                      : null
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _numberController,
              enabled: _isEnabled,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+1234567890',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
              validator: _isEnabled
                  ? (v) => v == null || v.trim().isEmpty
                      ? 'Required'
                      : null
                  : null,
            ),
            const SizedBox(height: 16),

            // Message template
            const Text(
              'Message template',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Use {location} to insert the location name.',
              style: TextStyle(
                  fontSize: 12, color: colorScheme.onSurface.withAlpha(153)),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _messageController,
              enabled: _isEnabled,
              decoration: const InputDecoration(
                hintText: 'I reached {location} safely.',
                prefixIcon: Icon(Icons.message_outlined),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: _isEnabled
                  ? (v) => v == null || v.trim().isEmpty
                      ? 'Required'
                      : null
                  : null,
            ),
            const SizedBox(height: 8),

            // Template suggestions
            Wrap(
              spacing: 8,
              children: AppConstants.defaultMessageTemplates.map((t) {
                return ActionChip(
                  label: Text(t, style: const TextStyle(fontSize: 12)),
                  onPressed: _isEnabled
                      ? () => setState(() => _messageController.text = t)
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Channel toggle
            const Text(
              'Send via',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('SMS'),
                  icon: Icon(Icons.sms_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('WhatsApp'),
                  icon: Icon(Icons.chat_outlined),
                ),
              ],
              selected: {_useWhatsApp},
              onSelectionChanged: _isEnabled
                  ? (s) => setState(() => _useWhatsApp = s.first)
                  : null,
            ),
            const SizedBox(height: 16),

            // Test button
            OutlinedButton.icon(
              onPressed: _isEnabled ? _testMessage : null,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Test message'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
