import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FacultyFilterStudentsScreen extends StatefulWidget {
  const FacultyFilterStudentsScreen({super.key});

  @override
  State<FacultyFilterStudentsScreen> createState() =>
      _FacultyFilterStudentsScreenState();
}

class _FacultyFilterStudentsScreenState extends State<FacultyFilterStudentsScreen> {
  final List<String> courses = ['B.Tech', 'BPharma', 'MPharma', 'MCA', 'MBA'];
  final List<String> branches = ['CSE', 'CSE AI', 'CSE AIML', 'CS', 'IT', 'CSIT', 'ECE', 'EEE', 'CIVIL', 'CE'];
  final List<String> sections = ['A', 'B', 'C'];
  final List<String> subjects = ['MLT', 'EITK', 'CFA', 'CN', 'SE', 'OOPS'];
  final List<String> categories = ['Physical', 'Medical', 'Placement', 'Remedial', 'Event'];
  final List<String> lectures = ['1', '2', '3', '4', '5', '6', '7', '8'];

  String? selectedCourse;
  String? selectedBranch;
  String? selectedSection;
  String? selectedSubject;
  String? selectedCategory;
  String? selectedLecture;
  DateTime? selectedDate;
  bool selectAll = false;

  List<Map<String, dynamic>> studentList = [];
  Set<String> selectedStudentIds = {};
  bool isLoading = false;
  String message = '';

  Future<void> fetchStudents() async {
    if (selectedCourse == null || selectedBranch == null || selectedSection == null) {
      setState(() => message = 'Please select all fields.');
      return;
    }

    setState(() {
      isLoading = true;
      studentList.clear();
      message = '';
      selectedStudentIds.clear();
    });

    try {
      final studentsRef = FirebaseFirestore.instance
          .collection('courses')
          .doc(selectedCourse)
          .collection('branches')
          .doc(selectedBranch)
          .collection('sections')
          .doc(selectedSection)
          .collection('students');

      final studentsSnap = await studentsRef.get();

      if (studentsSnap.docs.isEmpty) {
        setState(() => message = 'No students found.');
        return;
      }

      final fetched = await Future.wait(studentsSnap.docs.map((doc) async {
        final studentId = doc.id;
        final profileSnap = await studentsRef
            .doc(studentId)
            .collection('profile')
            .doc('personal_details')
            .get();

        if (!profileSnap.exists) return null;

        final data = profileSnap.data()!;
        data['id'] = studentId;
        return data;
      }));

      final validStudents = fetched.whereType<Map<String, dynamic>>().toList();

      setState(() {
        studentList = validStudents;
        message = validStudents.isEmpty
            ? 'No profile found for students.'
            : 'Found ${validStudents.length} students.';
      });
    } catch (e) {
      setState(() => message = 'Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> markAttendance() async {
    if (selectedSubject == null || selectedCategory == null || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Select Subject, Lecture, Category, and Date."),
      ));
      return;
    }

    try {
      final batch = FirebaseFirestore.instance.batch();
      final date = DateFormat('yyyy-MM-dd').format(selectedDate!);
      final lecture = selectedLecture;
      const semester = 'sem_6';
      const facultyId = 'facultyUid';

      final allStudentIds = studentList.map((s) => s['id'] as String).toList();

      for (String studentId in selectedStudentIds) {
        final studentRef = FirebaseFirestore.instance
            .collection('courses')
            .doc(selectedCourse)
            .collection('branches')
            .doc(selectedBranch)
            .collection('sections')
            .doc(selectedSection)
            .collection('students')
            .doc(studentId)
            .collection('attendance')
            .doc(semester);

        final dailyRef = studentRef
            .collection('daily')
            .doc(date)
            .collection('lectures')
            .doc(lecture); // auto ID

        batch.set(dailyRef, {
          'subject_code': selectedSubject,
          'status': selectedCategory,
          'markedBy': facultyId,
        });

        final totalRef = studentRef.collection('total').doc('summary');
        batch.set(totalRef, {
          'last_updated': Timestamp.now(),
          selectedCategory!.toLowerCase(): FieldValue.increment(1),
          '$selectedSubject.${selectedCategory!.toLowerCase()}': FieldValue.increment(1),
          'total' : FieldValue.increment(1),
        }, SetOptions(merge: true));
      }

      if (selectedCategory == "Physical") {
        final unselectedStudentIds =
        allStudentIds.where((id) => !selectedStudentIds.contains(id)).toList();

        for (String studentId in unselectedStudentIds) {
          final studentRef = FirebaseFirestore.instance
              .collection('courses')
              .doc(selectedCourse)
              .collection('branches')
              .doc(selectedBranch)
              .collection('sections')
              .doc(selectedSection)
              .collection('students')
              .doc(studentId)
              .collection('attendance')
              .doc(semester);

          final dailyRef = studentRef
              .collection('daily')
              .doc(date)
              .collection('lectures')
              .doc(lecture);
          batch.set(dailyRef, {
            'subject_code': selectedSubject,
            'status': "Absent",
            'markedBy': facultyId,
          });

          final totalRef = studentRef
              .collection('total')
              .doc('summary');
          batch.set(totalRef, {
            'last_updated': Timestamp.now(),
            'absent': FieldValue.increment(1),
            '$selectedSubject.absent': FieldValue.increment(1),
            'total' : FieldValue.increment(1),
          }, SetOptions(merge: true));
        }
      }
      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            "Marked $selectedCategory for ${selectedStudentIds.length} students."
                "${selectedCategory == "Physical Attendance" ? " Absent marked for ${studentList.length - selectedStudentIds.length} students." : ""}"),
        )
      );

      setState(() {
        selectedStudentIds.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _buildDropdown(String label, List<String> options, String? value, Function(String?) onChanged) {
    return Expanded(
      child: DropdownButtonFormField<String>(
        value: value,
        decoration:
        InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items:
        options.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildDropdown('Course', courses, selectedCourse, (val) => setState(() => selectedCourse = val)),
                const SizedBox(width: 10),
                _buildDropdown('Branch', branches, selectedBranch, (val) => setState(() => selectedBranch = val)),
                const SizedBox(width: 10),
                _buildDropdown('Section', sections, selectedSection, (val) => setState(() => selectedSection = val)),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: isLoading ? null : fetchStudents,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: const Color(0xFF3B4F47),
              ),
              child: const Text(
                '   Fetch Students   ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            if (studentList.isNotEmpty) ...[
              Row(
                children: [
                  _buildDropdown('Subject', subjects, selectedSubject, (val) => setState(() => selectedSubject = val)),
                  const SizedBox(width: 10),
                  _buildDropdown('Lecture', lectures, selectedLecture, (val) => setState(() => selectedLecture = val)),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  _buildDropdown('Attend. Category', categories, selectedCategory, (val) => setState(() => selectedCategory = val)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(selectedDate == null
                          ? 'Select Date'
                          : DateFormat('dd/MM/yyyy').format(selectedDate!), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            if (isLoading) const CircularProgressIndicator(),
            if (message.isNotEmpty)
              Text(message),
            if (studentList.isNotEmpty)
              ...[
                // ✅ Select All Checkbox
                CheckboxListTile(
                  title: const Text('Select All Students'),
                  value: selectAll,
                  onChanged: (bool? value) {
                    setState(() {
                      selectAll = value ?? false;
                      if (selectAll) {
                        selectedStudentIds = studentList.map((s) => s['id'] as String).toSet();
                      } else {
                        selectedStudentIds.clear();
                      }
                    });
                  },
                ),

                // ✅ Student List
                Expanded(
                  child: ListView.builder(
                    itemCount: studentList.length,
                    itemBuilder: (context, index) {
                      final student = studentList[index];
                      final studentId = student['id'];
                      final isSelected = selectedStudentIds.contains(studentId);

                      return CheckboxListTile(
                        value: isSelected,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              selectedStudentIds.add(studentId);
                            } else {
                              selectedStudentIds.remove(studentId);
                            }
                            // ✅ Update selectAll checkbox state
                            selectAll = selectedStudentIds.length == studentList.length;
                          });
                        },
                        title: Text(student['studname'] ?? 'Unknown'),
                        subtitle: Text('Roll No: ${student['rollno'] ?? 'N/A'}'),
                      );
                    },
                  ),
                ),
              ],

            ElevatedButton(
              onPressed: markAttendance,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: const Color(0xFF3B4F47),
              ),
              child: const Text(
                '   Mark Attendance   ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}