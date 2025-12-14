import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Providers/timer_provider.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final timerNotifier = ref.read(timerProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Timer",
          style: GoogleFonts.kanit(
            fontSize: 35,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 280,
                  width: 280,
                  child: CircularProgressIndicator(
                    backgroundColor: theme.colorScheme.surface,
                    color: theme.colorScheme.secondary,
                    value: timerState.initialTime > 0
                        ? timerState.remainingTime / timerState.initialTime
                        : 0,
                    strokeWidth: 12,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showTimePicker(context, timerNotifier, theme),
                  child: Text(
                    _formatTime(timerState.remainingTime),
                    style: GoogleFonts.lato(
                      fontWeight: FontWeight.bold,
                      fontSize: 64,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 100),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildControlButton(
                  context,
                  onPressed: timerState.isRunning
                      ? timerNotifier.pauseTimer
                      : timerNotifier.startTimer,
                  icon: timerState.isRunning ? Icons.pause : Icons.play_arrow,
                  label: timerState.isRunning ? 'Pause' : 'Start',
                ),
                const SizedBox(width: 80),
                _buildControlButton(
                  context,
                  onPressed: timerNotifier.resetTimer,
                  icon: Icons.refresh,
                  label: 'Reset',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(BuildContext context, {required VoidCallback onPressed, required IconData icon, required String label}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: theme.colorScheme.secondary,
          child: Icon(icon, color: theme.colorScheme.onSecondary, size: 30),
        ),
        const SizedBox(height: 8),
        Text(label, style: GoogleFonts.lato(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 14)),
      ],
    );
  }

  void _showTimePicker(BuildContext context, TimerNotifier timerNotifier, ThemeData theme) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          color: theme.bottomSheetTheme.backgroundColor,
          height: 300,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: theme.brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 24),
              ),
            ),
            child: CupertinoTimerPicker(
              mode: CupertinoTimerPickerMode.hms,
              initialTimerDuration:
                  Duration(seconds: timerNotifier.state.remainingTime),
              onTimerDurationChanged: (Duration newDuration) {
                if (newDuration.inSeconds > 0) {
                  timerNotifier.setTime(newDuration.inSeconds);
                }
              },
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int totalSecond) {
    int hours = totalSecond ~/ 3600;
    int minutes = (totalSecond % 3600) ~/ 60;
    int seconds = totalSecond % 60;
    return "${hours.toString().padLeft(2, "0")}:${minutes.toString().padLeft(2, "0")}:${seconds.toString().padLeft(2, "0")}";
  }
}
