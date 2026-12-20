import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';

class SuperAdminPortalScreen extends StatefulWidget {
  const SuperAdminPortalScreen({super.key});
  @override
  State<SuperAdminPortalScreen> createState() => _SuperAdminPortalScreenState();
}

class _SuperAdminPortalScreenState extends State<SuperAdminPortalScreen> {
  final _superFormKey = GlobalKey<FormState>();
  final _schoolNameController = TextEditingController();
  final _schoolBranchController = TextEditingController();
  final _schoolEmailController = TextEditingController();
  final _schoolPhoneController = TextEditingController();
  bool _isRegistering = false;

  void _registerNewSchoolTenant() {
    if (!_superFormKey.currentState!.validate()) return;
    setState(() { _isRegistering = true; });

    String uniqueSchoolId = "school_" + DateTime.now().millisecondsSinceEpoch.toString();

    final Map<String, dynamic> tenantData = {
      'school_id': uniqueSchoolId,
      'school_name': _schoolNameController.text.trim(),
      'branch_location': _schoolBranchController.text.trim(),
      'admin_email': _schoolEmailController.text.trim(),
      'contact_number': _schoolPhoneController.text.trim(),
      'system_status': 'Active',
      'created_at': DateTime.now().toString(),
    };

    FirebaseFirestore.instance
        .collection('registered_schools')
        .doc(uniqueSchoolId)
        .set(tenantData);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New Campus Deployed successfully!'), backgroundColor: Color(0xFF00B050)),
    );

    _schoolNameController.clear(); _schoolBranchController.clear();
    _schoolEmailController.clear(); _schoolPhoneController.clear();
    setState(() { _isRegistering = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          Container(
            width: 380, color: const Color(0xFF0B192C), padding: const EdgeInsets.all(32),
            child: Form(key: _superFormKey,
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.hub, color: Color(0xFF0052CC), size: 48),
                    const SizedBox(height: 16),
                    const Text('SchoolNex SaaS Master', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text('Centralized Network Provisioning Desk.', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    const Divider(height: 40, color: Colors.white24),
                    TextFormField(controller: _schoolNameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'School Name', labelStyle: TextStyle(color: Colors.grey))),
                    const SizedBox(height: 16),
                    TextFormField(controller: _schoolBranchController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Branch Location', labelStyle: TextStyle(color: Colors.grey))),
                    const SizedBox(height: 16),
                    TextFormField(controller: _schoolEmailController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Admin Email', labelStyle: TextStyle(color: Colors.grey))),
                    const SizedBox(height: 16),
                    TextFormField(controller: _schoolPhoneController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Helpline Number', labelStyle: TextStyle(color: Colors.grey))),
                    const SizedBox(height: 40),
                    _isRegistering ? const Center(child: CircularProgressIndicator())
                        : SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC), foregroundColor: Colors.white), onPressed: _registerNewSchoolTenant, child: const Text('DEPLOY CAMPUS NODE'))),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(padding: const EdgeInsets.all(32.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active School Networks', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const Text('Click any deployed campus card below to log straight into its separate database environment.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 24),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('registered_schools').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) return const Center(child: Text('Error'));
                        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No campus detected.'));

                        return GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.3),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, idx) {
                            final data = snapshot.data!.docs[idx].data() as Map<String, dynamic>;
                            return Card(color: Colors.white,
                              child: InkWell(
                                onTap: () {
                                  // LOCKED CONTEXT: Storing unique school ID into variable to separate student records!
                                  currentActiveSchoolId = data['school_id'] ?? 'global_main';
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminDashboard()));
                                },
                                child: Padding(padding: const EdgeInsets.all(20.0),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Icon(Icons.domain, color: Color(0xFF0052CC)),
                                          Chip(label: Text(data['system_status'] ?? 'Active', style: const TextStyle(fontSize: 10)))
                                        ],
                                      ),
                                      Column(crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(data['school_name'] ?? 'Campus', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                          Text("Branch: ${data['branch_location'] ?? 'N/A'}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                      Text("SaaS ID: ${data['school_id'] ?? 'N/A'}", style: const TextStyle(color: Colors.blueGrey, fontSize: 10)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
