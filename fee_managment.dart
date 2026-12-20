import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';

class FeeManagementScreen extends StatefulWidget {
  const FeeManagementScreen({super.key});

  @override
  State<FeeManagementScreen> createState() => _FeeManagementScreenState();
}

class _FeeManagementScreenState extends State<FeeManagementScreen> {
final _rollSearchController = TextEditingController();
final _studentNameController = TextEditingController();
final _classController = TextEditingController();
final _tuitionFeeController = TextEditingController();
final _otherChargesController = TextEditingController(text: '0');
final _discountController = TextEditingController(text: '0');

String _selectedMonth = 'November 2026';
String _paymentStatus = 'Unpaid';
String _filterStatus = 'All';
String _searchQuery = '';
bool _isGenerating = false;

Future<void> _fetchStudentByRoll() async {
String rollId = _rollSearchController.text.trim().replaceAll('/', '-');
if (rollId.isEmpty) return;

try {
var doc = await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('students')
.doc(rollId)
.get();

if (doc.exists && doc.data() != null) {
var data = doc.data()!;
setState(() {
_studentNameController.text = data['student_name'] ?? '';
_classController.text = '${data['class'] ?? ''} ${data['section'] ?? ''}'.trim();
});
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Student Record Found!'), backgroundColor: Color(0xFF00B050)),
);
}
} else {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Is Roll ID ka koi student nahi mila. Naam khud likh lein.'), backgroundColor: Colors.orange),
);
}
}
} catch (e) {
// Ignore network hiccup
}
}
Future<void> _generateFeeChallan() async {
if (_rollSearchController.text.trim().isEmpty ||
_studentNameController.text.trim().isEmpty ||
_tuitionFeeController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Roll ID, Student Name aur Tuition Fee likhna zaroori hai!'), backgroundColor: Colors.redAccent),
);
return;
}

setState(() { _isGenerating = true; });
String rollId = _rollSearchController.text.trim().replaceAll('/', '-');

try {
// 1. DUPLICATE CHALLAN CHECK (Same Roll ID + Same Month)
var existing = await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('fee_challans')
.where('roll_number', isEqualTo: rollId)
.where('fee_month', isEqualTo: _selectedMonth)
.get();

if (existing.docs.isNotEmpty) {
if (mounted) {
setState(() { _isGenerating = false; });
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Warning: Roll ID $rollId ka $_selectedMonth ka challan pehle se bana hua hai!'),
backgroundColor: Colors.redAccent,
duration: const Duration(seconds: 5),
),
);
}
return;
}

double tuition = double.tryParse(_tuitionFeeController.text.trim()) ?? 0;
double other = double.tryParse(_otherChargesController.text.trim()) ?? 0;
double discount = double.tryParse(_discountController.text.trim()) ?? 0;
double totalAmount = (tuition + other) - discount;
if (totalAmount < 0) totalAmount = 0;

String challanId = 'CH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

final Map<String, dynamic> challanData = {
'challan_id': challanId,
'roll_number': rollId,
'student_name': _studentNameController.text.trim(),
'class_name': _classController.text.trim(),
'fee_month': _selectedMonth,
'tuition_fee': tuition,
'other_charges': other,
'discount': discount,
'total_amount': totalAmount,
'status': _paymentStatus,
'paid_date': _paymentStatus == 'Paid' ? DateTime.now().toString().split(' ')[0] : 'Pending',
'created_at': DateTime.now().toString(),
};

await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('fee_challans')
.doc(challanId)
.set(challanData);

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Challan $challanId Generated (Net: $totalAmount PKR)!'), backgroundColor: const Color(0xFF00B050)),
);
_rollSearchController.clear();
_studentNameController.clear();
_classController.clear();
_tuitionFeeController.clear();
_otherChargesController.text = '0';
_discountController.text = '0';
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
);
}
} finally {
if (mounted) setState(() { _isGenerating = false; });
}
}

Future<void> _markAsPaid(String docId, String studentName) async {
await FirebaseFirestore.instance
.collection('schools')
.doc(currentActiveSchoolId)
.collection('fee_challans')
.doc(docId)
.update({
'status': 'Paid',
'paid_date': DateTime.now().toString().split(' ')[0],
});

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('$studentName ki fee Paid mark ho gayi!'), backgroundColor: const Color(0xFF00B050)),
);
}
}

Future<void> _deleteChallan(String docId, String challanId) async {
bool confirm = await showDialog(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('Delete Challan'),
content: Text('Kya aap waqai Challan "$challanId" ko delete karna chahte hain?'),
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
.collection('fee_challans')
.doc(docId)
.delete();

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Challan $challanId deleted!'), backgroundColor: Colors.redAccent),
);
}
}
}
void _showChallanVoucherDialog(Map<String, dynamic> data) {
showDialog(
context: context,
builder: (ctx) => AlertDialog(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
title: Row(
children: [
const Icon(Icons.receipt_long, color: Color(0xFF0052CC)),
const SizedBox(width: 8),
Text('Fee Voucher (${data['challan_id']})'),
],
),
content: SizedBox(
width: 400,
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Divider(),
Text('Student Name: ${data['student_name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
const SizedBox(height: 6),
Text('Roll ID: ${data['roll_number']}  |  Class: ${data['class_name']}'),
Text('Billing Month: ${data['fee_month']}'),
const Divider(height: 24),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Tuition Fee:'), Text('PKR ${data['tuition_fee']}')]),
const SizedBox(height: 6),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Transport / Other:'), Text('PKR ${data['other_charges']}')]),
const SizedBox(height: 6),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Discount / Concession:', style: TextStyle(color: Colors.green)), Text('- PKR ${data['discount'] ?? 0}', style: const TextStyle(color: Colors.green))]),
const Divider(height: 20),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const Text('Net Payable:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
Text('PKR ${data['total_amount']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0052CC))),
],
),
const SizedBox(height: 12),
Text('Payment Status: ${data['status']} (${data['paid_date']})', style: TextStyle(fontWeight: FontWeight.bold, color: data['status'] == 'Paid' ? const Color(0xFF00B050) : Colors.redAccent)),
],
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
return Scaffold(
backgroundColor: const Color(0xFFF1F5F9),
appBar: AppBar(
title: const Text('Fee & Finance Management Hub'),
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
const Text('Generate New Fee Challan / Collect Fee', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0B192C))),
const SizedBox(height: 16),
Row(
children: [
Expanded(
flex: 2,
child: TextField(
controller: _rollSearchController,
decoration: InputDecoration(
labelText: 'Roll ID',
border: const OutlineInputBorder(),
suffixIcon: IconButton(
tooltip: 'Fetch Student',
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
child: TextField(controller: _classController, decoration: const InputDecoration(labelText: 'Class (e.g. 9-A)', border: OutlineInputBorder())),
),
const SizedBox(width: 12),
Expanded(
flex: 2,
child: DropdownButtonFormField<String>(
value: _selectedMonth,
decoration: const InputDecoration(labelText: 'Month', border: OutlineInputBorder()),
items: ['September 2026', 'October 2026', 'November 2026', 'December 2026', 'January 2027']
.map((m) => DropdownMenuItem(value: m, child: Text(m)))
.toList(),
onChanged: (v) => setState(() => _selectedMonth = v!),
),
),
],
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: TextField(controller: _tuitionFeeController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tuition Fee (PKR)', border: OutlineInputBorder())),
),
const SizedBox(width: 12),
Expanded(
child: TextField(controller: _otherChargesController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Transport / Other (PKR)', border: OutlineInputBorder())),
),
const SizedBox(width: 12),
Expanded(
child: TextField(controller: _discountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount / Concession (PKR)', border: OutlineInputBorder())),
),
const SizedBox(width: 12),
Expanded(
child: DropdownButtonFormField<String>(
value: _paymentStatus,
decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
items: ['Unpaid', 'Paid'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
onChanged: (v) => setState(() => _paymentStatus = v!),
),
),
const SizedBox(width: 16),
SizedBox(
height: 52,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20)),
onPressed: _isGenerating ? null : _generateFeeChallan,
icon: const Icon(Icons.add_card),
label: Text(_isGenerating ? 'Saving...' : 'Generate Challan', style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
),
],
),
),
const SizedBox(height: 20),
  Row(
    children: [
      Expanded(
        flex: 3,
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search Challan by Student Name, Roll ID, or Challan ID...',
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
          value: _filterStatus,
          decoration: InputDecoration(
            labelText: 'Filter List',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: ['All', 'Paid', 'Unpaid']
              .map((s) => DropdownMenuItem(value: s, child: Text(s == 'Unpaid' ? 'Unpaid (Defaulters)' : s)))
              .toList(),
          onChanged: (val) => setState(() => _filterStatus = val!),
        ),
      ),
    ],
  ),
  const SizedBox(height: 16),
  Expanded(
    child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('schools')
          .doc(currentActiveSchoolId)
          .collection('fee_challans')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Abhi tak koi Fee Challan generate nahi hua.', style: TextStyle(color: Colors.grey, fontSize: 16)));
        }

        double totalPaid = 0;
        double totalPending = 0;

        for (var doc in snapshot.data!.docs) {
          var d = doc.data() as Map<String, dynamic>;
          double amt = (d['total_amount'] ?? 0).toDouble();
          if (d['status'] == 'Paid') {
            totalPaid += amt;
          } else {
            totalPending += amt;
          }
        }

        var filteredDocs = snapshot.data!.docs.where((doc) {
          var d = doc.data() as Map<String, dynamic>;
          String name = (d['student_name'] ?? '').toString().toLowerCase();
          String roll = (d['roll_number'] ?? '').toString().toLowerCase();
          String cId = (d['challan_id'] ?? '').toString().toLowerCase();
          String st = (d['status'] ?? 'Unpaid').toString();

          bool matchSearch = name.contains(_searchQuery) || roll.contains(_searchQuery) || cId.contains(_searchQuery);
          bool matchFilter = _filterStatus == 'All' || st == _filterStatus;
          return matchSearch && matchFilter;
        }).toList();

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: const Color(0xFF0B192C), borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Total Collected (Paid): PKR ${totalPaid.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('Pending Dues (Defaulters): PKR ${totalPending.toStringAsFixed(0)}', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  var doc = filteredDocs[index];
                  var data = doc.data() as Map<String, dynamic>;
                  bool isPaid = data['status'] == 'Paid';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isPaid ? const Color(0xFF00B050).withOpacity(0.15) : Colors.redAccent.withOpacity(0.15),
                        child: Icon(isPaid ? Icons.check_circle : Icons.pending_actions, color: isPaid ? const Color(0xFF00B050) : Colors.redAccent),
                      ),
                      title: Text('${data['student_name']} (Roll: ${data['roll_number']}) • ${data['fee_month']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Challan: ${data['challan_id']} | Class: ${data['class_name']} | Net: PKR ${data['total_amount']} (Disc: ${data['discount'] ?? 0})'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isPaid)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B050), foregroundColor: Colors.white),
                              onPressed: () => _markAsPaid(doc.id, data['student_name'] ?? 'Student'),
                              child: const Text('Mark Paid'),
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'View Challan Receipt',
                            icon: const Icon(Icons.receipt, color: Color(0xFF0052CC)),
                            onPressed: () => _showChallanVoucherDialog(data),
                          ),
                          IconButton(
                            tooltip: 'Delete Challan',
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => _deleteChallan(doc.id, data['challan_id'] ?? doc.id),
                          ),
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
),
);
}
}
