import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../models/room.dart';
import '../services/booking_service.dart';
import '../models/booking.dart';
import '../services/auth_service.dart';
import '../models/room_data.dart';

class BookingForm extends StatefulWidget {
  final String? roomName;
  const BookingForm({super.key, this.roomName});

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> with SingleTickerProviderStateMixin {
  // --- 🎨 Premium Palette ---
  static const Color kPrimaryDark = Color(0xFF0F172A);
  static const Color kAccentGold = Color(0xFFC4B5FD);
  static const Color kTextSecondary = Color(0xFF94A3B8);
  static const Color kInputBackground = Color(0xFFF8FAFC);

  final _formKey = GlobalKey<FormState>();
  final _reasonCtr = TextEditingController();
  final _bookingService = BookingService();
  final _authService = AuthService();

  String? _selectedRoom;
  DateTime? _selectedDate;
  String? _timeStart;
  String? _timeEnd;
  String? _meetingType;
  final List<String> _selectedEquipment = [];
  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Room> _availableRoomsList = availableRooms; 
  late final List<String> _roomNames;

  final List<String> _meetingTypes = ['วิชาการ', 'ธุรกิจ', 'สัมมนา', 'กิจกรรม', 'อบรม', 'Workshop'];
  final List<String> _equipments = ['Projector', 'Whiteboard', 'Microphone', 'Speakers', 'Video Conference'];
  final List<String> _timeSlots = ['09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00'];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('th');
    _roomNames = _availableRoomsList.map((room) => room.name).toList();
    _selectedRoom = widget.roomName;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _reasonCtr.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // ✅ ตรวจสอบการจองซ้ำโดยใช้ชื่อห้อง (roomId ใน Firebase)
  Future<bool> _isRoomAvailable(String roomName, DateTime date, String startTime, String endTime) async {
    try {
      final existingBookings = await _bookingService.getBookingsForRoom(roomName, date);
      for (final booking in existingBookings) {
        if (booking.status.toLowerCase() == 'approved') {
          if (_isTimeOverlap(startTime, endTime, booking.timeStart, booking.timeEnd)) return false;
        }
      }
      return true;
    } catch (e) { return false; }
  }

  bool _isTimeOverlap(String s1, String e1, String s2, String e2) {
    int toMin(String t) => int.parse(t.split(':')[0]) * 60 + int.parse(t.split(':')[1]);
    return toMin(s1) < toMin(e2) && toMin(s2) < toMin(e1);
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoom == null) { _showSnackBar('กรุณาเลือกห้องประชุม', Colors.orange); return; }
    if (_selectedDate == null) { _showSnackBar('กรุณาเลือกวันที่', Colors.orange); return; }
    if (_timeStart == null || _timeEnd == null) { _showSnackBar('กรุณาเลือกเวลา', Colors.orange); return; }
    if (_meetingType == null) { _showSnackBar('กรุณาเลือกประเภทการประชุม', Colors.orange); return; }

    int toMin(String t) => int.parse(t.split(':')[0]) * 60 + int.parse(t.split(':')[1]);
    if (toMin(_timeStart!) >= toMin(_timeEnd!)) {
      _showSnackBar('เวลาสิ้นสุดต้องอยู่หลังเวลาเริ่มต้นครับ', Colors.redAccent);
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user == null) throw 'กรุณาเข้าสู่ระบบก่อน';

      // ✅ เช็คห้องว่างก่อนจอง
      final isAvailable = await _isRoomAvailable(_selectedRoom!, _selectedDate!, _timeStart!, _timeEnd!);
      if (!isAvailable) throw 'ห้องไม่ว่างในช่วงเวลานี้ กรุณาเลือกเวลาอื่น';

      // ✅ สร้าง Object Booking โดยใช้ชื่อห้องลงใน roomId ตามที่ Firebase ของพี่ต้องการ
      final booking = Booking(
        id: '', // Firestore จะสร้าง Auto ID ให้เอง
        userId: user.uid, // ✅ ตรงกับฟิลด์ userId ในรูปที่ 7
        userName: user.email ?? 'Unknown User',
        roomId: _selectedRoom!, // ✅ บันทึกเป็นชื่อห้อง (เช่น team_room_beta) เพื่อให้ My Room แสดงชื่อห้องได้เลย
        reason: _reasonCtr.text.trim(),
        date: _selectedDate!,
        timeStart: _timeStart!,
        timeEnd: _timeEnd!,
        equipment: _selectedEquipment,
        meetingType: _meetingType!,
        status: 'pending', // ✅ เริ่มต้นที่ pending ตามรูปที่ 7
      );

      await _bookingService.createBooking(booking);
      if (mounted) {
        _showSnackBar('ส่งคำขอจองเรียบร้อยแล้ว', Colors.green);
        Navigator.pop(context, true); // กลับหน้าก่อนหน้าและแจ้งว่ามีการอัปเดต
      }
    } catch (e) {
      _showSnackBar(e.toString(), Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('New Booking', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimaryDark)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kPrimaryDark),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("รายละเอียดการจอง", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kPrimaryDark)),
                const SizedBox(height: 8),
                const Text("กรุณากรอกข้อมูลให้ครบถ้วนเพื่อความรวดเร็วในการอนุมัติ", style: TextStyle(color: kTextSecondary)),
                const SizedBox(height: 32),

                _buildLabel("ห้องประชุม"),
                _buildRoomDropdown(),
                const SizedBox(height: 20),

                _buildLabel("วันที่ต้องการใช้ห้อง"),
                _buildDatePickerField(),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel("เริ่ม"), _buildTimeDropdown(true)])),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel("สิ้นสุด"), _buildTimeDropdown(false)])),
                  ],
                ),
                const SizedBox(height: 20),

                _buildLabel("ประเภทการประชุม"),
                _buildMeetingTypeDropdown(),
                const SizedBox(height: 20),

                _buildLabel("วัตถุประสงค์"),
                TextFormField(
                  controller: _reasonCtr,
                  maxLines: 3,
                  decoration: _inputDecoration(hint: "เช่น ประชุมทีมประจำสัปดาห์..."),
                  validator: (v) => v!.isEmpty ? 'กรุณาระบุวัตถุประสงค์' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel("อุปกรณ์เพิ่มเติม"),
                Wrap(
                  spacing: 8,
                  children: _equipments.map((e) => _buildEquipmentChip(e)).toList(),
                ),
                const SizedBox(height: 40),

                _buildSubmitButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI Helpers ---
  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: kPrimaryDark, fontSize: 14)),
  );

  InputDecoration _inputDecoration({String? hint, IconData? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: kTextSecondary, fontSize: 14),
      filled: true,
      fillColor: kInputBackground,
      suffixIcon: suffix != null ? Icon(suffix, color: kTextSecondary, size: 20) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kAccentGold)),
    );
  }

  Widget _buildRoomDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedRoom,
      decoration: _inputDecoration(),
      dropdownColor: Colors.white,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      items: _roomNames.map((name) => DropdownMenuItem(value: name, child: Text(name, style: const TextStyle(fontSize: 15)))).toList(),
      onChanged: (v) => setState(() => _selectedRoom = v),
    );
  }

  Widget _buildDatePickerField() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2027));
        if (date != null) setState(() => _selectedDate = date);
      },
      child: IgnorePointer(
        child: TextFormField(
          decoration: _inputDecoration(
            hint: _selectedDate == null ? "เลือกวันที่" : DateFormat('d MMMM yyyy', 'th').format(_selectedDate!),
            suffix: Icons.calendar_month_rounded,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeDropdown(bool isStart) {
    return DropdownButtonFormField<String>(
      value: isStart ? _timeStart : _timeEnd,
      decoration: _inputDecoration(),
      items: _timeSlots.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
      onChanged: (v) => setState(() => isStart ? _timeStart = v : _timeEnd = v),
    );
  }

  Widget _buildMeetingTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _meetingType,
      decoration: _inputDecoration(),
      items: _meetingTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
      onChanged: (v) => setState(() => _meetingType = v),
    );
  }

  Widget _buildEquipmentChip(String label) {
    bool isSelected = _selectedEquipment.contains(label);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) => setState(() => val ? _selectedEquipment.add(label) : _selectedEquipment.remove(label)),
      selectedColor: kPrimaryDark,
      backgroundColor: kInputBackground,
      labelStyle: TextStyle(color: isSelected ? Colors.white : kPrimaryDark, fontSize: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("ยืนยันการจองห้อง", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}