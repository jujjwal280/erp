import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceScreen extends StatefulWidget {
  final String course;
  final String branch;
  final String section;
  final String studentId;
  final String semester;

  const AttendanceScreen({
    super.key,
    required this.course,
    required this.branch,
    required this.section,
    required this.studentId,
    required this.semester,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  Map<String, Map<String, int>> subjectAttendance = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSubjectWiseAttendance();
  }

  Future<Map<String, Map<String, int>>> fetchSubjectWiseAttendance({
    required String selectedCourse,
    required String selectedBranch,
    required String selectedSection,
    required String studentId,
    required String semester,
  }) async {
    try {
      final summaryDoc = FirebaseFirestore.instance
          .collection('courses')
          .doc(selectedCourse)
          .collection('branches')
          .doc(selectedBranch)
          .collection('sections')
          .doc(selectedSection)
          .collection('students')
          .doc(studentId)
          .collection('attendance')
          .doc(semester)
          .collection('total')
          .doc('summary');

      final snapshot = await summaryDoc.get();

      if (!snapshot.exists) return {};

      final data = snapshot.data()!;
      final Map<String, Map<String, int>> subjectWise = {};

      for (var entry in data.entries) {
        final key = entry.key;
        if (key.contains('.') && entry.value is int) {
          final parts = key.split('.');
          final subject = parts[0];
          final category = parts[1];

          subjectWise.putIfAbsent(subject, () => {});
          subjectWise[subject]![category] = entry.value as int;
        }
      }

      return subjectWise;
    } catch (e) {
      print("Error fetching subject-wise attendance: $e");
      return {};
    }
  }

  Future<void> loadSubjectWiseAttendance() async {
    final data = await fetchSubjectWiseAttendance(
      selectedCourse: widget.course,
      selectedBranch: widget.branch,
      selectedSection: widget.section,
      studentId: widget.studentId,
      semester: widget.semester,
    );

    setState(() {
      subjectAttendance = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Subject-wise Attendance")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : subjectAttendance.isEmpty
          ? const Center(child: Text("No subject attendance data found."))
          : ListView.builder(
        itemCount: subjectAttendance.length,
        itemBuilder: (context, index) {
          final subject = subjectAttendance.keys.elementAt(index);
          final categories = subjectAttendance[subject]!;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subject,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ...categories.entries.map((e) => Text(
                    "${e.key[0].toUpperCase()}${e.key.substring(1)}: ${e.value}",
                    style: const TextStyle(fontSize: 16),
                  )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
