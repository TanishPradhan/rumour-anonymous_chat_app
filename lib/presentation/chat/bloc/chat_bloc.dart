import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rumour/data/dao/user_identity_data_source.dart';
import 'package:rumour/data/model/message_model.dart';
import 'package:rumour/domain/repository/chat_repository.dart';
import 'package:rumour/domain/repository/room_repository.dart';
import 'package:rumour/presentation/chat/bloc/chat_event.dart';
import 'package:rumour/presentation/chat/bloc/chat_state.dart';
import 'package:bloc/bloc.dart';
import 'package:rumour/presentation/chat/view/date_separator.dart';
import 'package:rumour/presentation/chat/view/message_bubble.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final UserIdentityDataSource roomLocalDb;
  final ChatRepository chatRepository;
  final RoomRepository roomRepository;

  StreamSubscription? chatStream;

  ChatBloc({
    required this.roomLocalDb,
    required this.chatRepository,
    required this.roomRepository,
  }) : super(ChatState()) {
    on<InitialChatEvent>(_onInitialChatEvent);

    on<AcknowledgementButtonPressed>(_onAcknowledgeButtonPressed);

    on<SendMessageEvent>(_onSendMessage);

    on<LoadMoreMessagesEvent>(_onLoadMoreMessageEvent);
  }

  void _onInitialChatEvent(
    InitialChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    final items = <Widget>[];
    int? roomMembersCount;

    final user = roomLocalDb.getRoomIdentity(event.roomCode);
    emit(state.copyWith(user: user));

    try {
      roomMembersCount = await roomRepository.getMembersCount(
        roomCode: event.roomCode,
      );
    } catch (e) {}

    await emit.onEach(
      chatRepository.listenLatestMessages(event.roomCode),
      onData: (data) {
        final messageFetchModel = data;
        items.clear();
        DateTime? lastDate;

        for (final msg in messageFetchModel.messages) {
          final msgDate = DateTime(
            msg.createdAt.year,
            msg.createdAt.month,
            msg.createdAt.day,
          );
          if (lastDate == null || msgDate.isAfter(lastDate)) {
            items.add(DateSeparator(date: msgDate));
            lastDate = msgDate;
          }

          final isMe = msg.userId == user?.userId;

          items.add(MessageBubble(message: msg, isMe: isMe));
          emit(
            state.copyWith(
              items: items,
              user: user,
              messageFetchModel: messageFetchModel,
              membersCount: roomMembersCount,
              moreChatLoading: false,
            ),
          );
        }
      },
    );
  }

  void _onAcknowledgeButtonPressed(
    AcknowledgementButtonPressed event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(chatStatus: ChatStatus.acknowledgeSuccess));
  }

  void _onSendMessage(SendMessageEvent event, Emitter<ChatState> emit) async {
    emit(state.copyWith(autoScrollEnabled: true));
    await chatRepository.sendMessage(
      roomCode: event.roomCode,
      message: event.message,
      userId: event.userId,
      userName: event.userName,
    );

    emit(state.copyWith(typedMessage: ""));
    await Future.delayed(
      Duration(milliseconds: 400),
      () => emit(state.copyWith(autoScrollEnabled: false)),
    );
  }

  void _onLoadMoreMessageEvent(
    LoadMoreMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(moreChatLoading: true));

    final items = <Widget>[];
    DateTime? lastDate;

    final messageFetchModel = await chatRepository.loadMore(
      roomId: event.roomCode,
      lastDoc: event.lastDoc,
    );

    if (messageFetchModel == null) {
      emit(
        state.copyWith(
          moreChatLoading: false,
          messageFetchModel: state.messageFetchModel?.copyWith(hasMore: false),
        ),
      );
    } else {
      final messages =
          (state.messageFetchModel?.messages ?? <MessageModel>[]) +
          messageFetchModel.messages;

      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      for (final msg in messages) {
        final msgDate = DateTime(
          msg.createdAt.year,
          msg.createdAt.month,
          msg.createdAt.day,
        );
        if (lastDate == null || msgDate.isAfter(lastDate)) {
          items.add(DateSeparator(date: msgDate));
          lastDate = msgDate;
        }

        final isMe = msg.userId == state.user?.userId;

        items.add(MessageBubble(message: msg, isMe: isMe));
        emit(
          state.copyWith(
            items: items,
            messageFetchModel: state.messageFetchModel?.copyWith(
              messages: messages,
              lastDoc: messageFetchModel.lastDoc,
              hasMore: messageFetchModel.hasMore,
            ),
            moreChatLoading: false,
            autoScrollEnabled: false,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    chatStream?.cancel();
    return super.close();
  }
}
