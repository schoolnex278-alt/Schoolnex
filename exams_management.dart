import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';

class ExamsManagementScreen extends StatefulWidget {
  const ExamsManagementScreen({super.key});

  @override
  State<ExamsManagementScreen> createState() => _ExamsManagementScreenState();
}

class _ExamsManagementScreenState extends State<ExamsManagementScreen> {
final _rollController = TextEditingController();
final _studentNameController = TextEditingController();
final _classController = TextEditingController();
final _testTopicController = TextEditingController();

String _selectedExam = 'Daily Class Test';
String _selectedLevel = 'Class 1 to 8 (Middle)';
String _searchQuery = '';
bool _isSaving = false;

final Map<String, List<String>> _levelSubjects = {
'Nursery to Prep (Pre-School)': [
'English',
'Urdu',
'Math',
'Nazra',
'Islamiat',
'Drawing',
],
'Class 1 to 8 (Middle)': [
'English',
'Urdu',
'Math',
'Science',
'Islamiat',
'Computer',
'Pak Studies',
],
'Class 9 & 10 (Matric - Biology)': [
'English',
'Urdu',
'Math',
'Islamiat',
'Pak Studies',
'Nazra',
'Physics',
'Chemistry',
'Biology',
],
'Class 9 & 10 (Matric - Computer)': [
'English',
'Urdu',
'Math',
'Islamiat',
'Pak Studies',
'Nazra',
'Physics',
'Chemistry',
'Computer',
],
};

final Map<String, TextEditingController> _marksControllers = {};

@override
void initState() {
super.initState();
_initSubjectControllers();
}

void _initSubjectControllers() {
for (var list in _levelSubjects.values) {
for (var sub in list) {
_marksControllers.putIfAbsent(sub, () => TextEditingController());
}
}
}
Future<void> _fetchStudentByRoll() async {
String rollId = _rollController.text.trim().replaceAll('/', '-');
if (rollId.isEmpty) return;

try {
var doc = await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.doc(rollId)
.get();

if (doc.exists && doc.data() != null) {
var d = doc.data()!;
String cls = (d['class'] ?? '').toString();
String sec = (d['section'] ?? '').toString();
String lowerCls = cls.toLowerCase();

String detectedLevel = _selectedLevel;
if (lowerCls.contains('nursery') || lowerCls.contains('prep') || lowerCls.contains('kg')) {
detectedLevel = 'Nursery to Prep (Pre-School)';
} else if (lowerCls.contains('9') || lowerCls.contains('10')) {
detectedLevel = 'Class 9 & 10 (Matric - Biology)';
} else {
detectedLevel = 'Class 1 to 8 (Middle)';
}

setState(() {
_studentNameController.text = d['student_name'] ?? '';
_classController.text = '$cls $sec'.trim();
_selectedLevel = detectedLevel;
});

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Loaded! Level set to $detectedLevel'), backgroundColor: const Color(0xFF00B050)),
);
}
} else {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Roll ID nahi mila. Details khud likhein.'), backgroundColor: Colors.orange),
);
}
}
} catch (e) {
// Ignore error
}
}

String _calculateGrade(double percentage) {
if (percentage >= 80) return 'A+';
if (percentage >= 70) return 'A';
if (percentage >= 60) return 'B';
if (percentage >= 50) return 'C';
if (percentage >= 40) return 'D';
return 'F (Fail)';
}

Future<void> _saveExamResult() async {
if (_rollController.text.trim().isEmpty || _studentNameController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Roll ID aur Student Name likhna zaroori hai!'), backgroundColor: Colors.redAccent),
);
return;
}

setState(() => _isSaving = true);
String rollId = _rollController.text.trim().replaceAll('/', '-');
List<String> activeSubjects = _levelSubjects[_selectedLevel] ?? [];

Map<String, double> subjectMarksMap = {};
double obtained = 0;
int enteredCount = 0;

for (String sub in activeSubjects) {
String txt = _marksControllers[sub]?.text.trim() ?? '';
if (txt.isNotEmpty) {
double val = double.tryParse(txt) ?? 0;
subjectMarksMap[sub] = val;
obtained += val;
enteredCount++;
}
}

if (enteredCount == 0) {
setState(() => _isSaving = false);
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Kam az kam ek subject ke marks enter karein!'), backgroundColor: Colors.redAccent),
);
return;
}

double totalMarks = enteredCount * 100.0;
double percentage = (obtained / totalMarks) * 100;
String grade = _calculateGrade(percentage);
String status = percentage >= 40 ? 'PASS' : 'FAIL';

String examLabel = _selectedExam == 'Daily Class Test' && _testTopicController.text.trim().isNotEmpty
? 'Daily Test (${_testTopicController.text.trim()})'
: _selectedExam;

String docId = 'RES-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}_$rollId';

try {
await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('exam_results')
.doc(docId)
.set({
'result_id': docId,
'exam_term': examLabel,
'academic_level': _selectedLevel,
'roll_number': rollId,
'student_name': _studentNameController.text.trim(),
'class_name': _classController.text.trim(),
'subject_marks': subjectMarksMap,
'obtained_marks': obtained,
'total_marks': totalMarks,
'percentage': double.parse(percentage.toStringAsFixed(1)),
'grade': grade,
'status': status,
'created_at': DateTime.now().toString().split(' ')[0],
});

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Result Saved! ${_studentNameController.text}: ${percentage.toStringAsFixed(1)}% ($grade)'),
backgroundColor: const Color(0xFF00B050),
),
);
_rollController.clear();
_studentNameController.clear();
_classController.clear();
_testTopicController.clear();
for (var ctrl in _marksControllers.values) {
ctrl.clear();
}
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
void _showReportCardDialog(Map<String, dynamic> d) {
bool isPass = d['status'] == 'PASS';
Map<String, dynamic> marksMap = (d['subject_marks'] as Map<String, dynamic>?) ?? {};

showDialog(
context: context,
builder: (ctx) => AlertDialog(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
title: Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(color: const Color(0xFF0B192C), borderRadius: BorderRadius.circular(10)),
child: Column(
children: [
const Text('SCHOOLNEX OFFICIAL REPORT CARD', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 4),
Text('${d['exam_term']} • ${d['academic_level'] ?? ''}', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12)),
],
),
),
content: SizedBox(
width: 450,
child: SingleChildScrollView(
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Student Name: ${d['student_name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
Text('Roll Number: ${d['roll_number']}   |   Class: ${d['class_name']}'),
const Divider(height: 24),
...marksMap.entries.map((entry) => Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(entry.key, style: const TextStyle(fontSize: 14)),
Text('${entry.value} / 100', style: const TextStyle(fontWeight: FontWeight.bold)),
],
),
)),
const Divider(height: 24),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('Total: ${d['obtained_marks']} / ${d['total_marks']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
Text('Percentage: ${d['percentage']}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0052CC))),
],
),
const SizedBox(height: 10),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('Grade: ${d['grade']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
Chip(
label: Text(d['status'] ?? 'PASS', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
backgroundColor: isPass ? const Color(0xFF00B050) : Colors.redAccent,
),
],
),
],
),
),
),
actions: [
TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
],
),
);
}
@override
Widget build(BuildContext context) {
List<String> currentSubjects = _levelSubjects[_selectedLevel] ?? [];

return Scaffold(
backgroundColor: const Color(0xFFF1F5F9),
appBar: AppBar(
title: const Text('Exams, Daily Tests & Class-Wise Report Cards'),
backgroundColor: const Color(0xFF0052CC),
foregroundColor: Colors.white,
),
body: Padding(
padding: const EdgeInsets.all(24),
child: Column(
children: [
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Expanded(
flex: 2,
child: DropdownButtonFormField<String>(
value: _selectedExam,
decoration: const InputDecoration(labelText: 'Exam / Test Type', border: OutlineInputBorder()),
items: ['Daily Class Test', 'First Term 2026', 'Mid Term 2026', 'Annual Term 2026']
.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontWeight: FontWeight.bold))))
.toList(),
onChanged: (v) => setState(() => _selectedExam = v!),
),
),
const SizedBox(width: 12),
Expanded(
flex: 3,
child: DropdownButtonFormField<String>(
value: _selectedLevel,
decoration: const InputDecoration(
labelText: 'Select Academic Level (Auto-Sets Subjects)',
border: OutlineInputBorder(),
),
items: _levelSubjects.keys
.map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0052CC)))))
.toList(),
onChanged: (v) => setState(() => _selectedLevel = v!),
),
),
if (_selectedExam == 'Daily Class Test') ...[
const SizedBox(width: 12),
Expanded(
flex: 2,
child: TextField(
controller: _testTopicController,
decoration: const InputDecoration(labelText: 'Test Date / Topic (e.g. Ch-1 Test)', border: OutlineInputBorder()),
),
),
],
],
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
flex: 2,
child: TextField(
controller: _rollController,
decoration: InputDecoration(
labelText: 'Roll ID',
border: const OutlineInputBorder(),
suffixIcon: IconButton(
icon: const Icon(Icons.search, color: Color(0xFF0052CC)),
onPressed: _fetchStudentByRoll,
),
),
),
),
const SizedBox(width: 12),
Expanded(
flex: 3,
child: TextField(controller: _studentNameController, decoration: const InputDecoration(labelText: 'Student Name', border: OutlineInputBorder())),
),
const SizedBox(width: 12),
Expanded(
flex: 2,
child: TextField(controller: _classController, decoration: const InputDecoration(labelText: 'Class (e.g. 9-A, Prep)', border: OutlineInputBorder())),
),
],
),
const SizedBox(height: 14),
Wrap(
spacing: 10,
runSpacing: 10,
children: [
...currentSubjects.map((sub) => SizedBox(
width: 125,
child: TextField(
controller: _marksControllers[sub],
keyboardType: TextInputType.number,
decoration: InputDecoration(labelText: sub, border: const OutlineInputBorder()),
),
)),
SizedBox(
height: 54,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 22)),
onPressed: _isSaving ? null : _saveExamResult,
icon: const Icon(Icons.grade),
label: Text(_isSaving ? 'Saving...' : 'Generate Result', style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
),
],
),
),
const SizedBox(height: 16),
  TextField(
    decoration: InputDecoration(
      hintText: 'Search Result Cards by Student Name, Roll ID, or Exam/Daily Test...',
      prefixIcon: const Icon(Icons.search),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
  ),
  const SizedBox(height: 14),
  Expanded(
    child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('schools')
          .doc(currentActiveSchoolId)
          .collection('exam_results')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Abhi tak koi result generate nahi hua.', style: TextStyle(color: Colors.grey)));
        }

        var docs = snapshot.data!.docs.where((doc) {
          var d = doc.data() as Map<String, dynamic>;
          String name = (d['student_name'] ?? '').toString().toLowerCase();
          String roll = (d['roll_number'] ?? '').toString().toLowerCase();
          String term = (d['exam_term'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || roll.contains(_searchQuery) || term.contains(_searchQuery);
        }).toList();

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var doc = docs[index];
            var d = doc.data() as Map<String, dynamic>;
            bool isPass = d['status'] == 'PASS';

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isPass ? const Color(0xFF00B050) : Colors.redAccent,
                  child: Text(d['grade'] ?? 'A', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                title: Text('${d['student_name']} (Roll: ${d['roll_number']}) • ${d['exam_term']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Class: ${d['class_name']} (${d['academic_level'] ?? ''}) | Marks: ${d['obtained_marks']}/${d['total_marks']} (${d['percentage']}%)'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white),
                      onPressed: () => _showReportCardDialog(d),
                      icon: const Icon(Icons.description, size: 18),
                      label: const Text('Report Card'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => doc.reference.delete(),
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
