import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StopWatchScreen extends StatefulWidget {
  const StopWatchScreen({super.key});

  @override
  State<StopWatchScreen> createState() => _StopWatchScreenState();
}

class _StopWatchScreenState extends State<StopWatchScreen> {
  final Stopwatch _stopwatch = Stopwatch();
  late Timer _timer;
  List<String> _laps = [];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startStopwatch() {
    setState(() {
      _stopwatch.start();
    });
  }

  void _stopStopwatch() {
    setState(() {
      _stopwatch.stop();
    });
  }

  void _resetStopwatch() {
    setState(() {
      _stopwatch.reset();
      _laps.clear();
    });
  }

  void _lapTime() {
    setState(() {
      _laps.add(_formatTime(_stopwatch.elapsedMilliseconds));
    });
  }

  String _formatTime(int milliseconds) {
    var secs = milliseconds ~/ 1000;
    var hours = (secs ~/ 3600).toString().padLeft(2, '0');
    var minutes = ((secs % 3600) ~/ 60).toString().padLeft(2, '0');
    var seconds = (secs % 60).toString().padLeft(2, '0');
    var milli = (milliseconds % 1000 ~/ 10).toString().padLeft(2, '0');
    return "$hours:$minutes:$seconds.$milli";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Stopwatch",
          style: GoogleFonts.kanit(
            fontSize: 35,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 40),
          Text(
            _formatTime(_stopwatch.elapsedMilliseconds),
            style: GoogleFonts.lato(
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _laps.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Lap ${index + 1}',
                        style: GoogleFonts.lato(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 18),
                      ),
                      Text(
                        _laps[index],
                        style: GoogleFonts.lato(fontSize: 18),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildControlButton(
                  context,
                  onPressed: _stopwatch.isRunning ? _stopStopwatch : _startStopwatch,
                  icon: _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                  label: _stopwatch.isRunning ? 'Pause' : 'Start',
                ),
                _buildControlButton(
                  context,
                  onPressed: _stopwatch.isRunning ? _lapTime : _resetStopwatch,
                  icon: _stopwatch.isRunning ? Icons.flag : Icons.refresh,
                  label: _stopwatch.isRunning ? 'Lap' : 'Reset',
                ),
              ],
            ),
          ),
        ],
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
}
