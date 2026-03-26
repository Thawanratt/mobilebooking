import 'package:flutter/material.dart';
import '../services/booking_service.dart';
import '../models/booking.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = BookingService();

    return Scaffold(
      backgroundColor: const Color(0xFF0D273D), // คุมโทนน้ำเงินเข้มแบบหน้า User
      appBar: AppBar(
        title: const Text('จัดการการจอง (Admin)'),
        backgroundColor: const Color(0xFF3E6985),
      ),
      body: StreamBuilder<List<Booking>>(
        stream: service.streamAllBookings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('ยังไม่มีรายการจอง', style: TextStyle(color: Colors.white70)));
          }

          final list = snapshot.data!;
          // เรียงให้รายการที่ยังไม่ทำอะไร (pending) อยู่บนสุด
          list.sort((a, b) => a.status.toLowerCase() == 'pending' ? -1 : 1);

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final b = list[i];
              return Card(
                color: const Color(0xFF1E3A5F),
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text('${b.roomId} - ${b.userName}', 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('สถานะ: ${b.status}', 
                    style: TextStyle(color: _getStatusColor(b.status))),
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (val) async {
                      if (val == 'approve') await service.updateStatus(b.id, 'approved'); // ✅ ใช้ตัวเล็กให้หมดจะได้เช็คง่ายๆ
                      if (val == 'reject') await service.updateStatus(b.id, 'rejected');
                      if (val == 'delete') await service.deleteBooking(b.id); // ✅ Admin ก็ลบได้
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 'approve', child: Text('อนุมัติ (Approved)')),
                      const PopupMenuItem(value: 'reject', child: Text('ปฏิเสธ (Rejected)')),
                      const PopupMenuItem(value: 'delete', child: Text('ลบทิ้ง (Delete)', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.toLowerCase() == 'approved') return Colors.greenAccent;
    if (status.toLowerCase() == 'rejected') return Colors.redAccent;
    return Colors.orangeAccent;
  }
}