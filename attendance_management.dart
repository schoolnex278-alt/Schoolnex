import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'main.dart';

class AttendanceManagementScreen extends StatefulWidget {
  const AttendanceManagementScreen({super.key});

  @override
  State<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState extends State<AttendanceManagementScreen>
    with SingleTickerProviderStateMixin {
late TabController _tabController;

String _selectedDate = DateTime.now().toString().split(' ')[0];
String _selectedClassDropdown = 'All Classes';
String _classSearchText = '';
bool _isSaving = false;
bool _isAlreadySavedToday = false;

final Map<String, String> _studentAttendanceMap = {};
final Map<String, String> _teacherAttendanceMap = {};

@override
void initState() {
super.initState();
_tabController = TabController(length: 2, vsync: this);
_loadSavedAttendanceForDate(_selectedDate);
}

Future<void> _loadSavedAttendanceForDate(String dateStr) async {
try {
var studentAttSnap = await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('student_attendance')
.where('date', isEqualTo: dateStr)
.get();

var teacherAttSnap = await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('teacher_attendance')
.where('date', isEqualTo: dateStr)
.get();

if (mounted) {
setState(() {
_studentAttendanceMap.clear();
_teacherAttendanceMap.clear();
_isAlreadySavedToday = studentAttSnap.docs.isNotEmpty;

for (var doc in studentAttSnap.docs) {
var d = doc.data();
String roll = (d['roll_number'] ?? '').toString();
String status = (d['status'] ?? 'Present').toString();
if (roll.isNotEmpty) _studentAttendanceMap[roll] = status;
}

for (var doc in teacherAttSnap.docs) {
var d = doc.data();
String staffId = (d['staff_id'] ?? '').toString();
String status = (d['status'] ?? 'Present').toString();
if (staffId.isNotEmpty) _teacherAttendanceMap[staffId] = status;
}
});
}
} catch (e) {
// Ignore error
}
}

Future<void> _pickDate() async {
DateTime? picked = await showDatePicker(
context: context,
initialDate: DateTime.tryParse(_selectedDate) ?? DateTime.now(),
firstDate: DateTime(2025),
lastDate: DateTime(2030),
);
if (picked != null) {
String newDate = picked.toString().split(' ')[0];
setState(() => _selectedDate = newDate);
await _loadSavedAttendanceForDate(newDate);
}
}
Future<void> _saveStudentAttendance(List<QueryDocumentSnapshot> docs) async {
if (docs.isEmpty) return;
setState(() => _isSaving = true);

try {
WriteBatch batch = FirebaseFirestore.instance.batch();
for (var doc in docs) {
var data = doc.data() as Map<String, dynamic>;
String rollId = doc.id;
String status = _studentAttendanceMap[rollId] ?? 'Present';

DocumentReference attRef = FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('student_attendance')
.doc('${_selectedDate}_$rollId');

batch.set(attRef, {
'date': _selectedDate,
'roll_number': rollId,
'student_name': data['student_name'] ?? '',
'class': data['class'] ?? '',
'section': data['section'] ?? '',
'status': status,
'updated_at': DateTime.now().toString(),
});
batch.update(doc.reference, {'attendance_status': status});
}
await batch.commit();

if (mounted) {
setState(() => _isAlreadySavedToday = true);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Success! $_selectedDate ($_selectedClassDropdown) ki Attendance save ho gayi!'),
backgroundColor: const Color(0xFF00B050),
),
);
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
);
}
} finally {
if (mounted) setState(() => _isSaving = false);
}
}

Future<void> _saveTeacherAttendance(List<QueryDocumentSnapshot> docs) async {
if (docs.isEmpty) return;
setState(() => _isSaving = true);

try {
WriteBatch batch = FirebaseFirestore.instance.batch();
for (var doc in docs) {
var data = doc.data() as Map<String, dynamic>;
String staffId = doc.id;
String status = _teacherAttendanceMap[staffId] ?? 'Present';

DocumentReference attRef = FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('teacher_attendance')
.doc('${_selectedDate}_$staffId');

batch.set(attRef, {
'date': _selectedDate,
'staff_id': staffId,
'teacher_name': data['teacher_name'] ?? '',
'designation': data['designation'] ?? '',
'status': status,
'updated_at': DateTime.now().toString(),
});
batch.update(doc.reference, {'attendance_status': status});
}
await batch.commit();

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Success! $_selectedDate ki Teachers Attendance save ho gayi!'),
backgroundColor: const Color(0xFF00B050),
),
);
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
);
}
} finally {
if (mounted) setState(() => _isSaving = false);
}
}

Widget _statusButton(String label, String currentStatus, Color color, VoidCallback onTap) {
bool isSelected = currentStatus == label;
return InkWell(
onTap: onTap,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
margin: const EdgeInsets.only(left: 6),
decoration: BoxDecoration(
color: isSelected ? color : Colors.grey.shade200,
borderRadius: BorderRadius.circular(8),
),
child: Text(
label,
style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
),
),
);
}
@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF1F5F9),
appBar: AppBar(
title: const Text('Daily Attendance Register (Hazri)'),
backgroundColor: const Color(0xFF0052CC),
foregroundColor: Colors.white,
actions: [
Padding(
padding: const EdgeInsets.only(right: 16),
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF0052CC)),
onPressed: _pickDate,
icon: const Icon(Icons.calendar_today, size: 18),
label: Text('Date: $_selectedDate', style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
bottom: TabBar(
controller: _tabController,
indicatorColor: const Color(0xFF00E676),
labelColor: Colors.white,
unselectedLabelColor: Colors.white70,
tabs: const [
Tab(icon: Icon(Icons.school), text: 'Student Class Sheets'),
Tab(icon: Icon(Icons.assignment_ind), text: 'Teachers / Staff Attendance'),
],
),
),
body: TabBarView(
controller: _tabController,
children: [
Padding(
padding: const EdgeInsets.all(24),
child: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.snapshots(),
builder: (context, snapshot) {
if (snapshot.connectionState == ConnectionState.waiting) {
return const Center(child: CircularProgressIndicator());
}
if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
return const Center(child: Text('Koi student register nahi hai.', style: TextStyle(color: Colors.grey)));
}

Set<String> classSet = {'All Classes'};
for (var doc in snapshot.data!.docs) {
var d = doc.data() as Map<String, dynamic>;
String cls = (d['class'] ?? '').toString().trim();
String sec = (d['section'] ?? '').toString().trim();
if (cls.isNotEmpty) {
classSet.add(sec.isNotEmpty ? '$cls - $sec' : cls);
}
}
List<String> availableClasses = classSet.toList();
if (!availableClasses.contains(_selectedClassDropdown)) {
_selectedClassDropdown = 'All Classes';
}

var filteredDocs = snapshot.data!.docs.where((doc) {
var d = doc.data() as Map<String, dynamic>;
String cls = (d['class'] ?? '').toString().trim();
String sec = (d['section'] ?? '').toString().trim();
String fullClass = sec.isNotEmpty ? '$cls - $sec' : cls;

bool matchDropdown = _selectedClassDropdown == 'All Classes' || fullClass == _selectedClassDropdown;
bool matchSearch = _classSearchText.isEmpty ||
fullClass.toLowerCase().contains(_classSearchText.toLowerCase()) ||
cls.toLowerCase().contains(_classSearchText.toLowerCase());
return matchDropdown && matchSearch;
}).toList();

int presentCount = 0, absentCount = 0, leaveCount = 0;
for (var doc in filteredDocs) {
String st = _studentAttendanceMap[doc.id] ?? 'Present';
if (st == 'Present') presentCount++;
else if (st == 'Absent') absentCount++;
else leaveCount++;
}
return Column(
children: [
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
child: Row(
children: [
Expanded(
flex: 2,
child: DropdownButtonFormField<String>(
value: _selectedClassDropdown,
decoration: const InputDecoration(
labelText: 'Select Class Sheet',
prefixIcon: Icon(Icons.class_, color: Color(0xFF0052CC)),
border: OutlineInputBorder(),
),
items: availableClasses
.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold))))
.toList(),
onChanged: (val) => setState(() => _selectedClassDropdown = val!),
),
),
const SizedBox(width: 12),
Expanded(
flex: 2,
child: TextField(
decoration: const InputDecoration(
labelText: 'Type Class No. (e.g. 9, 10, 5)',
prefixIcon: Icon(Icons.search),
border: OutlineInputBorder(),
),
onChanged: (val) => setState(() => _classSearchText = val),
),
),
const SizedBox(width: 12),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18)),
onPressed: () {
setState(() {
for (var doc in filteredDocs) {
_studentAttendanceMap[doc.id] = 'Present';
}
});
},
icon: const Icon(Icons.done_all),
label: const Text('All Present'),
),
const SizedBox(width: 12),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18)),
onPressed: _isSaving ? null : () => _saveStudentAttendance(filteredDocs),
icon: const Icon(Icons.save),
label: Text(_isSaving ? 'Saving...' : 'Save Sheet', style: const TextStyle(fontWeight: FontWeight.bold)),
),
],
),
),
const SizedBox(height: 14),
Container(
padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
decoration: BoxDecoration(color: const Color(0xFF0B192C), borderRadius: BorderRadius.circular(12)),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Row(
children: [
const Icon(Icons.assignment, color: Colors.amber, size: 22),
const SizedBox(width: 10),
Text('Sheet: $_selectedClassDropdown  |  Date: $_selectedDate', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
const SizedBox(width: 12),
Container(
padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
decoration: BoxDecoration(color: _isAlreadySavedToday ? const Color(0xFF00B050) : Colors.orange, borderRadius: BorderRadius.circular(6)),
child: Text(_isAlreadySavedToday ? 'SAVED LOADED' : 'NOT SAVED', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
),
],
),
Row(
children: [
Text('Total: ${filteredDocs.length}   ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
Text('Present: $presentCount   ', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
Text('Absent: $absentCount   ', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
Text('Leave: $leaveCount', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
],
),
],
),
),
const SizedBox(height: 14),
Expanded(
child: filteredDocs.isEmpty
? const Center(child: Text('Is class mein koi student nahi mila.', style: TextStyle(color: Colors.grey, fontSize: 16)))
: ListView.builder(
itemCount: filteredDocs.length,
itemBuilder: (context, index) {
var doc = filteredDocs[index];
var d = doc.data() as Map<String, dynamic>;
String currentStatus = _studentAttendanceMap[doc.id] ?? 'Present';
String photo = d['student_photo_base64'] ?? 'N/A';

return Card(
margin: const EdgeInsets.only(bottom: 10),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
child: ListTile(
leading: CircleAvatar(
backgroundColor: const Color(0xFFE2E8F0),
backgroundImage: (photo != 'N/A' && photo.isNotEmpty) ? MemoryImage(base64Decode(photo)) : null,
child: (photo == 'N/A' || photo.isEmpty) ? const Icon(Icons.person, color: Color(0xFF0052CC)) : null,
),
title: Text('${d['student_name']} (Roll: ${d['roll_number']})', style: const TextStyle(fontWeight: FontWeight.bold)),
subtitle: Text('Class: ${d['class']} - ${d['section']}  |  Father: ${d['father_name']}'),
trailing: Row(
mainAxisSize: MainAxisSize.min,
children: [
_statusButton('Present', currentStatus, const Color(0xFF00B050), () => setState(() => _studentAttendanceMap[doc.id] = 'Present')),
_statusButton('Absent', currentStatus, Colors.redAccent, () => setState(() => _studentAttendanceMap[doc.id] = 'Absent')),
_statusButton('Leave', currentStatus, Colors.orange, () => setState(() => _studentAttendanceMap[doc.id] = 'Leave')),
],
),
),
);
},
),
),
],
);
},
),
),
  Padding(
    padding: const EdgeInsets.all(24),
    child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('schools')
          .doc(currentActiveSchoolId)
          .collection('teachers')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Koi teacher register nahi hai.', style: TextStyle(color: Colors.grey)));
        }

        var docs = snapshot.data!.docs;
        int presentCount = 0, absentCount = 0, leaveCount = 0;

        for (var doc in docs) {
          String st = _teacherAttendanceMap[doc.id] ?? 'Present';
          if (st == 'Present') presentCount++;
          else if (st == 'Absent') absentCount++;
          else leaveCount++;
        }

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16)),
                  onPressed: () {
                    setState(() {
                      for (var doc in docs) {
                        _teacherAttendanceMap[doc.id] = 'Present';
                      }
                    });
                  },
                  icon: const Icon(Icons.done_all),
                  label: const Text('Mark All Staff Present'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: _isSaving ? null : () => _saveTeacherAttendance(docs),
                  icon: const Icon(Icons.save),
                  label: Text(_isSaving ? 'Saving...' : 'Save Staff Attendance', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(color: const Color(0xFF0B192C), borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Total Staff: ${docs.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('Present: $presentCount', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
                  Text('Absent: $absentCount', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  Text('Leave: $leaveCount', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var doc = docs[index];
                  var d = doc.data() as Map<String, dynamic>;
                  String currentStatus = _teacherAttendanceMap[doc.id] ?? 'Present';
                  String photo = d['teacher_photo_base64'] ?? 'N/A';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE2E8F0),
                        backgroundImage: (photo != 'N/A' && photo.isNotEmpty) ? MemoryImage(base64Decode(photo)) : null,
                        child: (photo == 'N/A' || photo.isEmpty) ? const Icon(Icons.person, color: Color(0xFF0052CC)) : null,
                      ),
                      title: Text('${d['teacher_name']} (${d['staff_id']})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${d['designation']} | Subjects: ${d['assigned_subjects']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _statusButton('Present', currentStatus, const Color(0xFF00B050), () => setState(() => _teacherAttendanceMap[doc.id] = 'Present')),
                          _statusButton('Absent', currentStatus, Colors.redAccent, () => setState(() => _teacherAttendanceMap[doc.id] = 'Absent')),
                          _statusButton('Leave', currentStatus, Colors.orange, () => setState(() => _teacherAttendanceMap[doc.id] = 'Leave')),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    ),
  ),
],
),
);
}
}
