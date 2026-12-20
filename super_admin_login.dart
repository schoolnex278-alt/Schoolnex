import 'package:flutter/material.dart';
import 'super_admin_portal.dart';

class SuperAdminLoginScreen extends StatefulWidget {
  const SuperAdminLoginScreen({super.key});

  @override
  State<SuperAdminLoginScreen> createState() => _SuperAdminLoginScreenState();
}

class _SuperAdminLoginScreenState extends State<SuperAdminLoginScreen> {
  final _superLoginKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // Master Secret Credentials for Deployed Network Control
  final String _masterEmail = "superadmin@schoolnex.com";
  final String _masterPassword = "master786";

  // Dynamic Console Credentials
  final String _dynamicEmail = "admin@schoolnex.com";
  final String _dynamicPassword = "123456";

  void _loginSuperAdmin() async {
    if (!_superLoginKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });

    // 1. Static Master Check
    if (_emailController.text.trim() == _masterEmail &&
        _passwordController.text.trim() == _masterPassword) {
      setState(() { _isLoading = false; });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SuperAdminPortalScreen()),
      );
      return;
    }

    // 2. Dynamic Verification Bypass (API Key Failure Correction)
    if (_emailController.text.trim() == _dynamicEmail &&
        _passwordController.text.trim() == _dynamicPassword) {
      setState(() { _isLoading = false; });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SuperAdminPortalScreen()),
      );
      return;
    } else {
      setState(() { _isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Login Failed: Invalid credentials or verification error."),
            backgroundColor: Colors.red
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
            ),
            child: Form(
              key: _superLoginKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, size: 64, color: Color(0xFF0052CC)),
                  const SizedBox(height: 16),
                  const Text(
                    'SchoolNex Security Portal',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Security Email', border: OutlineInputBorder()),
                    validator: (val) => val!.isEmpty ? 'Enter email' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Master Key / Password', border: OutlineInputBorder()),
                    validator: (val) => val!.isEmpty ? 'Enter password' : null,
                  ),
                  const SizedBox(height: 24),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loginSuperAdmin,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC)),
                      child: const Text('Authenticate Security', style: TextStyle(color: Colors.white)),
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
