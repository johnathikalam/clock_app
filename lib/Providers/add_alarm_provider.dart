import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alarm_provider.dart';

class AddAlarmState {
  final int hour;
  final int minute;
  final bool isAM;
  final bool isRepeated;
  final bool isVibration;

  AddAlarmState({
    required this.hour,
    required this.minute,
    required this.isAM,
    required this.isRepeated,
    required this.isVibration,
  });

  AddAlarmState copyWith({
    int? hour,
    int? minute,
    bool? isAM,
    bool? isRepeated,
    bool? isVibration,
  }) {
    return AddAlarmState(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isAM: isAM ?? this.isAM,
      isRepeated: isRepeated ?? this.isRepeated,
      isVibration: isVibration ?? this.isVibration,
    );
  }
}

class AddAlarmNotifier extends StateNotifier<AddAlarmState> {
  AddAlarmNotifier()
      : super(AddAlarmState(
          hour: 7, // Default to 7:00 AM
          minute: 0,
          isAM: true,
          isRepeated: false,
          isVibration: false,
        ));

  void setTime(int hour, int minute, bool isAM) {
    state = state.copyWith(
      hour: hour,
      minute: minute,
      isAM: isAM,
    );
  }

  void toggleRepeat() {
    state = state.copyWith(isRepeated: !state.isRepeated);
  }

  void toggleVibration() {
    state = state.copyWith(isVibration: !state.isVibration);
  }
}

final addAlarmProvider =
    StateNotifierProvider<AddAlarmNotifier, AddAlarmState>((ref) {
  return AddAlarmNotifier();
});
