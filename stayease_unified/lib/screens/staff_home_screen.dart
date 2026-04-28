import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import 'staff_modules/staff_dashboard.dart';
import 'staff_modules/booking_management.dart';
import 'staff_modules/housekeeping_management.dart';
import 'staff_modules/service_management.dart';
import 'staff_modules/emergency_panel.dart';

class StaffHomeScreen extends StatefulWidget {
  final String staffName;
  final String staffRole;
  
  const StaffHomeScreen({super.key, required this.staffName, required this.staffRole});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const StaffDashboard(),
      const BookingManagement(),
      const HousekeepingManagement(),
      const ServiceManagement(),
      const EmergencyPanel(),
    ];
    
    // Auto-select starting tab based on role
    if (widget.staffRole == 'Housekeeping') {
      _currentIndex = 2; // Jump to housekeeping
    } else if (widget.staffRole == 'Reception') {
      _currentIndex = 1; // Jump to booking/reception
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isStaffLoggedIn');
    await prefs.remove('staffUsername');
    await prefs.remove('staffName');
    await prefs.remove('staffRole');
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgPage,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hotel Manager',
                style: GoogleFonts.playfairDisplay(
                    color: kNavy, fontWeight: FontWeight.bold, fontSize: 22)),
            Text('${widget.staffRole} - ${widget.staffName}',
                style: GoogleFonts.lato(color: kTextMid, fontSize: 13)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _logout,
            tooltip: 'Logout',
          )
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: kGold,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.book_online_rounded), label: 'Reception'),
          BottomNavigationBarItem(icon: Icon(Icons.cleaning_services_rounded), label: 'Cleaning'),
          BottomNavigationBarItem(icon: Icon(Icons.room_service_rounded), label: 'Service'),
          BottomNavigationBarItem(icon: Icon(Icons.warning_amber_rounded), label: 'SOS'),
        ],
      ),
    );
  }
}
