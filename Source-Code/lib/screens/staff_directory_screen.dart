import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_card.dart';
import 'meeting_requests_screen.dart';
import 'messaging_screen.dart';

/// Fictional subject-wise staff contact entry for parent concerns.
class StaffMember {
  const StaffMember({
    required this.name,
    required this.subject,
    required this.email,
    required this.phone,
    required this.officeHours,
    required this.room,
  });

  final String name;
  final String subject;
  final String email;
  final String phone;
  final String officeHours;
  final String room;
}

/// Screen listing subject-wise teachers so parents can reach the right staff.
class StaffDirectoryScreen extends StatefulWidget {
  const StaffDirectoryScreen({super.key});

  @override
  State<StaffDirectoryScreen> createState() => _StaffDirectoryScreenState();
}

class _StaffDirectoryScreenState extends State<StaffDirectoryScreen> {
  static const List<StaffMember> _staff = <StaffMember>[
    StaffMember(
      name: 'Ms. Elena Vance',
      subject: 'Mathematics',
      email: 'elena.vance@oakridge.edu',
      phone: '+91 98000 11101',
      officeHours: 'Mon–Fri, 2:30 PM – 3:30 PM',
      room: 'Room 204',
    ),
    StaffMember(
      name: 'Mr. Rajesh Kumar',
      subject: 'Science',
      email: 'rajesh.kumar@oakridge.edu',
      phone: '+91 98000 11102',
      officeHours: 'Tue & Thu, 2:00 PM – 3:15 PM',
      room: 'Lab 102',
    ),
    StaffMember(
      name: 'Ms. Anita Nair',
      subject: 'English',
      email: 'anita.nair@oakridge.edu',
      phone: '+91 98000 11103',
      officeHours: 'Mon & Wed, 3:00 PM – 4:00 PM',
      room: 'Room 208',
    ),
    StaffMember(
      name: 'Mr. David Chen',
      subject: 'Social Studies',
      email: 'david.chen@oakridge.edu',
      phone: '+91 98000 11104',
      officeHours: 'Wed & Fri, 2:15 PM – 3:15 PM',
      room: 'Room 210',
    ),
    StaffMember(
      name: 'Ms. Kavya Reddy',
      subject: 'Tamil / Regional Language',
      email: 'kavya.reddy@oakridge.edu',
      phone: '+91 98000 11105',
      officeHours: 'Mon–Thu, 2:45 PM – 3:30 PM',
      room: 'Room 205',
    ),
  ];

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = _staff.where((s) {
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.subject.toLowerCase().contains(q) ||
          s.room.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Subject-Wise Staff')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by subject, teacher name, or room...',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: EmptyStateCard(message: 'No matching staff found.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final m = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  CircleAvatar(
                                    child: Text(m.subject.substring(0, 1)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          m.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text('${m.subject} • ${m.room}'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text('Email: ${m.email}'),
                              Text('Phone: ${m.phone}'),
                              Text('Office Hours: ${m.officeHours}'),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: <Widget>[
                                  FilledButton.tonalIcon(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const MessagingScreen(),
                                      ),
                                    ),
                                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                                    label: const Text('Message'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const MeetingRequestsScreen(),
                                      ),
                                    ),
                                    icon: const Icon(Icons.event_available_outlined, size: 18),
                                    label: const Text('Request Meeting'),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
