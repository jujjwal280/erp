class UserModel {
  final String uid;
  final String username;
  final String email;
  final bool isAdmin;
  final bool isFaculty;
  final String? photoUrl;
  // Student fields
  final String? course;
  final String? branch;
  final String? section;
  final String? rollno;
  final String? semester;
  final String? studentId;
  // Faculty fields
  final String? department;
  final String? designation;

  const UserModel({
    required this.uid,
    required this.username,
    required this.email,
    this.isAdmin = false,
    this.isFaculty = false,
    this.photoUrl,
    this.course,
    this.branch,
    this.section,
    this.rollno,
    this.semester,
    this.studentId,
    this.department,
    this.designation,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid:         uid,
      username:    data['username']    ?? '',
      email:       data['email']       ?? '',
      isAdmin:     data['isAdmin']     ?? false,
      isFaculty:   data['isFaculty']   ?? false,
      photoUrl:    data['photoUrl'],
      course:      data['course'],
      branch:      data['branch'],
      section:     data['section'],
      rollno:      data['rollno'],
      semester:    data['semester']    ?? 'sem_6',
      studentId:   data['studentId'],
      department:  data['department'],
      designation: data['designation'],
    );
  }

  Map<String, dynamic> toMap() => {
    'username':    username,
    'email':       email,
    'isAdmin':     isAdmin,
    'isFaculty':   isFaculty,
    if (photoUrl != null)    'photoUrl':    photoUrl,
    if (course != null)      'course':      course,
    if (branch != null)      'branch':      branch,
    if (section != null)     'section':     section,
    if (rollno != null)      'rollno':      rollno,
    if (semester != null)    'semester':    semester,
    if (studentId != null)   'studentId':   studentId,
    if (department != null)  'department':  department,
    if (designation != null) 'designation': designation,
  };

  UserModel copyWith({String? photoUrl, String? semester}) => UserModel(
    uid:         uid,
    username:    username,
    email:       email,
    isAdmin:     isAdmin,
    isFaculty:   isFaculty,
    photoUrl:    photoUrl    ?? this.photoUrl,
    course:      course,
    branch:      branch,
    section:     section,
    rollno:      rollno,
    semester:    semester    ?? this.semester,
    studentId:   studentId,
    department:  department,
    designation: designation,
  );

  String get initials {
    final parts = username.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return username.isNotEmpty ? username[0].toUpperCase() : '?';
  }

  String get role {
    if (isAdmin)   return 'Admin';
    if (isFaculty) return 'Faculty';
    return 'Student';
  }
}