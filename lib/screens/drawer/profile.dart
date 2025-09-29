import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Personal Info
  String? _studname;
  String? _fname;
  String? _mname;
  String? _courseName;
  String? _branchName;
  String? _sectionName;
  int? _rollNo;
  String? _email;
  String? _phoneNumber;
  String? _dob;
  String? _bloodGroup;
  String? _gender;
  String? _curraddress;
  String? _permaddress;
  int? _age;

  String? _accholderName;
  String? _bankName;
  String? _accountNumber;
  String? _ifscCode;
  String? _branchAddress;
  String? _selectedGender, _selectedBank;
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _bankOptions = [
    'Axis Bank',
    'Bank of Baroda',
    'HDFC Bank',
    'ICICI Bank',
    'Indusland Bank',
    'Kotak Mahindra Bank',
    'Punjab National Bank',
    'Punjab Sindh Bank',
    'State Bank of India',
    'Union Bank of India'
  ];

  final List<String> _courseOptions = ['B.Tech', 'MCA', 'MBA'];
  final List<String> _branchOptions = ['CSE', 'CSE AI', 'CSE AIML', 'CS', 'IT', 'CSIT', 'ECE', 'EEE', 'CIVIL', 'CE'];
  final List<String> _sectionOptions = ['A', 'B', 'C'];

  bool _showPersonalFull = false;
  bool _showBankFull = false;

  // Controllers
  final _studnameController = TextEditingController();
  final _fnameController = TextEditingController();
  final _mnameController = TextEditingController();
  final _courseNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _sectionNameController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _dobController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _curraddressController = TextEditingController();
  final _permaddressController = TextEditingController();
  final _ageController = TextEditingController();

  final _accholderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _branchAddressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchUserProfile();
    });
  }

  void showSnackbar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    });
  }

  void _fetchUserProfile() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (!userDoc.exists) {
          showSnackbar("User document not found in users collection.");
          return;
        }

        final course = userDoc['coursename'];
        final branch = userDoc['branchname'];
        final section = userDoc['sectionname'];

        // Validate that none of them are empty
        if ([course, branch, section].any((e) => e == null || e.toString().trim().isEmpty)) {
          showSnackbar("Invalid course, branch, or section info in user document.");
          return;
        }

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
          showSnackbar("One or more profile sections are missing.");
          return;
        }

        final data = personalSnapshot.data() as Map<String, dynamic>;
        final bank = bankSnapshot.data() as Map<String, dynamic>;

        setState(() {
          _studname = data['studname'];
          _fname = data['fname'];
          _mname = data['mname'];
          _courseName = data['coursename'];
          _branchName = data['branchname'];
          _sectionName = data['sectionname'];
          _rollNo = data['rollno'];
          _email = user.email;
          _phoneNumber = data['phone_number'] ?? '';
          _dob = data['dob'] ?? '';
          _gender = data['sex'] ?? '';
          _bloodGroup = data['bloodgroup'] ?? '';
          _curraddress = data['curraddress'] ?? '';
          _permaddress = data['permaddress'] ?? '';
          _age = data['age'] ?? 0;

          _accholderName = bank['accholdername'];
          _bankName = bank['bank_name'] ?? '';
          _accountNumber = bank['account_number'] ?? '';
          _ifscCode = bank['ifsc_code'] ?? '';
          _branchAddress = bank['branch_address'] ?? '';

          // Update controllers
          _studnameController.text = _studname ?? '';
          _fnameController.text = _fname ?? '';
          _mnameController.text = _mname ?? '';
          _courseNameController.text = _courseName ?? '';
          _branchNameController.text = _branchName ?? '';
          _sectionNameController.text = _sectionName ?? '';
          _rollNoController.text = (_rollNo ?? 0).toString();
          _emailController.text = _email ?? '';
          _phoneNumberController.text = _phoneNumber ?? '';
          _dobController.text = _dob ?? '';
          _curraddressController.text = _curraddress ?? '';
          _permaddressController.text = _permaddress ?? '';
          _ageController.text = (_age ?? 0).toString();
          _bloodGroupController.text = _bloodGroup ?? '';
          _selectedGender = _genderOptions.contains(data['sex']) ? data['sex'] : null;

          _accholderNameController.text = _accholderName ?? '';
          _accountNumberController.text = _accountNumber ?? '';
          _selectedBank = _bankOptions.contains(bank['bank_name']) ? bank['bank_name'] : null;
          _ifscCodeController.text = _ifscCode ?? '';
          _branchAddressController.text = _branchAddress ?? '';
        });
      } catch (e) {
        showSnackbar("Error fetching profile: $e");
      }
    } else {
      showSnackbar("No user is signed in.");
    }
  }

  void _updateUserProfile() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showSnackbar("No user is signed in.");
      return;
    }

    final course = _courseNameController.text.trim();
    final branch = _branchNameController.text.trim();
    final section = _sectionNameController.text.trim();

    // Validate fields
    if ([course, branch, section].any((e) => e.isEmpty)) {
      showSnackbar("Course, Branch, and Section cannot be empty.");
      return;
    }

    final personalDetails = {
      'studname': _studnameController.text.trim(),
      'fname': _fnameController.text.trim(),
      'mname': _mnameController.text.trim(),
      'coursename': course,
      'branchname': branch,
      'sectionname': section,
      'rollno': int.tryParse(_rollNoController.text) ?? 0,
      'email': _emailController.text.trim(),
      'phone_number': _phoneNumberController.text.trim(),
      'dob': _dobController.text.trim(),
      'curraddress': _curraddressController.text.trim(),
      'permaddress': _permaddressController.text.trim(),
      'age': int.tryParse(_ageController.text) ?? 0,
      'bloodgroup': _bloodGroupController.text.trim(),
      'sex': _selectedGender ?? '',
    };

    final bankDetails = {
      'accholdername': _accholderNameController.text.trim(),
      'bank_name': _selectedBank ?? '',
      'account_number': _accountNumberController.text.trim(),
      'ifsc_code': _ifscCodeController.text.trim(),
      'branch_address': _branchAddressController.text.trim(),
    };

    try {
      final studentDocRef = FirebaseFirestore.instance
          .collection('courses')
          .doc(course)
          .collection('branches')
          .doc(branch)
          .collection('sections')
          .doc(section)
          .collection('students')
          .doc(user.uid);

      // Save personal and bank details under profile
      await studentDocRef.collection('profile').doc('personal_details').set(personalDetails);
      await studentDocRef.collection('profile').doc('bank_details').set(bankDetails);

      await FirebaseFirestore.instance
          .collection('courses')
          .doc(course)
          .collection('branches')
          .doc(branch)
          .collection('sections')
          .doc(section)
          .collection('students')
          .doc(user.uid)
          .set({
        'createdAt': FieldValue.serverTimestamp(),
      });


      // Update user's hierarchy reference
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'coursename': course,
        'branchname': branch,
        'sectionname': section,
      }, SetOptions(merge: true));

      showSnackbar("Profile updated successfully ✅");

      // Navigate after update
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/home');
      });
    } catch (e) {
      showSnackbar("Failed to update profile: $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime initialDate = DateTime.now();
    DateTime firstDate = DateTime(1900);
    DateTime lastDate = DateTime(currentDate.year + 1);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null && picked != initialDate) {
      setState(() {
        _dobController.text = "${picked.toLocal()}".split(' ')[0];
      });
    }
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showPersonalFull) return _buildPersonalDetails(expanded: true);
    if (_showBankFull) return _buildBankDetails(expanded: true);

    return Scaffold(
      appBar: AppBar(title: const Text("Student Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Personal Details Card
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showPersonalFull = true),
                child: _buildCard("Personal Details", Icons.person),
              ),
            ),
            const SizedBox(width: 5),
            // Bank Details Card
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showBankFull = true),
                child: _buildCard("Bank Details", Icons.account_balance),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, IconData icon) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        height: 200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 70),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Tap to expand", style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalDetails({required bool expanded}) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Personal Details"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _showPersonalFull = false),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            const Divider(thickness: 1),
            const SizedBox(height: 5),
            _buildTextField("Student Name", _studnameController),
            const SizedBox(height: 10),
            _buildTextField("Father's Name", _fnameController),
            const SizedBox(height: 10),
            _buildTextField("Mother's Name", _mnameController),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _courseNameController.text.isNotEmpty ? _courseNameController.text : null,
              items: _courseOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _courseNameController.text = val ?? ''),
              decoration: InputDecoration(
                labelText: "Course",
                filled: true,
                fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _branchNameController.text.isNotEmpty ? _branchNameController.text : null,
              items: _branchOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _branchNameController.text = val ?? ''),
              decoration: InputDecoration(
                labelText: "Branch",
                filled: true,
                fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _sectionNameController.text.isNotEmpty ? _sectionNameController.text : null,
              items: _sectionOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _sectionNameController.text = val ?? ''),
              decoration: InputDecoration(
                labelText: "Section",
                filled: true,
                fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildTextField("Roll Number", _rollNoController, isNumber: true),
            const SizedBox(height: 10),
            _buildTextField("Phone Number", _phoneNumberController),
            const SizedBox(height: 10),
            _buildTextField("Email", _emailController),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(
                child: _buildTextField("Date of Birth", _dobController),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedGender,
              items: _genderOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _selectedGender = val),
              decoration: InputDecoration(
                labelText: "Gender",
                filled: true,
                fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildTextField("Blood Group", _bloodGroupController),
            const SizedBox(height: 10),
            _buildTextField("Current Address", _curraddressController),
            const SizedBox(height: 10),
            _buildTextField("Permanent Address", _permaddressController),
            const SizedBox(height: 10),
            _buildTextField("Age", _ageController, isNumber: true),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: _updateUserProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: const Color(0xFF3B4F47),
                ),
                child: const Text(
                  '   Save Profile   ',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetails({required bool expanded}) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bank Details"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _showBankFull = false),
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTextField("Account Holder Name", _accholderNameController),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedBank,
                  items: _bankOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => setState(() => _selectedBank = val),
                  decoration: InputDecoration(
                    labelText: "Bank Name",
                    filled: true,
                    fillColor: const Color(0xFF6C9585).withAlpha((0.2 * 255).toInt()),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF3B4F47), width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF426E66), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildTextField("Account Number", _accountNumberController),
                const SizedBox(height: 10),
                _buildTextField("IFSC Code", _ifscCodeController),
                const SizedBox(height: 10),
                _buildTextField("Branch Address", _branchAddressController),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Center(
            child: ElevatedButton(
              onPressed: _updateUserProfile,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                backgroundColor: const Color(0xFF3B4F47),
              ),
              child: const Text(
                '   Save Profile   ',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
