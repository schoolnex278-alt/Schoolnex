import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'main.dart';
import 'teacher_registration.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
String _searchQuery = '';
String _selectedStatusFilter = 'All';

Future<void> _deleteTeacher(String docId, String name) async {
bool confirm = await showDialog(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('Confirm Delete'),
content: Text('Kya aap waqai "$name" ka record delete karna chahte hain?'),
actions: [
TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
onPressed: () => Navigator.pop(ctx, true),
child: const Text('Delete'),
),
],
),
) ??
false;

if (confirm) {
await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('teachers')
.doc(docId)
.delete();

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('$name deleted successfully.'), backgroundColor: Colors.redAccent),
);
}
}
}
void _showTeacherProfileDialog(Map<String, dynamic> data) {
String photoBase64 = data['teacher_photo_base64'] ?? 'N/A';

showDialog(
context: context,
builder: (ctx) => Dialog(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
child: Container(
width: 600,
padding: const EdgeInsets.all(24),
child: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
mainAxisSize: MainAxisSize.min,
children: [
Row(
children: [
CircleAvatar(
radius: 36,
backgroundColor: const Color(0xFFE2E8F0),
backgroundImage: (photoBase64 != 'N/A' && photoBase64.isNotEmpty)
? MemoryImage(base64Decode(photoBase64))
: null,
child: (photoBase64 == 'N/A' || photoBase64.isEmpty)
? const Icon(Icons.person, size: 36, color: Color(0xFF0052CC))
: null,
),
const SizedBox(width: 16),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(data['teacher_name'] ?? 'Unknown', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
Text('${data['designation'] ?? 'Teacher'} • ID: ${data['staff_id'] ?? 'N/A'}', style: const TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Chip(
label: Text(data['status'] ?? 'Active', style: const TextStyle(color: Colors.white, fontSize: 12)),
backgroundColor: (data['status'] == 'Active') ? const Color(0xFF00B050) : Colors.orange,
padding: EdgeInsets.zero,
),
],
),
),
IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
],
),
const Divider(height: 28),
_infoRow('Father / Husband', data['father_or_husband_name']),
_infoRow('CNIC Number', data['cnic']),
_infoRow('Mobile / WhatsApp', data['phone']),
_infoRow('Email', data['email']),
_infoRow('Qualification', '${data['highest_qualification']} (${data['university_or_board']})'),
_infoRow('Experience', '${data['experience_years']} Years'),
_infoRow('Assigned Subjects', data['assigned_subjects']),
_infoRow('Assigned Classes', data['assigned_classes']),
_infoRow('Class In-charge', data['is_class_incharge'] == true ? (data['incharge_class'] ?? 'Yes') : 'No'),
_infoRow('Joining Date', data['joining_date']),
_infoRow('Employment Type', data['employment_type']),
_infoRow('Basic Salary', 'PKR ${data['basic_salary'] ?? 0}'),
_infoRow('Bank / Account', data['bank_account_detail']),
_infoRow('Current Address', data['current_address']),
],
),
),
),
),
);
}

Widget _infoRow(String label, dynamic value) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 6),
child: Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
SizedBox(width: 160, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))),
Expanded(child: Text('${value ?? 'N/A'}', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500))),
],
),
);
}
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF8FAFC),
    appBar: AppBar(
      title: const Text('Faculty & Teachers Directory'),
      backgroundColor: const Color(0xFF0052CC),
      foregroundColor: Colors.white,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherRegistrationScreen()));
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Add New Teacher'),
          ),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by Teacher Name, Staff ID, or Subject...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: DropdownButtonFormField<String>(
                  value: _selectedStatusFilter,
                  decoration: InputDecoration(
                    labelText: 'Filter Status',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ['All', 'Active', 'On Leave', 'Inactive / Left']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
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
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No teacher profiles found. Click "Add New Teacher" to register.', style: TextStyle(fontSize: 16, color: Colors.grey)));
                }

                var docs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String name = (data['teacher_name'] ?? '').toString().toLowerCase();
                  String id = (data['staff_id'] ?? '').toString().toLowerCase();
                  String subject = (data['assigned_subjects'] ?? '').toString().toLowerCase();
                  String status = (data['status'] ?? 'Active').toString();

                  bool matchesSearch = name.contains(_searchQuery) || id.contains(_searchQuery) || subject.contains(_searchQuery);
                  bool matchesStatus = _selectedStatusFilter == 'All' || status == _selectedStatusFilter;
                  return matchesSearch && matchesStatus;
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No matching teachers found.'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    var data = doc.data() as Map<String, dynamic>;
                    String photoBase64 = data['teacher_photo_base64'] ?? 'N/A';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFFE2E8F0),
                          backgroundImage: (photoBase64 != 'N/A' && photoBase64.isNotEmpty)
                              ? MemoryImage(base64Decode(photoBase64))
                              : null,
                          child: (photoBase64 == 'N/A' || photoBase64.isEmpty)
                              ? const Icon(Icons.person, color: Color(0xFF0052CC))
                              : null,
                        ),
                        title: Text(
                          '${data['teacher_name'] ?? 'Unknown'} (${data['staff_id'] ?? ''})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${data['designation'] ?? 'Teacher'} • Subjects: ${data['assigned_subjects'] ?? 'N/A'}\nPhone: ${data['phone'] ?? 'N/A'} • Salary: PKR ${data['basic_salary'] ?? 0}',
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'View Full Profile',
                              icon: const Icon(Icons.visibility, color: Color(0xFF0052CC)),
                              onPressed: () => _showTeacherProfileDialog(data),
                            ),
                            IconButton(
                              tooltip: 'Delete Record',
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => _deleteTeacher(doc.id, data['teacher_name'] ?? 'Teacher'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
}
