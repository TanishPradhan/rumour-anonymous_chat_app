import 'package:hive/hive.dart';
import 'package:rumour/data/model/user_identity_model.dart';

part 'user_model_local.g.dart';

@HiveType(typeId: 0)
class UserModelLocal extends HiveObject {
  @HiveField(0)
  final String? roomId;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String userName;

  UserModelLocal({
    this.roomId,
    required this.userId,
    required this.userName,
  });

  UserIdentityModel toEntity() => UserIdentityModel(
    roomId: roomId,
    userId: userId,
    userName: userName
  );

  factory UserModelLocal.fromEntity(UserIdentityModel entity) =>
      UserModelLocal(
        roomId: entity.roomId,
        userId: entity.userId,
        userName: entity.userName,
      );
}