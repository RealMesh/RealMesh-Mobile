import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/known_node.dart';
import '../models/trace_result.dart';
import 'remote_admin_screen.dart';
import '../providers/bluetooth_provider.dart';
import 'range_test_screen.dart';
import 'map_screen.dart';
import '../widgets/probe_results_view.dart';

/// Nodes the connected node knows, grouped by distance, with a traceroute
/// for each one.
class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  bool _loading = false;

  Future<void> _refresh() async {
    final provider = context.read<BluetoothProvider>();
    if (!provider.isConnected) return;
    setState(() => _loading = true);
    await provider.refreshKnownNodes();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<BluetoothProvider>();
    final nodes = [...provider.knownNodes]..sort((a, b) {
        final byHops = a.hops.compareTo(b.hops);
        return byHops != 0 ? byHops : b.rssi.compareTo(a.rssi);
      });
    final direct = nodes.where((n) => n.isNeighbour).toList();
    final far = nodes.where((n) => !n.isNeighbour).toList();

    Widget body;
    if (!provider.isConnected) {
      body = _centered(l10n.networkNotConnected);
    } else if (nodes.isEmpty && !_loading) {
      body = RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(children: [const SizedBox(height: 120), _centered(l10n.networkEmpty)]),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            if (direct.isNotEmpty) _header(context, l10n.directNeighbours, direct.length),
            ...direct.map((n) => _nodeTile(context, n)),
            if (far.isNotEmpty) _header(context, l10n.hopsGroup, far.length),
            ...far.map((n) => _nodeTile(context, n)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.networkTab),
        actions: [
          if (provider.isConnected)
            IconButton(
              icon: const Icon(Icons.wifi_tethering),
              tooltip: l10n.probeTooltip,
              onPressed: () => _showProbe(context),
            ),
          if (provider.isConnected)
            IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: l10n.mapOpen,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MapScreen()),
              ),
            ),
          if (provider.isConnected)
            IconButton(
              icon: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh),
              tooltip: l10n.refresh,
              onPressed: _loading ? null : _refresh,
            ),
        ],
      ),
      body: body,
    );
  }

  void _showProbe(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Consumer<BluetoothProvider>(
            builder: (_, provider, __) => ProbeResultsView(
              result: provider.lastProbe,
              running: provider.probeRunning,
              until: provider.probeUntil,
              onAsk: provider.isConnected
                  ? () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final error = await provider.startProbe();
                      if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
                    }
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _centered(String text) => Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(text, textAlign: TextAlign.center)),
      );

  Widget _header(BuildContext context, String title, int count) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
        child: Text('$title ($count)', style: Theme.of(context).textTheme.titleSmall),
      );

  Widget _nodeTile(BuildContext context, KnownNode node) {
    final l10n = AppLocalizations.of(context)!;
    final hops = node.isNeighbour ? '' : ' · ${node.hops} ${l10n.hopsCount}';
    final battery = node.batteryPercent == null ? '' : ' · ${l10n.nodeSensors(node.batteryPercent!)}';
    return Card(
      child: ListTile(
        leading: Icon(node.stationary ? Icons.cell_tower : Icons.smartphone, color: _signalColor(node.snr)),
        title: Text(node.address),
        subtitle: Text('${node.rssi} dBm · SNR ${node.snr.toStringAsFixed(1)} dB$hops · '
            '${l10n.heardAgo} ${_ago(node.lastHeardSeconds)}$battery'
            '${node.hostsBoard ? ' · ${l10n.boardBadge}' : ''}'
            '${node.hostsArchive ? ' · ${l10n.archiveBadge}' : ''}'
            '${node.knowsTime ? ' · ${l10n.timeBadge(node.timeStratum!)}' : ''}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.route),
              tooltip: l10n.traceRoute,
              onPressed: () => _trace(context, node.address),
            ),
            if (node.stationary)
              IconButton(
                icon: const Icon(Icons.admin_panel_settings_outlined),
                tooltip: l10n.remoteAdmin,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RemoteAdminScreen(target: node.address)),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.radar),
              tooltip: l10n.rangeTest,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => RangeTestScreen(target: node.address)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _signalColor(double snr) {
    // LoRa decodes down to about -20 dB at SF12; above 0 dB the link is solid
    if (snr >= 0) return Colors.green;
    if (snr >= -10) return Colors.orange;
    return Colors.red;
  }

  static String _ago(int seconds) {
    if (seconds < 60) return '${seconds}s';
    if (seconds < 3600) return '${seconds ~/ 60} min';
    return '${seconds ~/ 3600} h';
  }

  Future<void> _trace(BuildContext context, String target) async {
    final provider = context.read<BluetoothProvider>();
    final future = provider.traceRoute(target);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TraceSheet(target: target, result: future),
    );
  }
}

class _TraceSheet extends StatelessWidget {
  final String target;
  final Future<TraceResult?> result;

  const _TraceSheet({required this.target, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<TraceResult?>(
          future: result,
          builder: (context, snapshot) {
            final children = <Widget>[
              Text(target, style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
            ];
            if (snapshot.connectionState != ConnectionState.done) {
              children.add(Row(children: [
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 12),
                Text(l10n.tracing),
              ]));
            } else {
              final r = snapshot.data;
              if (r == null) {
                children.add(Text('${l10n.error}: ${context.read<BluetoothProvider>().lastError}'));
              } else if (!r.success) {
                children.add(Text(l10n.traceNoAnswer));
              } else {
                children.add(Text(l10n.traceThere, style: theme.textTheme.labelLarge));
                children.addAll(r.forward.map((h) => _hop(h)));
                children.add(const SizedBox(height: 8));
                children.add(Text(l10n.traceBack, style: theme.textTheme.labelLarge));
                children.addAll(r.back.map((h) => _hop(h)));
                final weakest = r.weakest;
                if (weakest != null) {
                  children.add(const SizedBox(height: 8));
                  children.add(Text('${l10n.traceWeakest}: ${weakest.node}, SNR ${weakest.snr.toStringAsFixed(1)} dB'));
                }
              }
            }
            return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: children);
          },
        ),
      ),
    );
  }

  Widget _hop(TraceHop hop) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.arrow_downward, color: _NetworkScreenState._signalColor(hop.snr)),
        title: Text(hop.node),
        subtitle: Text('${hop.rssi} dBm · SNR ${hop.snr.toStringAsFixed(1)} dB'),
      );
}
