import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/probe_result.dart';

/// Answers to "who hears me?": each neighbour with the signal both ways.
class ProbeResultsView extends StatelessWidget {
  final ProbeResult? result;
  final bool running;
  final DateTime? until;
  final VoidCallback? onAsk;

  const ProbeResultsView({super.key, this.result, this.running = false, this.until, this.onAsk});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final r = result;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.probeTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.probeHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        if (running) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(until == null
              ? l10n.probeWaiting
              : l10n.probeWaitingUntil(TimeOfDay.fromDateTime(until!).format(context))),
        ] else if (r == null)
          Text(l10n.probeNone)
        else if (r.empty)
          Text(l10n.probeNobody)
        else ...[
          Text(l10n.probeSummary(r.nodes.length, r.backboneCount), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          for (final n in r.nodes) _row(context, n),
        ],
        if (onAsk != null && !running)
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.wifi_tethering),
              label: Text(r == null ? l10n.probeAsk : l10n.probeAskAgain),
              onPressed: onAsk,
            ),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, ProbeNode n) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (n.quality) {
      LinkQuality.good => Colors.green[700],
      LinkQuality.fair => Colors.orange[700],
      LinkQuality.weak => Colors.red[700],
    };
    final label = switch (n.quality) {
      LinkQuality.good => l10n.linkGood,
      LinkQuality.fair => l10n.linkFair,
      LinkQuality.weak => l10n.linkWeak,
    };
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(n.backbone ? Icons.cell_tower : Icons.smartphone, color: color),
      title: Text(n.address),
      subtitle: Text([
        l10n.probeHearsUs(n.rssiThere, n.snrThere.toStringAsFixed(1)),
        l10n.probeWeHear(n.rssiHere, n.snrHere.toStringAsFixed(1)),
        if (n.lopsided) l10n.probeLopsided,
      ].join('\n')),
      trailing: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
