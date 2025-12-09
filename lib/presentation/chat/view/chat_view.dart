import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rumour/injection/injection.dart';
import 'package:rumour/presentation/chat/bloc/chat_bloc.dart';
import 'package:rumour/presentation/chat/bloc/chat_event.dart';
import 'package:rumour/presentation/chat/bloc/chat_state.dart';
import 'package:rumour/utils/colors.dart';

class ChatView extends StatefulWidget {
  final String roomCode;

  const ChatView({super.key, required this.roomCode});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  TextEditingController textController = TextEditingController();
  late ChatBloc chatBloc;
  FocusNode textFieldFocusNode = FocusNode();
  ScrollController scrollController = ScrollController();
  List<Widget> items = [];
  int? membersCount;
  ChatStatus status = ChatStatus.acknowledgePending;
  bool autoScrollEnabled = true;

  @override
  void initState() {
    chatBloc = ChatBloc(
      roomLocalDb: mainModule(),
      chatRepository: mainModule(),
      roomRepository: mainModule(),
    );
    chatBloc.add(InitialChatEvent(roomCode: widget.roomCode));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BlocProvider(
          create: (context) => chatBloc,
          child: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              if (state.items != null && state.items!.isNotEmpty) {
                items = state.items!;
              }
              textController.text = state.typedMessage ?? "";
              membersCount = state.membersCount;
              status = state.chatStatus ?? ChatStatus.acknowledgePending;
              autoScrollEnabled = state.autoScrollEnabled ?? true;

              if (state.chatStatus == ChatStatus.acknowledgeSuccess &&
                  autoScrollEnabled) {
                Future.delayed(
                  Duration(milliseconds: 200),
                  () => scrollController.animateTo(
                    scrollController.position.maxScrollExtent,
                    duration: Duration(milliseconds: 400),
                    curve: Curves.easeIn,
                  ),
                );
              }

              return Column(
                children: [
                  Container(
                    color: CustomColors.backgroundColor,
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: CustomColors.primaryColorVarient,
                            ),
                            child: Icon(
                              Icons.chevron_left,
                              size: 32.0,
                              color: CustomColors.whiteColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                "Room #${widget.roomCode}",
                                style: TextStyle(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w700,
                                  color: CustomColors.primaryTextColor,
                                ),
                              ),
                              if (membersCount != null)
                                Text(
                                  "$membersCount Member",
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w400,
                                    color: CustomColors.secondaryTextColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: 40.0),
                      ],
                    ),
                  ),
                  if (status == ChatStatus.acknowledgePending) ...[
                    Expanded(
                      child: AcknowledgePendingState(
                        userName: state.user?.userName ?? "",
                        onTap: () =>
                            chatBloc.add(AcknowledgementButtonPressed()),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification.metrics.pixels <=
                                  notification.metrics.minScrollExtent + 20 &&
                              state.messageFetchModel != null &&
                              state.messageFetchModel!.hasMore == true &&
                              state.chatStatus ==
                                  ChatStatus.acknowledgeSuccess &&
                              state.moreChatLoading == false &&
                              state.messageFetchModel?.lastDoc != null) {
                            chatBloc.add(
                              LoadMoreMessagesEvent(
                                roomCode: widget.roomCode,
                                lastDoc: state.messageFetchModel!.lastDoc!,
                              ),
                            );
                          }
                          return false;
                        },
                        child: ListView.builder(
                          itemCount: items.length,
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemBuilder: (BuildContext context, int index) {
                            return items[index];
                          },
                        ),
                      ),
                    ),
                    GestureDetector(
                      onVerticalDragDown: (drag) =>
                          textFieldFocusNode.unfocus(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          spacing: 16.0,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                  vertical: 2.0,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      CustomColors.otherUserMessageBubbleColor,
                                  borderRadius: BorderRadius.circular(30.0),
                                ),
                                child: TextField(
                                  focusNode: textFieldFocusNode,
                                  controller: textController,
                                  style: TextStyle(
                                    color: CustomColors.primaryTextColor,
                                  ),
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    hintText: "Type a message",
                                    border: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                if (state.user != null &&
                                    textController.text.isNotEmpty) {
                                  chatBloc.add(
                                    SendMessageEvent(
                                      roomCode: widget.roomCode,
                                      message: textController.text.trim(),
                                      userId: state.user!.userId,
                                      userName: state.user!.userName,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.only(
                                  left: 16.0,
                                  right: 12.0,
                                  top: 12.0,
                                  bottom: 12.0,
                                ),
                                decoration: BoxDecoration(
                                  color: CustomColors.secondaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Transform.rotate(
                                  angle: 3.14 / 0.57,
                                  child: Icon(Icons.send),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class AcknowledgePendingState extends StatelessWidget {
  final String userName;
  final VoidCallback onTap;

  const AcknowledgePendingState({
    super.key,
    required this.userName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 50.0,
              horizontal: 12.0,
            ),
            decoration: BoxDecoration(
              color: CustomColors.primaryColor,
              borderRadius: BorderRadius.circular(16.0),
            ),
            margin: const EdgeInsets.only(bottom: 30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8.0,
              children: [
                Text(
                  "For this room, you are",
                  style: TextStyle(
                    fontSize: 14.0,
                    color: CustomColors.primaryColorTime,
                  ),
                ),
                ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return LinearGradient(
                      colors: <Color>[
                        CustomColors.userNameGradientStart,
                        CustomColors.userNameGradientEnd,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 30.0));
                  },
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    userName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 60.0,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    "This is your anonymous identifier, visible only to others in this room.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,
                      color: CustomColors.primaryColorTime,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: BoxDecoration(
                color: CustomColors.secondaryColor,
                borderRadius: BorderRadius.circular(16.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Text(
                  "Acknowledge and continue",
                  style: TextStyle(
                    fontSize: 18.0,
                    color: CustomColors.backgroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
