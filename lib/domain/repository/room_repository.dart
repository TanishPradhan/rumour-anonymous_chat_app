import 'package:rumour/data/model/room_model.dart';

abstract class RoomRepository {
  Future<RoomModel?> createRoom({
    required String roomCode,
    required String userId,
  });

  Future<int?> getMembersCount({required String roomCode});
}
