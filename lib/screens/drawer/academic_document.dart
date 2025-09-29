import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class AcademicDocumentsScreen extends StatelessWidget {
  const AcademicDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final documents = [
      {'title': 'Semester 1 Marks Card', 'file': 'marks_sem1.pdf'},
      {'title': 'Bonafide Certificate', 'file': 'bonafide.pdf'},
      {'title': 'Fee Receipt', 'file': 'fee_receipt.pdf'},
    ];

    return Scaffold(
      body: ListView.builder(
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final doc = documents[index];
          return Card(
            child: ListTile(
              title: Text(doc['title']!),
              subtitle: Text(doc['file']!),
              trailing: const Icon(Icons.picture_as_pdf),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Opening ${doc['file']}')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}