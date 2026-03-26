import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String userId;    // ✅ ต้องสะกดแบบนี้ (I ตัวใหญ่)
  final String userName;
  final String roomId;    // ✅ เก็บเป็นชื่อห้อง (เช่น Room A) เพื่อให้หน้า My Room แสดงผลได้เลย
  final String reason;
  final DateTime date;
  final String timeStart;
  final String timeEnd;
  final List<String> equipment;
  final String meetingType;
  final String status;

  Booking({
    required this.id, required this.userId, required this.userName,
    required this.roomId, required this.reason, required this.date,
    required this.timeStart, required this.timeEnd, required this.equipment,
    required this.meetingType, required this.status,
  });

  factory Booking.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      roomId: data['roomId'] ?? '',
      reason: data['reason'] ?? '',
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : DateTime.now(),
      timeStart: data['timeStart'] ?? '',
      timeEnd: data['timeEnd'] ?? '',
      equipment: List<String>.from(data['equipment'] ?? []),
      meetingType: data['meetingType'] ?? '',
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'roomId': roomId,
      'reason': reason,
      'date': Timestamp.fromDate(date),
      'timeStart': timeStart,
      'timeEnd': timeEnd,
      'equipment': equipment,
      'meetingType': meetingType,
      'status': status,
    };
  }
}