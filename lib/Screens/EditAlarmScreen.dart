import 'package:alarm_clock/Providers/alarm_provider.dart';
import 'package:alarm_clock/Services/notification_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class EditAlarmScreen extends ConsumerStatefulWidget {
  final Alarm alarm;

  const EditAlarmScreen({super.key, required this.alarm});

  @override
  _EditAlarmScreenState createState() => _EditAlarmScreenState();
}

class _EditAlarmScreenState extends ConsumerState<EditAlarmScreen> {
  late int _hour;
  late int _minute;
  late bool _isAM;
  late bool _isRepeated;
  late bool _isVibration;

  @override
  void initState() {
    super.initState();
    _hour = widget.alarm.hour;
    _minute = widget.alarm.minute;
    _isAM = widget.alarm.isAM;
    _isRepeated = widget.alarm.isRepeated;
    _isVibration = widget.alarm.isVibration;
  }

  @override
  Widget build(BuildContext context) {
    final alarmNotifier = ref.read(alarmProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Alarm",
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
              onTap: () => _showTimePicker(context, theme),
              child: Column(
                children: [
                  Text(
                    _formatTime(_hour, _minute),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 72,
                    ),
                  ),
                  Text(
                    _isAM ? 'AM' : 'PM',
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
                value: _isRepeated,
                onChanged: (value) {
                  setState(() {
                    _isRepeated = value;
                  });
                },
                activeColor: theme.colorScheme.secondary,
              ),
            ),
            _buildSettingTile(
              context,
              title: "Vibration",
              trailing: Switch(
                value: _isVibration,
                onChanged: (value) {
                  setState(() {
                    _isVibration = value;
                  });
                },
                activeColor: theme.colorScheme.secondary,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                final updatedAlarm = widget.alarm.copyWith(
                  hour: _hour,
                  minute: _minute,
                  isAM: _isAM,
                  isRepeated: _isRepeated,
                  isVibration: _isVibration,
                );

                alarmNotifier.updateAlarm(updatedAlarm);

                int hour = _hour;
                if (_isAM && hour == 12) { // 12 AM is 00:00
                  hour = 0;
                } else if (!_isAM && hour != 12) {
                  hour += 12;
                }

                final now = DateTime.now();
                var scheduledTime = DateTime(now.year, now.month, now.day, hour, _minute);

                NotificationService().scheduleAlarm(
                  widget.alarm.id,
                  scheduledTime,
                  'Alarm',
                  'Your alarm is ringing',
                  _isRepeated,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alarm updated successfully!')),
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
                "Save Changes",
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

  void _showTimePicker(BuildContext context, ThemeData theme) {
    int initialHour = _hour;
    if (_isAM && _hour == 12) { // 12 AM is 0
        initialHour = 0;
    } else if (!_isAM && _hour != 12) {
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
                _minute,
              ),
              onDateTimeChanged: (DateTime newDateTime) {
                setState(() {
                  _hour = newDateTime.hour % 12 == 0 ? 12 : newDateTime.hour % 12;
                  _minute = newDateTime.minute;
                  _isAM = newDateTime.hour < 12;
                });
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
}
