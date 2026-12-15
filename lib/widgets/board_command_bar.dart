import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/bulletin_board.dart';

/// Quick board commands above the message field, in a conversation with a
/// node that hosts a bulletin board. Each chip sends its command; "post"
/// only starts the text so the person can write the post.
class BoardCommandBar extends StatelessWidget {
  final BoardCommands commands;
  final bool enabled;
  final void Function(String command) onSend;
  final void Function(String start) onStartPost;

  const BoardCommandBar({
    super.key,
    required this.commands,
    required this.onSend,
    required this.onStartPost,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget chip(String key, String label, VoidCallback action, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ActionChip(
        key: ValueKey('board-cmd-$key'),
        avatar: icon == null ? null : Icon(icon, size: 16),
        label: Text(label),
        onPressed: enabled ? action : null,
      ),
    );
    return Container(
      key: const ValueKey('board-command-bar'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Tooltip(message: l10n.boardHostedHere, child: const Icon(Icons.forum_outlined, size: 18)),
            ),
            chip('new', commands.newPosts, () => onSend(commands.newPosts)),
            chip('list', commands.list, () => onSend(commands.list)),
            chip('topics', commands.topics, () => onSend(commands.topics)),
            chip('post', commands.post.trim(), () => onStartPost(commands.post), icon: Icons.edit_outlined),
            chip('help', commands.help, () => onSend(commands.help)),
          ],
        ),
      ),
    );
  }
}
