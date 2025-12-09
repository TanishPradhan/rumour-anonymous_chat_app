import 'dart:io';
import 'package:http/http.dart';
import 'package:rumour/data/dao/get_random_user.dart';
import 'package:rumour/data/dao/user_identity_data_source.dart';
import 'package:rumour/domain/repository/room_repository.dart';

class RoomSetupUseCase {
  final RoomRepository _roomRepository;
  final UserIdentityDataSource _roomLocalDb;
  final GetRandomUser _getRandomUser;

  RoomSetupUseCase({
    required RoomRepository roomRepository,
    required UserIdentityDataSource roomLocalDb,
    required GetRandomUser getRandomUser,
  }) : _roomRepository = roomRepository,
       _roomLocalDb = roomLocalDb,
       _getRandomUser = getRandomUser;

  Future<String?> execute({required String roomCode}) async {
    try {
      final room = _roomLocalDb.getRoomIdentity(roomCode);
      if (room != null) {
        return roomCode;
      }

      final user = await _getRandomUser.getRandomUser();

      if (user != null) {
        await _roomLocalDb.saveRoomIdentity(user.copyWith(roomId: roomCode));
        final room = await _roomRepository.createRoom(
          roomCode: roomCode,
          userId: user.userId,
        );
        if (room != null) {
          return room.roomCode;
        }
      }
    } on SocketException {
      rethrow;
    } on ClientException {
      rethrow;
    }

    return null;
  }
}
