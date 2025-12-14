import 'package:alarm_clock/Providers/add_alarm_provider.dart';
import 'package:alarm_clock/Services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Providers/alarm_provider.dart';

class AddAlarmScreen extends ConsumerWidget {
  const AddAlarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addAlarmState = ref.watch(addAlarmProvider);
    final addAlarmNotifier = ref.read(addAlarmProvider.notifier);
    final alarmNotifier = ref.read(alarmProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Alarm",
          style: GoogleFonts.kanit(
            fontSize: 35,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => _showTimePicker(context, addAlarmNotifier, addAlarmState, theme),
              child: Column(
                children: [
                  Text(
                    _formatTime(addAlarmState.hour, addAlarmState.minute),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 72,
                    ),
                  ),
                  Text(
                    _formatAM(addAlarmState.isAM),
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                      fontSize: 32,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildSettingTile(
              context,
              title: "Repeat Alarm",
              trailing: Switch(
                value: addAlarmState.isRepeated,
                onChanged: (value) => addAlarmNotifier.toggleRepeat(),
                activeColor: theme.colorScheme.secondary,
              ),
            ),
            _buildSettingTile(
              context,
              title: "Vibration",
              trailing: Switch(
                value: addAlarmState.isVibration,
                onChanged: (value) => addAlarmNotifier.toggleVibration(),
                activeColor: theme.colorScheme.secondary,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
                final newAlarm = Alarm(
                  id: id,
                  hour: addAlarmState.hour,
                  minute: addAlarmState.minute,
                  isAM: addAlarmState.isAM,
                  isRepeated: addAlarmState.isRepeated,
                  isVibration: addAlarmState.isVibration,
                );

                alarmNotifier.addAlarm(newAlarm);

                int hour = addAlarmState.hour;
                if (addAlarmState.isAM && hour == 12) { // 12 AM is 00:00
                  hour = 0;
                } else if (!addAlarmState.isAM && hour != 12) {
                  hour += 12;
                }

                final now = DateTime.now();
                var scheduledTime = DateTime(now.year, now.month, now.day, hour, addAlarmState.minute);

                NotificationService().scheduleAlarm(
                  id,
                  scheduledTime,
                  'Alarm',
                  'Your alarm is ringing',
                  addAlarmState.isRepeated,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alarm set successfully!')),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                "Set Alarm",
                style: TextStyle(
                  color: theme.colorScheme.onSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {required String title, required Widget trailing}) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18)),
          trailing,
        ],
      ),
    );
  }

  void _showTimePicker(
      BuildContext context, AddAlarmNotifier notifier, AddAlarmState state, ThemeData theme) {
    int initialHour = state.hour;
    if (state.isAM && state.hour == 12) { // 12 AM is 0
        initialHour = 0;
    } else if (!state.isAM && state.hour != 12) {
        initialHour += 12;
    }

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
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              initialDateTime: DateTime(
                DateTime.now().year,
                DateTime.now().month,
                DateTime.now().day,
                initialHour,
                state.minute,
              ),
              onDateTimeChanged: (DateTime newDateTime) {
                notifier.setTime(
                  newDateTime.hour % 12 == 0 ? 12 : newDateTime.hour % 12,
                  newDateTime.minute,
                  newDateTime.hour < 12,
                );
              },
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int hour, int minute) {
    final formattedHour = hour.toString().padLeft(2, '0');
    final formattedMinute = minute.toString().padLeft(2, '0');
    return "$formattedHour:$formattedMinute";
  }

  String _formatAM(bool isAM) {
    return isAM ? 'AM' : 'PM';
  }
}
