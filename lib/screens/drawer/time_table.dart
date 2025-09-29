import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class TimeTableScreen extends StatelessWidget {
  const TimeTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final schedule = [
      'Maths - 9 AM',
      'Physics - 10 AM',
      'Chemistry - 11 AM',
    ];

    return Scaffold(
      body: ListView.builder(
        itemCount: days.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text('${days[index]}'),
              subtitle: Text(schedule.join(' | ')),
            ),
          );
        },
      ),
    );
  }
}