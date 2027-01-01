import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The coloured box and time around a message in direct and group chats.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.isMine, required this.sentAt, required this.child});

  final bool isMine;
  final DateTime sentAt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: isMine ? const Color(0xFF01506F) : AppColors.panel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          child,
          const SizedBox(height: 2),
          Text(
            _timeText(context),
            style: const TextStyle(fontSize: 11, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }

  String _timeText(BuildContext context) {
    final time = TimeOfDay.fromDateTime(sentAt).format(context);
    if (DateUtils.isSameDay(sentAt, DateTime.now())) return time;
    return '${MaterialLocalizations.of(context).formatShortMonthDay(sentAt)}, $time';
  }
}
