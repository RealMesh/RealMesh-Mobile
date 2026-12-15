import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/node_time.dart';

/// The connected node's clock (firmware 0.13.0): its time, where it came
/// from, and a button that sets it from the phone.
class NodeTimeCard extends StatelessWidget {
  /// Null when the node didn't answer "time" (firmware older than 0.13.0).
  final NodeTime? time;

  /// The phone's time, to show how far the node is off.
  final DateTime now;
  final bool busy;
  final VoidCallback? onSetFromPhone;

  const NodeTimeCard({super.key, required this.time, required this.now, this.busy = false, this.onSetFromPhone});

  static String sourceName(AppLocalizations l10n, NodeTimeSource source) => switch (source) {
    NodeTimeSource.phone => l10n.timeSourcePhone,
    NodeTimeSource.mesh => l10n.timeSourceMesh,
    NodeTimeSource.manual => l10n.timeSourceManual,
    NodeTimeSource.none => l10n.timeSourceNone,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = time;
    final lines = <Widget>[];
    if (t == null) {
      lines.add(Text(l10n.timeUnsupported, key: const Key('time-unsupported')));
    } else if (!t.valid) {
      lines.add(Text(l10n.timeUnknown, key: const Key('time-unknown')));
    } else {
      final local = t.utc!.toLocal();
      lines.add(
        Text(
          DateFormat('yyyy-MM-dd HH:mm').format(local),
          key: const Key('time-value'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
      lines.add(Text(l10n.timeSourceLine(sourceName(l10n, t.source), t.stratum, t.ageMinutes)));
      final off = t.offsetFrom(now)!;
      if (t.isOff(now)) {
        lines.add(
          Text(
            l10n.timeOffBy(off.inMinutes.abs()),
            key: const Key('time-off'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );
      }
    }
    if (t != null && (t.fromPhone + t.fromMesh + t.refused + t.answers) > 0) {
      lines.add(
        Text(l10n.timeCounters(t.fromPhone, t.fromMesh, t.refused, t.answers), key: const Key('time-counters')),
      );
    }
    if (t != null && t.caughtUpMinutes > 0) {
      lines.add(Text(l10n.timeCaughtUp(t.caughtUpMinutes), key: const Key('time-caught-up')));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.timeTitle, style: Theme.of(context).textTheme.titleSmall)),
              ],
            ),
            const SizedBox(height: 8),
            ...lines,
            if (t != null) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                key: const Key('time-set-phone'),
                onPressed: busy ? null : onSetFromPhone,
                icon: const Icon(Icons.phone_android),
                label: Text(l10n.timeSetFromPhone),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
