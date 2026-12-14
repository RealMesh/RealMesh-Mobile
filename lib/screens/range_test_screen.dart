import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/range_test.dart';
import '../providers/bluetooth_provider.dart';

/// Range test to one node: probes at a fixed interval, with loss and signal.
/// Walk or drive with this phone and its node; the other node stays put.
class RangeTestScreen extends StatefulWidget {
  final String target;

  const RangeTestScreen({super.key, required this.target});

  @override
  State<RangeTestScreen> createState() => _RangeTestScreenState();
}

class _RangeTestScreenState extends State<RangeTestScreen> {
  double _count = 20;
  double _interval = 30;
  bool _busy = false;

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final error = await context
        .read<BluetoothProvider>()
        .startRangeTest(widget.target, _count.round(), _interval.round());
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${l10n.error}: $error')));
    }
  }

  Future<void> _copyCsv(RangeTestSession session) async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: session.toCsv()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.rangeCsvCopied)));
  }

  static Color _signalColor(double snr) {
    if (snr >= 0) return Colors.green;
    if (snr >= -10) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = context.watch<BluetoothProvider>();
    final session = provider.rangeTest?.target == widget.target ? provider.rangeTest : null;
    final running = session?.active == true;

    final children = <Widget>[
      Text(widget.target, style: theme.textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(l10n.rangeTestHelp, style: theme.textTheme.bodySmall),
      const SizedBox(height: 16),
    ];

    if (!running) {
      children.addAll([
        Text('${l10n.rangeProbes}: ${_count.round()}'),
        Slider(value: _count, min: 5, max: 100, divisions: 19, onChanged: (v) => setState(() => _count = v)),
        Text('${l10n.rangeInterval}: ${_interval.round()} s'),
        Slider(value: _interval, min: 10, max: 120, divisions: 11, onChanged: (v) => setState(() => _interval = v)),
        Text(l10n.rangeAirtimeHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _busy || !provider.isConnected ? null : _start,
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.rangeStart),
        ),
      ]);
    } else {
      children.add(OutlinedButton.icon(
        onPressed: provider.stopRangeTest,
        icon: const Icon(Icons.stop),
        label: Text(l10n.rangeStop),
      ));
    }

    if (session != null) {
      final s = session.summary;
      children.addAll([
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(running ? l10n.rangeRunning : (session.stopped ? l10n.rangeStopped : l10n.rangeDone),
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('${l10n.rangeAnswered}: ${s.answered} / ${s.sent} (${s.count})'),
                Text('${l10n.rangeLoss}: ${s.lossPercent}%'),
                if (s.avgRssi != null)
                  Text('RSSI ${s.minRssi}…${s.maxRssi} dBm · ${l10n.rangeAverage} ${s.avgRssi} dBm'),
                if (s.avgSnr != null) Text('SNR ${l10n.rangeAverage} ${s.avgSnr!.toStringAsFixed(1)} dB'),
                if (session.probes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _copyCsv(session),
                    icon: const Icon(Icons.copy),
                    label: Text(l10n.rangeCopyCsv),
                  ),
                ],
              ],
            ),
          ),
        ),
      ]);
      for (final p in session.probes.reversed) {
        final time = '${p.at.hour.toString().padLeft(2, '0')}:${p.at.minute.toString().padLeft(2, '0')}:'
            '${p.at.second.toString().padLeft(2, '0')}';
        children.add(ListTile(
          dense: true,
          leading: Icon(p.success ? Icons.check_circle : Icons.cancel,
              color: p.success ? _signalColor(p.snrBack) : Colors.red),
          title: Text(p.success
              ? '${l10n.traceThere} ${p.rssiThere} dBm / ${p.snrThere.toStringAsFixed(1)} dB · '
                  '${l10n.traceBack} ${p.rssiBack} dBm / ${p.snrBack.toStringAsFixed(1)} dB'
              : l10n.rangeLost),
          subtitle: Text(p.success && p.hops > 1 ? '$time · ${p.hops} ${l10n.hopsCount}' : time),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rangeTest)),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
