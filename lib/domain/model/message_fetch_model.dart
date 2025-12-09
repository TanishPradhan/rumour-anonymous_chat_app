import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rumour/data/model/message_model.dart';

class MessageFetchModel {
  final List<MessageModel> messages;
  final QueryDocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;

  MessageFetchModel({
    required this.messages,
    this.lastDoc,
    required this.hasMore,
  });

  MessageFetchModel copyWith({
    List<MessageModel>? messages,
    QueryDocumentSnapshot<Map<String, dynamic>>? lastDoc,
    bool? hasMore,
  }) {
    return MessageFetchModel(
      messages: messages ?? this.messages,
      lastDoc: lastDoc ?? this.lastDoc,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}