import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class InitialChatEvent extends ChatEvent {
  final String roomCode;

  const InitialChatEvent({required this.roomCode});
  @override
  List<Object?> get props => [];
}

class AcknowledgementButtonPressed extends ChatEvent {
  const AcknowledgementButtonPressed();

  @override
  List<Object?> get props => [];
}

class SendMessageEvent extends ChatEvent {
  final String roomCode;
  final String message;
  final String userId;
  final String userName;

  const SendMessageEvent({
    required this.roomCode,
    required this.message,
    required this.userId,
    required this.userName,
  });
  @override
  List<Object?> get props => [];
}

class LoadMoreMessagesEvent extends ChatEvent {
  final String roomCode;
  final DocumentSnapshot<Map<String, dynamic>> lastDoc;

  const LoadMoreMessagesEvent({required this.roomCode, required this.lastDoc});
  @override
  List<Object?> get props => [];
}