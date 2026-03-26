import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../services/booking_service.dart';
import '../models/booking.dart';
import '../services/auth_service.dart';
import '../models/room.dart';
import '../models/room_data.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  static const Color kPrimaryDark = Color(0xFF0F172A);
  static const Color kAccentGold = Color(0xFFC4B5FD);
  static const Color kSurface = Color(0xFFF8FAFC);
  static const Color kTextSecondary = Color(0xFF94A3B8);

  final AuthService _auth = AuthService();
  final BookingService _bookingService = BookingService();
  int _selectedIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('th');
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // ✅ แยก Stream ตามหน้า
    final List<Widget> pages = [
      _buildRoomSelectionPage(),
      _buildBookingsListPage(_bookingService.streamAllBookings(), "ไม่มีรายการจองในระบบ", isMyRoom: false),
      _buildBookingsListPage(_bookingService.streamUserBookings(currentUser.uid), "คุณยังไม่มีรายการจอง", isMyRoom: true),
    ];

    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("สวัสดี, ${currentUser.displayName ?? currentUser.email!.split('@')[0]}", 
            style: const TextStyle(color: kPrimaryDark, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.logout_rounded, color: kPrimaryDark), onPressed: () => _confirmSignOut(context)),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          if (_selectedIndex == 0) _buildSearchHeader(),
          Expanded(child: IndexedStack(index: _selectedIndex, children: pages)),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: "ค้นหาห้องประชุม...",
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: kSurface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildRoomSelectionPage() {
    List<Room> filteredRooms = availableRooms.where((room) {
      return room.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.8,
      ),
      itemCount: filteredRooms.length,
      itemBuilder: (context, index) => _buildRoomCard(filteredRooms[index]),
    );
  }

  Widget _buildRoomCard(Room room) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/bookingForm', arguments: room.name),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Image.network(
                  room.imageUrl, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[200],
                    child: Center(child: Icon(Icons.meeting_room, color: Colors.grey[400], size: 40)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(room.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1),
                    Text(room.location, style: const TextStyle(color: kTextSecondary, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text("${room.capacity} คน", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ ปรับจูนให้รับ parameter isMyRoom เพื่อเลือกว่าจะโชว์ปุ่มลบไหม
  Widget _buildBookingsListPage(Stream<List<Booking>> stream, String emptyMsg, {required bool isMyRoom}) {
    return StreamBuilder<List<Booking>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) return Center(child: Text(emptyMsg, style: const TextStyle(color: kTextSecondary)));

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: bookings.length,
          itemBuilder: (ctx, i) => _buildBookingListItem(bookings[i], isMyRoom),
        );
      },
    );
  }

  // ✅ เพิ่มปุ่มลบ (Trash Icon) สำหรับหน้า My Room
  Widget _buildBookingListItem(Booking b, bool isMyRoom) {
    Color statusColor = _getStatusColor(b.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(width: 4, height: 45, decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.roomId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text("${DateFormat('d MMM yyyy', 'th').format(b.date)} | ${b.timeStart}-${b.timeEnd}", 
                    style: const TextStyle(color: kTextSecondary, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Text(b.status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8), // เพิ่มระยะห่างนิดนึง
              
              // ✅ เปลี่ยนจาก IconButton เป็นปุ่มข้อความ "ยกเลิกการจอง"
              if (isMyRoom)
                SizedBox(
                  height: 30,
                  child: TextButton(
                    onPressed: () => _confirmDelete(b.id),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.red, // พื้นหลังแดงอ่อน
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      "ยกเลิกการจอง",
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  void _confirmDelete(String docId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยกเลิกการจอง?'),
        content: const Text('คุณต้องการลบข้อมูลการจองนี้ออกจากระบบใช่หรือไม่?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ไม่')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ลบเลย', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _bookingService.deleteBooking(docId);
    }
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
        selectedItemColor: kPrimaryDark,
        unselectedItemColor: kTextSecondary,
        showUnselectedLabels: true,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_outlined), label: 'All'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'My Room'),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
          TextButton(onPressed: () async {
            await _auth.signOut();
            if (mounted) Navigator.of(context).pushReplacementNamed('/login');
          }, child: const Text('ยืนยัน', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}