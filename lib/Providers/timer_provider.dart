import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Timer State
class TimerState {
  final int remainingTime;
  final int initialTime;
  final bool isRunning;

  const TimerState({
    required this.remainingTime,
    required this.initialTime,
    required this.isRunning,
  });

  // Copy with method for immutability
  TimerState copyWith({
    int? remainingTime,
    int? initialTime,
    bool? isRunning,
  }) {
    return TimerState(
      remainingTime: remainingTime ?? this.remainingTime,
      initialTime: initialTime ?? this.initialTime,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

// Timer Notifier
class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier() : super(const TimerState(remainingTime: 60, initialTime: 60, isRunning: false));

  Timer? _timer;

  void startTimer() {
    if (_timer != null || state.remainingTime == 0) return;

    state = state.copyWith(isRunning: true);

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (state.remainingTime > 0) {
          state = state.copyWith(remainingTime: state.remainingTime - 1);
        } else {
          _timer?.cancel();
          _timer = null;
          state = state.copyWith(
            remainingTime: state.initialTime,
            isRunning: false,
          );
        }
      },
    );
  }

  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(isRunning: false);
  }

  void resetTimer() {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(
      remainingTime: state.initialTime,
      isRunning: false,
    );
  }

  void setTime(int seconds) {
    state = state.copyWith(
      remainingTime: seconds,
      initialTime: seconds,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Timer Provider
final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier();
});
