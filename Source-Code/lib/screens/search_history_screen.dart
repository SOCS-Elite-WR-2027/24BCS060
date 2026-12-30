import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/empty_state_card.dart';

/// Global search across homework, notices, remarks, messages, meetings, and students.
class SearchHistoryScreen extends StatefulWidget {
  /// Creates a [SearchHistoryScreen].
  const SearchHistoryScreen({super.key});

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  static const List<String> _categories = <String>[
    'All',
    'Homework',
    'Notice',
    'Remark',
    'Message',
    'Meeting',
    'Student',
  ];

  final TextEditingController _controller = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool saveToHistory = false}) {
    setState(() => _query = value);
    if (saveToHistory && value.trim().isNotEmpty) {
      AppScope.of(context).addSearchQuery(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = _query.trim().toLowerCase();

    final allItems = <Map<String, String>>[
      for (final hw in state.homework)
        <String, String>{
          'type': 'Homework',
          'title': hw.title,
          'body': '${hw.subject} • ${hw.description}',
        },
      for (final n in state.notices)
        <String, String>{
          'type': 'Notice',
          'title': n.title,
          'body': '${n.category} • ${n.body}',
        },
      for (final r in state.remarks)
        <String, String>{
          'type': 'Remark',
          'title': '${r.subject} (${r.scoreOrGrade})',
          'body': r.remark,
        },
      for (final m in state.messages)
        <String, String>{
          'type': 'Message',
          'title': m.senderRole.name.toUpperCase(),
          'body': m.body,
        },
      for (final mr in state.meetings)
        <String, String>{
          'type': 'Meeting',
          'title': '${mr.topic} (${mr.status.name.toUpperCase()})',
          'body': mr.notes,
        },
      for (final s in state.students)
        <String, String>{
          'type': 'Student',
          'title': s.name,
          'body': 'Roll ${s.rollNumber}',
        },
    ];

    final results = allItems.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item['type'] == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          (item['title'] ?? '').toLowerCase().contains(q) ||
          (item['body'] ?? '').toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Search'),
        actions: <Widget>[
          if (state.searchHistory.isNotEmpty)
            TextButton.icon(
              onPressed: state.clearSearchHistory,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Clear History'),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _applyQuery('');
                        },
                      )
                    : null,
                hintText: 'Search homework, notices, students, messages...',
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) => _applyQuery(value),
              onSubmitted: (value) => _applyQuery(value, saveToHistory: true),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return FilterChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          if (state.searchHistory.isNotEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Text(
                'Recent Searches',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: state.searchHistory.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final term = state.searchHistory[index];
                  return ActionChip(
                    avatar: const Icon(Icons.history, size: 16),
                    label: Text(term),
                    onPressed: () {
                      _controller.text = term;
                      _applyQuery(term);
                    },
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: EmptyStateCard(message: 'No matching items found.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      return Card(
                        child: ListTile(
                          leading: Chip(label: Text(item['type'] ?? '')),
                          title: Text(item['title'] ?? ''),
                          subtitle: Text(item['body'] ?? ''),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
