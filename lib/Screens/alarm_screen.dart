import 'package:alarm_clock/Providers/alarm_provider.dart';
import 'package:alarm_clock/Screens/EditAlarmScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'AddAlarmScreen.dart';

class AlarmScreen extends ConsumerWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmProvider);
    final alarmNotifier = ref.read(alarmProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 20.0),
          child: Center(
            child: Text(
              "Alarms",
              style: GoogleFonts.kanit(
                fontSize: 35,
              ),
            ),
          ),
        ),
      ),
      body: alarms.isEmpty
          ? Center(
              child: Text(
                'No alarms set',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: alarms.length,
              itemBuilder: (context, index) {
                final alarm = alarms[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditAlarmScreen(alarm: alarm),
                      ),
                    );
                  },
                  onLongPress: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: theme.dialogBackgroundColor,
                        title: const Text('Delete Alarm'),
                        content: const Text(
                            'Are you sure you want to delete this alarm?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              alarmNotifier.deleteAlarm(alarm.id);
                              Navigator.pop(context);
                            },
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_formatTime(alarm.hour, alarm.minute)} ${_formatAM(alarm.isAM)}',
                              style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              alarm.isRepeated ? 'Repeats' : 'One-time',
                              style: TextStyle(
                                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                                  fontSize: 14),
                            ),
                          ],
                        ),
                        Switch(
                          value: alarm.isActive,
                          onChanged: (value) => alarmNotifier.toggleAlarm(alarm.id),
                          activeColor: theme.colorScheme.secondary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.colorScheme.secondary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAlarmScreen()),
          );
        },
        child: Icon(Icons.add, color: theme.colorScheme.onSecondary, size: 30),
      ),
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
