import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class UserIdentityModel {
  final String userId;
  final String userName;
  final String? roomId;

  UserIdentityModel({
    required this.userId,
    required this.userName,
    this.roomId,
  });

  factory UserIdentityModel.fromJson(Map<String, dynamic> map) {
    return UserIdentityModel(
      userId: Uuid().v4(),
      userName: map['name']['first'] + map['name']['last'],
    );
  }

  factory UserIdentityModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return UserIdentityModel(
      roomId: doc['room_id'],
      userId: doc['user_id'],
      userName: doc['user_name'],
    );
  }

  UserIdentityModel copyWith({
    String? userId,
    String? userName,
    String? roomId,
  }) => UserIdentityModel(
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    roomId: roomId ?? this.roomId,
  );
}
