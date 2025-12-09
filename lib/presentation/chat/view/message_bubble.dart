import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rumour/data/model/message_model.dart';
import 'package:rumour/utils/colors.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const MessageBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(16);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0, left: isMe ? 40.0 : 0.0, right: isMe ? 0.0 : 40.0),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isMe ? "You" : "@${message.userName}",
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: CustomColors.primaryTextColor,
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isMe
                    ? CustomColors.secondaryColor
                    : CustomColors.otherUserMessageBubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: isMe ? radius : Radius.zero,
                  topRight: isMe ? Radius.zero : radius,
                  bottomLeft: radius,
                  bottomRight: radius,
                ),
              ),
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                spacing: 4.0,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,
                      color: isMe
                          ? CustomColors.secondaryColorText
                          : CustomColors.primaryTextColor,
                    ),
                  ),
                  Text(
                    DateFormat("hh:mm aa").format(message.createdAt),
                    style: TextStyle(
                      fontSize: 10.0,
                      color: isMe
                          ? CustomColors.secondaryColorText
                          : CustomColors.primaryColorTime,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
