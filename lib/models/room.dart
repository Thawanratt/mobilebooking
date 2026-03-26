// === ROOM TYPE ENUM ===
enum RoomType {
  focusPod('Focus Pod'),
  huddleRoom('Huddle Room'),
  teamRoom('Team Room'),
  creativeLab('Creative Lab'),
  conference('Conference Room'),
  executive('Executive Suite'),
  projectRoom('Project Room'),
  training('Training Room'),
  boardroom('Boardroom'),
  seminar('Seminar Hall'),
  workshop('Workshop'),
  auditorium('Auditorium'),
  exhibition('Exhibition Hall'),
  other('Other');

  const RoomType(this.displayName);
  final String displayName;

  // ฟังก์ชันช่วยแปลง String จาก Firebase เป็น Enum
  static RoomType fromString(String value) {
    return RoomType.values.firstWhere(
      (e) => e.displayName == value || e.name == value,
      orElse: () => RoomType.other,
    );
  }
}

// === ROOM MODEL ===
class Room {
  final String id;
  final String name;
  final String imageUrl;
  final int capacity;
  final int size;
  final RoomType type;
  final String location;        // ✅ เพิ่มตาม Firebase
  final List<String> amenities; // ✅ เพิ่มตาม Firebase (เช่น Whiteboard, Screen)

  Room({
    String? id,
    required this.name,
    required this.imageUrl,
    required this.capacity,
    required this.size,
    required this.type,
    this.location = 'ไม่ระบุชั้น', // ค่าเริ่มต้น
    this.amenities = const [],   // ค่าเริ่มต้นเป็น List ว่าง
  }) : id = id ?? name.toLowerCase().replaceAll(' ', '_');

  // ฟังก์ชันสำหรับแปลงข้อมูลจาก Map (Firebase) มาเป็น Object Room
  factory Room.fromMap(Map<String, dynamic> map, String documentId) {
    return Room(
      id: documentId,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      capacity: (map['capacity'] ?? 0) is int ? map['capacity'] : int.parse(map['capacity'].toString()),
      size: map['size'] ?? 0,
      location: map['location'] ?? 'ไม่ระบุ',
      amenities: List<String>.from(map['amenities'] ?? []),
      type: RoomType.fromString(map['name'] ?? ''), // หรือ map['type'] ถ้าในฐานข้อมูลมี field นี้
    );
  }
}