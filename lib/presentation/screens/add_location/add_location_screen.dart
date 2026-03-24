import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/location_reminder.dart';
import '../../../domain/entities/task_item.dart';
import '../../providers/location_provider.dart';
import '../../providers/reminders_provider.dart';
import 'map_picker_widget.dart';

class AddLocationScreen extends ConsumerStatefulWidget {
  final LocationReminder? existing;

  const AddLocationScreen({super.key, this.existing});

  @override
  ConsumerState<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends ConsumerState<AddLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final _taskController = TextEditingController();
  final _uuid = const Uuid();

  LatLng? _selectedPosition;
  double _radius = AppConstants.defaultRadius;
  final List<TaskItem> _tasks = [];
  bool _isSaving = false;
  Timer? _searchDebounce;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (widget.existing case final r?) {
      _nameController.text = r.name;
      _selectedPosition = LatLng(r.latitude, r.longitude);
      _radius = r.radiusMeters;
      _tasks.addAll(r.tasks);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    _taskController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      ref.read(geocodingProvider.notifier).search(query);
    });
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    setState(() {
      _tasks.add(TaskItem(
        id: _uuid.v4(),
        title: title,
        createdAt: DateTime.now(),
      ));
    });
    _taskController.clear();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tap the map to select a location')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final reminder = LocationReminder(
      id: widget.existing?.id ?? _uuid.v4(),
      name: _nameController.text.trim(),
      latitude: _selectedPosition!.latitude,
      longitude: _selectedPosition!.longitude,
      radiusMeters: _radius,
      isActive: widget.existing?.isActive ?? true,
      tasks: List.unmodifiable(_tasks),
      messageConfig: widget.existing?.messageConfig,
      isRecurring: widget.existing?.isRecurring ?? true,
      lastTriggeredAt: widget.existing?.lastTriggeredAt,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    final notifier = ref.read(remindersProvider.notifier);
    if (_isEditing) {
      await notifier.updateReminder(reminder);
    } else {
      await notifier.addReminder(reminder);
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(currentLocationProvider);
    final geocodingAsync = ref.watch(geocodingProvider);

    final defaultCenter = locationAsync.valueOrNull ?? const LatLng(9.0, 38.7);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit location' : 'Add location'),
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
            TextButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Location name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Location name',
                hintText: 'e.g. Office, Home, University',
                prefixIcon: Icon(Icons.label_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // Search bar
            TextFormField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search address',
                hintText: 'Type to search…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onSearchChanged,
            ),

            // Geocoding results
            if (geocodingAsync.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              ),
            if (geocodingAsync.hasValue &&
                (geocodingAsync.value?.isNotEmpty ?? false))
              Card(
                margin: const EdgeInsets.only(top: 4),
                child: Column(
                  children: geocodingAsync.value!
                      .map(
                        (r) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.place_outlined, size: 18),
                          title: Text(r.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                          onTap: () {
                            setState(() => _selectedPosition = r.position);
                            _searchController.clear();
                            ref.read(geocodingProvider.notifier).clear();
                          },
                        ),
                      )
                      .toList(),
                ),
              ),

            const SizedBox(height: 16),

            // Map
            SizedBox(
              height: 260,
              child: MapPickerWidget(
                initialCenter: _selectedPosition ?? defaultCenter,
                selectedPosition: _selectedPosition,
                radius: _radius,
                onPositionSelected: (pos) =>
                    setState(() => _selectedPosition = pos),
              ),
            ),
            const SizedBox(height: 16),

            // Radius slider
            Row(
              children: [
                const Icon(Icons.radar, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Radius: ${_radius.toInt()} m',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            Slider(
              value: _radius,
              min: AppConstants.minRadius,
              max: AppConstants.maxRadius,
              divisions: 19,
              label: '${_radius.toInt()} m',
              onChanged: (v) => setState(() => _radius = v),
            ),
            const SizedBox(height: 8),

            // Tasks section
            const _SectionHeader(label: 'Tasks', icon: Icons.checklist),
            const SizedBox(height: 8),
            ..._tasks.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.drag_handle,
                            size: 18, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(e.value.title,
                              style: const TextStyle(fontSize: 14)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setState(() => _tasks.removeAt(e.key)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      hintText: 'Add a task…',
                      prefixIcon: Icon(Icons.add_task, size: 18),
                    ),
                    onFieldSubmitted: (_) => _addTask(),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SectionHeader({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
