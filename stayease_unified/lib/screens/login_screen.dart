import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _glowState = false;
  Timer? _glowTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    _glowTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (mounted) setState(() => _glowState = !_glowState);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _glowTimer?.cancel();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final identifier = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      _showSnack(
        'Please enter Username/Room No. and Password',
        Colors.redAccent,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Check if firebase is actually configured and ready
      if (FirebaseFirestore.instance.app == null) {
        throw Exception("Firebase is not initialized.");
      }

      // 1. Check for hardcoded admin first
      if (identifier == 'admin' && password == 'admin123') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isStaffLoggedIn', true);
        await prefs.setString('staffUsername', 'admin');
        await prefs.setString('staffName', 'Admin User');
        await prefs.setString('staffRole', 'Manager');
        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.pushReplacementNamed(
            context,
            '/staff_home',
            arguments: {'staffName': 'Admin User', 'staffRole': 'Manager'},
          );
        }
        return;
      }

      // 2. Check staff collection
      final staffDoc = await FirebaseFirestore.instance
          .collection('staff')
          .doc(identifier)
          .get();
      if (staffDoc.exists) {
        final data = staffDoc.data() as Map<String, dynamic>;
        if (data['password'] == password) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isStaffLoggedIn', true);
          await prefs.setString('staffUsername', identifier);
          await prefs.setString('staffName', data['name'] ?? 'Staff Member');
          await prefs.setString('staffRole', data['role'] ?? 'General');
          if (mounted) {
            setState(() => _isLoading = false);
            Navigator.pushReplacementNamed(
              context,
              '/staff_home',
              arguments: {
                'staffName': data['name'] ?? 'Staff Member',
                'staffRole': data['role'] ?? 'General',
              },
            );
          }
          return;
        }
      }

      // 3. Check rooms collection
      final roomDoc = await FirebaseFirestore.instance
          .collection('rooms')
          .doc(identifier)
          .get();
      if (roomDoc.exists) {
        final data = roomDoc.data() as Map<String, dynamic>;
        if (data['password'] == password) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('userName', 'Room $identifier');
          await prefs.setString('roomNumber', identifier);
          await prefs.setString('roomData', jsonEncode(data));

          if (mounted) {
            setState(() => _isLoading = false);
            Navigator.pushReplacementNamed(
              context,
              '/home',
              arguments: {'userName': 'Room $identifier'},
            );
          }
          return;
        }
      }

      // If none match
      _showSnack('Incorrect credentials', Colors.redAccent);
      setState(() => _isLoading = false);
    } catch (e) {
      _showSnack(
        'Server error: $e. Please contact front desk.',
        Colors.redAccent,
      );
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhite,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48),
                  // Logo
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kNavy,
                        border: Border.all(color: kGold, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: kGold.withOpacity(0.28),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.domain, color: kGold, size: 44),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'StayEase',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      color: kNavy,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Your Smart Room Companion',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(
                      color: kTextMid,
                      fontSize: 13,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 44),

                  // Form card
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.065),
                          blurRadius: 28,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Welcome back',
                          style: GoogleFonts.playfairDisplay(
                            color: kNavy,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sign in to continue',
                          style: GoogleFonts.lato(
                            color: kTextMid,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _field(
                          controller: _usernameController,
                          label: 'Username or Room No.',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline_rounded,
                          obscure: _obscurePassword,
                          suffix: GestureDetector(
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            child: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: kTextMid,
                              size: 20,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => _showSnack(
                              'Please contact hotel staff for password recovery or assistance.',
                              Colors.grey,
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Forgot password?',
                              style: GoogleFonts.lato(
                                color: kNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Glowing login button
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 900),
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [kGold, kGoldDark],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: kGold.withOpacity(
                                  _glowState ? 0.5 : 0.15,
                                ),
                                blurRadius: _glowState ? 18 : 6,
                                spreadRadius: _glowState ? 2 : 0,
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _isLoading ? null : _handleLogin,
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: kNavy,
                                        ),
                                      )
                                    : Text(
                                        'LOGIN',
                                        style: GoogleFonts.lato(
                                          color: kNavy,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2.2,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  Center(
                    child: Text(
                      'Powered by StayEase Hotel System',
                      style: GoogleFonts.lato(color: kTextLight, fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.lato(color: kNavy, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.lato(color: kTextMid, fontSize: 13),
        prefixIcon: Icon(icon, color: kGold.withOpacity(0.85), size: 20),
        suffixIcon: suffix != null
            ? Padding(padding: const EdgeInsets.only(right: 10), child: suffix)
            : null,
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kGold, width: 1.6),
        ),
      ),
    );
  }
}
