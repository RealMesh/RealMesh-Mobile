import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/network_stats.dart';

/// The node's counters as label/value rows (used in a bottom sheet).
class NetworkStatsView extends StatelessWidget {
  final NetworkStats stats;
  const NetworkStatsView({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = <MapEntry<String, String>>[
      if (stats.noiseFloor != null) MapEntry(l10n.adminNoise, '${stats.noiseFloor} dBm'),
      if (stats.averageRssi != null) MapEntry(l10n.adminRssi, '${stats.averageRssi!.round()} dBm'),
      MapEntry(l10n.adminAirtimeHour, '${stats.airtimeSeconds} s (${stats.dutyPercent}%)'),
      MapEntry(l10n.adminSent, '${stats.sent}'),
      MapEntry(l10n.adminReceived, '${stats.received}'),
      MapEntry(l10n.messageDelivered, '${stats.delivered}'),
      MapEntry(l10n.messageFailed, '${stats.failed}'),
      MapEntry(l10n.adminForwarded, '${stats.forwarded}'),
      MapEntry(l10n.adminSkipped, '${stats.relaysSkipped}'),
      MapEntry(l10n.adminAgain, '${stats.hopResends}'),
      MapEntry(l10n.adminDuplicates, '${stats.duplicates}'),
      MapEntry(l10n.adminRxErrors, '${stats.receiveErrors}'),
      MapEntry(l10n.adminBusy, '${stats.channelBusy}'),
      if (stats.staticRouted > 0) MapEntry(l10n.statsStaticRouted, '${stats.staticRouted}'),
      if (stats.nameConflicts > 0) MapEntry(l10n.statsNameConflicts, '${stats.nameConflicts}'),
      if (stats.routesLostSent > 0 || stats.routesLostHeard > 0)
        MapEntry(l10n.statsRoutesLost, '${stats.routesLostSent} / ${stats.routesLostHeard}'),
      if (stats.routesBackSent > 0 || stats.routesBackHeard > 0)
        MapEntry(l10n.statsRoutesBack, '${stats.routesBackSent} / ${stats.routesBackHeard}'),
      if (stats.filteredSenders > 0 || stats.filteredTypes > 0)
        MapEntry(l10n.statsFiltered, '${stats.filteredSenders} / ${stats.filteredTypes}'),
      if (stats.prioritiesCapped > 0) MapEntry(l10n.statsPrioritiesCapped, '${stats.prioritiesCapped}'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stats.noisy)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange[700], size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.noisyHere)),
              ],
            ),
          ),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(row.key, style: const TextStyle(color: Colors.black54))),
                Text(row.value, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    );
  }
}
