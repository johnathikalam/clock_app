import 'package:alarm_clock/Providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../Widgets/clock.dart';
import '../Widgets/time.dart';

class ClockScreen extends ConsumerWidget {
  const ClockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final formattedDay = DateFormat('EEEE').format(now);
    final formattedDate = DateFormat('d MMMM').format(now);
    final theme = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "World Clock",
          style: GoogleFonts.kanit(),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
            icon: Icon(
              theme == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              formattedDay,
              style: GoogleFonts.lato(
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              formattedDate,
              style: GoogleFonts.lato(
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 40),
            ClockView(),
            const SizedBox(height: 40),
            const TimeView(),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
