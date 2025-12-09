import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rumour/utils/colors.dart';

class DateSeparator extends StatelessWidget {
  final DateTime date;

  const DateSeparator({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final text = date.day < DateTime.now().day
        ? DateFormat.yMMMd().format(date)
        : "Today";
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            decoration: BoxDecoration(
              color: CustomColors.primaryColorVarient,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: CustomColors.secondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
