import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';

class ServiceManagement extends StatefulWidget {
  const ServiceManagement({super.key});

  @override
  State<ServiceManagement> createState() => _ServiceManagementState();
}

class _ServiceManagementState extends State<ServiceManagement> {
  Future<void> _markCompleted(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('staff_notifications').doc(docId).update({
        'status': 'completed'
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request marked as delivered/completed!', style: TextStyle(color: kNavy)), backgroundColor: kGold),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _editOrder(String docId, Map<String, dynamic> data) async {
    List<dynamic> items = List.from(data['items'] ?? []);
    bool isFood = data['type'] == 'food';
    String customRequest = data['customRequest'] ?? '';
    final ctrl = TextEditingController(text: customRequest);

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            int newTotal = 0;
            if (isFood) {
              for (var i in items) {
                 if (i is Map) {
                    newTotal += (i['price'] as int) * (i['count'] as int);
                 }
              }
            }

            return AlertDialog(
              title: Text(isFood ? 'Edit Food Order' : 'Edit Service Request', style: GoogleFonts.playfairDisplay(color: kNavy)),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          if (isFood && item is Map) {
                            return ListTile(
                              title: Text(item['name'], style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                              subtitle: Text('₹${item['price']}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      if (item['count'] > 0) {
                                        setStateDialog(() => item['count']--);
                                      }
                                    },
                                  ),
                                  Text('${item['count']}', style: const TextStyle(fontSize: 16)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      setStateDialog(() => item['count']++);
                                    },
                                  )
                                ],
                              )
                            );
                          } else {
                             // Service Request Editable Items
                             return ListTile(
                               title: Text(item.toString()),
                               trailing: IconButton(
                                 icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                 onPressed: () {
                                   setStateDialog(() {
                                     items.removeAt(index);
                                   });
                                 },
                               ),
                             );
                          }
                        },
                      ),
                      if (!isFood) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(labelText: 'Custom Note / Request'),
                          maxLines: 3,
                        )
                      ]
                    ],
                  ),
                ),
              ),
              actions: [
                if (isFood) Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Text('Total: ₹$newTotal', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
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
        int finalTotal = 0;
        List<dynamic> filteredItems = items;
        if (isFood) {
          filteredItems = items.where((i) => i is Map && i['count'] > 0).toList();
          for (var i in filteredItems) {
             finalTotal += (i['price'] as int) * (i['count'] as int);
          }
        }
        await FirebaseFirestore.instance.collection('staff_notifications').doc(docId).update({
          'items': filteredItems,
          if (isFood) 'total': finalTotal,
          if (!isFood) 'customRequest': ctrl.text.trim(),
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request updated successfully.')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: kNavy,
            unselectedLabelColor: kTextMid,
            indicatorColor: kGold,
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.room_service), text: 'Service Requests'),
              Tab(icon: Icon(Icons.restaurant), text: 'Food Orders'),
            ],
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('staff_notifications')
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                   return Center(child: Text('Error loading notifications: ${snapshot.error}', style: GoogleFonts.lato(color: Colors.redAccent)));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                   return const Center(child: CircularProgressIndicator(color: kTeal));
                }

                final docs = snapshot.data?.docs ?? [];
                docs.sort((a, b) {
                  final tA = (a.data() as Map<String, dynamic>)['timestamp'];
                  final tB = (b.data() as Map<String, dynamic>)['timestamp'];
                  if (tA == null && tB == null) return 0;
                  if (tA == null) return 1;
                  if (tB == null) return -1;
                  return (tB as Timestamp).compareTo(tA as Timestamp);
                });

                final serviceDocs = docs.where((d) => (d.data() as Map<String, dynamic>)['type'] == 'service').toList();
                final foodDocs = docs.where((d) => (d.data() as Map<String, dynamic>)['type'] == 'food').toList();

                return TabBarView(
                  children: [
                    _buildList(serviceDocs, 'room service'),
                    _buildList(foodDocs, 'food orders'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<QueryDocumentSnapshot> docs, String typeName) {
    if (docs.isEmpty) {
       return Center(
         child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           children: [
             const Icon(Icons.check_circle_outline, size: 60, color: kTeal),
             const SizedBox(height: 16),
             Text("You're all caught up!", style: GoogleFonts.lato(fontSize: 18, color: kNavy, fontWeight: FontWeight.bold)),
             Text('No pending $typeName', style: GoogleFonts.lato(fontSize: 14, color: kTextMid)),
           ]
         )
       );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        
        final isFood = data['type'] == 'food';
        final roomNumber = data['roomNumber'] ?? 'N/A';
        final items = data['items'] as List<dynamic>? ?? [];
        final customReq = data['customRequest'] as String? ?? '';
        final total = data['total'] ?? 0;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
            border: Border(left: BorderSide(color: isFood ? kGold : kTeal, width: 6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Row(
                     children: [
                       Icon(isFood ? Icons.restaurant : Icons.room_service, color: isFood ? kGold : kTeal, size: 20),
                       const SizedBox(width: 8),
                       Text(isFood ? 'Food Order' : 'Room Service', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kNavy, fontSize: 16)),
                     ]
                   ),
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                     decoration: BoxDecoration(color: kNavy, borderRadius: BorderRadius.circular(8)),
                     child: Text(roomNumber, style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
                   )
                ],
              ),
              const SizedBox(height: 12),
              if (items.isNotEmpty) ...[
                 Text('Requested Items:', style: GoogleFonts.lato(fontSize: 13, color: kTextMid, fontWeight: FontWeight.bold)),
                 ...items.map((item) {
                     if (item is Map) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Text('• ${item['count']}x ${item['name']}', style: GoogleFonts.lato(fontSize: 15, color: kNavy)),
                        );
                     } else {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Text('• $item', style: GoogleFonts.lato(fontSize: 15, color: kNavy)),
                        );
                     }
                 }).toList(),
                 if (isFood) const SizedBox(height: 8),
                 if (isFood) Text('Total: ₹$total', style: GoogleFonts.lato(fontSize: 15, color: Colors.green[700], fontWeight: FontWeight.bold)),
                 const SizedBox(height: 8),
              ],
              if (customReq.isNotEmpty) ...[
                 Text('Custom Note:', style: GoogleFonts.lato(fontSize: 13, color: kTextMid, fontWeight: FontWeight.bold)),
                 Text(customReq, style: GoogleFonts.lato(fontSize: 15, color: kNavy, fontStyle: FontStyle.italic)),
                 const SizedBox(height: 8),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _editOrder(doc.id, data),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kNavy,
                      side: BorderSide(color: Colors.grey.shade300)
                    )
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                     onPressed: () => _markCompleted(doc.id),
                     icon: const Icon(Icons.check, size: 18, color: Colors.white),
                     label: Text(isFood ? 'Mark as Delivered' : 'Mark as Completed', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: kTeal,
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                     )
                  )
                ]
              )
            ]
          )
        );
      },
    );
  }
}
