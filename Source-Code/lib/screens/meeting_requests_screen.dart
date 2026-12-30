import 'package:material_ui/material_ui.dart';

import '../data/seed_data.dart';
import '../models/meeting_request.dart';
import '../state/app_state.dart';
import '../widgets/empty_state_card.dart';

/// Complete Meeting Management screen for parents and teachers.
class MeetingRequestsScreen extends StatelessWidget {
  /// Creates a [MeetingRequestsScreen].
  const MeetingRequestsScreen({super.key});

  String _formatDateTime(DateTime dt) {
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day at $hour:$minute';
  }

  Future<void> _showRequestDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final topicCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 2));
    TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 30);
    final state = AppScope.of(context);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Request Parent-Teacher Meeting'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Teacher: ${SeedData.teacher.name} (${SeedData.schoolClass.name})',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: topicCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Meeting Reason / Topic',
                      hintText: 'e.g. Math progress discussion',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 3) ? 'Enter a topic (min 3 chars)' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Additional Notes (optional)',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 90)),
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(selectedTime.format(ctx)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setDialogState(() => selectedTime = picked);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final dt = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                state.addMeetingRequest(
                  topic: topicCtrl.text,
                  requestedDateTime: dt,
                  notes: notesCtrl.text,
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Meeting request submitted.')),
                );
              },
              child: const Text('Submit Request'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRescheduleDialog(
    BuildContext context,
    MeetingRequest meeting,
  ) async {
    final state = AppScope.of(context);
    DateTime newDate = meeting.requestedDateTime;
    TimeOfDay newTime = TimeOfDay.fromDateTime(meeting.requestedDateTime);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Reschedule Meeting'),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}',
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: newDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (picked != null) {
                    setDialogState(() => newDate = picked);
                  }
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time, size: 16),
                label: Text(newTime.format(ctx)),
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: ctx,
                    initialTime: newTime,
                  );
                  if (picked != null) {
                    setDialogState(() => newTime = picked);
                  }
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final dt = DateTime(
                  newDate.year,
                  newDate.month,
                  newDate.day,
                  newTime.hour,
                  newTime.minute,
                );
                state.updateMeetingStatus(
                  meeting.id,
                  MeetingRequestStatus.rescheduled,
                  requestedDateTime: dt,
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Meeting rescheduled.')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Meeting?'),
        content: const Text('Are you sure you want to remove this meeting request?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel Meeting'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      AppScope.of(context).deleteMeetingRequest(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meeting cancelled.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.meetings;

    return Scaffold(
      appBar: AppBar(title: const Text('Meeting Requests')),
      body: items.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyStateCard(message: 'No meeting requests yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final m = items[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                m.topic,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Chip(label: Text(m.status.name.toUpperCase())),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            const Icon(Icons.schedule, size: 16),
                            const SizedBox(width: 6),
                            Text(_formatDateTime(m.requestedDateTime)),
                          ],
                        ),
                        if (m.notes.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(m.notes),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            if (state.isTeacher) ...<Widget>[
                              FilledButton.tonal(
                                onPressed: () => state.updateMeetingStatus(
                                  m.id,
                                  MeetingRequestStatus.approved,
                                ),
                                child: const Text('Approve'),
                              ),
                              OutlinedButton(
                                onPressed: () => state.updateMeetingStatus(
                                  m.id,
                                  MeetingRequestStatus.declined,
                                ),
                                child: const Text('Decline'),
                              ),
                            ],
                            OutlinedButton(
                              onPressed: () => _showRescheduleDialog(context, m),
                              child: const Text('Reschedule'),
                            ),
                            TextButton(
                              onPressed: () => _confirmCancel(context, m.id),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: state.isTeacher
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showRequestDialog(context),
              icon: const Icon(Icons.event_available),
              label: const Text('Request'),
            ),
    );
  }
}
