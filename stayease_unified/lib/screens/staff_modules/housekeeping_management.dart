import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';

class HousekeepingManagement extends StatelessWidget {
  const HousekeepingManagement({super.key});

  Future<void> _updateCleaningStatus(String roomId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('rooms').doc(roomId).update({
        'cleaningStatus': newStatus
      });
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Dirty': return Colors.redAccent;
      case 'Cleaning': return Colors.orangeAccent;
      case 'Ready': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Dirty': return Icons.warning_amber_rounded;
      case 'Cleaning': return Icons.cleaning_services_rounded;
      case 'Ready': return Icons.check_circle_outline_rounded;
      default: return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Housekeeping Tasks', 
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kNavy),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                 return const Center(child: Text('Error loading rooms.'));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                 return const Center(child: CircularProgressIndicator(color: kTeal));
              }

              final rooms = snapshot.data?.docs ?? [];
              
              // Sort so Dirty comes first, then Cleaning, then Ready
              rooms.sort((a, b) {
                 final aData = a.data() as Map<String, dynamic>;
                 final bData = b.data() as Map<String, dynamic>;
                 final aStat = aData['cleaningStatus'] ?? 'Ready';
                 final bStat = bData['cleaningStatus'] ?? 'Ready';
                 
                 const weights = {'Dirty': 0, 'Cleaning': 1, 'Ready': 2};
                 final aW = weights[aStat] ?? 3;
                 final bW = weights[bStat] ?? 3;
                 
                 if (aW == bW) {
                    int? numA = int.tryParse(a.id);
                    int? numB = int.tryParse(b.id);
                    if (numA != null && numB != null) return numA.compareTo(numB);
                    return a.id.compareTo(b.id);
                 }
                 return aW.compareTo(bW);
              });

              if (rooms.isEmpty) {
                 return const Center(child: Text('No rooms found.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: rooms.length,
                itemBuilder: (context, index) {
                  final room = rooms[index];
                  final data = room.data() as Map<String, dynamic>;
                  final status = data['cleaningStatus'] ?? 'Ready';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                         children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: _getStatusColor(status).withOpacity(0.15),
                                child: Icon(_getStatusIcon(status), color: _getStatusColor(status)),
                              ),
                              title: Text('Room ${room.id}', 
                                style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kNavy)
                              ),
                              subtitle: Text('Current: $status',
                                style: GoogleFonts.lato(color: _getStatusColor(status), fontWeight: FontWeight.bold)
                              ),
                            ),
                            const SizedBox(height: 8),
                            SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'Dirty', icon: Icon(Icons.warning, size: 16), label: Text('Dirty')),
                                ButtonSegment(value: 'Cleaning', icon: Icon(Icons.cleaning_services, size: 16), label: Text('Cleaning')),
                                ButtonSegment(value: 'Ready', icon: Icon(Icons.check, size: 16), label: Text('Ready')),
                              ],
                              selected: {status},
                              onSelectionChanged: (Set<String> newSelection) {
                                _updateCleaningStatus(room.id, newSelection.first);
                              },
                              style: ButtonStyle(
                                iconColor: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.selected)) return Colors.white;
                                  return kNavy;
                                }),
                                foregroundColor: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.selected)) return Colors.white;
                                  return kNavy; 
                                }),
                                backgroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
                                  if (states.contains(WidgetState.selected)) {
                                     return _getStatusColor(status);
                                  }
                                  return Colors.transparent;
                                }),
                              ),
                            )
                         ]
                      )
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
