import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/location_reminder.dart';

// Maps each reminder to a gradient by cycling through branded palettes
final _cardGradients = [
  [const Color(0xFF2563EB), const Color(0xFF7C3AED)],
  [const Color(0xFF0891B2), const Color(0xFF2563EB)],
  [const Color(0xFF059669), const Color(0xFF0891B2)],
  [const Color(0xFFF97316), const Color(0xFFEF4444)],
  [const Color(0xFF7C3AED), const Color(0xFFEC4899)],
];

List<Color> _gradientForId(String id) {
  final i = id.codeUnitAt(0) % _cardGradients.length;
  return _cardGradients[i];
}

class LocationCard extends StatefulWidget {
  final LocationReminder reminder;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const LocationCard({
    super.key,
    required this.reminder,
    required this.onTap,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _pressScale = Tween(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reminder = widget.reminder;
    final gradient = _gradientForId(reminder.id);
    final isActive = reminder.isActive;
    final totalTasks = reminder.tasks.length;
    final completedTasks = reminder.completedTaskCount;

    return Dismissible(
      key: ValueKey(reminder.id),
      direction: DismissDirection.endToStart,
      background: _DeleteBackground(),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => widget.onDelete(),
      child: ScaleTransition(
        scale: _pressScale,
        child: GestureDetector(
          onTapDown: (_) => _pressCtrl.forward(),
          onTapUp: (_) {
            _pressCtrl.reverse();
            widget.onTap();
          },
          onTapCancel: () => _pressCtrl.reverse(),
          child: AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.65,
            duration: const Duration(milliseconds: 300),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: gradient.first.withAlpha(40),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                        const BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : [
                        const BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  // ── Gradient left accent strip ─────────────────
                  Container(
                    width: 6,
                    height: 90,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isActive
                            ? gradient
                            : [Colors.grey.shade400, Colors.grey.shade300],
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(3),
                        bottomRight: Radius.circular(3),
                      ),
                    ),
                  ),

                  // ── Icon ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isActive
                              ? gradient
                              : [Colors.grey.shade400, Colors.grey.shade300],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: gradient.first.withAlpha(60),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: const Icon(Icons.location_on_rounded,
                          color: Colors.white, size: 24),
                    ),
                  ),

                  // ── Content ───────────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name + toggle
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  reminder.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Transform.scale(
                                scale: 0.75,
                                child: Switch.adaptive(
                                  value: isActive,
                                  onChanged: (_) => widget.onToggleActive(),
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: gradient.first,
                                ),
                              ),
                            ],
                          ),

                          // Radius
                          Text(
                            '${reminder.radiusMeters.toInt()} m radius',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Progress bar + chips
                          if (totalTasks > 0) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: _ProgressBar(
                                    completed: completedTasks,
                                    total: totalTasks,
                                    gradient: gradient,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$completedTasks/$totalTasks',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? gradient.first
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],

                          Row(
                            children: [
                              _SmallChip(
                                label: '${reminder.tasks.length} tasks',
                                color: gradient.first,
                              ),
                              if (reminder.hasMessage) ...[
                                const SizedBox(width: 6),
                                const _SmallChip(
                                  label: 'Auto-msg',
                                  icon: Icons.message_outlined,
                                  color: AppColors.teal,
                                ),
                              ],
                              if (reminder.hasTimeFilter) ...[
                                const SizedBox(width: 6),
                                _SmallChip(
                                  label: '${reminder.startHour}h–${reminder.endHour}h',
                                  icon: Icons.schedule,
                                  color: AppColors.accent,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Chevron ───────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary.withAlpha(120),
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete location?'),
        content: Text('Remove "${widget.reminder.name}" and all its tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Progress bar ───────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int completed;
  final int total;
  final List<Color> gradient;

  const _ProgressBar(
      {required this.completed,
      required this.total,
      required this.gradient});

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 5,
        backgroundColor: gradient.first.withAlpha(30),
        valueColor: AlwaysStoppedAnimation(gradient.first),
      ),
    );
  }
}

// ── Small chip ─────────────────────────────────────────────────────────────────

class _SmallChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _SmallChip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Delete background ─────────────────────────────────────────────────────────

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.error.withAlpha(180), AppColors.error],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_rounded, color: Colors.white, size: 26),
          SizedBox(height: 4),
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
