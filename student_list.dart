import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;
import 'main.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() =>
      _StudentListScreenState();
}

class _StudentListScreenState
    extends State<StudentListScreen> {
String _selectedClass = 'All';
String _selectedSection = 'All';
String _selectedWing = 'All';
final _searchIdController =
TextEditingController();

bool _isPrincipalModeActive = false;
final _pinController =
TextEditingController();
final String _masterPrincipalPin = "7860";

final List<String> _classes = [
'All', 'Prep', '1st', '2nd', '3rd',
'4th', '5th', '6th', '7th', '8th',
'9th', '10th'
];
final List<String> _sections = [
'All', 'A', 'B', 'C', 'D'
];
final List<String> _wings = [
'All', 'Boys Section', 'Girls Section'
];
@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF8FAFC),
appBar: AppBar(
title: const Text(
'SchoolNex - Secure Student Desk',
style: TextStyle(fontWeight: FontWeight.bold),
),
backgroundColor: const Color(0xFF0052CC),
foregroundColor: Colors.white,
elevation: 0,
),
body: Row(
children: [
Container(
width: 320,
color: Colors.white,
padding: const EdgeInsets.all(24),
child: SingleChildScrollView(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: _isPrincipalModeActive
? const Color(0xFF00B050)
.withOpacity(0.1)
: const Color(0xFF0B192C)
.withOpacity(0.05),
borderRadius:
BorderRadius.circular(12),
border: Border.all(
color: _isPrincipalModeActive
? const Color(0xFF00B050)
: Colors.black12),
),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Row(
children: [
Icon(Icons.security,
color:
_isPrincipalModeActive
? const Color(0xFF00B050)
: const Color(0xFF0B192C)),
const SizedBox(width: 8),
const Text(
'Principal Authority',
style: TextStyle(
fontWeight: FontWeight.bold)),
],
),
const SizedBox(height: 12),
_isPrincipalModeActive
? Row(
mainAxisAlignment:
MainAxisAlignment.spaceBetween,
children: [
const Text(
'Status: UNLOCKED ✅',
style: TextStyle(
color: Color(0xFF00B050),
fontSize: 12,
fontWeight: FontWeight.bold)),
TextButton(
onPressed: () => setState(() {
_isPrincipalModeActive = false;
_pinController.clear(); }),
child: const Text('Lock Desk',
style: TextStyle(color: Colors.red,
fontSize: 12)),
)
],
)
: Column(
children: [
TextField(
controller: _pinController,
obscureText: true, maxLength: 4,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
hintText: 'Enter 4-Digit Pin',
counterText: '',
contentPadding: EdgeInsets.symmetric(
horizontal: 10, vertical: 8),
border: OutlineInputBorder()),
),
const SizedBox(height: 8),
SizedBox(
width: double.infinity,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF0B192C),
foregroundColor: Colors.white),
onPressed: () {
if (_pinController.text.trim() ==
_masterPrincipalPin) {
setState(() { _isPrincipalModeActive = true; });
} else {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Invalid!'),
backgroundColor: Colors.red));
}
},
child: const Text('Unlock Actions',
style: TextStyle(fontSize: 11)),
),
)
],
)
],
),
),
const Divider(height: 32),
const Row(
children: [
Icon(Icons.tune, color: Color(0xFF0052CC)),
SizedBox(width: 8),
Text('Filter Engine', style: TextStyle(
fontSize: 16, fontWeight: FontWeight.bold)),
],
),
const SizedBox(height: 16),
const Text('Search Student Roll ID', style: TextStyle(
fontWeight: FontWeight.w600)),
const SizedBox(height: 8),
TextField(
controller: _searchIdController,
onChanged: (val) => setState(() {}),
decoration: InputDecoration(
hintText: 'Enter ID (e.g. 1, 2)',
prefixIcon: const Icon(Icons.search, size: 20),
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(10))),
),
const SizedBox(height: 20),
DropdownButtonFormField<String>(
value: _selectedWing,
decoration: const InputDecoration(border: OutlineInputBorder(),
labelText: 'School Wing Division'),
items: _wings.map((w) => DropdownMenuItem(value: w,
child: Text(w))).toList(),
onChanged: (val) => setState(() { _selectedWing = val!; }),
),
const SizedBox(height: 20),
DropdownButtonFormField<String>(
value: _selectedClass,
decoration: const InputDecoration(border: OutlineInputBorder(),
labelText: 'Class / Grade Standard'),
items: _classes.map((c) => DropdownMenuItem(value: c,
child: Text(c))).toList(),
onChanged: (val) => setState(() { _selectedClass = val!; }),
),
const SizedBox(height: 20),
DropdownButtonFormField<String>(
value: _selectedSection,
decoration: const InputDecoration(border: OutlineInputBorder(),
labelText: 'Class Section Room'),
items: _sections.map((s) => DropdownMenuItem(value: s,
child: Text(s))).toList(),
onChanged: (val) => setState(() { _selectedSection = val!; }),
),
],
),
),
),
Expanded(
child: Padding(
padding: const EdgeInsets.all(32.0),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Active Student Records',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      const Text(
        'Delete or Edit operations are restricted via Principal Pin.',
        style: TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 24),

Expanded(
child: StreamBuilder<QuerySnapshot>(
// ISOLATED STREAM: Querying strictly within the logged-in School Tenant Node Directory
stream: FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.snapshots(),
builder: (context, snapshot) {
if (snapshot.hasError) return const Center(child: Text('Error'));
if (snapshot.connectionState == ConnectionState.waiting) {
return const Center(child: CircularProgressIndicator());
}
if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
return const Center(child: Text('No student profiles found.'));
}

final docs = snapshot.data!.docs.where((doc) {
final data = doc.data() as Map<String, dynamic>;
final matchesId = _searchIdController.text.isEmpty ||
(data['roll_number']?.toString().toLowerCase() ?? '')
.contains(_searchIdController.text.trim().toLowerCase());
final matchesClass = _selectedClass == 'All' ||
(data['class']?.toString() ?? '') == _selectedClass;
final matchesSection = _selectedSection == 'All' ||
(data['section']?.toString() ?? '') == _selectedSection;
final matchesWing = _selectedWing == 'All' ||
(_selectedWing == 'Boys Section' ?
(data['transport_type'] == 'With Driver') :
(data['transport_type'] == 'Individual'));
return matchesId && matchesClass && matchesSection && matchesWing;
}).toList();

if (docs.isEmpty) return const Center(child: Text('No matching results.'));
return ListView.builder(
itemCount: docs.length,
itemBuilder: (context, index) {
final doc = docs[index];
final data = doc.data() as Map<String, dynamic>;
Uint8List? thumbImageBytes;
if (data['student_photo_base64'] != null &&
data['student_photo_base64'] != 'N/A') {
thumbImageBytes = base64Decode(data['student_photo_base64']);
}

return Card(
margin: const EdgeInsets.symmetric(vertical: 8),
color: Colors.white,
child: ListTile(
contentPadding: const EdgeInsets.symmetric(
horizontal: 20, vertical: 12),
leading: CircleAvatar(
radius: 26, backgroundColor: const Color(0xFFECEFF1),
child: thumbImageBytes != null ? ClipRRect(
borderRadius: BorderRadius.circular(26),
child: Image.memory(thumbImageBytes, width: 52,
height: 52, fit: BoxFit.cover))
: const Icon(Icons.person, color: Color(0xFF0052CC), size: 28),
),
title: Text(data['student_name'] ?? 'Unregistered',
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
subtitle: Text("Class: ${data['class'] ?? 'N/A'} | Section: ${data['section'] ?? 'A'}",
style: const TextStyle(color: Colors.grey, fontSize: 13)),
trailing: Row(
mainAxisSize: MainAxisSize.min,
children: [
IconButton(
icon: const Icon(Icons.edit, color: Color(0xFF0052CC), size: 20),
onPressed: () => _executeSecureEdit(context, doc.id, data),
),
IconButton(
icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
onPressed: () => _executeSecureDelete(context, doc.id, data['student_name'] ?? 'Record'),
),
const SizedBox(width: 8),
Chip(
label: Text("ID: ${data['roll_number'] ?? 'N/A'}",
style: const TextStyle(color: Color(0xFF00B050), fontWeight: FontWeight.bold)),
backgroundColor: const Color(0xFF00B050).withOpacity(0.1), side: BorderSide.none,
),
],
),
onTap: () => _openOfficialPopup(context, data),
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
)
],
),
);
}
void _executeSecureDelete(BuildContext context, String docId, String name) {
if (!_isPrincipalModeActive) {
_showSecurityAlert(context, "Delete Restricted", "Principal Control Desk Pin code unlock karein.");
return;
}
FirebaseFirestore.instance.collection('schools').doc(currentActiveSchoolId).collection('students').doc(docId).delete();
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Purged successfully!'), backgroundColor: Colors.orange));
}

void _executeSecureEdit(BuildContext context, String docId, Map<String, dynamic> data) {
if (!_isPrincipalModeActive) {
_showSecurityAlert(context, "Modification Restricted", "Principal Key authorize privilege required.");
return;
}
final nameEditController = TextEditingController(text: data['student_name']);
final classEditController = TextEditingController(text: data['class']);
showDialog(
context: context,
builder: (context) => AlertDialog(
title: const Text('Fast Modify Profile'),
content: Column(
mainAxisSize: MainAxisSize.min,
children: [
TextField(controller: nameEditController, decoration: const InputDecoration(labelText: 'Name')),
TextField(controller: classEditController, decoration: const InputDecoration(labelText: 'Class')),
],
),
actions: [
TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
ElevatedButton(
onPressed: () {
FirebaseFirestore.instance.collection('schools').doc(currentActiveSchoolId).collection('students').doc(docId).update({
'student_name': nameEditController.text.trim(),
'class': classEditController.text.trim(),
});
Navigator.pop(context);
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated live!'), backgroundColor: Color(0xFF00B050)));
},
child: const Text('Update'),
)
],
),
);
}

void _showSecurityAlert(BuildContext context, String title, String msg) {
showDialog(
context: context,
builder: (context) => AlertDialog(
title: Row(children: [const Icon(Icons.lock, color: Colors.red), const SizedBox(width: 8), Text(title, style: const TextStyle(color: Colors.red))]),
content: Text(msg),
actions: [ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
),
);
}
void _openOfficialPopup(BuildContext context, Map<String, dynamic> data) {
  Uint8List? mainProfilePhotoBytes;
  if (data['student_photo_base64'] != null && data['student_photo_base64'] != 'N/A') {
    mainProfilePhotoBytes = base64Decode(data['student_photo_base64']);
  }
  bool hasAttachment = data['attached_pdf_base64'] != null && data['attached_pdf_base64'] != 'N/A';

  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          width: 750, padding: const EdgeInsets.all(32), color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16), color: const Color(0xFF0B192C),
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Icon(Icons.school, size: 36, color: Color(0xFF0052CC))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('GREEN VALLEY HIGH SCHOOL ACADEMY', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('Official Profile Card | SchoolNex ERP System', style: TextStyle(color: const Color(0xFF00B050), fontSize: 11, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 130, height: 150,
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), border: Border.all(color: const Color(0xFFE2E8F0))),
                      child: mainProfilePhotoBytes != null ? Image.memory(mainProfilePhotoBytes, fit: BoxFit.cover)
                          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.account_box, size: 60, color: Colors.grey), Text('[ No Pic ]', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold))]),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['student_name'] ?? 'N/A', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0052CC))),
                          const SizedBox(height: 8),
                          _buildFormRowData('Roll ID:', data['roll_number']?.toString() ?? 'N/A'),
                          _buildFormRowData('Class:', data['class']?.toString() ?? 'N/A'),
                          _buildFormRowData('Section:', data['section']?.toString() ?? 'A'),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                const Text('2. Parental Relations, Identification & Addresses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _buildFormBlockData('Father Name', data['father_name'] ?? 'N/A')),
                  Expanded(child: _buildFormBlockData('Father CNIC', data['father_cnic'] ?? 'N/A')),
                ]),
                Row(children: [
                  Expanded(child: _buildFormBlockData('Mother Name', data['mother_name'] ?? 'N/A')),
                  Expanded(child: _buildFormBlockData('Mother CNIC', data['mother_cnic'] ?? 'N/A')),
                ]),
                Row(children: [
                  Expanded(child: _buildFormBlockData('Father Contact', data['father_contact'] ?? 'N/A')),
                  Expanded(child: _buildFormBlockData('Guardian Mobile', data['guardian_contact'] ?? 'N/A')),
                ]),
                _buildFormBlockData('Emergency Contact', data['emergency_contact'] ?? 'N/A'),
                _buildFormBlockData('Current Address', data['current_address'] ?? 'N/A'),
                _buildFormBlockData('Permanent Address', data['permanent_address'] ?? 'N/A'),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                const Text('3. Fleet Logistics, Transport Details & Attachments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _buildFormBlockData('Transport Method', data['transport_type'] ?? 'Individual Entry')),
                  Expanded(child: _buildFormBlockData('Vehicle Detail', data['vehicle_detail'] ?? 'N/A')),
                ]),
                Row(children: [
                  Expanded(child: _buildFormBlockData('Driver Name', data['driver_name'] ?? 'N/A')),
                  Expanded(child: _buildFormBlockData('Driver CNIC', data['driver_cnic'] ?? 'N/A')),
                ]),
                _buildFormBlockData('Driver Contact', data['driver_phone'] ?? 'N/A'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16), color: const Color(0xFFF8FAFC),
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf, color: hasAttachment ? Colors.red : Colors.grey, size: 28),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(hasAttachment ? 'Attached Ledger.pdf' : 'No document attached.', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                        Text(hasAttachment ? 'Verification active.' : 'Vacant.', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      ])),
                      if (hasAttachment)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE2E8F0), foregroundColor: Colors.black87, elevation: 0),
                          icon: const Icon(Icons.open_in_new, size: 16), label: const Text('Open PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            final bytes = base64Decode(data['attached_pdf_base64']);
                            final blob = html.Blob([bytes], 'application/pdf');
                            final url = html.Url.createObjectUrlFromBlob(blob);
                            html.window.open(url, '_blank');
                            html.Url.revokeObjectUrl(url);
                          },
                        )
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('DISMISS CERTIFICATE DATA FORM VIEW', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildFormRowData(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(children: [Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 13)), const SizedBox(width: 6), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14))]),
  );
}

Widget _buildFormBlockData(String heading, String description) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(heading, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 11)), const SizedBox(height: 4), Text(description, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14))]),
  );
}
}
