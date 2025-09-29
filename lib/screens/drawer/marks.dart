import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class MarksScreen extends StatelessWidget {
  const MarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {'subject': 'Maths', 'marks': 85},
      {'subject': 'Physics', 'marks': 78},
      {'subject': 'Chemistry', 'marks': 92},
    ];

    return Scaffold(
      body: ListView.builder(
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final item = subjects[index];
          return ListTile(
            title: Text('subject'),
            trailing: Text('${item['marks']} / 100'),
          );
        },
      ),
    );
  }
}