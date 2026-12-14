import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/map_point.dart';
import '../providers/bluetooth_provider.dart';

/// Nodes that share a position, on an OpenStreetMap map, with their battery
/// and temperature. Nodes hear announces only from a couple of hops away,
/// so this is the neighbourhood, not the whole network.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MeshMap? _map;
  bool _loading = true;
  bool _unsupported = false;

  // Belgrade, until a node gives a better place to start
  static const _fallbackCenter = LatLng(44.8125, 20.4612);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final map = await context.read<BluetoothProvider>().fetchMap();
    if (!mounted) return;
    setState(() {
      _map = map;
      _unsupported = map == null;
      _loading = false;
    });
  }

  Future<void> _announce(AppLocalizations l10n) async {
    final error = await context.read<BluetoothProvider>().announceNow();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? l10n.mapAnnounced)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final map = _map;
    Widget body;
    if (_loading && map == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_unsupported) {
      body = Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.mapNotSupported)));
    } else {
      body = _content(context, l10n, map ?? const MeshMap());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign_outlined),
            tooltip: l10n.mapAnnounce,
            onPressed: _unsupported ? null : () => _announce(l10n),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, MeshMap map) {
    final placed = map.placed;
    final unplaced = map.unplaced;
    final points = [for (final p in placed) LatLng(p.latitude!, p.longitude!)];
    final options = points.length >= 2
        ? MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: points,
              padding: const EdgeInsets.all(48),
              maxZoom: 15,
            ),
          )
        : MapOptions(
            initialCenter: points.isNotEmpty ? points.first : _fallbackCenter,
            initialZoom: points.isNotEmpty ? 13 : 7,
          );
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: FlutterMap(
            options: options,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.realmesh.realmesh_mobile',
              ),
              MarkerLayer(
                markers: [
                  for (final p in placed)
                    Marker(
                      point: LatLng(p.latitude!, p.longitude!),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => _details(context, l10n, p),
                        child: Icon(
                          p.isSelf ? Icons.my_location : (p.backbone ? Icons.cell_tower : Icons.location_on),
                          size: 36,
                          color: p.isSelf ? Colors.blue : (p.backbone ? Colors.deepPurple : Colors.red),
                        ),
                      ),
                    ),
                ],
              ),
              const RichAttributionWidget(
                attributions: [TextSourceAttribution('OpenStreetMap contributors')],
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              if (placed.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.mapNobodyPlaced),
                ),
              for (final p in [...placed, ...unplaced]) _tile(context, l10n, p),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.mapHint, style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, AppLocalizations l10n, MapPoint p) {
    final line = p.sensorLine;
    final parts = <String>[
      if (line.isNotEmpty) line,
      if (!p.hasPosition) l10n.mapNoPosition,
      if (p.isSelf && p.hasPosition && !p.shared) l10n.mapOnlyYouSee,
      if (!p.isSelf) l10n.mapHeardAgo(_ago(p.ageSeconds)),
    ];
    return ListTile(
      dense: true,
      leading: Icon(p.isSelf ? Icons.my_location : (p.backbone ? Icons.cell_tower : Icons.smartphone)),
      title: Text(p.isSelf ? '${p.address} (${l10n.mapThisNode})' : p.address),
      subtitle: Text(parts.join(' · ')),
      onTap: p.hasPosition ? () => _details(context, l10n, p) : null,
    );
  }

  void _details(BuildContext context, AppLocalizations l10n, MapPoint p) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.address, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (p.sensorLine.isNotEmpty) Text(p.sensorLine),
              if (p.hasPosition)
                SelectableText('${p.latitude!.toStringAsFixed(5)}, ${p.longitude!.toStringAsFixed(5)}'),
              if (!p.isSelf) Text(l10n.mapHeardAgo(_ago(p.ageSeconds))),
              if (p.temperature != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.mapChipTemperature, style: Theme.of(context).textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _ago(int seconds) {
    if (seconds < 60) return '${seconds}s';
    if (seconds < 3600) return '${seconds ~/ 60} min';
    return '${seconds ~/ 3600} h';
  }
}
