import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/message_archive.dart';

/// Quick archive commands above the message field, in a conversation with a
/// node that keeps an archive of the public channel. "Archive" sends at once;
/// "find" and "from" only start the text so the person can add the words.
class ArchiveCommandBar extends StatelessWidget {
  final ArchiveCommands commands;
  final bool enabled;
  final void Function(String command) onSend;
  final void Function(String start) onStart;

  const ArchiveCommandBar({
    super.key,
    required this.commands,
    required this.onSend,
    required this.onStart,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget chip(String key, String label, VoidCallback action, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ActionChip(
        key: ValueKey('archive-cmd-$key'),
        avatar: icon == null ? null : Icon(icon, size: 16),
        label: Text(label),
        onPressed: enabled ? action : null,
      ),
    );
    return Container(
      key: const ValueKey('archive-command-bar'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Tooltip(message: l10n.archiveHostedHere, child: const Icon(Icons.inventory_2_outlined, size: 18)),
            ),
            chip('archive', commands.archive, () => onSend(commands.archive)),
            chip('find', commands.find.trim(), () => onStart(commands.find), icon: Icons.search),
            chip('from', commands.from.trim(), () => onStart(commands.from), icon: Icons.person_search_outlined),
          ],
        ),
      ),
    );
  }
}
