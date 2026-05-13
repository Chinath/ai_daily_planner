import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/calendar_event.dart';

final currentDateProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(minutes: 1),
    (_) => DateTime.now(),
  );
});

final calendarEventsProvider =
    NotifierProvider<CalendarEventsController, List<CalendarEvent>>(
  CalendarEventsController.new,
);

class CalendarEventsController extends Notifier<List<CalendarEvent>> {
  int _nextId = 5;

  @override
  List<CalendarEvent> build() {
    return const [
      CalendarEvent(
        id: 'event-1',
        day: 11,
        title: '高数课 + 错题复盘',
        time: '08:00 - 09:40',
        type: CalendarEventType.course,
      ),
      CalendarEvent(
        id: 'event-2',
        day: 11,
        title: '英语作文初稿提交',
        time: '20:00 截止',
        type: CalendarEventType.assignment,
      ),
      CalendarEvent(
        id: 'event-3',
        day: 13,
        title: '模拟考试',
        time: '14:00 - 16:00',
        type: CalendarEventType.exam,
      ),
      CalendarEvent(
        id: 'event-4',
        day: 15,
        title: '运动恢复日',
        time: '18:30',
        type: CalendarEventType.wellness,
      ),
    ];
  }

  void addEvent({
    required int day,
    required String title,
    required String time,
    required CalendarEventType type,
  }) {
    state = [
      ...state,
      CalendarEvent(
        id: 'event-${_nextId++}',
        day: day.clamp(1, 31),
        title: title.trim().isEmpty ? '未命名安排' : title.trim(),
        time: time.trim().isEmpty ? '时间待定' : time.trim(),
        type: type,
      ),
    ];
  }

  void removeEvent(String id) {
    state = state.where((event) => event.id != id).toList();
  }
}
