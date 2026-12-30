import 'package:material_ui/material_ui.dart';

import '../models/homework.dart';
import '../state/app_state.dart';
import '../widgets/empty_state_card.dart';

/// Complete Homework Management screen for teachers and parents.
class HomeworkScreen extends StatefulWidget {
  /// Creates a [HomeworkScreen].
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  static const List<String> _subjects = <String>[
    'All',
    'Mathematics',
    'Science',
    'English',
    'Social Studies',
    'General',
  ];

  static const List<String> _classes = <String>['Grade 5A', 'Grade 5B'];

  String _searchQuery = '';
  String _selectedSubject = 'All';
  String _statusFilter = 'All';

  String _formatDue(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d $h:$min';
  }

  Future<void> _showHomeworkDialog(
    BuildContext context, {
    Homework? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String selectedSubject = existing?.subject ?? 'Mathematics';
    if (!_subjects.contains(selectedSubject)) {
      selectedSubject = 'General';
    }
    String selectedClass = existing?.classId == 'c5b' ? 'Grade 5B' : 'Grade 5A';
    DateTime dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 2));
    TimeOfDay dueTime = TimeOfDay.fromDateTime(dueDate);
    final state = AppScope.of(context);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Homework' : 'Edit Homework'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DropdownButtonFormField<String>(
                    initialValue: selectedClass,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: _classes
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedClass = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSubject,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: _subjects
                        .where((s) => s != 'All')
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedSubject = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (v) =>
                        (v == null || v.trim().length < 3) ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description / Instructions'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}',
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: dueDate,
                            firstDate: DateTime.now().subtract(const Duration(days: 1)),
                            lastDate: DateTime.now().add(const Duration(days: 180)),
                          );
                          if (picked != null) {
                            setDialogState(() => dueDate = picked);
                          }
                        },
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(dueTime.format(ctx)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: dueTime,
                          );
                          if (picked != null) {
                            setDialogState(() => dueTime = picked);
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
                final combinedDue = DateTime(
                  dueDate.year,
                  dueDate.month,
                  dueDate.day,
                  dueTime.hour,
                  dueTime.minute,
                );
                final classId = selectedClass == 'Grade 5B' ? 'c5b' : 'c5a';
                if (existing == null) {
                  state.addHomework(
                    subject: selectedSubject,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    dueDate: combinedDue,
                    classId: classId,
                  );
                } else {
                  state.updateHomework(
                    id: existing.id,
                    subject: selectedSubject,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    dueDate: combinedDue,
                    classId: classId,
                  );
                }
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      existing == null ? 'Homework posted.' : 'Homework updated.',
                    ),
                  ),
                );
              },
              child: Text(existing == null ? 'Post' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Homework hw) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Homework?'),
        content: Text('Delete "${hw.title}"? This action cannot be undone.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      AppScope.of(context).deleteHomework(hw.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Homework deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = _searchQuery.trim().toLowerCase();

    final items = state.homework.where((hw) {
      final matchesSubject =
          _selectedSubject == 'All' || hw.subject == _selectedSubject;
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Completed' && hw.isCompleted) ||
          (_statusFilter == 'Pending' && !hw.isCompleted);
      final matchesQuery = q.isEmpty ||
          hw.title.toLowerCase().contains(q) ||
          hw.description.toLowerCase().contains(q) ||
          hw.subject.toLowerCase().contains(q);
      return matchesSubject && matchesStatus && matchesQuery;
    }).toList();

    return Scaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search homework...',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _subjects.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final s = _subjects[index];
                return FilterChip(
                  label: Text(s),
                  selected: _selectedSubject == s,
                  onSelected: (_) => setState(() => _selectedSubject = s),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
            child: Row(
              children: <Widget>[
                for (final status in <String>['All', 'Pending', 'Completed']) ...<Widget>[
                  ChoiceChip(
                    label: Text(status),
                    selected: _statusFilter == status,
                    onSelected: (_) => setState(() => _statusFilter = status),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: EmptyStateCard(message: 'No matching homework found.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final hw = items[index];
                      final desc = state.preferredLanguageCode == 'en'
                          ? hw.description
                          : '[Demo Translation • ${state.preferredLanguageCode}] ${hw.description}';
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: hw.isCompleted,
                            onChanged: (_) => state.toggleHomework(hw.id),
                          ),
                          title: Text(
                            hw.title,
                            style: TextStyle(
                              decoration: hw.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${hw.subject} • Due: ${_formatDue(hw.dueDate)}\n$desc',
                          ),
                          isThreeLine: true,
                          trailing: state.isTeacher
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _showHomeworkDialog(
                                        context,
                                        existing: hw,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _confirmDelete(context, hw),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: state.isTeacher
          ? FloatingActionButton.extended(
              heroTag: 'hw_fab',
              onPressed: () => _showHomeworkDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Homework'),
            )
          : null,
    );
  }
}
