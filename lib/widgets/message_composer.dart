import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'feedback.dart';

/// The text field and send button under comments and chats.
class MessageComposer extends StatefulWidget {
  const MessageComposer({
    super.key,
    required this.hint,
    required this.maxLength,
    required this.onSend,
    this.leading,
  });

  final String hint;
  final int maxLength;
  final Future<void> Function(String text) onSend;
  final Widget? leading;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    final sent = await runAction(context, () => widget.onSend(text));
    // Give the text back after a failure, unless something new was typed meanwhile.
    if (!sent && mounted && _controller.text.isEmpty) _controller.text = text;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: [
              ?widget.leading,
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: widget.maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: widget.hint, counterText: ''),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send',
                onPressed: _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
