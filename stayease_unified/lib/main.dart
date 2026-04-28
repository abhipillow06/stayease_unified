import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/room_service_screen.dart';
import 'screens/wifi_info_screen.dart';
import 'screens/food_order_screen.dart';
import 'screens/emergency_sos_screen.dart';
import 'screens/staff_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (Firebase.apps.isNotEmpty) {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      if (!kIsWeb) {
        await messaging.subscribeToTopic('emergencies');
      }
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM Foreground: ${message.notification?.title}');
      });
    } else {
      debugPrint("Firebase app not created, dropping FCM initialization.");
    }
  } catch (e) {
    debugPrint("Firebase initialization failed (please run flutterfire configure): $e");
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final savedName = prefs.getString('userName') ?? '';
  final isStaffLoggedIn = prefs.getBool('isStaffLoggedIn') ?? false;
  final staffName = prefs.getString('staffName') ?? '';
  final staffRole = prefs.getString('staffRole') ?? 'General';
  runApp(StayEaseApp(
      isLoggedIn: isLoggedIn, 
      savedName: savedName,
      isStaffLoggedIn: isStaffLoggedIn,
      staffName: staffName,
      staffRole: staffRole,
  ));
}

class StayEaseApp extends StatelessWidget {
  final bool isLoggedIn;
  final String savedName;
  final bool isStaffLoggedIn;
  final String staffName;
  final String staffRole;
  const StayEaseApp(
      {super.key, required this.isLoggedIn, required this.savedName, required this.isStaffLoggedIn, required this.staffName, required this.staffRole});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StayEase',
      debugShowCheckedModeBanner: false,
      theme: stayEaseTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) {
             if (isStaffLoggedIn) return StaffHomeScreen(staffName: staffName, staffRole: staffRole);
             return isLoggedIn ? HomeScreen(userName: savedName) : const LoginScreen();
        },
        '/login': (context) => const LoginScreen(),
        '/roomservice': (context) => const RoomServiceScreen(),
        '/wifi': (context) => const WiFiInfoScreen(),
        '/food': (context) => const FoodOrderScreen(),
        '/emergency': (context) => const EmergencySOSScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/home') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (_) => HomeScreen(userName: args?['userName'] ?? ''),
          );
        } else if (settings.name == '/staff_home') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (_) => StaffHomeScreen(
              staffName: args?['staffName'] ?? '', 
              staffRole: args?['staffRole'] ?? 'General'
            ),
          );
        }
        return null;
      },
    );
  }
}
