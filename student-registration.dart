import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:convert';
import 'dart:typed_data';
import 'main.dart';

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({super.key});
  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState
    extends State<StudentRegistrationScreen> {
final _formKey = GlobalKey<FormState>();

final _nameController = TextEditingController();
final _fatherController = TextEditingController();
final _fatherCnicController = TextEditingController();
final _motherController = TextEditingController();
final _motherCnicController = TextEditingController();
final _rollController = TextEditingController();
final _portalPasswordController = TextEditingController();
final _classController = TextEditingController();
final _sectionController = TextEditingController();
final _currentAddressController = TextEditingController();
final _permanentAddressController = TextEditingController();
final _fContactController = TextEditingController();
final _gContactController = TextEditingController();
final _eContactController = TextEditingController();

String _transportType = 'Individual';
final _driverNameController = TextEditingController();
final _driverPhoneController = TextEditingController();
final _driverCnicController = TextEditingController();
final _vehicleDetailController = TextEditingController();

bool _isSaving = false;

Uint8List? _studentImageBytes;
String _imageBase64String = 'N/A';
String _pdfBase64String = 'N/A';
String _imageFileName = '';
String _pdfFileName = '';

Future<void> _pickStudentImage() async {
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
_studentImageBytes = finalBytes;
_imageFileName = result.files.first.name;
_imageBase64String = base64Encode(finalBytes);
});
}
}

Future<void> _pickPDFDocument() async {
FilePickerResult? result = await FilePicker.platform.pickFiles(
type: FileType.custom,
allowedExtensions: ['pdf'],
allowMultiple: false,
);
if (result != null && result.files.first.bytes != null) {
setState(() {
_pdfFileName = result.files.first.name;
_pdfBase64String = base64Encode(result.files.first.bytes!);
});
}
}
Future<void> _saveMegaStudentProfile() async {
if (!_formKey.currentState!.validate()) return;
setState(() {
_isSaving = true;
});

String rollId = _rollController.text.trim().replaceAll('/', '-');

if (_imageBase64String.length > 900000 || _pdfBase64String.length > 900000) {
setState(() {
_isSaving = false;
});
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Error: Attached PDF file size 600KB se chota rakhein!'),
backgroundColor: Colors.redAccent,
),
);
return;
}

final Map<String, dynamic> masterData = {
'school_id': currentActiveSchoolId,
'student_name': _nameController.text.trim(),
'father_name': _fatherController.text.trim(),
'father_cnic': _fatherCnicController.text.trim(),
'mother_name': _motherController.text.trim(),
'mother_cnic': _motherCnicController.text.trim(),
'roll_number': rollId,
'portal_password': _portalPasswordController.text.trim(),
'class': _classController.text.trim(),
'section': _sectionController.text.trim(),
'current_address': _currentAddressController.text.trim(),
'permanent_address': _permanentAddressController.text.trim(),
'father_contact': _fContactController.text.trim(),
'guardian_contact': _gContactController.text.trim(),
'emergency_contact': _eContactController.text.trim(),
'transport_type': _transportType,
'driver_name': _transportType == 'With Driver' ? _driverNameController.text.trim() : 'N/A',
'driver_phone': _transportType == 'With Driver' ? _driverPhoneController.text.trim() : 'N/A',
'driver_cnic': _transportType == 'With Driver' ? _driverCnicController.text.trim() : 'N/A',
'vehicle_detail': _transportType == 'With Driver' ? _vehicleDetailController.text.trim() : 'N/A',
'student_photo_base64': _imageBase64String,
'attached_pdf_base64': _pdfBase64String,
'attendance_status': 'Present',
'created_at': DateTime.now().toString(),
};

try {
await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.doc(rollId)
.set(masterData);

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Success! Saved (App ID: $rollId | Pass: ${_portalPasswordController.text.trim()})'),
backgroundColor: const Color(0xFF00B050),
),
);
_clearFormFields();
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Save Error: $e'),
backgroundColor: Colors.redAccent,
duration: const Duration(seconds: 8),
),
);
}
} finally {
if (mounted) {
setState(() {
_isSaving = false;
});
}
}
}

void _clearFormFields() {
_nameController.clear();
_fatherController.clear();
_motherController.clear();
_fatherCnicController.clear();
_motherCnicController.clear();
_currentAddressController.clear();
_permanentAddressController.clear();
_rollController.clear();
_portalPasswordController.clear();
_classController.clear();
_sectionController.clear();
_fContactController.clear();
_gContactController.clear();
_eContactController.clear();
_driverNameController.clear();
_driverPhoneController.clear();
_driverCnicController.clear();
_vehicleDetailController.clear();
setState(() {
_studentImageBytes = null;
_imageBase64String = 'N/A';
_pdfBase64String = 'N/A';
_imageFileName = '';
_pdfFileName = '';
});
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Add Ultimate Student Profile'),
backgroundColor: const Color(0xFF0052CC),
foregroundColor: Colors.white,
),
body: Center(
child: Container(
width: 750,
padding: const EdgeInsets.all(32),
child: Form(
key: _formKey,
child: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'1. Academic & Mobile App Login Information',
style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72)),
),
const SizedBox(height: 16),
Row(
children: [
Container(
width: 100,
height: 110,
decoration: BoxDecoration(
color: const Color(0xFFF1F5F9),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: const Color(0xFFE2E8F0)),
),
child: _studentImageBytes != null
? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_studentImageBytes!, fit: BoxFit.cover))
: const Icon(Icons.add_a_photo, color: Colors.grey, size: 32),
),
const SizedBox(width: 16),
ElevatedButton.icon(
onPressed: _pickStudentImage,
icon: const Icon(Icons.upload),
label: Text(_imageFileName.isEmpty ? 'Upload Student Photo Asset' : 'Photo Selected: $_imageFileName'),
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE2E8F0), foregroundColor: Colors.black87),
),
],
),
const SizedBox(height: 24),
Row(children: [
Expanded(child: TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Student Full Name', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _rollController, decoration: const InputDecoration(labelText: 'Roll Register ID (App Login ID)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
TextFormField(
controller: _portalPasswordController,
decoration: const InputDecoration(
labelText: 'Student Mobile App Password (e.g. pass123)',
prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF0052CC)),
border: OutlineInputBorder(),
),
validator: (v) => v!.isEmpty ? 'Mobile App Password Required' : null,
),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _fatherController, decoration: const InputDecoration(labelText: 'Father Full Name', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _fatherCnicController, decoration: const InputDecoration(labelText: 'Father CNIC', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _motherController, decoration: const InputDecoration(labelText: 'Mother Full Name', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _motherCnicController, decoration: const InputDecoration(labelText: 'Mother CNIC', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
const SizedBox(height: 16),
Row(children: [
Expanded(child: TextFormField(controller: _classController, decoration: const InputDecoration(labelText: 'Class (e.g. Grade 9)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
const SizedBox(width: 16),
Expanded(child: TextFormField(controller: _sectionController, decoration: const InputDecoration(labelText: 'Section (e.g. A)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
]),
  const SizedBox(height: 24),
  const Text(
    '2. Contact & Address Details',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72)),
  ),
  const SizedBox(height: 16),
  Row(children: [
    Expanded(child: TextFormField(controller: _fContactController, decoration: const InputDecoration(labelText: 'Father Contact No.', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _gContactController, decoration: const InputDecoration(labelText: 'Guardian Contact No.', border: OutlineInputBorder()))),
    const SizedBox(width: 16),
    Expanded(child: TextFormField(controller: _eContactController, decoration: const InputDecoration(labelText: 'Emergency Contact No.', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null)),
  ]),
  const SizedBox(height: 16),
  TextFormField(controller: _currentAddressController, decoration: const InputDecoration(labelText: 'Current Residential Address', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null),
  const SizedBox(height: 16),
  TextFormField(controller: _permanentAddressController, decoration: const InputDecoration(labelText: 'Permanent Address', border: OutlineInputBorder())),
  const SizedBox(height: 24),
  const Text(
    '3. Transport & Documents',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF002D72)),
  ),
  const SizedBox(height: 16),
  DropdownButtonFormField<String>(
    value: _transportType,
    decoration: const InputDecoration(labelText: 'Transport Mode', border: OutlineInputBorder()),
    items: const [
      DropdownMenuItem(value: 'Individual', child: Text('Individual / Self')),
      DropdownMenuItem(value: 'With Driver', child: Text('School Van / With Driver')),
    ],
    onChanged: (val) => setState(() => _transportType = val!),
  ),
  if (_transportType == 'With Driver') ...[
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: TextFormField(controller: _driverNameController, decoration: const InputDecoration(labelText: 'Driver Name', border: OutlineInputBorder()))),
      const SizedBox(width: 16),
      Expanded(child: TextFormField(controller: _driverPhoneController, decoration: const InputDecoration(labelText: 'Driver Phone', border: OutlineInputBorder()))),
    ]),
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: TextFormField(controller: _driverCnicController, decoration: const InputDecoration(labelText: 'Driver CNIC', border: OutlineInputBorder()))),
      const SizedBox(width: 16),
      Expanded(child: TextFormField(controller: _vehicleDetailController, decoration: const InputDecoration(labelText: 'Vehicle Number / Detail', border: OutlineInputBorder()))),
    ]),
  ],
  const SizedBox(height: 16),
  OutlinedButton.icon(
    onPressed: _pickPDFDocument,
    icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
    label: Text(_pdfFileName.isEmpty ? 'Attach B-Form / Document (PDF)' : 'Attached: $_pdfFileName'),
  ),
  const SizedBox(height: 32),
  SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton.icon(
      onPressed: _isSaving ? null : _saveMegaStudentProfile,
      icon: _isSaving
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.save),
      label: Text(_isSaving ? 'Saving Profile...' : 'Save Student Profile', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
