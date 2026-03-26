import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'home_page/login_screen.dart';
import 'home_page/register_screen.dart';
import 'screens/user_dashboard.dart';
import 'screens/booking_form.dart';
import 'screens/my_bookings_screen.dart';
import 'screens/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const RoomBookingApp());
}

class RoomBookingApp extends StatelessWidget {
  const RoomBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Room Booking App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const UserDashboard(),
        '/myBookings': (context) => const MyBookingsScreen(),
        '/admin': (context) => const AdminDashboard(), // แก้ไขตรงนี้
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/bookingForm') {
          final roomName = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) {
              return BookingForm(roomName: roomName ?? 'Unknown Room');
            },
          );
        }
        return null;
      },
    );
  }
}
