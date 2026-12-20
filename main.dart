import 'fee_managment.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'student-registration.dart';
import 'student_list.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'super_admin_portal.dart';
import 'super_admin_login.dart';
import 'teacher_registration.dart';
import 'teacher_list.dart';
import 'fee_reports.dart';
import 'attendance_management.dart';
import 'exams_management.dart';

String currentActiveSchoolId = "school_default_green_valley";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDRXid3rQ0aVo0lZPsgecCDDIMcy607FRI",
      authDomain: "schoolnex-bcedf.firebaseapp.com",
      projectId: "schoolnex-bcedf",
      storageBucket: "schoolnex-bcedf.firebasestorage.app",
      messagingSenderId: "586936033032",
      appId: "1:586936033032:web:6ec3c05598871efed3d6bd",
      measurementId: "G-FH5N7JRL3S",
    ),
  );
  runApp(const SchoolERPApp());
}

class SchoolERPApp extends StatelessWidget {
  const SchoolERPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SchoolNex ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0052CC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0052CC),
          secondary: const Color(0xFF00B050),
        ),
        useMaterial3: true,
      ),
      home: const SchoolNexSplashScreen(),
    );
  }
}

class SchoolNexSplashScreen extends StatefulWidget {
  const SchoolNexSplashScreen({super.key});

  @override
  State<SchoolNexSplashScreen> createState() => _SchoolNexSplashScreenState();
}

class _SchoolNexSplashScreenState extends State<SchoolNexSplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: 350, fit: BoxFit.contain),
            const SizedBox(height: 36),
            const SizedBox(
              width: 240,
              child: LinearProgressIndicator(
                color: Color(0xFF0052CC),
                backgroundColor: Color(0xFFE2E8F0),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Loading Enterprise Cloud Workspace...',
              style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
final _loginKey = GlobalKey<FormState>();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
bool _isLoading = false;

void _loginAdmin() async {
if (!_loginKey.currentState!.validate()) return;
setState(() { _isLoading = true; });

try {
await FirebaseAuth.instance.signInWithEmailAndPassword(
email: _emailController.text.trim(),
password: _passwordController.text.trim(),
);
if (mounted) {
Navigator.pushReplacement(
context,
MaterialPageRoute(builder: (context) => const AdminDashboard()),
);
}
} catch (e) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Login Fail: $e'), backgroundColor: Colors.redAccent),
);
} finally {
if (mounted) setState(() { _isLoading = false; });
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF8FAFC),
body: Row(
children: [
Expanded(
flex: 4,
child: Container(
color: const Color(0xFFF1F5F9),
padding: const EdgeInsets.all(48),
child: Column(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const SizedBox(height: 10),
Column(
children: [
Image.asset('assets/logo.png', width: 320, fit: BoxFit.contain),
const SizedBox(height: 24),
const Text(
'Centralized Cloud ERP for Modern Educational Institutions',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.black54, fontSize: 14, height: 1.5),
),
],
),
const Text('© 2026 SchoolNex ERP. All rights reserved.', style: TextStyle(color: Colors.black38, fontSize: 12)),
],
),
),
),
  Expanded(
    flex: 5,
    child: Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 32),
      child: Center(
        child: SizedBox(
          width: 420,
          child: Form(
            key: _loginKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sign In Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
                  const Text('Provide institutional administration token values to proceed.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 36),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 32),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0052CC),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _loginAdmin,
                      child: const Text('AUTHENTICATE SECURITY LOG ACCESS', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: Colors.black12)),
                      Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('OR', style: TextStyle(color: Colors.grey, fontSize: 12))),
                      Expanded(child: Divider(color: Colors.black12)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0052CC),
                        side: const BorderSide(color: Color(0xFF0052CC), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.shield_outlined, size: 18),
                      label: const Text('Access SaaS Super Admin Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SuperAdminLoginScreen()));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
],
),
);
}
}


class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
String _selectedMenu = 'Dashboard';

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF1F5F9),
body: Row(
children: [
Container(
width: 280,
color: const Color(0xFF0B192C),
child: Column(
children: [
const SizedBox(height: 24),
Padding(
padding: const EdgeInsets.symmetric(horizontal: 16.0),
child: Row(
children: [
Container(
padding: const EdgeInsets.all(8),
decoration: BoxDecoration(
color: const Color(0xFF0052CC),
borderRadius: BorderRadius.circular(12),
),
child: const Icon(Icons.school, color: Colors.white, size: 28),
),
const SizedBox(width: 12),
const Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('SchoolNex', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
Text('Management.', style: TextStyle(color: Color(0xFF00B050), fontSize: 10)),
],
)
],
),
),
const SizedBox(height: 24),
Expanded(
child: SingleChildScrollView(
child: Column(
children: [
_buildSidebarTile(context, Icons.dashboard, 'Dashboard'),
_buildSidebarTile(context, Icons.person_add, 'Add Student'),
_buildSidebarTile(context, Icons.people, 'Student List'),
_buildSidebarTile(context, Icons.person_add_alt_1, 'Add Teacher'),
_buildSidebarTile(context, Icons.assignment_ind, 'Teacher List'),
_buildSidebarTile(context, Icons.fact_check, 'Daily Attendance'),
_buildSidebarTile(context, Icons.workspace_premium, 'Exams & Results'),
_buildSidebarTile(context, Icons.account_balance_wallet, 'Fee & Finance'),
_buildSidebarTile(context, Icons.bar_chart, 'Reports'),
],
),
),
),
const Divider(color: Colors.white12),
IconButton(
tooltip: 'Logout',
icon: const Icon(Icons.logout, color: Colors.redAccent, size: 24),
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
);
},
),
const SizedBox(height: 12),
],
),
),
Expanded(
child: Column(
children: [
Container(
color: Colors.white,
padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
child: const Row(
children: [
Expanded(
child: Text(
'SchoolNex Administration Board',
style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0B192C)),
),
),
CircleAvatar(backgroundColor: Color(0xFF0052CC), child: Icon(Icons.person, color: Colors.white)),
SizedBox(width: 8),
Text('Super Admin', style: TextStyle(fontWeight: FontWeight.bold)),
],
),
),
Expanded(
child: Padding(
padding: const EdgeInsets.all(24.0),
child: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('Welcome Back, Admin! 👋', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
const SizedBox(height: 24),
StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.snapshots(),
builder: (context, studentSnap) {
String totalStudents = studentSnap.hasData ? studentSnap.data!.docs.length.toString() : "0";
return StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('teachers')
.snapshots(),
builder: (context, teacherSnap) {
String totalTeachers = teacherSnap.hasData ? teacherSnap.data!.docs.length.toString() : "0";
return StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('fee_challans')
.snapshots(),
builder: (context, feeSnap) {
double paidTotal = 0;
if (feeSnap.hasData) {
for (var doc in feeSnap.data!.docs) {
var d = doc.data() as Map<String, dynamic>;
if (d['status'] == 'Paid') {
paidTotal += (d['total_amount'] ?? 0).toDouble();
}
}
}
return Row(
children: [
_buildStatCard('Total Students', totalStudents, const Color(0xFF0052CC), Icons.people_outline),
const SizedBox(width: 16),
_buildStatCard('Total Teachers', totalTeachers, const Color(0xFF00B050), Icons.assignment_ind_outlined),
const SizedBox(width: 16),
_buildStatCard('Fees Collected', 'Rs. ${paidTotal.toStringAsFixed(0)}', Colors.purple, Icons.account_balance_wallet_outlined),
],
);
},
);
},
);
},
),
const SizedBox(height: 32),
Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('Quick Operations Workspace', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
const SizedBox(height: 16),
Wrap(
spacing: 16,
runSpacing: 16,
children: [
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white, minimumSize: const Size(210, 50)),
icon: const Icon(Icons.person_add),
label: const Text('Add Student'),
onPressed: () {
setState(() => _selectedMenu = 'Add Student');
Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentRegistrationScreen()));
},
),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white, minimumSize: const Size(210, 50)),
icon: const Icon(Icons.view_list),
label: const Text('Student List'),
onPressed: () {
setState(() => _selectedMenu = 'Student List');
Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentListScreen()));
},
),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B192C), foregroundColor: Colors.white, minimumSize: const Size(210, 50)),
icon: const Icon(Icons.person_add_alt_1),
label: const Text('Add Teacher'),
onPressed: () {
setState(() => _selectedMenu = 'Add Teacher');
Navigator.push(context, MaterialPageRoute(builder: (context) => const TeacherRegistrationScreen()));
},
),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, minimumSize: const Size(210, 50)),
icon: const Icon(Icons.assignment_ind),
label: const Text('Teacher List'),
onPressed: () {
setState(() => _selectedMenu = 'Teacher List');
Navigator.push(context, MaterialPageRoute(builder: (context) => const TeacherListScreen()));
},
),
],
),
],
),
)
],
),
),
),
)
],
),
)
],
),
);
}
Widget _buildSidebarTile(BuildContext context, IconData icon, String title) {
  bool isSelected = _selectedMenu == title;
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: isSelected ? const Color(0xFF0052CC) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ListTile(
      dense: true,
      leading: Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 20),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey,
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() {
          _selectedMenu = title;
        });
        if (title == 'Add Student') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentRegistrationScreen()));
        } else if (title == 'Student List') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentListScreen()));
        } else if (title == 'Add Teacher') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const TeacherRegistrationScreen()));
        } else if (title == 'Teacher List') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const TeacherListScreen()));
        } else if (title == 'Daily Attendance') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AttendanceManagementScreen()));
        } else if (title == 'Exams & Results') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ExamsManagementScreen()));
        } else if (title == 'Fee & Finance') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const FeeManagementScreen()));
        } else if (title == 'Reports') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const FeeReportsScreen()));
        }
      },
    ),
  );
}

Widget _buildStatCard(String title, String value, Color color, IconData icon) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 22, child: Icon(icon, color: color)),
        ],
      ),
    ),
  );
}
}

