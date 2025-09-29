import 'package:erp/admin/faculty.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'drawer/admin.dart';
import 'drawer/profile.dart';
import 'drawer/academic_document.dart';
import 'bottom_bar/notification.dart';
import 'bottom_bar/attendance.dart';
import 'drawer/marks.dart';
import 'drawer/feedback.dart';
import 'drawer/datesheet.dart';
import 'drawer/mentor_card.dart';
import 'drawer/time_table.dart';


class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isAdmin = false;
  int _selectedIndex = 0;
  String? _username;
  String? _courseName;
  String? _branchName;
  String? _sectionName;
  int? _rollNo;
  String? _accountNumber;
  String? _bankName;
  bool isLogout = false;
  final GlobalKey<FlipCardState> _flipCardKey = GlobalKey<FlipCardState>();
  Map<String, double> attendanceCategories = {}; // initialize as empty
  double totalAttendance = 0.0; // optional if you want to use this dynamically

  @override

  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showSnackbar("No user is signed in.");
      return;
    }

    try {
      // Step 1: Get user document from `users` collection
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        showSnackbar("User document not found.");
        return;
      }

      final course = userDoc['coursename']?.toString() ?? '';
      final branch = userDoc['branchname']?.toString() ?? '';
      final section = userDoc['sectionname']?.toString() ?? '';

      if (course.isEmpty || branch.isEmpty || section.isEmpty) {
        showSnackbar("Missing course, branch, or section in user document.");
        return;
      }

      // Step 2: Fetch student profile details from nested path
      final studentDocRef = FirebaseFirestore.instance
          .collection('courses')
          .doc(course)
          .collection('branches')
          .doc(branch)
          .collection('sections')
          .doc(section)
          .collection('students')
          .doc(user.uid)
          .collection('profile');

      final personalSnapshot = await studentDocRef.doc('personal_details').get();
      final bankSnapshot = await studentDocRef.doc('bank_details').get();

      if (!personalSnapshot.exists || !bankSnapshot.exists) {
        showSnackbar("Missing personal or bank details.");
        return;
      }

      final personalData = personalSnapshot.data() as Map<String, dynamic>;
      final bankData = bankSnapshot.data() as Map<String, dynamic>;

      // Step 3: Update state with profile details
      setState(() {
        _username = personalData['studname'] ?? '';
        _courseName = personalData['coursename'] ?? '';
        _branchName = personalData['branchname'] ?? '';
        _sectionName = personalData['sectionname'] ?? '';
        _rollNo = personalData['rollno'] ?? '';
      });

      // Step 4: Fetch attendance summary
      final attendance = await fetchAndFormatAttendanceCategories(
        selectedCourse: course,
        selectedBranch: branch,
        selectedSection: section,
        studentId: user.uid,
        semester: 'sem_6', // Change if dynamic
      );

      // Step 5: Store attendance in state
      setState(() {
        attendanceCategories = attendance;
        totalAttendance = attendance.entries
            .where((e) => e.key != "Absent")
            .fold(0.0, (sum, entry) => sum + entry.value);
      });

    } catch (e) {
      showSnackbar("Error fetching profile or attendance: $e");
    }
  }


  Future<Map<String, double>> fetchAndFormatAttendanceCategories({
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

      if (!snapshot.exists) {
        print('No summary document found.');
        return {};
      }

      final data = snapshot.data()!;
      final total = (data['total'] ?? 0) as num;

      if (total == 0) {
        print('Total attendance is 0.');
        return {};
      }

      final categoryKeys = {
        'physical': 'Physical Attendance',
        'medical': 'Medical Attendance',
        'placement': 'Placement Attendance',
        'remedial': 'Remedial Attendance',
        'event': 'Event Attendance',
        'absent': 'Absent',
      };

      final Map<String, double> attendanceCategories = {};

      for (var entry in categoryKeys.entries) {
        final key = entry.key;
        final label = entry.value;

        final count = (data[key] ?? 0) as num;
        final percentage = (count / total) * 100;

        attendanceCategories[label] = double.parse(percentage.toStringAsFixed(1));
      }

      return attendanceCategories;
    } catch (e) {
      print('Error fetching attendance categories: $e');
      return {};
    }
  }

  void showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _onBottomTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() async {
    setState(() {
      isLogout = true;
    });
    widget.onThemeToggle;
    await Future.delayed(const Duration(seconds: 1));
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
    setState(() {
      isLogout = false;
    });
  }

  void _onDrawerTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return DashboardScreen(
          username: _username,
          totalAttendance: totalAttendance, // now from actual data
          categoryAttendance: attendanceCategories,
          flipCardKey: _flipCardKey,
          currentSemester: "Semester 6",
        );
      case 1:
        return AttendanceScreen(
          course: _courseName ?? '',
          branch: _branchName ?? '',
          section: _sectionName ?? '',
          studentId: FirebaseAuth.instance.currentUser!.uid,
          semester: 'sem_6',
        );
      case 2:
        return const NotificationScreen();
      case 3:
        return const ProfileScreen();
      case 4:
        return const TimeTableScreen();
      case 5:
        return const MarksScreen();
      case 6:
        return const DatesheetScreen();
      case 7:
        return const MentorCardScreen();
      case 8:
        return const FeedbackScreen();
      case 9:
        return const AcademicDocumentsScreen();
      case 10:
        return const FacultyFilterStudentsScreen();
      case 11:
        return const AdminScreen();
      default:
        return DashboardScreen(
          username: _username,
          totalAttendance: totalAttendance,
          categoryAttendance: attendanceCategories,
          flipCardKey: _flipCardKey,
          currentSemester: "Semester 6",
        );
    }
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return "Dashboard";
      case 1:
        return "Attendance";
      case 2:
        return "Notifications";
      case 3:
        return "Profile";
      case 4:
        return "Time Table";
      case 5:
        return "Marks";
      case 6:
        return "Date  Sheet";
      case 7:
        return "Mentor Card";
      case 8:
        return "Feedback";
      case 9:
        return "Academic Document";
      case 10:
        return "Admin";
      default:
        return "Dashboard";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(_selectedIndex), style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF3B4F47),
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu_rounded, size: 28),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout,
              size: 28,
              color: widget.isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text(
                    'Are you sure you want to log out?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(fontSize: 18,),),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _logout,
                      child: isLogout
                          ? const Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: CircularProgressIndicator(),
                      )
                          : const Text(
                        '  LogOut   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: widget.isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Custom header
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: const BoxDecoration(
                color: Color(0xFF3B4F47),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.account_circle, size: 40, color: Color(0xFF3B4F47),),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _username ?? 'User Name',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _accountNumber ?? 'Roll No. ',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            _bankName ?? 'Branch Name',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(thickness: 1),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Dashboard',
              ),
              selected: _selectedIndex == 0,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(0),
            ),
            const Divider(thickness: 1,),
            ListTile(
              leading: const Icon(Icons.person, color: Color(0xFF3B4F47)),
              title: const Text(
                'Profile',
              ),
              selected: _selectedIndex == 3,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(3),
            ),
            const Divider(thickness: 1),
            ListTile(
              leading: const Icon(Icons.table_view_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Time Table',
              ),
              selected: _selectedIndex == 4,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(4),
            ),
            const Divider(thickness: 1,),
            ListTile(
              leading: const Icon(Icons.view_comfy_alt_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Marks',
              ),
              selected: _selectedIndex == 5,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(5),
            ),
            const Divider(thickness: 1,),
            ListTile(
              leading: const Icon(Icons.date_range_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Datesheet',
              ),
              selected: _selectedIndex == 6,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(6),
            ),
            const Divider(thickness: 1),
            ListTile(
              leading: const Icon(Icons.card_travel_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Mentor Card',
              ),
              selected: _selectedIndex == 7,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(7),
            ),
            const Divider(thickness: 1,),
            ListTile(
              leading: const Icon(Icons.insert_comment_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Feedback',
              ),
              selected: _selectedIndex == 8,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(8),
            ),
            const Divider(thickness: 1,),
            ListTile(
              leading: const Icon(Icons.contact_page, color: Color(0xFF3B4F47)),
              title: const Text(
                'Academic Document',
              ),
              selected: _selectedIndex == 9,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(9),
            ),
            const Divider(thickness: 1),
            ListTile(
              leading: const Icon(Icons.domain_rounded, color: Color(0xFF3B4F47)),
              title: const Text(
                'Attendance Portal',
              ),
              selected: _selectedIndex == 10,
              selectedTileColor: const Color(0xFFBAC9B5),
              onTap: () => _onDrawerTap(10),
            ),
            const Divider(thickness: 1),
            if (isAdmin)
              ListTile(
                leading: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF3B4F47)),
                title: const Text(
                  'Admin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                selected: _selectedIndex == 11,
                selectedTileColor: const Color(0xFFBAC9B5),
                onTap: () => _onDrawerTap(11),
              ),
            const Divider(thickness: 1),
          ],
        ),
      ),
      body: _getScreen(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex > 2 ? 0 : _selectedIndex,
        onTap: _onBottomTap,
        backgroundColor: const Color(0xFF3B4F47),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.white,
        selectedLabelStyle: const  TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        showSelectedLabels: true,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.dashboard_rounded,
              color: _selectedIndex == 1 ||  _selectedIndex == 2 ? Colors.white : const Color(0xFF6C9585),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.bar_chart_rounded,
              color: _selectedIndex == 1 ? const Color(0xFF6C9585) : Colors.white,
            ),
            label: 'Attendance',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.notifications_none_outlined,
              color: _selectedIndex == 2 ? const Color(0xFF6C9585) : Colors.white,
            ),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final String? username;
  final double totalAttendance;
  final Map<String, double> categoryAttendance;
  final GlobalKey<FlipCardState> flipCardKey;
  final String currentSemester;

  const DashboardScreen({
    super.key,
    this.username,
    required this.totalAttendance,
    required this.categoryAttendance,
    required this.flipCardKey,
    required this.currentSemester,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: ListView(
        children: [
          if (widget.username != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Welcome, ${widget.username}!',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Card(
            elevation: 8,
            color: const Color(0xFFF5F5F5),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    "${widget.currentSemester} Attendance Overview",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B4F47),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${widget.totalAttendance.toStringAsFixed(2)}%",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          widget.categoryAttendance.isEmpty
              ? const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                "No attendance data available",
                style: TextStyle(color: Color(0xFF3B4F47), fontSize: 16),
              ),
            ),
          )
              : FlipCard(
            key: widget.flipCardKey,
            direction: FlipDirection.HORIZONTAL,
            front: Card(
              elevation: 4,
              color: const Color(0xFF3B4F47),
              margin: const EdgeInsets.all(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Stack(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: widget.categoryAttendance.entries.toList().asMap().entries.map((entry) {
                            int index = entry.key;
                            final category = entry.value.key;
                            final value = entry.value.value;
                            bool isTouched = index == touchedIndex;

                            return PieChartSectionData(
                              color: categoryColors[category] ?? Colors.grey,
                              value: value,
                              title: "${value.toStringAsFixed(1)}%",
                              radius: isTouched ? 55 : 45,
                              titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                          borderData: FlBorderData(show: false),
                          sectionsSpace: 4,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions || pieTouchResponse?.touchedSection == null) {
                                  touchedIndex = null;
                                } else {
                                  touchedIndex = pieTouchResponse!.touchedSection!.touchedSectionIndex;
                                }
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
                        onPressed: () {
                          widget.flipCardKey.currentState?.toggleCard();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            back: Card(
              elevation: 4,
              color: const Color(0xFF3B4F47),
              margin: const EdgeInsets.all(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Attendance by Category",
                        style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 160,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: widget.categoryAttendance.entries.map((entry) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      color: categoryColors[entry.key] ?? Colors.grey,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      "${entry.key}: ${entry.value.toStringAsFixed(1)}%",
                                      style: const TextStyle(color: Colors.white, fontSize: 17),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}


final Map<String, Color> categoryColors = {
  "Physical Attendance": const Color(0xFFECB762),     // Golden yellow
  "Medical Attendance": const Color(0xFFA5CCA9),      // Mint green
  "Placement Attendance": const Color(0xFFF4BAB0),    // Light pink
  "Remedial Attendance": const Color(0xFFB2967D),     // Muted brown
  "Event Attendance": const Color(0xFFF47F7D),        // Coral red
  "Absent": const Color(0xFFEF5350),                 // Red for Absent (unchanged or brighter)
};

