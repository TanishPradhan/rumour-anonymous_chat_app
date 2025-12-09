import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rumour/domain/model/message_fetch_model.dart';

abstract class ChatRepository {

  Future<void> sendMessage({
    required String roomCode,
    required String message,
    required String userId,
    required String userName,
  });

  Stream<MessageFetchModel> listenLatestMessages(
    String roomId, {
    int limit = 30,
  });

  Future<MessageFetchModel?> loadMore({
    required String roomId,
    required DocumentSnapshot lastDoc,
    int limit = 30,
  });
}
