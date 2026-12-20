import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'main.dart';

class FeeReportsScreen extends StatefulWidget {
  const FeeReportsScreen({super.key});

  @override
  State<FeeReportsScreen> createState() => _FeeReportsScreenState();
}

class _FeeReportsScreenState extends State<FeeReportsScreen> {
String _selectedMonth = 'All Months';
String _selectedStatus = 'All';

void _exportToExcelCSV(List<QueryDocumentSnapshot> docs, double totalBilled, double totalCollected, double totalPending) {
List<String> rows = [];

// Excel Header Row
rows.add('Challan ID,Roll Number,Student Name,Class,Billing Month,Tuition Fee,Other Charges,Discount,Net Amount,Status,Paid Date');

// Data Rows
for (var doc in docs) {
var d = doc.data() as Map<String, dynamic>;
String cId = (d['challan_id'] ?? '').toString().replaceAll(',', ' ');
String roll = (d['roll_number'] ?? '').toString().replaceAll(',', ' ');
String name = (d['student_name'] ?? '').toString().replaceAll(',', ' ');
String cls = (d['class_name'] ?? '').toString().replaceAll(',', ' ');
String month = (d['fee_month'] ?? '').toString().replaceAll(',', ' ');
String tuition = (d['tuition_fee'] ?? 0).toString();
String other = (d['other_charges'] ?? 0).toString();
String disc = (d['discount'] ?? 0).toString();
String net = (d['total_amount'] ?? 0).toString();
String status = (d['status'] ?? 'Unpaid').toString();
String paidDate = (d['paid_date'] ?? 'Pending').toString().replaceAll(',', ' ');

rows.add('$cId,$roll,$name,$cls,$month,$tuition,$other,$disc,$net,$status,$paidDate');
}

// Blank Row & Balance Tally Summary at Bottom of Excel
rows.add('');
rows.add(',,,,,,,TOTAL BILLED AMOUNT (PKR):,$totalBilled,,');
rows.add(',,,,,,,TOTAL COLLECTED / JAMA (PKR):,$totalCollected,,');
rows.add(',,,,,,,TOTAL PENDING / BAQI (PKR):,$totalPending,,');

String csvContent = rows.join('\n');
final bytes = utf8.encode(csvContent);
final blob = html.Blob([bytes], 'text/csv;charset=utf-8;');
final url = html.Url.createObjectUrlFromBlob(blob);

final anchor = html.AnchorElement(href: url)
..setAttribute('download', 'SchoolNex_Fee_Report_${_selectedMonth.replaceAll(' ', '_')}.csv')
..click();

html.Url.revokeObjectUrl(url);

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Excel Report (.csv) Download Ho Gayi Hai! Downloads folder check karein.'),
backgroundColor: Color(0xFF00B050),
),
);
}
Widget _buildBalanceCard(String title, String amount, Color color, IconData icon) {
return Expanded(
child: Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: color.withOpacity(0.3), width: 1.5),
),
child: Row(
children: [
CircleAvatar(
radius: 24,
backgroundColor: color.withOpacity(0.12),
child: Icon(icon, color: color, size: 26),
),
const SizedBox(width: 16),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(title, style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
const SizedBox(height: 6),
Text(amount, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
],
),
),
],
),
),
);
}
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF1F5F9),
    appBar: AppBar(
      title: const Text('Fee Reconciliation & Financial Reports'),
      backgroundColor: const Color(0xFF0052CC),
      foregroundColor: Colors.white,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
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
            return const Center(child: Text('Abhi tak koi fee record maujood nahi hai.', style: TextStyle(fontSize: 16, color: Colors.grey)));
          }

          var filteredDocs = snapshot.data!.docs.where((doc) {
            var d = doc.data() as Map<String, dynamic>;
            String month = (d['fee_month'] ?? '').toString();
            String status = (d['status'] ?? 'Unpaid').toString();

            bool matchMonth = _selectedMonth == 'All Months' || month == _selectedMonth;
            bool matchStatus = _selectedStatus == 'All' || status == _selectedStatus;
            return matchMonth && matchStatus;
          }).toList();

          double totalBilled = 0;
          double totalCollected = 0;
          double totalPending = 0;

          for (var doc in filteredDocs) {
            var d = doc.data() as Map<String, dynamic>;
            double amt = (d['total_amount'] ?? 0).toDouble();
            totalBilled += amt;
            if (d['status'] == 'Paid') {
              totalCollected += amt;
            } else {
              totalPending += amt;
            }
          }

          double recoveryPercent = totalBilled > 0 ? (totalCollected / totalBilled) * 100 : 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Filter & Excel Export Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedMonth,
                        decoration: const InputDecoration(labelText: 'Select Billing Month', border: OutlineInputBorder()),
                        items: ['All Months', 'September 2026', 'October 2026', 'November 2026', 'December 2026', 'January 2027']
                            .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (val) => setState(() => _selectedMonth = val!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(labelText: 'Payment Filter', border: OutlineInputBorder()),
                        items: ['All', 'Paid', 'Unpaid']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s == 'Paid' ? 'Collected (Paid)' : (s == 'Unpaid' ? 'Pending (Unpaid)' : 'All Records'))))
                            .toList(),
                        onChanged: (val) => setState(() => _selectedStatus = val!),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D6F42), // Excel Green Color
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _exportToExcelCSV(filteredDocs, totalBilled, totalCollected, totalPending),
                        icon: const Icon(Icons.table_view),
                        label: const Text('Export to Excel (.csv)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4 Live Balance Tally Cards
              Row(
                children: [
                  _buildBalanceCard('Total Billed Amount', 'PKR ${totalBilled.toStringAsFixed(0)}', const Color(0xFF0052CC), Icons.receipt_long),
                  const SizedBox(width: 16),
                  _buildBalanceCard('Total Jama (Collected)', 'PKR ${totalCollected.toStringAsFixed(0)}', const Color(0xFF00B050), Icons.check_circle_outline),
                  const SizedBox(width: 16),
                  _buildBalanceCard('Total Pending (Baqi)', 'PKR ${totalPending.toStringAsFixed(0)}', Colors.redAccent, Icons.pending_actions),
                  const SizedBox(width: 16),
                  _buildBalanceCard('Recovery Ratio', '${recoveryPercent.toStringAsFixed(1)}%', Colors.purple, Icons.pie_chart_outline),
                ],
              ),
              const SizedBox(height: 20),

              // Detailed Balance Sheet Table
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: SingleChildScrollView(
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                      columns: const [
                        DataColumn(label: Text('Challan ID', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Roll No', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Student Name', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Class', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Month', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Net Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Paid Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: filteredDocs.map((doc) {
                        var d = doc.data() as Map<String, dynamic>;
                        bool isPaid = d['status'] == 'Paid';
                        return DataRow(cells: [
                          DataCell(Text('${d['challan_id'] ?? ''}')),
                          DataCell(Text('${d['roll_number'] ?? ''}')),
                          DataCell(Text('${d['student_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text('${d['class_name'] ?? ''}')),
                          DataCell(Text('${d['fee_month'] ?? ''}')),
                          DataCell(Text('PKR ${d['total_amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isPaid ? const Color(0xFF00B050).withOpacity(0.15) : Colors.redAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isPaid ? 'PAID' : 'PENDING',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isPaid ? const Color(0xFF00B050) : Colors.redAccent),
                              ),
                            ),
                          ),
                          DataCell(Text('${d['paid_date'] ?? 'Pending'}')),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
}
