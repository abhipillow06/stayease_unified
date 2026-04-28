import 'package:flutter/material.dart';
import '../theme.dart';
import '../config.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FoodOrderScreen extends StatefulWidget {
  const FoodOrderScreen({super.key});
  @override 
  State<FoodOrderScreen> createState() => _FoodOrderScreenState();
}

class _FoodOrderScreenState extends State<FoodOrderScreen> {
  String? _existingOrderId;
  bool _isLoadingMenu = true;

  final List<Map<String, dynamic>> _menu = [
    {'name': 'Veg Biryani', 'price': 180, 'icon': Icons.rice_bowl, 'count': 0},
    {'name': 'Butter Naan', 'price': 60, 'icon': Icons.lunch_dining, 'count': 0},
    {'name': 'Paneer Tikka', 'price': 220, 'icon': Icons.kebab_dining, 'count': 0},
    {'name': 'Masala Chai', 'price': 40, 'icon': Icons.emoji_food_beverage, 'count': 0},
    {'name': 'Club Sandwich', 'price': 150, 'icon': Icons.fastfood, 'count': 0},
    {'name': 'Fresh Juice', 'price': 90, 'icon': Icons.local_drink, 'count': 0},
  ];

  int get _total => _menu.fold(0, (s, i) => s + (i['price'] as int) * (i['count'] as int));

  @override
  void initState() {
    super.initState();
    _loadExistingOrder();
  }

  Future<void> _loadExistingOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roomNumber = prefs.getString('roomNumber') ?? 'Unknown';
      
      final snapshot = await FirebaseFirestore.instance
          .collection('staff_notifications')
          .where('type', isEqualTo: 'food')
          .where('roomNumber', isEqualTo: roomNumber)
          .where('status', isEqualTo: 'pending')
          .get();
          
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        setState(() {
          _existingOrderId = doc.id;
          final items = doc.data()['items'] as List<dynamic>? ?? [];
          for (var orderItem in items) {
            for (var menuItem in _menu) {
              if (menuItem['name'] == orderItem['name']) {
                menuItem['count'] = orderItem['count'];
              }
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading existing order: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMenu = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingMenu) {
      return Scaffold(
        backgroundColor: kBgPage,
        appBar: AppBar(
          title: Text('Food Order', style: GoogleFonts.playfairDisplay(color: kNavy, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: kNavy),
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator(color: kGold)),
      );
    }

    return Scaffold(
      backgroundColor: kBgPage,
      appBar: AppBar(
        title: Text('Food Order',
            style: GoogleFonts.playfairDisplay(
                color: kNavy, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: kNavy),
        elevation: 0,
      ),
      body: Column(
        children: [
          if (_existingOrderId != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              color: Colors.orangeAccent.withOpacity(0.2),
              child: Row(
                children: [
                  const Icon(Icons.edit, color: Colors.orange, size: 18),
                  const SizedBox(width: 8),
                  Text('You are editing an active pending order.', 
                    style: GoogleFonts.lato(color: Colors.orange[800], fontWeight: FontWeight.w600)
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _menu.length,
              itemBuilder: (context, index) {
                final item = _menu[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Color(0xFFFF8F00).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item['icon'] as IconData, color: const Color(0xFFFF8F00), size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item['name'] as String,
                              style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 14, color: kNavy)),
                          Text('₹${item['price']}',
                              style: GoogleFonts.lato(color: const Color(0xFFFF8F00), fontWeight: FontWeight.bold, fontSize: 13)),
                        ]),
                      ),
                      Row(children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: kNavy, size: 22),
                          onPressed: () { if ((item['count'] as int) > 0) setState(() => _menu[index]['count']--); },
                        ),
                        Text('${item['count']}', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 15)),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Color(0xFFFF8F00), size: 22),
                          onPressed: () => setState(() => _menu[index]['count']++),
                        ),
                      ]),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: Colors.white,
            child: Row(
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Total', style: GoogleFonts.lato(color: Colors.grey, fontSize: 12)),
                  Text('₹$_total', style: GoogleFonts.lato(color: kNavy, fontWeight: FontWeight.bold, fontSize: 22)),
                ]),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (_total == 0 && _existingOrderId != null) ? Colors.redAccent : kGold,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (_total == 0 && _existingOrderId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add items')));
                        return;
                      }

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const Center(child: CircularProgressIndicator()),
                      );

                      try {
                        final prefs = await SharedPreferences.getInstance();
                        final userName = prefs.getString('userName') ?? 'Guest';
                        final roomNumber = prefs.getString('roomNumber') ?? 'Unknown';
                        
                        final itemsToOrder = _menu
                            .where((i) => (i['count'] as int) > 0)
                            .map((i) => {
                                  'name': i['name'],
                                  'price': i['price'],
                                  'count': i['count']
                                })
                            .toList();
                        
                        if (_total == 0 && _existingOrderId != null) {
                           // Cancel Order
                           await FirebaseFirestore.instance.collection('staff_notifications').doc(_existingOrderId).delete();
                           if (context.mounted) {
                             Navigator.pop(context);
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Cancelled')));
                             setState(() { _existingOrderId = null; });
                           }
                           return;
                        }

                        if (_existingOrderId != null) {
                           // Update
                           await FirebaseFirestore.instance.collection('staff_notifications').doc(_existingOrderId).update({
                              'items': itemsToOrder,
                              'total': _total,
                              'timestamp': FieldValue.serverTimestamp(),
                           });
                        } else {
                           // Add new
                           final docRef = await FirebaseFirestore.instance.collection('staff_notifications').add({
                               'type': 'food',
                               'userId': userName,
                               'roomNumber': roomNumber,
                               'items': itemsToOrder,
                               'total': _total,
                               'timestamp': FieldValue.serverTimestamp(),
                               'status': 'pending'
                           });
                           _existingOrderId = docRef.id;
                        }

                        if (context.mounted) {
                            Navigator.pop(context); // Dismiss loading
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(_existingOrderId != null ? 'Order Updated! 🎉' : 'Order Placed! 🎉'),
                                content: const Text('Your food will arrive soon.'),
                                actions: [ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    // Notice: we do NOT reset the menu to 0 anymore, so they see what they ordered
                                    setState(() {});
                                  },
                                  child: const Text('OK', style: TextStyle(color: kNavy)),
                                )],
                              ),
                            );
                        }
                      } catch (e) {
                         if (mounted) {
                           Navigator.pop(context);
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to process order: $e')));
                         }
                      }
                    },
                    child: Text(
                      (_total == 0 && _existingOrderId != null) ? 'Cancel Order' : (_existingOrderId != null ? 'Update Order' : 'Place Order'),
                      style: GoogleFonts.lato(color: (_total == 0 && _existingOrderId != null) ? Colors.white : kNavy, fontWeight: FontWeight.bold, fontSize: 15)
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}