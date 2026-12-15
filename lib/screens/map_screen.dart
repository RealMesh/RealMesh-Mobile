import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/map_point.dart';
import '../models/waypoint.dart';
import '../providers/bluetooth_provider.dart';
import 'waypoint_sheets.dart';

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
    final provider = context.read<BluetoothProvider>();
    final map = await provider.fetchMap();
    // Waypoints and the node's own neighbours need firmware 0.15.0
    final hasWaypoints = map != null && await provider.loadWaypoints();
    if (hasWaypoints) await provider.neighbourInfo();
    if (!mounted) return;
    setState(() {
      _map = map;
      _unsupported = map == null;
      _hasWaypoints = hasWaypoints;
      _loading = false;
    });
  }

  bool _hasWaypoints = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addWaypoint(AppLocalizations l10n, LatLng at, {Waypoint? editing}) async {
    final provider = context.read<BluetoothProvider>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(sheet).viewInsets.bottom),
        child: SingleChildScrollView(
          child: WaypointForm(
            latitude: at.latitude,
            longitude: at.longitude,
            editing: editing,
            onSave: (draft) async {
              final error = await provider.sendWaypoint(
                latitude: at.latitude,
                longitude: at.longitude,
                name: draft.name,
                note: draft.note,
                to: editing?.to ?? draft.to,
                id: editing?.id,
              );
              if (sheet.mounted) Navigator.pop(sheet);
              _snack(error ?? l10n.waypointShared);
            },
          ),
        ),
      ),
    );
  }

  void _waypointDetails(AppLocalizations l10n, Waypoint w) {
    final provider = context.read<BluetoothProvider>();
    final mine = w.author == (provider.nodeStatus?.address ?? '');
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: WaypointDetails(
            waypoint: w,
            mine: mine,
            onMove: () {
              Navigator.pop(sheet);
              setState(() => _moving = w);
              _snack(l10n.waypointMoveHint);
            },
            onDelete: () async {
              Navigator.pop(sheet);
              final error = await provider.deleteWaypoint(w.id);
              _snack(error ?? l10n.waypointDeleted);
            },
          ),
        ),
      ),
    );
  }

  /// An own waypoint waiting for a long press on its new place
  Waypoint? _moving;

  Future<void> _askNeighbours(AppLocalizations l10n, String address) async {
    final error = await context.read<BluetoothProvider>().askNeighbours(address);
    _snack(error ?? l10n.neighboursAsked(address));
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
    final provider = context.watch<BluetoothProvider>();
    final waypoints = _hasWaypoints ? provider.waypointBook.all : const <Waypoint>[];
    final placed = map.placed;
    final where = {for (final p in placed) p.address: LatLng(p.latitude!, p.longitude!)};
    final lines = [
      for (final l in meshLines(provider.neighbourReports.values))
        if (where[l.a] != null && where[l.b] != null) l,
    ];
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
    final withPress = MapOptions(
      initialCameraFit: options.initialCameraFit,
      initialCenter: options.initialCenter,
      initialZoom: options.initialZoom,
      onLongPress: _hasWaypoints
          ? (_, at) {
              final moving = _moving;
              setState(() => _moving = null);
              _addWaypoint(l10n, at, editing: moving);
            }
          : null,
    );
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: FlutterMap(
            options: withPress,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.realmesh.realmesh_mobile',
              ),
              PolylineLayer(
                polylines: [
                  for (final l in lines)
                    Polyline(
                      points: [where[l.a]!, where[l.b]!],
                      strokeWidth: 3,
                      color: (l.quality == 2 ? Colors.green : (l.quality == 1 ? Colors.orange : Colors.red))
                          .withValues(alpha: 0.7),
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final w in waypoints)
                    Marker(
                      point: LatLng(w.latitude, w.longitude),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => _waypointDetails(l10n, w),
                        child: const Icon(Icons.flag, size: 32, color: Colors.orange),
                      ),
                    ),
                ],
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
              if (_hasWaypoints) ...[
                ListTile(
                  dense: true,
                  title: Text(l10n.waypointsTitle(waypoints.length), style: Theme.of(context).textTheme.titleSmall),
                  subtitle: Text(_moving != null ? l10n.waypointMoveHint : l10n.waypointAddHint),
                ),
                for (final w in waypoints)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.flag, color: Colors.orange),
                    title: Text(w.name),
                    subtitle: Text(w.note.isNotEmpty ? '${w.author} · ${w.note}' : w.author),
                    onTap: () => _waypointDetails(l10n, w),
                  ),
              ],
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
        child: SingleChildScrollView(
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
              if (_hasWaypoints && context.read<BluetoothProvider>().neighbourReports[p.address] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: NeighbourReportView(report: context.read<BluetoothProvider>().neighbourReports[p.address]!),
                ),
              if (_hasWaypoints && !p.isSelf)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.hub_outlined),
                    label: Text(l10n.neighboursAsk),
                    onPressed: () {
                      Navigator.pop(context);
                      _askNeighbours(l10n, p.address);
                    },
                  ),
                ),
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
