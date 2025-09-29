import 'package:flutter/material.dart';

class MentorCardScreen extends StatefulWidget {
  const MentorCardScreen({super.key});

  @override
  State<MentorCardScreen> createState() => _MentorCardScreenState();
}

class _MentorCardScreenState extends State<MentorCardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String selectedSession = '2425e';
  List<String> sessions = ['2423o', '2423e', '2324o', '2324e', '2425e'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Mentor Card"),
        backgroundColor: Colors.black,
        centerTitle: true,
        elevation: 0,
        leading: const Icon(Icons.menu),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [
                _buildPersonalDetailsPage(),
                _buildAcademicDetailsPage(),
                _buildUniversityMarksPage(),
                _buildSubjectRemarksPage(),
                _buildMentorInfoPage(),
                _buildMentorReportPage()
              ],
            ),
          ),
          _buildPageIndicator(),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _currentPage == index ? Colors.blue : Colors.grey,
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }

  // ---------- Page 1 ----------
  Widget _buildPersonalDetailsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Card(
            color: Colors.grey[900],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text("UJJWAL JAIN", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text("Class Roll No - 57", style: TextStyle(color: Colors.white)),
                        Text("Roll No - 2200291530124", style: TextStyle(color: Colors.white)),
                        Text("Lib ID - 2226CSE(AI&ML)1011", style: TextStyle(color: Colors.white)),
                        Text("SECTION - B", style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/profile.jpg'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _infoCard("jujjwal280@gmail.com", "Email ID"),
          _infoCard("6397650021", "Contact Number"),
          _infoCard("2005-08-24", "DOB"),
          _infoCard("ANU JAIN", "Mother's Name"),
          _infoCard("6397650021", "Mother's Number"),
          _infoCard("ASHOK JAIN", "Father's Name"),
          _infoCard("9027115362", "Father's Number"),
          _infoCard("Titron, Saharanpur\nNEAR JAIN MANDIR", "Current Address"),
          _infoCard("Titron, Saharanpur\nMOH. AFGANAN KALA", "Permanent Address"),
        ],
      ),
    );
  }

  // ---------- Page 2 ----------
  Widget _buildAcademicDetailsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle("Academic Details"),
          _academicCard(1, "10TH", "2020", "70%", "CBSE"),
          const SizedBox(height: 10),
          _academicCard(2, "12TH", "2022", "80.4%", "CBSE"),
        ],
      ),
    );
  }

  // ---------- Page 3 ----------
  Widget _buildUniversityMarksPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _sectionTitle("University Marks"),
          _marksCard("Sem 1", "SGPA: 8.2", "Status: PASS"),
          _marksCard("Sem 2", "SGPA: 8.4", "Status: PASS"),
          _marksCard("Sem 3", "SGPA: 8.5", "Status: PASS"),
        ],
      ),
    );
  }

  // ---------- Page 4 ----------
  Widget _buildSubjectRemarksPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _sectionTitle("Subject-wise Remarks"),
          _remarksCard("Subject: DAA", "Performance: Good", "Remarks: Can Improve in Optimization"),
          _remarksCard("Subject: OS", "Performance: Excellent", "Remarks: Very Attentive"),
          _remarksCard("Subject: CN", "Performance: Average", "Remarks: Needs more participation"),
        ],
      ),
    );
  }

  // ---------- Page 5 ----------
  Widget _buildMentorInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _sectionTitle("Mentor Information"),
          _infoCard("Dr. Smith", "Mentor Name"),
          _infoCard("drsmith@example.com", "Email"),
          _infoCard("Room 204, Block A", "Office"),
          _infoCard("Next Meeting: 28 July, 10:00 AM", "Upcoming Meeting"),
        ],
      ),
    );
  }

  List<Widget> _buildSemesterMarks() {
    List<Map<String, dynamic>> marksData = [
      {'sem': '1 (2223o)', 'carry': 0, 'agg': '83.67%', 'marks': 753, 'outof': 900},
      {'sem': '2 (2223e)', 'carry': 0, 'agg': '79.00%', 'marks': 711, 'outof': 900},
      {'sem': '3 (2324o)', 'carry': 0, 'agg': '73.60%', 'marks': 736, 'outof': 1000},
      {'sem': '4 (2324e)', 'carry': 0, 'agg': '79.22%', 'marks': 713, 'outof': 900},
    ];

    return marksData.map((data) {
      return Card(
        color: Colors.grey[900],
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text('${marksData.indexOf(data) + 1}',
                style: const TextStyle(color: Colors.white)),
          ),
          title: Text('Semester : ${data['sem']}',
              style: const TextStyle(color: Colors.white)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Carry_Over : ${data['carry']}', style: const TextStyle(color: Colors.white70)),
              Text('Aggregate : ${data['agg']}', style: const TextStyle(color: Colors.white70)),
              Text('Marks Obtained : ${data['marks']}', style: const TextStyle(color: Colors.white70)),
              Text('Out of : ${data['outof']}', style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildSubjectTiles() {
    List<String> subjects = [
      "SOFTWARE ENGINEERING",
      "MACHINE LEARNING TECHNIQUES",
      "COMPUTER NETWORKS",
      "CYBER FORENSIC ANALYTICS",
      "SOCIAL MEDIA",
      "ESSENCE OF INDIAN TRADITIONAL KNOWLEDGE",
      "OOPS",
      "SOFT SKILL"
    ];

    return subjects.map((subject) {
      return ExpansionTile(
        title: Text(subject,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            alignment: Alignment.centerLeft,
            child: const Text(
              'Subject details or remarks go here.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
        backgroundColor: Colors.grey[850],
        collapsedBackgroundColor: Colors.grey[900],
        iconColor: Colors.white,
        collapsedIconColor: Colors.white70,
      );
    }).toList();
  }


  // ---------- Reusable Widgets ----------

  Widget _infoCard(String value, String label) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _academicCard(int index, String className, String year, String percent, String board) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.blue,
              child: Text("$index", style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _labelText("Class", className),
                  _labelText("Year", year),
                  _labelText("Percentage", percent),
                  _labelText("Board/Uni", board),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _marksCard(String sem, String sgpa, String status) {
    return _infoCard("$sgpa\n$status", sem);
  }

  Widget _remarksCard(String subject, String performance, String remarks) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subject, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(performance, style: const TextStyle(color: Colors.white)),
            Text(remarks, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _labelText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text("$label:", style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(title, style: const TextStyle(fontSize: 18, color: Colors.blue, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildMentorReportPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("University Marks"),
          ..._buildSemesterMarks(),
          const SizedBox(height: 20),
          _sectionTitle("Semester Details"),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButton<String>(
              dropdownColor: Colors.grey[900],
              value: selectedSession,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: sessions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: const TextStyle(color: Colors.white)),
                );
              }).toList(),
              onChanged: (newVal) {
                setState(() {
                  selectedSession = newVal!;
                });
              },
              underline: const SizedBox(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Mentor Name: BHUVNESH MALIK\nSession: $selectedSession',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 20),
          _sectionTitle("Subject-wise Remarks"),
          ..._buildSubjectTiles(),
        ],
      ),
    );
  }

}
