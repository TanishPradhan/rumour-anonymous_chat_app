import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rumour/domain/model/message_fetch_model.dart';
import 'package:rumour/data/model/message_model.dart';
import 'package:rumour/domain/repository/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepositoryImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _messagesCollection =>
      _firestore.collection('messages');

  @override
  Stream<MessageFetchModel> listenLatestMessages(
    String roomId, {
    int limit = 10,
  }) {
    return _messagesCollection
        .where('room_id', isEqualTo: roomId)
        .orderBy('created_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          final messages = snapshot.docs
              .map((e) => MessageModel.fromDoc(e))
              .toList();
          messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

          final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
          final hasMore = snapshot.docs.length == limit;

          return MessageFetchModel(
            messages: messages,
            lastDoc: lastDoc,
            hasMore: hasMore,
          );
        });
  }

  @override
  Future<MessageFetchModel?> loadMore({
    required String roomId,
    required DocumentSnapshot<Object?> lastDoc,
    int limit = 5,
  }) async {
    final querySnapshot = await _messagesCollection
        .where('room_id', isEqualTo: roomId)
        .orderBy('created_at', descending: true)
        .startAfterDocument(lastDoc)
        .limit(limit)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final messages = querySnapshot.docs
          .map((e) => MessageModel.fromDoc(e))
          .toList();
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      final last = querySnapshot.docs.last;
      final hasMore = querySnapshot.docs.length == limit;

      return MessageFetchModel(
        messages: messages,
        lastDoc: last,
        hasMore: hasMore,
      );
    }

    return null;
  }

  @override
  Future<void> sendMessage({
    required String roomCode,
    required String message,
    required String userId,
    required String userName,
  }) async {
    await _messagesCollection.add({
      'room_id': roomCode,
      'user_id': userId,
      'user_name': userName,
      'text': message,
      'created_at': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('rooms').doc(roomCode).update({
      'last_message_at': FieldValue.serverTimestamp(),
    });
  }
}
