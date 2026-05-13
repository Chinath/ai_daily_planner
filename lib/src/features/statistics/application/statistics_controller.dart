import 'package:flutter_riverpod/flutter_riverpod.dart';

final statisticsControllerProvider =
    NotifierProvider<StatisticsController, StatisticsState>(
  StatisticsController.new,
);

class StatisticsController extends Notifier<StatisticsState> {
  int _nextFocusId = 1;
  int _nextInterruptionId = 1;
  int _nextSleepId = 1;

  @override
  StatisticsState build() {
    return const StatisticsState(
      focusSessions: [],
      interruptions: [],
      sleepRecords: [],
    );
  }

  void recordFocusSession({
    required String title,
    required int durationSeconds,
    DateTime? endedAt,
  }) {
    final normalizedEndedAt = endedAt ?? DateTime.now();
    final normalizedDuration = durationSeconds.clamp(0, 24 * 60 * 60);

    state = state.copyWith(
      focusSessions: [
        FocusSessionRecord(
          id: 'focus-${_nextFocusId++}',
          title: title,
          startedAt: normalizedEndedAt.subtract(
            Duration(seconds: normalizedDuration),
          ),
          endedAt: normalizedEndedAt,
          durationSeconds: normalizedDuration,
        ),
        ...state.focusSessions,
      ],
    );
  }

  void recordInterruption({
    required String title,
    required String reason,
    required int elapsedSeconds,
    DateTime? interruptedAt,
  }) {
    final normalizedReason = reason.trim().isEmpty ? '未填写' : reason.trim();

    state = state.copyWith(
      interruptions: [
        InterruptionRecord(
          id: 'interrupt-${_nextInterruptionId++}',
          title: title,
          reason: normalizedReason,
          interruptedAt: interruptedAt ?? DateTime.now(),
          elapsedSeconds: elapsedSeconds.clamp(0, 24 * 60 * 60),
        ),
        ...state.interruptions,
      ],
    );
  }

  void recordBedtime({DateTime? at}) {
    state = state.copyWith(pendingBedtime: OptionalValue(at ?? DateTime.now()));
  }

  void recordWakeTime({DateTime? at}) {
    final wakeAt = at ?? DateTime.now();
    final bedAt = state.pendingBedtime;
    if (bedAt == null) {
      state = state.copyWith(lastWakeWithoutBedtime: OptionalValue(wakeAt));
      return;
    }

    final normalizedWakeAt =
        wakeAt.isAfter(bedAt) ? wakeAt : bedAt.add(const Duration(minutes: 1));

    state = state.copyWith(
      pendingBedtime: const OptionalValue(null),
      lastWakeWithoutBedtime: const OptionalValue(null),
      sleepRecords: [
        SleepRecord(
          id: 'sleep-${_nextSleepId++}',
          bedAt: bedAt,
          wakeAt: normalizedWakeAt,
        ),
        ...state.sleepRecords,
      ],
    );
  }
}

class StatisticsState {
  const StatisticsState({
    required this.focusSessions,
    required this.interruptions,
    required this.sleepRecords,
    this.pendingBedtime,
    this.lastWakeWithoutBedtime,
  });

  final List<FocusSessionRecord> focusSessions;
  final List<InterruptionRecord> interruptions;
  final List<SleepRecord> sleepRecords;
  final DateTime? pendingBedtime;
  final DateTime? lastWakeWithoutBedtime;

  StatisticsState copyWith({
    List<FocusSessionRecord>? focusSessions,
    List<InterruptionRecord>? interruptions,
    List<SleepRecord>? sleepRecords,
    OptionalValue<DateTime?>? pendingBedtime,
    OptionalValue<DateTime?>? lastWakeWithoutBedtime,
  }) {
    return StatisticsState(
      focusSessions: focusSessions ?? this.focusSessions,
      interruptions: interruptions ?? this.interruptions,
      sleepRecords: sleepRecords ?? this.sleepRecords,
      pendingBedtime:
          pendingBedtime == null ? this.pendingBedtime : pendingBedtime.value,
      lastWakeWithoutBedtime: lastWakeWithoutBedtime == null
          ? this.lastWakeWithoutBedtime
          : lastWakeWithoutBedtime.value,
    );
  }
}

class OptionalValue<T> {
  const OptionalValue(this.value);

  final T value;
}

class FocusSessionRecord {
  const FocusSessionRecord({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
  });

  final String id;
  final String title;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;

  int get durationMinutes => (durationSeconds / 60).round();
}

class InterruptionRecord {
  const InterruptionRecord({
    required this.id,
    required this.title,
    required this.reason,
    required this.interruptedAt,
    required this.elapsedSeconds,
  });

  final String id;
  final String title;
  final String reason;
  final DateTime interruptedAt;
  final int elapsedSeconds;

  int get elapsedMinutes => (elapsedSeconds / 60).round();
}

class SleepRecord {
  const SleepRecord({
    required this.id,
    required this.bedAt,
    required this.wakeAt,
  });

  final String id;
  final DateTime bedAt;
  final DateTime wakeAt;

  Duration get duration => wakeAt.difference(bedAt);
  int get durationMinutes => duration.inMinutes;
}
