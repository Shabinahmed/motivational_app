import 'package:flutter/material.dart';
import 'notification_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();
    NotificationService.init();
  }

  Future<void> pickTime() async {
    final TimeOfDay? picked =
    await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });

      // ab schedule zonedSchedule se hoga
      await NotificationService.scheduleDailyQuote(picked.hour, picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Motivation Reminder")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(selectedTime == null
                ? "No reminder set"
                : "Reminder at ${selectedTime!.format(context)}"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: pickTime,
              child: const Text("Set Daily Reminder"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: NotificationService.showQuoteNotification,
              child: const Text("Test Notification"),
            ),
          ],
        ),
      ),
    );
  }
}
