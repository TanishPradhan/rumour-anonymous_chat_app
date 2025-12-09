import 'package:flutter/material.dart';
import 'package:rumour/domain/model/message_fetch_model.dart';
import 'package:rumour/data/model/user_identity_model.dart';

class ChatState {
  final MessageFetchModel? messageFetchModel;
  final String? typedMessage;
  final List<Widget>? items;
  final UserIdentityModel? user;
  final int? membersCount;
  final ChatStatus? chatStatus;
  final bool? moreChatLoading;
  final bool? autoScrollEnabled;

  ChatState({
    this.messageFetchModel,
    this.typedMessage,
    this.items,
    this.user,
    this.membersCount,
    this.chatStatus,
    this.moreChatLoading,
    this.autoScrollEnabled,
  });

  ChatState copyWith({
    MessageFetchModel? messageFetchModel,
    String? typedMessage,
    List<Widget>? items,
    UserIdentityModel? user,
    int? membersCount,
    ChatStatus? chatStatus,
    bool? moreChatLoading,
    bool? autoScrollEnabled,
  }) {
    return ChatState(
      messageFetchModel: messageFetchModel ?? this.messageFetchModel,
      typedMessage: typedMessage ?? this.typedMessage,
      items: items ?? this.items,
      user: user ?? this.user,
      membersCount: membersCount ?? this.membersCount,
      chatStatus: chatStatus ?? this.chatStatus,
      moreChatLoading: moreChatLoading ?? this.moreChatLoading,
      autoScrollEnabled: autoScrollEnabled ?? this.autoScrollEnabled,
    );
  }
}

enum ChatStatus { acknowledgePending, acknowledgeSuccess }
