import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Nodes whose messages the connected node hides, with unblock and add.
class BlockedNodesCard extends StatelessWidget {
  final List<String> blocked;
  final int hidden;
  final void Function(String address) onUnblock;
  final VoidCallback? onAdd;

  const BlockedNodesCard({
    super.key,
    required this.blocked,
    required this.onUnblock,
    this.hidden = 0,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.blockedNodes, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.blockedHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            if (blocked.isEmpty) Text(l10n.noBlocked),
            ...blocked.map((a) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.block),
                  title: Text(a),
                  trailing: TextButton(
                    onPressed: () => onUnblock(a),
                    child: Text(l10n.unblockNode),
                  ),
                )),
            if (hidden > 0) Text(l10n.blockedCount(hidden), style: theme.textTheme.bodySmall),
            if (onAdd != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.blockNode),
                  onPressed: onAdd,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
