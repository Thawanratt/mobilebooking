import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';

class BookingService {
  // ✅ อ้างอิง Collection 'bookings' ตามใน Firebase ของพี่
  final CollectionReference _bookings = FirebaseFirestore.instance.collection('bookings');

  // 1️⃣ สร้างการจองใหม่ (ทำงานตอนพี่กด Confirm ในหน้า BookingForm)
  Future<void> createBooking(Booking b) async {
    try {
      await _bookings.add(b.toMap());
    } catch (e) {
      throw Exception("บันทึกข้อมูลไม่สำเร็จ: $e");
    }
  }

  // 2️⃣ ดึงข้อมูลเฉพาะของคนจอง (ใช้ในหน้า MyBookingsScreen)
  // ✅ ตัด orderBy ออกเพื่อให้ข้อมูลขึ้นทันทีโดยไม่ต้องตั้งค่า Index ใน Firebase
  Stream<List<Booking>> streamUserBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId) // กรองเฉพาะของคนนี้
        .snapshots()
        .map((snap) {
          return snap.docs.map((doc) => Booking.fromDoc(doc)).toList();
        });
  }

  // 3️⃣ ฟังก์ชันลบข้อมูลหลังบ้าน (ตัวนี้แหละที่ปุ่มลบในหน้าแอปจะเรียกใช้)
  // ✅ รับ docId มาเพื่อชี้ตัวใน Firebase แล้วสั่งลบวับไปกับตา
  Future<void> deleteBooking(String docId) async {
    try {
      if (docId.isEmpty) return;
      await _bookings.doc(docId).delete();
    } catch (e) {
      print("Error deleting document: $e");
      throw Exception("ลบข้อมูลไม่สำเร็จ: $e");
    }
  }

  // 4️⃣ ดึงรายการทั้งหมด (สำหรับหน้า Admin/Dashboard)
  Stream<List<Booking>> streamAllBookings() {
    return _bookings.snapshots().map((snap) {
      return snap.docs.map((doc) => Booking.fromDoc(doc)).toList();
    });
  }

  // 5️⃣ อัปเดตสถานะ (เช่นเปลี่ยนจาก Pending เป็น Approved)
  Future<void> updateStatus(String docId, String newStatus) async {
    await _bookings.doc(docId).update({'status': newStatus});
  }

  // 6️⃣ เช็คห้องว่าง (สำหรับหน้า BookingForm)
  Future<List<Booking>> getBookingsForRoom(String roomName, DateTime date) async {
    try {
      DateTime start = DateTime(date.year, date.month, date.day, 0, 0, 0);
      DateTime end = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final querySnapshot = await _bookings
          .where('roomId', isEqualTo: roomName)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .get();

      return querySnapshot.docs.map((doc) => Booking.fromDoc(doc)).toList();
    } catch (e) {
      print("Error checking room: $e");
      return [];
    }
  }
}