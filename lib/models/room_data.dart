import 'room.dart';

final List<Room> availableRooms = [
  Room(
    id: 'room_focus_alpha',
    name: 'Focus Pod Alpha', 
   imageUrl: 'https://images.unsplash.com/photo-1520032484190-e5ef81d87978?q=80&w=800',
    capacity: 1, size: 5, type: RoomType.focusPod,
    location: 'ชั้น 21', amenities: ['Power Outlet', 'Privacy Glass']
  ),
  Room(
    id: 'room_huddle_101',
    name: 'Huddle Room 101', 
    imageUrl: 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?q=80&w=800', 
    capacity: 4, size: 12, type: RoomType.huddleRoom,
    location: 'ชั้น 21', amenities: ['Whiteboard', 'Display Screen']
  ),
  Room(
    id: 'room_team_beta',
    name: 'Team Room Beta', 
    imageUrl: 'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?q=80&w=800', 
    capacity: 6, size: 18, type: RoomType.teamRoom,
    location: 'ชั้น 22', amenities: ['Projector', 'Conference Phone']
  ),
  Room(
    id: 'room_creative_lab',
    name: 'Creative Lab', 
    imageUrl: 'https://images.unsplash.com/photo-1527192491265-7e15c55b1ed2?q=80&w=800', 
    capacity: 8, size: 25, type: RoomType.creativeLab,
    location: 'ชั้น 22', amenities: ['Mac Studio', 'Drawing Tablet']
  ),
  Room(
    id: '1ljXVnZSlei3ZRm5LyH0', 
    name: 'Conference Room 100', 
    imageUrl: 'https://images.unsplash.com/photo-1521737604893-d14cc237f11d?q=80&w=800', 
    capacity: 10, size: 45, type: RoomType.conference,
    location: 'ชั้น 22', amenities: ['Video Conference', 'Whiteboard']
  ),
  Room(
    id: 'room_executive',
    name: 'Executive Suite', 
    imageUrl: 'https://images.unsplash.com/photo-1568992688065-536aad8a12f6?q=80&w=800', 
    capacity: 10, size: 45, type: RoomType.executive,
    location: 'ชั้น 25', amenities: ['Premium Lounge', 'Minibar']
  ),
  Room(
    id: 'room_project_gamma',
    name: 'Project Room Gamma', 
    imageUrl: 'https://images.unsplash.com/photo-1517048676732-d65bc937f952?q=80&w=800', 
    capacity: 10, size: 30, type: RoomType.projectRoom,
    location: 'ชั้น 23', amenities: ['Sticky Notes Wall', 'Monitor']
  ),
  Room(
    id: 'room_training_a',
    name: 'Training Room A', 
    imageUrl: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?q=80&w=800',
    capacity: 15, size: 40, type: RoomType.training,
    location: 'ชั้น 20', amenities: ['Audio System', 'Microphone']
  ),
  Room(
    id: 'room_boardroom',
    name: 'Boardroom Luxury', 
    imageUrl: 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=800', 
    capacity: 16, size: 55, type: RoomType.boardroom,
    location: 'ชั้น 25', amenities: ['Smart Glass', 'Catering Service']
  ),
  Room(
    id: 'room_seminar_grand',
    name: 'Seminar Hall Grand', 
    imageUrl: 'https://images.unsplash.com/photo-1519389950473-47ba0277781c?q=80&w=800', 
    capacity: 40, size: 80, type: RoomType.seminar,
    location: 'ชั้น 19', amenities: ['Stage', 'Lighting Rig']
  ),
  Room(
    id: 'room_workshop_x',
    name: 'Workshop Space X', 
    imageUrl: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?q=80&w=800', 
    capacity: 20, size: 50, type: RoomType.workshop,
    location: 'ชั้น 18', amenities: ['Whiteboard Wall', 'Flexible Seating']
  ),
  Room(
    id: 'room_lounge_connect',
    name: 'Connect Lounge', 
    imageUrl: 'https://images.unsplash.com/photo-1556761175-b413da4baf72?q=80&w=800', 
    capacity: 12, size: 35, type: RoomType.teamRoom,
    location: 'ชั้น 24', amenities: ['Coffee Station', 'High-speed Wi-Fi']
  ),
  Room(
    id: 'room_zen_pod',
    name: 'Zen Focus Pod', 
    imageUrl: 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?q=80&w=800', 
    capacity: 1, size: 6, type: RoomType.focusPod,
    location: 'ชั้น 21', amenities: ['Noise Cancellation', 'Adjustable Desk']
  ),
  Room(
    id: 'room_studio_vlog',
    name: 'Content Studio A', 
    imageUrl: 'https://images.unsplash.com/photo-1492619375914-88005aa9e8fb?q=80&w=800', 
    capacity: 4, size: 20, type: RoomType.creativeLab,
    location: 'ชั้น 18', amenities: ['Green Screen', 'Professional Lighting']
  ),
  Room(
    id: 'room_library_silent',
    name: 'The Silent Library', 
    imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=800', 
    capacity: 30, size: 100, type: RoomType.focusPod, // ใช้ Type นี้เพื่อให้กรองเจอในส่วนพื้นที่เงียบ
    location: 'ชั้น 19', amenities: ['Individual Carrels', 'No-Phone Zone']
  ),
  Room(
    id: 'room_sky_lounge',
    name: 'Skyline Meeting Room', 
    imageUrl: 'https://images.unsplash.com/photo-1431540015161-0bf868a2d407?q=80&w=800', 
    capacity: 12, size: 40, type: RoomType.executive,
    location: 'ชั้น 30', amenities: ['Panoramic View', 'Smart Glass']
  ),
  Room(
    id: 'room_coding_cave',
    name: 'Coding Cave Beta', 
    imageUrl: 'https://images.unsplash.com/photo-1517048676732-d65bc937f952?q=80&w=800', 
    capacity: 8, size: 25, type: RoomType.teamRoom,
    location: 'ชั้น 17', amenities: ['Dual Monitors', 'Standing Desks']
  ),
  Room(
    id: 'room_grand_ballroom',
    name: 'Grand Ballroom', 
    imageUrl: 'https://images.unsplash.com/photo-1511578314322-379afb476865?q=80&w=800', 
    capacity: 200, size: 500, type: RoomType.seminar,
    location: 'ชั้น 1', amenities: ['Full Stage', 'Buffet Area']
  ),
];