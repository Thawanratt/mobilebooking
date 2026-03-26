import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onDelete; // ✅ 1. เพิ่มตัวแปรรับฟังก์ชันลบ

  const BookingCard({
    super.key, 
    required this.booking, 
    this.onTap, 
    this.onDelete, // ✅ 2. เพิ่มใน Constructor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(booking.roomId, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${DateFormat('d MMM yyyy').format(booking.date)} | ${booking.timeStart}-${booking.timeEnd}',
        ),
        // ✅ 3. เพิ่มปุ่มถังขยะที่ส่วนท้าย (Trailing)
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusBadge(booking.status),
            if (onDelete != null) // ถ้ามีการส่ง onDelete มาถึงจะโชว์ปุ่ม
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onDelete, // กดแล้วทำงานตามที่สั่งในหน้า My Room
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}