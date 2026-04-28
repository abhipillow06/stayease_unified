import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';
import 'package:intl/intl.dart';

class EmergencyPanel extends StatefulWidget {
  const EmergencyPanel({super.key});

  @override
  State<EmergencyPanel> createState() => _EmergencyPanelState();
}

class _EmergencyPanelState extends State<EmergencyPanel> {
  
  Future<void> _updateAlertStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('emergency_alerts').doc(docId).update({
        'status': newStatus
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Alert updated to $newStatus.')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Emergency SOS Panel', 
                style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
              Text('Live alerts from guests', style: GoogleFonts.lato(fontSize: 12, color: kTextMid)),
            ]
          )
        ),
        // BROADCAST BUTTON
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Broadcast alert initiated')));
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFD32F2F), // Dark Red
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign, color: Colors.white, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BROADCAST HOTEL-WIDE ALERT', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Send emergency message to all guests', style: GoogleFonts.lato(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('emergency_alerts').where('status', isNotEqualTo: 'resolved').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text('Error loading alerts.'));
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.redAccent));

              final alerts = snapshot.data?.docs ?? [];
              
              if (alerts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.security, size: 60, color: Colors.green),
                      const SizedBox(height: 16),
                      Text("All Clear", style: GoogleFonts.lato(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                      Text('No active emergencies.', style: GoogleFonts.lato(fontSize: 14, color: kTextMid)),
                    ]
                  )
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: alerts.length,
                itemBuilder: (context, index) {
                  final alert = alerts[index];
                  final data = alert.data() as Map<String, dynamic>;
                  
                  final type = data['disasterType'] ?? 'Unknown';
                  final severity = data['severity'] ?? 'Unknown';
                  final roomNumber = data['roomNumber'] ?? 'Unknown';
                  final status = data['status'] ?? 'active'; // active, accepted, resolved
                  final timestamp = data['timestamp'] as Timestamp?;
                  
                  String timeStr = 'Just now';
                  if (timestamp != null) {
                    timeStr = DateFormat('hh:mm a').format(timestamp.toDate());
                  }

                  final bool isActive = status == 'active';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isActive ? Colors.redAccent.withOpacity(0.1) : Colors.orangeAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isActive ? Colors.redAccent : Colors.orangeAccent, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: isActive ? Colors.redAccent : Colors.orangeAccent, size: 28),
                                const SizedBox(width: 10),
                                Text(type, style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: kNavy)),
                              ],
                            ),
                            Text(timeStr, style: GoogleFonts.lato(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Room: $roomNumber', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: kNavy)),
                        Text('Severity: $severity', style: GoogleFonts.lato(fontSize: 14, color: kTextMid)),
                        if (data['mediaUrls'] != null && (data['mediaUrls'] as List).isNotEmpty) ...[
                           const SizedBox(height: 8),
                           Text('Attachments:', style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: kNavy)),
                           const SizedBox(height: 4),
                           Wrap(
                             spacing: 8,
                             runSpacing: 8,
                             children: (data['mediaUrls'] as List).map((url) {
                               return ClipRRect(
                                 borderRadius: BorderRadius.circular(8),
                                 child: Image.network(url as String, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 80, color: Colors.grey)),
                               );
                             }).toList(),
                           )
                        ],
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (isActive)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                onPressed: () => _updateAlertStatus(alert.id, 'accepted'),
                                child: const Text('Accept & Respond', style: TextStyle(color: Colors.white)),
                              ),
                            if (!isActive)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                onPressed: () => _updateAlertStatus(alert.id, 'resolved'),
                                child: const Text('Mark as Resolved', style: TextStyle(color: Colors.white)),
                              )
                          ],
                        )
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
