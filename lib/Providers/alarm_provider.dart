import 'package:alarm_clock/Services/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Alarm {
  final int id;
  final int hour;
  final int minute;
  final bool isAM;
  final bool isRepeated;
  final bool isVibration;
  final bool isActive;

  Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    required this.isAM,
    required this.isRepeated,
    required this.isVibration,
    this.isActive = true,
  });

  Alarm copyWith({
    int? id,
    int? hour,
    int? minute,
    bool? isAM,
    bool? isRepeated,
    bool? isVibration,
    bool? isActive,
  }) {
    return Alarm(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isAM: isAM ?? this.isAM,
      isRepeated: isRepeated ?? this.isRepeated,
      isVibration: isVibration ?? this.isVibration,
      isActive: isActive ?? this.isActive,
    );
  }
}

class AlarmNotifier extends StateNotifier<List<Alarm>> {
  AlarmNotifier() : super([]);

  void addAlarm(Alarm alarm) {
    state = [...state, alarm];
  }

  void updateAlarm(Alarm updatedAlarm) {
    state = [
      for (final alarm in state)
        if (alarm.id == updatedAlarm.id) updatedAlarm else alarm,
    ];
  }

  void deleteAlarm(int id) {
    state = state.where((alarm) => alarm.id != id).toList();
    NotificationService().cancelAlarm(id);
  }

  void toggleAlarm(int id) {
    state = [
      for (final alarm in state)
        if (alarm.id == id)
          alarm.copyWith(isActive: !alarm.isActive)
        else
          alarm,
    ];

    final alarm = state.firstWhere((alarm) => alarm.id == id);
    if (alarm.isActive) {
      int hour = alarm.hour;
      if (alarm.isAM && hour == 12) { // 12 AM is 00:00 in 24-hour format
        hour = 0;
      } else if (!alarm.isAM && hour != 12) { // other PM times
        hour += 12;
      }

      final now = DateTime.now();
      var scheduledTime = DateTime(now.year, now.month, now.day, hour, alarm.minute);
      NotificationService().scheduleAlarm(alarm.id, scheduledTime, 'Alarm', 'Your alarm is ringing', alarm.isRepeated);
    } else {
      NotificationService().cancelAlarm(alarm.id);
    }
  }
}

final alarmProvider = StateNotifierProvider<AlarmNotifier, List<Alarm>>((ref) {
  return AlarmNotifier();
});
