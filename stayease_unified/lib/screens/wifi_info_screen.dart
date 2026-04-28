import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';

class WiFiInfoScreen extends StatelessWidget {
  const WiFiInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('WiFi Access',
            style: GoogleFonts.playfairDisplay(
                color: kNavy, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: kNavy),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(28, 40, 28, 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kPurple.withOpacity(0.07),
              ),
              child: const Icon(Icons.wifi_rounded,
                  color: kPurple, size: 52),
            ),
            const SizedBox(height: 24),

            Text('Hotel WiFi',
                style: GoogleFonts.playfairDisplay(
                    color: kNavy,
                    fontSize: 26,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to view your\nWiFi credentials for this stay.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                  color: Colors.grey[400], fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 48),

            // ── WiFi Details Button ──
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPurple,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.wifi_password_rounded,
                    color: Colors.white, size: 20),
                label: Text('View WiFi Details',
                    style: GoogleFonts.lato(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                onPressed: () async {
                  // Show loading dialog while fetching live data
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator(color: kPurple)),
                  );

                  final prefs = await SharedPreferences.getInstance();
                  final roomNumber = prefs.getString('roomNumber');
                  
                  String ssid = 'Not Available';
                  String pass = 'Not Available';

                  try {
                    if (roomNumber != null && FirebaseFirestore.instance.app != null) {
                      final doc = await FirebaseFirestore.instance.collection('rooms').doc(roomNumber).get();
                      if (doc.exists) {
                        final data = doc.data() as Map<String, dynamic>;
                        ssid = data['wifiName']?.toString() ?? ssid;
                        pass = data['wifiPass']?.toString() ?? pass;
                        
                        // Update cached local data too
                        final oldDataStr = prefs.getString('roomData');
                        if (oldDataStr != null) {
                          final oldData = jsonDecode(oldDataStr);
                          oldData['wifiName'] = ssid;
                          oldData['wifiPass'] = pass;
                          await prefs.setString('roomData', jsonEncode(oldData));
                        }
                      }
                    }
                  } catch (e) {
                    debugPrint('Error fetching live wifi data: $e');
                    // Fallback to cached data if offline
                    final roomDataStr = prefs.getString('roomData');
                    if (roomDataStr != null) {
                      try {
                        final parsed = jsonDecode(roomDataStr);
                        ssid = parsed['wifiName']?.toString() ?? ssid;
                        pass = parsed['wifiPass']?.toString() ?? pass;
                      } catch (_) {}
                    }
                  }

                  if (context.mounted) {
                    Navigator.pop(context); // Dismiss loading dialog
                  }

                  if (context.mounted) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: Row(
                          children: [
                            const Icon(Icons.wifi, color: kPurple),
                            const SizedBox(width: 10),
                            Text('Network Details', style: GoogleFonts.playfairDisplay(color: kNavy, fontWeight: FontWeight.bold, fontSize: 20)),
                          ],
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Network (SSID)', style: GoogleFonts.lato(color: Colors.grey, fontSize: 12)),
                            Text(ssid, style: GoogleFonts.lato(color: kNavy, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 16),
                            Text('Password', style: GoogleFonts.lato(color: Colors.grey, fontSize: 12)),
                            Text(pass, style: GoogleFonts.lato(color: kNavy, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close', style: TextStyle(color: kPurple)),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
            ),

            const SizedBox(height: 16),

            Text('Complimentary WiFi for all guests',
                style: GoogleFonts.lato(
                    color: Colors.grey[300], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}