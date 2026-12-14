import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/node_status.dart';

/// Warns that another node holds this node's name; only an SOS can go out
/// until the owner picks another one.
class NameTakenCard extends StatelessWidget {
  final String address;
  final NameTaken info;
  final VoidCallback? onRename;

  const NameTakenCard({super.key, required this.address, required this.info, this.onRename});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hours = info.freeInHours;
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge_outlined, color: Colors.red[800]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.nameTakenTitle(address),
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[900])),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.nameTakenBody),
            if (info.toldBy.isNotEmpty) Text(l10n.nameTakenToldBy(info.toldBy), style: Theme.of(context).textTheme.bodySmall),
            if (hours > 0) Text(l10n.nameTakenFreeIn(hours), style: Theme.of(context).textTheme.bodySmall),
            if (onRename != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.edit),
                  label: Text(l10n.nameTakenRename),
                  onPressed: onRename,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
