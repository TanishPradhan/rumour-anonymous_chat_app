import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rumour/domain/repository/room_repository.dart';
import 'package:uuid/uuid.dart';
import '../model/room_model.dart';

class RoomRepositoryImpl implements RoomRepository {
  final FirebaseFirestore _firestore;

  RoomRepositoryImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference get _rooms => _firestore.collection('rooms');

  @override
  Future<RoomModel?> createRoom({
    required String roomCode,
    required String userId,
  }) async {
    String roomId = Uuid().v4();
    final doc = _rooms.doc(roomId);
    final snap = await doc.get();
    if (!snap.exists) {
      String roomName = 'Room $roomCode';

      await doc.set({
        'room_id': roomId,
        'room_code': roomCode,
        'room_name': roomName,
        'user_id': userId,
        'created_at': FieldValue.serverTimestamp(),
        'last_message_at': FieldValue.serverTimestamp(),
      });

      return RoomModel(
        roomId: roomId,
        roomCode: roomCode,
        roomName: roomName,
        userId: userId,
      );
    } else {
      return null;
    }
  }

  @override
  Future<int?> getMembersCount({required String roomCode}) async {
    final docs = _rooms.where('room_code', isEqualTo: roomCode);

    final countSnapshot = await docs.count().get();

    return countSnapshot.count;
  }
}
