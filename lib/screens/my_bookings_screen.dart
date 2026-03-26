import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../services/booking_service.dart';
import '../models/booking.dart';
import '../services/auth_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  // --- 🎨 Color Palette (คุมโทนเดิมของพี่) ---
  static const Color yankeesBlue = Color(0xFF0D273D);
  static const Color tealBlue = Color(0xFF3E6985);
  static const Color pewterBlue = Color(0xFF8AA7BC);
  static const Color dangerRed = Color(0xFFD9534F);

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('th');
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null) {
      return const Scaffold(backgroundColor: yankeesBlue, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: yankeesBlue,
      appBar: AppBar(
        title: const Text('การจองของฉัน', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: tealBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Booking>>(
        // ✅ กรองเฉพาะของอีเมลที่ Login อยู่
        stream: BookingService().streamUserBookings(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: pewterBlue));
          }
          if (snapshot.hasError) {
            return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}', style: const TextStyle(color: pewterBlue)));
          }
          
          final bookings = snapshot.data ?? [];
          if (bookings.isEmpty) {
            return const Center(
              child: Text("คุณยังไม่มีรายการจอง", style: TextStyle(color: pewterBlue, fontSize: 16)),
            );
          }

          // เรียงวันที่ใหม่ล่าสุดอยู่บน
          bookings.sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (ctx, i) {
              final b = bookings[i];
              return _buildBookingCard(b);
            },
          );
        },
      ),
    );
  }

  // --- 🛠️ ส่วนของการ์ดที่มี "ปุ่มถังขยะ" โผล่มาให้เห็นเลย ---
  Widget _buildBookingCard(Booking b) {
    return Card(
      color: tealBlue,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.roomId, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      _statusBadge(b.status),
                    ],
                  ),
                ),
                // ✅ นี่คือปุ่มถังขยะที่พี่หาอยู่ครับ!
                IconButton(
                  icon: const Icon(Icons.delete_forever_rounded, color: Colors.orangeAccent, size: 28),
                  onPressed: () async {
                    bool? confirm = await _showCancelConfirmationDialog(context);
                    if (confirm == true) {
                      await BookingService().deleteBooking(b.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ยกเลิกการจองเรียบร้อย'), backgroundColor: dangerRed),
                      );
                    }
                  },
                ),
              ],
            ),
            const Divider(color: pewterBlue),
            _infoRow(Icons.calendar_month, "วันที่", DateFormat('d MMM yyyy', 'th').format(b.date)),
            const SizedBox(height: 4),
            _infoRow(Icons.access_time, "เวลา", "${b.timeStart} - ${b.timeEnd}"),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: pewterBlue),
        const SizedBox(width: 8),
        Text("$label: ", style: const TextStyle(color: pewterBlue, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color color = status.toLowerCase() == 'approved' ? Colors.greenAccent : (status.toLowerCase() == 'rejected' ? Colors.redAccent : Colors.orangeAccent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(5)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Future<bool?> _showCancelConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: yankeesBlue,
        title: const Text('ยืนยันการยกเลิก', style: TextStyle(color: Colors.white)),
        content: const Text('คุณต้องการลบรายการจองนี้ใช่หรือไม่?', style: TextStyle(color: pewterBlue)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ไม่ใช่', style: TextStyle(color: Colors.white))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ใช่, ลบเลย', style: TextStyle(color: dangerRed, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}