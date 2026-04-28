import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';

class BookingManagement extends StatefulWidget {
  const BookingManagement({super.key});

  @override
  State<BookingManagement> createState() => _BookingManagementState();
}

class _BookingManagementState extends State<BookingManagement> {
  Future<void> _addRoom() async {
    final numCtrl = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add New Room', style: GoogleFonts.playfairDisplay(color: kNavy)),
        content: TextField(
          controller: numCtrl,
          decoration: const InputDecoration(labelText: 'Room Number (e.g. 101, 204B)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kTeal),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add Room', style: TextStyle(color: Colors.white)),
          )
        ],
      )
    );

    if (result == true && numCtrl.text.trim().isNotEmpty) {
      try {
        final roomId = numCtrl.text.trim().toUpperCase();
        // Check if exists
        final doc = await FirebaseFirestore.instance.collection('rooms').doc(roomId).get();
        if (doc.exists) {
           if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room already exists!')));
           return;
        }

        await FirebaseFirestore.instance.collection('rooms').doc(roomId).set({
          'status': 'Available',
          'cleaningStatus': 'Ready',
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room added successfully.')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _editRoom(String roomId, Map<String, dynamic> currentData) async {
    final fNameCtrl = TextEditingController(text: currentData['firstName'] ?? '');
    final lNameCtrl = TextEditingController(text: currentData['lastName'] ?? '');
    final ageCtrl = TextEditingController(text: currentData['age']?.toString() ?? '');
    String currentStatus = currentData['status'] ?? 'Available';
    String currentCleaning = currentData['cleaningStatus'] ?? 'Ready';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Edit Room $roomId', style: GoogleFonts.playfairDisplay(color: kNavy)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: currentStatus,
                      decoration: const InputDecoration(labelText: 'Room Status'),
                      items: ['Available', 'Occupied', 'Maintenance'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setStateDialog(() => currentStatus = val!),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: currentCleaning,
                      decoration: const InputDecoration(labelText: 'Cleaning Status'),
                      items: ['Ready', 'Cleaning', 'Dirty'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setStateDialog(() => currentCleaning = val!),
                    ),
                    if (currentStatus == 'Occupied') ...[
                      const SizedBox(height: 10),
                      TextField(controller: fNameCtrl, decoration: const InputDecoration(labelText: 'First Name')),
                      TextField(controller: lNameCtrl, decoration: const InputDecoration(labelText: 'Last Name')),
                      TextField(controller: ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')),
                    ]
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save Changes', style: TextStyle(color: kNavy)),
                )
              ],
            );
          }
        );
      }
    );

    if (result == true) {
      try {
        Map<String, dynamic> updates = {
          'status': currentStatus,
          'cleaningStatus': currentCleaning,
        };
        
        if (currentStatus == 'Occupied') {
          updates['firstName'] = fNameCtrl.text.trim();
          updates['lastName'] = lNameCtrl.text.trim();
          int? ageParsed = int.tryParse(ageCtrl.text.trim());
          if (ageParsed != null) {
            updates['age'] = ageParsed;
          }
        } else {
          updates['firstName'] = FieldValue.delete();
          updates['lastName'] = FieldValue.delete();
          updates['age'] = FieldValue.delete();
        }

        await FirebaseFirestore.instance.collection('rooms').doc(roomId).update(updates);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room updated.')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _deleteRoom(String roomId) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Room?'),
        content: Text('Are you sure you want to permanently delete Room $roomId?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          )
        ],
      )
    );

    if (result == true) {
      FirebaseFirestore.instance.collection('rooms').doc(roomId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reception & Booking', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kNavy)),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text('Add Room', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: kNavy),
                onPressed: _addRoom,
              )
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text('Error loading rooms.'));
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: kTeal));

              final rooms = snapshot.data?.docs ?? [];
              // Sort numerically if possible, otherwise alphabetically
              rooms.sort((a,b) {
                 int? numA = int.tryParse(a.id);
                 int? numB = int.tryParse(b.id);
                 if (numA != null && numB != null) return numA.compareTo(numB);
                 return a.id.compareTo(b.id);
              });
              
              if (rooms.isEmpty) return const Center(child: Text('No rooms found. Add some!'));

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: rooms.length,
                itemBuilder: (context, index) {
                  final room = rooms[index];
                  final data = room.data() as Map<String, dynamic>;
                  final status = data['status'] ?? 'Available';
                  final firstName = data['firstName'] ?? '';
                  final lastName = data['lastName'] ?? '';
                  final age = data['age']?.toString() ?? '';
                  final guestStr = (firstName.isEmpty && lastName.isEmpty) ? '' : '$firstName $lastName (Age: $age)';

                  final isOccupied = status == 'Occupied';
                  final isMaintenance = status == 'Maintenance';

                  Color statusColor = Colors.green;
                  if (isOccupied) statusColor = Colors.orangeAccent;
                  if (isMaintenance) statusColor = Colors.redAccent;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Room ${room.id}', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: kNavy)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(status, style: GoogleFonts.lato(color: statusColor.withOpacity(0.8), fontWeight: FontWeight.bold)),
                              )
                            ],
                          ),
                          if (isOccupied && guestStr.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Guest: $guestStr', style: GoogleFonts.lato(color: kTextMid, fontSize: 15)),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                onPressed: () => _deleteRoom(room.id),
                              ),
                              const Spacer(),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: kNavy,
                                  side: const BorderSide(color: Colors.grey),
                                ),
                                icon: const Icon(Icons.edit, size: 16),
                                onPressed: () => _editRoom(room.id, data),
                                label: Text('Edit Data', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isOccupied ? Colors.redAccent : kTeal,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onPressed: () {
                                   if (isOccupied) {
                                      _editRoom(room.id, {...data, 'status': 'Available', 'cleaningStatus': 'Dirty'});
                                   } else if (status == 'Available') {
                                      _editRoom(room.id, {...data, 'status': 'Occupied'});
                                   } else {
                                      _editRoom(room.id, data);
                                   }
                                },
                                child: Text(isOccupied ? 'Check Out' : 'Check In', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          )
                        ],
                      ),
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
