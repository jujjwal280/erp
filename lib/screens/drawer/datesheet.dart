import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class DatesheetScreen extends StatelessWidget {
  const DatesheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exams = [
      {'subject': 'Maths', 'date': '2025-06-22'},
      {'subject': 'Physics', 'date': '2025-06-24'},
      {'subject': 'Chemistry', 'date': '2025-06-26'},
    ];

    return Scaffold(
      body: ListView(
        children: exams.map((e) => ListTile(
          title: Text(e['subject']!),
          subtitle: Text('Date: ${e['date']}'),
        )).toList(),
      ),
    );
  }
}