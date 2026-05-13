enum CalendarEventType { course, assignment, exam, wellness }

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.day,
    required this.title,
    required this.time,
    required this.type,
  });

  final String id;
  final int day;
  final String title;
  final String time;
  final CalendarEventType type;
}
