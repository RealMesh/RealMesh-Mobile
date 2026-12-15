import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/packet_log.dart';
import '../providers/bluetooth_provider.dart';

typedef PacketLogLoader = Future<PacketLogPage?> Function({int? since, int limit, bool? on, bool clear});

/// The node's packet log (firmware 0.16.0), read every few seconds while open.
class PacketLogScreen extends StatefulWidget {
  /// Reads the log; the connected node's by default (tests pass their own)
  final PacketLogLoader? load;
  final Duration every;

  const PacketLogScreen({super.key, this.load, this.every = const Duration(seconds: 3)});

  @override
  State<PacketLogScreen> createState() => _PacketLogScreenState();
}

class _PacketLogScreenState extends State<PacketLogScreen> {
  final PacketLogBook _book = PacketLogBook();
  Timer? _timer;
  bool _loading = true;
  bool _supported = true;
  bool _paused = false;
  bool _reading = false;
  bool _busy = false;
  PacketDirection? _only;
  bool _hideControl = false;
  int _capacity = 48;

  PacketLogLoader get _load => widget.load ?? context.read<BluetoothProvider>().packetLog;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _read();
      if (mounted) _timer = Timer.periodic(widget.every, (_) => _paused ? null : _read());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Reads everything new, a page of 20 at a time (at most 5 pages per tick)
  Future<void> _read() async {
    if (_reading) return;
    _reading = true;
    try {
      for (var i = 0; i < 5; i++) {
        final page = await _load(since: _book.since, limit: 20);
        if (!mounted) return;
        if (page == null) {
          if (_loading) setState(() => _supported = false);
          break;
        }
        _book.add(page);
        _capacity = page.capacity;
        if (!page.more) break;
      }
    } finally {
      _reading = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _change({bool? on, bool clear = false}) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context)!.packetLogUnsupported;
    setState(() => _busy = true);
    try {
      final page = await _load(since: _book.since, limit: 20, on: on, clear: clear);
      if (!mounted) return;
      if (page == null) {
        messenger.showSnackBar(SnackBar(content: Text(failed)));
        return;
      }
      if (clear) _book.clear();
      setState(() => _book.add(page));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l10n.packetLogClearConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          TextButton(
            key: const Key('packet-log-clear-yes'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.packetLogClear),
          ),
        ],
      ),
    );
    if (ok == true) await _change(clear: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.packetLogTitle),
        actions: [
          if (_supported && !_loading) ...[
            IconButton(
              key: const Key('packet-log-pause'),
              tooltip: _paused ? l10n.packetLogResume : l10n.packetLogPause,
              icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
              onPressed: () => setState(() => _paused = !_paused),
            ),
            IconButton(
              key: const Key('packet-log-clear'),
              tooltip: l10n.packetLogClear,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _busy ? null : _confirmClear,
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : !_supported
          ? Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.packetLogUnsupported)),
            )
          : _body(context, l10n),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    final shown = _book.filtered(_only, hideControl: _hideControl);
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                key: const Key('packet-log-switch'),
                title: Text(l10n.packetLogOn),
                subtitle: Text(l10n.packetLogOnHint(_capacity)),
                value: _book.on,
                onChanged: _busy ? null : (v) => _change(on: v),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.packetLogCounters(_book.received, _book.sent, _book.dropped)),
                    if (_book.drops.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final d in _book.drops.entries)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text('${dropReasonText(l10n, d.key)}: ${d.value}'),
                              ),
                          ],
                        ),
                      ),
                    if (_book.lost > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.packetLogLost(_book.lost),
                          key: const Key('packet-log-lost'),
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final (dir, label) in [
                (null, l10n.packetLogAll),
                (PacketDirection.received, l10n.packetLogReceived),
                (PacketDirection.sent, l10n.packetLogSent),
                (PacketDirection.dropped, l10n.packetLogDropped),
              ])
                ChoiceChip(
                  key: Key('packet-log-filter-${dir?.name ?? 'all'}'),
                  label: Text(label),
                  selected: _only == dir,
                  onSelected: (_) => setState(() => _only = dir),
                ),
              FilterChip(
                key: const Key('packet-log-hide-control'),
                label: Text(l10n.packetLogHideControl),
                selected: _hideControl,
                onSelected: (v) => setState(() => _hideControl = v),
              ),
            ],
          ),
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.packetLogEmpty)),
          )
        else
          for (final e in shown) PacketLogTile(entry: e, now: now),
      ],
    );
  }
}

String dropReasonText(AppLocalizations l10n, String reason) => switch (reason) {
  'duplicate' => l10n.packetLogDropDuplicate,
  'own echo' => l10n.packetLogDropOwnEcho,
  'invalid' => l10n.packetLogDropInvalid,
  'blocked' => l10n.packetLogDropBlocked,
  'filtered' => l10n.packetLogDropFiltered,
  'queue full' => l10n.packetLogDropQueueFull,
  'send failed' => l10n.packetLogDropSendFailed,
  _ => reason,
};

String packetAgeText(AppLocalizations l10n, Duration age) {
  final s = age.inSeconds < 0 ? 0 : age.inSeconds;
  if (s < 120) return l10n.packetLogAgeSeconds(s);
  if (s < 7200) return l10n.packetLogAgeMinutes(s ~/ 60);
  return l10n.packetLogAgeHours(s ~/ 3600);
}

class PacketLogTile extends StatelessWidget {
  final PacketLogEntry entry;
  final DateTime now;

  const PacketLogTile({super.key, required this.entry, required this.now});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final e = entry;
    final (icon, color) = switch (e.direction) {
      PacketDirection.received => (Icons.south_west, Colors.green.shade700),
      PacketDirection.sent => (Icons.north_east, scheme.primary),
      PacketDirection.dropped => (Icons.block, scheme.error),
    };
    final details = <String>[
      '#${e.idHex}',
      if (e.part > 0) l10n.packetLogPart(e.part),
      l10n.packetLogHops(e.hops, e.maxHops),
      '${e.length} B',
      'p${e.priority}',
      if (e.rssi != null) '${e.rssi} dBm',
      if (e.snr != null) '${e.snr!.toStringAsFixed(1)} dB',
      if (e.reason != null) dropReasonText(l10n, e.reason!),
      packetAgeText(l10n, now.difference(e.at)),
    ];
    return ListTile(
      key: Key('packet-log-entry-${e.seq}'),
      dense: true,
      leading: Icon(icon, color: color),
      title: Text('${e.type}  ${e.from} → ${e.to}', maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details.join(' · ')),
    );
  }
}
