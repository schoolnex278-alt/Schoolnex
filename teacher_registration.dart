import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:convert';
import 'dart:typed_data';
import 'main.dart';

class TeacherRegistrationScreen extends StatefulWidget {
  const TeacherRegistrationScreen({super.key});

  @override
  State<TeacherRegistrationScreen> createState() =>
      _TeacherRegistrationScreenState();
}

class _TeacherRegistrationScreenState
    extends State<TeacherRegistrationScreen> {
final _formKey = GlobalKey<FormState>();

final _staffIdController = TextEditingController();
final _nameController = TextEditingController();
final _fatherHusbandController = TextEditingController();
final _cnicController = TextEditingController();
final _dobController = TextEditingController();
String _gender = 'Male';
String _maritalStatus = 'Single';
String _bloodGroup = 'O+';

final _phoneController = TextEditingController();
final _emailController = TextEditingController();
final _emergencyNameController = TextEditingController();
final _emergencyPhoneController = TextEditingController();
final _currentAddressController = TextEditingController();
final _permanentAddressController = TextEditingController();

final _qualificationController = TextEditingController();
final _universityController = TextEditingController();
final _passingYearController = TextEditingController();
final _experienceYearsController = TextEditingController();
final _previousSchoolController = TextEditingController();

String _designation = 'Subject Specialist';
final _assignedSubjectsController = TextEditingController();
final _assignedClassesController = TextEditingController();
bool _isClassIncharge = false;
final _inchargeClassController = TextEditingController();

final _joiningDateController = TextEditingController();
String _employmentType = 'Permanent (Full-Time)';
final _basicSalaryController = TextEditingController();
final _bankAccountController = TextEditingController();
String _status = 'Active';

bool _isSaving = false;
Uint8List? _teacherImageBytes;
String _imageBase64String = 'N/A';
String _cvPdfBase64String = 'N/A';
String _imageFileName = '';
String _cvFileName = '';
Future<void> _pickTeacherImage() async {
FilePickerResult? result = await FilePicker.platform.pickFiles(
type: FileType.image,
allowMultiple: false,
);
if (result != null && result.files.first.bytes != null) {
Uint8List rawBytes = result.files.first.bytes!;
Uint8List finalBytes = rawBytes;

try {
img.Image? decoded = img.decodeImage(rawBytes);
if (decoded != null) {
img.Image resized = img.copyResize(decoded, width: 350);
finalBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 75));
}
} catch (e) {
finalBytes = rawBytes;
}

setState(() {
_teacherImageBytes = finalBytes;
_imageFileName = result.files.first.name;
_imageBase64String = base64Encode(finalBytes);
});
}
}

Future<void> _pickCVDocument() async {
FilePickerResult? result = await FilePicker.platform.pickFiles(
type: FileType.custom,
allowedExtensions: ['pdf'],
allowMultiple: false,
);
if (result != null && result.files.first.bytes != null) {
setState(() {
_cvFileName = result.files.first.name;
_cvPdfBase64String = base64Encode(result.files.first.bytes!);
});
}
}
Future<void> _saveTeacherProfile() async {
if (!_formKey.currentState!.validate()) return;
setState(() { _isSaving = true; });

String staffId = _staffIdController.text.trim().replaceAll('/', '-');

if (_imageBase64String.length > 900000 || _cvPdfBase64String.length > 900000) {
setState(() { _isSaving = false; });
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Error: CV/Degree PDF size 600KB se chota rakhein!'),
backgroundColor: Colors.redAccent,
),
);
return;
}

final Map<String, dynamic> teacherData = {
'staff_id': staffId,
'teacher_name': _nameController.text.trim(),
'father_or_husband_name': _fatherHusbandController.text.trim(),
'cnic': _cnicController.text.trim(),
'dob': _dobController.text.trim(),
'gender': _gender,
'marital_status': _maritalStatus,
'blood_group': _bloodGroup,
'phone': _phoneController.text.trim(),
'email': _emailController.text.trim(),
'emergency_contact_name': _emergencyNameController.text.trim(),
'emergency_contact_phone': _emergencyPhoneController.text.trim(),
'current_address': _currentAddressController.text.trim(),
'permanent_address': _permanentAddressController.text.trim(),
'highest_qualification': _qualificationController.text.trim(),
'university_or_board': _universityController.text.trim(),
'passing_year': _passingYearController.text.trim(),
'experience_years': _experienceYearsController.text.trim(),
'previous_school': _previousSchoolController.text.trim(),
'designation': _designation,
'assigned_subjects': _assignedSubjectsController.text.trim(),
'assigned_classes': _assignedClassesController.text.trim(),
'is_class_incharge': _isClassIncharge,
'incharge_class': _isClassIncharge ? _inchargeClassController.text.trim() : 'N/A',
'joining_date': _joiningDateController.text.trim(),
'employment_type': _employmentType,
'basic_salary': double.tryParse(_basicSalaryController.text.trim()) ?? 0.0,
'bank_account_detail': _bankAccountController.text.trim(),
'status': _status,
'teacher_photo_base64': _imageBase64String,
'cv_pdf_base64': _cvPdfBase64String,
'attendance_status': 'Present',
'created_at': DateTime.now().toString(),
};

try {
await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('teachers')
.doc(staffId)
.set(teacherData);

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Success! Teacher Profile Permanently Saved!'),
backgroundColor: Color(0xFF00B050),
),
);
_clearFormFields();
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Save Error: $e'), backgroundColor: Colors.redAccent),
);
}
} finally {
if (mounted) setState(() { _isSaving = false; });
}
}

void _clearFormFields() {
_staffIdController.clear(); _nameController.clear(); _fatherHusbandController.clear();
_cnicController.clear(); _dobController.clear(); _phoneController.clear();
_emailController.clear(); _emergencyNameController.clear(); _emergencyPhoneController.clear();
_currentAddressController.clear(); _permanentAddressController.clear();
_qualificationController.clear(); _universityController.clear(); _passingYearController.clear();
_experienceYearsController.clear(); _previousSchoolController.clear();
_assignedSubjectsController.clear(); _assignedClassesController.clear();
_inchargeClassController.clear(); _joiningDateController.clear();
_basicSalaryController.clear(); _bankAccountController.clear();
setState(() {
_teacherImageBytes = null; _imageBase64String = 'N/A'; _cvPdfBase64String = 'N/A';
_imageFileName = ''; _cvFileName = ''; _isClassIncharge = false;
});
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Faculty & Teacher Registration'),
backgroundColor: const Color(0xFF0052CC),
foregroundColor: Colors.white,
),
body: Center(
child: Container(
width: 820,
padding: const EdgeInsets.all(32),
child: Form(
key: _formKey,
child: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('1. Personal & Identity Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72))),
const SizedBox(height: 16),
Row(
children: [
Container(
width: 100, height: 110,
decoration: BoxDecoration(
color: const Color(0xFFF1F5F9),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: const Color(0xFFE2E8F0)),
),
child: _teacherImageBytes != null
? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_teacherImageBytes!, fit: BoxFit.cover))
: const Icon(Icons.person_add_alt_1, color: Colors.grey, size: 36),
),
const SizedBox(width: 16),
ElevatedButton.icon(
onPressed: _pickTeacherImage,
icon: const Icon(Icons.upload),
label: Text(_imageFileName.isEmpty ? 'Upload Teacher Photo' : 'Selected: $_imageFileName'),
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE2E8F0), foregroundColor: Colors.black87),
),
],
),
const SizedBox(height: 20),
Row(children: [
Expanded(child: TextFormField(controller: _staffIdController, decoration: const InputDecoration(labelText: 'Staff ID (e.g. TCH-101)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Teacher Full Name', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _fatherHusbandController, decoration: const InputDecoration(labelText: 'Father / Husband Name', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _cnicController, decoration: const InputDecoration(labelText: 'CNIC Number', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _dobController, decoration: const InputDecoration(labelText: 'DOB (DD-MM-YYYY)', border: OutlineInputBorder()))),
const SizedBox(width: 12),
Expanded(
child: DropdownButtonFormField<String>(
value: _gender,
decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
items: ['Male', 'Female'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
onChanged: (v) => setState(() => _gender = v!),
),
),
const SizedBox(width: 12),
Expanded(
child: DropdownButtonFormField<String>(
value: _maritalStatus,
decoration: const InputDecoration(labelText: 'Marital Status', border: OutlineInputBorder()),
items: ['Single', 'Married'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
onChanged: (v) => setState(() => _maritalStatus = v!),
),
),
const SizedBox(width: 12),
Expanded(
child: DropdownButtonFormField<String>(
value: _bloodGroup,
decoration: const InputDecoration(labelText: 'Blood', border: OutlineInputBorder()),
items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
onChanged: (v) => setState(() => _bloodGroup = v!),
),
),
]),
const SizedBox(height: 28),
const Text('2. Contact & Residential Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72))),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Mobile / WhatsApp No.', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()))),
]),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _emergencyNameController, decoration: const InputDecoration(labelText: 'Emergency Person Name', border: OutlineInputBorder()))),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _emergencyPhoneController, decoration: const InputDecoration(labelText: 'Emergency Phone', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
TextFormField(controller: _currentAddressController, decoration: const InputDecoration(labelText: 'Current Address', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null),
const SizedBox(height: 16),
TextFormField(controller: _permanentAddressController, decoration: const InputDecoration(labelText: 'Permanent Address', border: OutlineInputBorder())),
  const SizedBox(height: 28),
  const Text('3. Academic Qualification & Experience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72))),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(child: TextFormField(controller: _qualificationController, decoration: const InputDecoration(labelText: 'Qualification (e.g. M.Sc / B.Ed)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _universityController, decoration: const InputDecoration(labelText: 'University / Board', border: OutlineInputBorder()))),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _passingYearController, decoration: const InputDecoration(labelText: 'Passing Year', border: OutlineInputBorder()))),
  ]),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(child: TextFormField(controller: _experienceYearsController, decoration: const InputDecoration(labelText: 'Experience (Years)', border: OutlineInputBorder()))),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _previousSchoolController, decoration: const InputDecoration(labelText: 'Previous School Name', border: OutlineInputBorder()))),
  ]),
  const SizedBox(height: 12),
  OutlinedButton.icon(
    onPressed: _pickCVDocument,
    icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
    label: Text(_cvFileName.isEmpty ? 'Attach CV / Degree Copy (PDF)' : 'Attached: $_cvFileName'),
  ),
  const SizedBox(height: 28),
  const Text('4. Academic Role & Class Assignment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72))),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(
      child: DropdownButtonFormField<String>(
        value: _designation,
        decoration: const InputDecoration(labelText: 'Designation', border: OutlineInputBorder()),
        items: ['Subject Specialist', 'Senior Teacher', 'Junior Teacher', 'Montessori Directress', 'Lab Assistant', 'Coordinator', 'Vice Principal']
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => _designation = v!),
      ),
    ),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _assignedSubjectsController, decoration: const InputDecoration(labelText: 'Assigned Subjects (e.g. Math, Physics)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
  ]),
  const SizedBox(height: 16),
  TextFormField(controller: _assignedClassesController, decoration: const InputDecoration(labelText: 'Assigned Classes (e.g. 9-A, 10-B)', border: OutlineInputBorder())),
  const SizedBox(height: 12),
  SwitchListTile(
    title: const Text('Is Class Teacher / In-charge?'),
    value: _isClassIncharge,
    onChanged: (val) => setState(() => _isClassIncharge = val),
  ),
  if (_isClassIncharge) ...[
    const SizedBox(height: 8),
    TextFormField(controller: _inchargeClassController, decoration: const InputDecoration(labelText: 'In-charge of Class (e.g. Grade 9-A)', border: OutlineInputBorder())),
  ],
  const SizedBox(height: 28),
  const Text('5. Joining & Salary (Payroll) Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72))),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(child: TextFormField(controller: _joiningDateController, decoration: const InputDecoration(labelText: 'Joining Date (DD-MM-YYYY)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
    const SizedBox(width: 16),
    Expanded(
      child: DropdownButtonFormField<String>(
        value: _employmentType,
        decoration: const InputDecoration(labelText: 'Employment Type', border: OutlineInputBorder()),
        items: ['Permanent (Full-Time)', 'Visiting / Part-Time', 'Contract / Probation']
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => _employmentType = v!),
      ),
    ),
  ]),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(child: TextFormField(controller: _basicSalaryController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Basic Monthly Salary (PKR)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _bankAccountController, decoration: const InputDecoration(labelText: 'Bank / EasyPaisa / JazzCash No.', border: OutlineInputBorder()))),
    const SizedBox(width: 16),
    Expanded(
      child: DropdownButtonFormField<String>(
        value: _status,
        decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
        items: ['Active', 'On Leave', 'Inactive / Left']
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => _status = v!),
      ),
    ),
  ]),
  const SizedBox(height: 32),
  SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton.icon(
      onPressed: _isSaving ? null : _saveTeacherProfile,
      icon: _isSaving
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.save),
      label: Text(_isSaving ? 'Saving Teacher Profile...' : 'Save Teacher Profile', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    ),
  ),
],
),
),
),
),
),
);
}
}
