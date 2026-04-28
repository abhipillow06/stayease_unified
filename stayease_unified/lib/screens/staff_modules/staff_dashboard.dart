import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';

class StaffDashboard extends StatelessWidget {
  const StaffDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Good shift!', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: kNavy)),
          const SizedBox(height: 20),
          
          // SOS Stream
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('emergency_alerts').where('status', isNotEqualTo: 'resolved').snapshots(),
            builder: (context, snapshot) {
              final alerts = snapshot.data?.docs ?? [];
              if (alerts.isEmpty) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 30),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ACTIVE EMERGENCY', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${alerts.length} alert(s) require immediate attention!', style: GoogleFonts.lato(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            children: [
              _buildStreamCard(
                title: 'Available Rooms',
                stream: FirebaseFirestore.instance.collection('rooms').where('status', isEqualTo: 'Available').snapshots(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              _buildStreamCard(
                title: 'Occupied Rooms',
                stream: FirebaseFirestore.instance.collection('rooms').where('status', isEqualTo: 'Occupied').snapshots(),
                icon: Icons.bed,
                color: Colors.orangeAccent,
              ),
              _buildStreamCard(
                title: 'Dirty Rooms',
                stream: FirebaseFirestore.instance.collection('rooms').where('cleaningStatus', isEqualTo: 'Dirty').snapshots(),
                icon: Icons.cleaning_services,
                color: Colors.redAccent,
              ),
              _buildStreamCard(
                title: 'Pending Orders',
                stream: FirebaseFirestore.instance.collection('staff_notifications').where('status', isEqualTo: 'pending').snapshots(),
                icon: Icons.room_service,
                color: kTeal,
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStreamCard({required String title, required Stream<QuerySnapshot> stream, required IconData icon, required Color color}) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final count = docs.length;
        
        return GestureDetector(
          onTap: () => _showDetailsSheet(context, title, docs, color),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 30, color: color),
                const SizedBox(height: 10),
                Text(count.toString(), style: GoogleFonts.lato(fontSize: 28, fontWeight: FontWeight.bold, color: kNavy)),
                const SizedBox(height: 5),
                Text(title, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 12, color: kTextMid)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDetailsSheet(BuildContext context, String title, List<QueryDocumentSnapshot> docs, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: docs.isEmpty ? const Center(child: Text('No records found.')) : ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    String details = '';
                    String mainTitle = 'Room ${docs[index].id}';
                    
                    if (title == 'Occupied Rooms') {
                       final fn = data['firstName'] ?? '';
                       final ln = data['lastName'] ?? '';
                       final age = data['age']?.toString() ?? '';
                       details = 'Guest: $fn $ln (Age: $age)';
                    } else if (title.contains('Orders')) {
                       mainTitle = 'Room ${data['roomNumber'] ?? 'Unknown'}';
                       final type = data['type'] == 'food' ? 'Food Order' : 'Service Request';
                       final items = data['items'] as List<dynamic>? ?? [];
                       String itemPreview = items.map((i) => i is Map ? '${i['count']}x ${i['name']}' : i.toString()).join(', ');
                       if (itemPreview.length > 50) itemPreview = '${itemPreview.substring(0, 47)}...';
                       if (itemPreview.isEmpty) itemPreview = data['customRequest'] ?? 'No specific items';
                       
                       details = '$type: $itemPreview';
                    } else if (title == 'Dirty Rooms') {
                       details = 'Needs Cleaning';
                    } else {
                       details = 'Status: ${data['status'] ?? 'Available'}';
                    }

                    Widget? trailingWidget;
                    if (title.contains('Orders')) {
                      trailingWidget = IconButton(
                        icon: const Icon(Icons.check_circle, color: Colors.green),
                        tooltip: 'Mark Completed/Delivered',
                        onPressed: () {
                          FirebaseFirestore.instance.collection('staff_notifications').doc(docs[index].id).update({'status': 'completed'});
                          Navigator.pop(context);
                        },
                      );
                    } else if (title == 'Dirty Rooms') {
                      trailingWidget = IconButton(
                        icon: const Icon(Icons.cleaning_services, color: Colors.orange),
                        tooltip: 'Start Cleaning',
                        onPressed: () {
                          FirebaseFirestore.instance.collection('rooms').doc(docs[index].id).update({'cleaningStatus': 'Cleaning'});
                          Navigator.pop(context);
                        },
                      );
                    } else if (title == 'Occupied Rooms') {
                      trailingWidget = IconButton(
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                        tooltip: 'Check Out',
                        onPressed: () {
                          FirebaseFirestore.instance.collection('rooms').doc(docs[index].id).update({
                            'status': 'Available',
                            'firstName': FieldValue.delete(),
                            'lastName': FieldValue.delete(),
                            'age': FieldValue.delete(),
                            'cleaningStatus': 'Dirty'
                          });
                          Navigator.pop(context);
                        },
                      );
                    }

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(Icons.info_outline, color: color, size: 20)),
                      title: Text(mainTitle, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kNavy)),
                      subtitle: Text(details, style: GoogleFonts.lato(color: kTextMid)),
                      trailing: trailingWidget,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }
}
