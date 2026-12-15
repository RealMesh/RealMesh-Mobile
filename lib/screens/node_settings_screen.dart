import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/node_settings.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/blocked_nodes_card.dart';
import '../widgets/static_routes_card.dart';
import '../services/firmware_image.dart';
import 'map_screen.dart';
import 'mqtt_screen.dart';
import 'backbone_filter_screen.dart';
import 'packet_log_screen.dart';
import 'archive_screen.dart';
import '../widgets/node_time_card.dart';
import 'board_screen.dart';
import 'priorities_screen.dart';
import 'quick_messages_screen.dart';
import 'waypoint_sheets.dart';

/// Settings stored on the connected node: name, role, power, radio profile.
class NodeSettingsScreen extends StatefulWidget {
  const NodeSettingsScreen({super.key});

  @override
  State<NodeSettingsScreen> createState() => _NodeSettingsScreenState();
}

class _NodeSettingsScreenState extends State<NodeSettingsScreen> {
  NodeSettings? _settings;
  bool _loading = true;
  bool _busy = false;
  bool _restartNeeded = false;
  final _name = TextEditingController();
  final _subdomain = TextEditingController();
  double? _power;
  double? _otaProgress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _name.dispose();
    _subdomain.dispose();
    super.dispose();
  }

  Future<void> _setTimeFromPhone(BluetoothProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final time = await provider.setNodeTimeFromPhone();
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.showSnackBar(SnackBar(content: Text(time != null ? l10n.timeSetDone : provider.lastError)));
  }

  Future<void> _load() async {
    final provider = context.read<BluetoothProvider>();
    if (!provider.isConnected) {
      setState(() => _loading = false);
      return;
    }
    final settings = await provider.getNodeSettings();
    await provider.refreshAdmins();
    await provider.refreshBlocked();
    await provider.refreshStaticRoutes();
    await provider.getNodeTime();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _loading = false;
      if (settings != null) {
        _name.text = settings.name;
        _subdomain.text = settings.subdomain;
        _power = settings.txPower.toDouble();
        _restartNeeded = settings.restartNeeded;
      }
    });
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _apply(Map<String, dynamic> changes, NodeSettings updated, {bool restart = false}) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final error = await context.read<BluetoothProvider>().applyNodeSettings(changes);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (error == null) {
        _settings = updated;
        if (restart) _restartNeeded = updated.restartNeeded;
      }
    });
    _show(error == null ? l10n.settingsSaved : '${l10n.error}: $error');
  }

  Future<void> _saveName() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    final subdomain = _subdomain.text.trim();
    if (name.isEmpty || subdomain.isEmpty) return;
    setState(() => _busy = true);
    final error = await context.read<BluetoothProvider>().changeNodeName(name, subdomain);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (error == null) _restartNeeded = true;
    });
    _show(error == null ? l10n.settingsSaved : '${l10n.error}: $error');
  }

  Future<void> _restart() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await context.read<BluetoothProvider>().rebootNode();
    if (!mounted) return;
    _show(ok ? l10n.nodeRestarting : l10n.error);
    if (ok) Navigator.of(context).maybePop();
  }

  Future<void> _updateFirmware() async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<BluetoothProvider>();
    final picked = await FilePicker.pickFiles(type: FileType.any, withData: true);
    final bytes = picked?.files.single.bytes;
    if (!mounted || bytes == null) return;
    if (FirmwareImage.check(bytes) != null) {
      _show(l10n.firmwareNotApp);
      return;
    }
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.firmwareConfirmTitle),
        content: Text('${picked!.files.single.name} (${(bytes.length / 1024).round()} KB)\n\n${l10n.firmwareConfirmBody}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.firmwareUpdateStart)),
        ],
      ),
    );
    if (go != true || !mounted) return;
    setState(() => _otaProgress = 0);
    final error = await provider.updateFirmware(bytes, (p) {
      if (mounted) setState(() => _otaProgress = p);
    });
    if (!mounted) return;
    setState(() => _otaProgress = null);
    if (error == null) {
      _show(l10n.firmwareDone);
      Navigator.of(context).maybePop();
    } else {
      _show('${l10n.error}: $error');
    }
  }

  Future<void> _changePin(NodeSettings settings) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: settings.blePinText);
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.changePin),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(labelText: l10n.newPin, helperText: l10n.pinRules),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: Text(l10n.save)),
        ],
      ),
    );
    controller.dispose();
    if (pin == null || !mounted) return;
    if (!NodeSettings.isValidPin(pin)) {
      _show(l10n.pinRules);
      return;
    }
    final updated = NodeSettings.fromJson({
      ...{
        'name': settings.name,
        'subdomain': settings.subdomain,
        'stationary': settings.stationary,
        'txPower': settings.txPower,
        'txPowerMin': settings.txPowerMin,
        'txPowerMax': settings.txPowerMax,
        'radioProfile': settings.radioProfile,
        'activeRadioProfile': settings.activeRadioProfile,
        'profiles': settings.profiles,
        'region': settings.region,
        'activeRegion': settings.activeRegion,
        'regions': settings.regions,
        'regionMaxTxPower': settings.regionMaxTxPower,
        'dutyPercent': settings.dutyPercent,
        'pairedPhones': settings.pairedPhones,
      },
      'blePin': int.parse(pin),
    });
    await _apply({'blePin': int.parse(pin)}, updated);
  }

  Future<void> _forgetPhones() async {
    final l10n = AppLocalizations.of(context)!;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.forgetPhones),
        content: Text(l10n.forgetPhonesConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.forgetPhones)),
        ],
      ),
    );
    if (go != true || !mounted) return;
    final count = await context.read<BluetoothProvider>().forgetPairedPhones();
    if (!mounted) return;
    _show(count == null ? l10n.error : l10n.forgetPhonesDone);
  }

  Widget _mapCard(AppLocalizations l10n, ThemeData theme, NodeSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.mapCard, style: theme.textTheme.titleMedium),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.mapShare),
              subtitle: Text(settings.hasPosition ? l10n.mapShareHint : l10n.mapNoStoredPosition),
              value: settings.sharePosition!,
              onChanged: _busy
                  ? null
                  : (value) => _apply({'sharePosition': value}, settings.copyWith(sharePosition: value)),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: Text(l10n.mapSetHere),
                  onPressed: _busy ? null : () => _setPositionHere(l10n, settings),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.mapOpen),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setPositionHere(AppLocalizations l10n, NodeSettings settings) async {
    final provider = context.read<BluetoothProvider>();
    setState(() => _busy = true);
    final ok = await provider.sharePosition(ask: true);
    if (ok && settings.sharePosition == true) {
      await provider.announceNow();   // may be refused if one went out minutes ago
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _settings = settings.copyWith(hasPosition: true);
    });
    _show(ok ? l10n.mapPositionSet : l10n.mapNoPhonePosition);
  }

  Widget _adminsCard(AppLocalizations l10n, ThemeData theme) {
    final provider = context.watch<BluetoothProvider>();
    final admins = provider.admins;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.admins, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.adminsHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            if (admins.isEmpty) Text(l10n.noAdmins),
            ...admins.map((a) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: Text(a),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => provider.removeAdmin(a),
                  ),
                )),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.addAdmin),
                onPressed: () => _addAdmin(l10n, provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAdmin(AppLocalizations l10n, BluetoothProvider provider) async {
    final controller = TextEditingController();
    final address = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addAdmin),
        content: TextField(
          controller: controller,
          autofocus: true,
          autocorrect: false,
          decoration: InputDecoration(labelText: l10n.adminAddress),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.addAdmin)),
        ],
      ),
    );
    controller.dispose();
    if (address == null || address.trim().isEmpty) return;
    final result = await provider.addAdmin(address);
    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.lastError)));
    }
  }

  Future<void> _addRoute(BluetoothProvider provider) async {
    final neighbours = provider.knownNodes.where((n) => n.isNeighbour).map((n) => n.address).toList();
    final route = await askStaticRoute(context, neighbours: neighbours);
    if (route == null) return;
    await _routeResult(provider.setStaticRoute(route.$1, route.$2));
  }

  Future<void> _routeResult(Future<String?> action) async {
    final error = await action;
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _addBlocked(AppLocalizations l10n, BluetoothProvider provider) async {
    final controller = TextEditingController();
    final address = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.blockNode),
        content: TextField(
          controller: controller,
          autofocus: true,
          autocorrect: false,
          decoration: InputDecoration(labelText: l10n.adminAddress),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.blockNode)),
        ],
      ),
    );
    controller.dispose();
    if (address == null || address.trim().isEmpty) return;
    final result = await provider.blockNode(address);
    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.lastError)));
    }
  }

  Widget _pinCard(AppLocalizations l10n, ThemeData theme, NodeSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.blePinTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (settings.blePin != 0)
              Text(settings.blePinText, style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 4)),
            const SizedBox(height: 4),
            Text(l10n.blePinHelp, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(onPressed: _busy ? null : () => _changePin(settings), child: Text(l10n.changePin)),
                OutlinedButton(onPressed: _busy ? null : _forgetPhones, child: Text(l10n.forgetPhones)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _firmwareCard(AppLocalizations l10n, ThemeData theme) {
    final provider = context.watch<BluetoothProvider>();
    final version = provider.nodeStatus?.firmwareVersion ?? '—';
    final progress = _otaProgress;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.firmwareUpdate, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('${l10n.firmwareCurrent}: $version'),
            const SizedBox(height: 8),
            if (!provider.supportsFirmwareUpdate)
              Text(l10n.firmwareNotSupported, style: theme.textTheme.bodySmall)
            else if (progress != null) ...[
              Text('${l10n.firmwareSending}: ${(progress * 100).round()}%'),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
            ] else ...[
              Text(l10n.firmwareUpdateHint, style: theme.textTheme.bodySmall),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _updateFirmware,
                  icon: const Icon(Icons.system_update),
                  label: Text(l10n.firmwareChoose),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _profileTitle(AppLocalizations l10n, String id) {
    switch (id) {
      case 'medium':
        return l10n.profileMedium;
      case 'fast':
        return l10n.profileFast;
      default:
        return l10n.profileLong;
    }
  }

  String _profileHint(AppLocalizations l10n, String id) {
    switch (id) {
      case 'medium':
        return l10n.profileMediumHint;
      case 'fast':
        return l10n.profileFastHint;
      default:
        return l10n.profileLongHint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = _settings;

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (settings == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.nodeSettingsNotConnected, textAlign: TextAlign.center),
        ),
      );
    } else {
      body = AbsorbPointer(
        absorbing: _busy || _otaProgress != null,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_restartNeeded)
              Card(
                color: theme.colorScheme.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.restart_alt),
                  title: Text(l10n.restartRequired),
                  trailing: TextButton(onPressed: _restart, child: Text(l10n.restartNode)),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _name,
                      decoration: InputDecoration(labelText: l10n.nodeName),
                    ),
                    TextField(
                      controller: _subdomain,
                      decoration: InputDecoration(labelText: l10n.nodeSubdomain),
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.nameRebootHint, style: theme.textTheme.bodySmall),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(onPressed: _saveName, child: Text(l10n.saveName)),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: SwitchListTile(
                title: Text(l10n.roleStationary),
                subtitle: Text(l10n.roleStationaryHint),
                value: settings.stationary,
                onChanged: (value) => _apply({'stationary': value}, settings.copyWith(stationary: value)),
              ),
            ),
            if (settings.powerSave != null)
              Card(
                child: SwitchListTile(
                  title: Text(l10n.powerSave),
                  subtitle: Text(settings.stationary ? l10n.powerSaveBackbone : l10n.powerSaveHint),
                  value: settings.powerSave!,
                  onChanged: (value) => _apply({'powerSave': value}, settings.copyWith(powerSave: value)),
                ),
              ),
            if (settings.encryptDirect != null)
              Card(
                child: SwitchListTile(
                  title: Text(l10n.encryptDirect),
                  subtitle: Text(settings.keyFingerprint.isEmpty
                      ? l10n.encryptDirectHint
                      : '${l10n.encryptDirectHint}\n${l10n.ownKeyFingerprint}: ${settings.keyFingerprint}'),
                  isThreeLine: settings.keyFingerprint.isNotEmpty,
                  value: settings.encryptDirect!,
                  onChanged: (value) =>
                      _apply({'encryptDirect': value}, settings.copyWith(encryptDirect: value)),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${l10n.transmitPower}: ${(_power ?? settings.txPower).round()} dBm',
                        style: theme.textTheme.titleMedium),
                    Slider(
                      min: settings.txPowerMin.toDouble(),
                      max: settings.txPowerMax.toDouble(),
                      divisions: settings.txPowerMax - settings.txPowerMin,
                      value: (_power ?? settings.txPower.toDouble())
                          .clamp(settings.txPowerMin.toDouble(), settings.txPowerMax.toDouble()),
                      onChanged: (value) => setState(() => _power = value),
                      onChangeEnd: (value) => _apply(
                        {'txPower': value.round()},
                        settings.copyWith(txPower: value.round()),
                      ),
                    ),
                    Text(l10n.transmitPowerHint, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.radioProfile, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(l10n.profileWarning,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                    for (final id in settings.profiles)
                      RadioListTile<String>(
                        value: id,
                        groupValue: settings.radioProfile,
                        title: Text(_profileTitle(l10n, id)),
                        subtitle: Text(_profileHint(l10n, id)),
                        contentPadding: EdgeInsets.zero,
                        onChanged: (value) {
                          if (value == null || value == settings.radioProfile) return;
                          _apply({'radioProfile': value}, settings.copyWith(radioProfile: value),
                              restart: true);
                        },
                      ),
                  ],
                ),
              ),
            ),
            if (settings.regions.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.radioRegion, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(l10n.radioRegionHint, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      DropdownButton<String>(
                        value: settings.regions.contains(settings.region) ? settings.region : null,
                        isExpanded: true,
                        items: [
                          for (final r in settings.regions)
                            DropdownMenuItem(value: r, child: Text(regionTitle(r))),
                        ],
                        onChanged: (value) {
                          if (value == null || value == settings.region) return;
                          _apply({'region': value}, settings.copyWith(region: value), restart: true);
                        },
                      ),
                      if (settings.dutyPercent > 0)
                        Text(
                          l10n.regionLimits(settings.regionMaxTxPower, settings.dutyPercent),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
            if (settings.sharePosition != null) _mapCard(l10n, theme, settings),
            _adminsCard(l10n, theme),
            BlockedNodesCard(
              blocked: context.watch<BluetoothProvider>().blocked,
              hidden: context.watch<BluetoothProvider>().blockedHidden,
              onUnblock: (a) => context.read<BluetoothProvider>().unblockNode(a),
              onAdd: () => _addBlocked(l10n, context.read<BluetoothProvider>()),
            ),
            StaticRoutesCard(
              routes: context.watch<BluetoothProvider>().staticRoutes,
              used: context.watch<BluetoothProvider>().staticRouted,
              onRemove: (p) => _routeResult(context.read<BluetoothProvider>().removeStaticRoute(p)),
              onAdd: () => _addRoute(context.read<BluetoothProvider>()),
            ),
            NodeTimeCard(
              time: context.watch<BluetoothProvider>().nodeTime,
              now: DateTime.now(),
              busy: _busy,
              onSetFromPhone: () => _setTimeFromPhone(context.read<BluetoothProvider>()),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.low_priority),
                title: Text(l10n.prioritiesTile),
                subtitle: Text(l10n.prioritiesTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrioritiesScreen()),
                ),
              ),
            ),
            NeighbourInfoTile(load: context.read<BluetoothProvider>().neighbourInfo),
            Card(
              child: ListTile(
                key: const Key('packet-log-tile'),
                leading: const Icon(Icons.list_alt),
                title: Text(l10n.packetLogTile),
                subtitle: Text(l10n.packetLogTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PacketLogScreen()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bolt),
                title: Text(l10n.quickTile),
                subtitle: Text(l10n.quickTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuickMessagesScreen()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.forum_outlined),
                title: Text(l10n.boardTile),
                subtitle: Text(l10n.boardTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BoardScreen()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(l10n.archiveTile),
                subtitle: Text(l10n.archiveTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ArchiveScreen()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.filter_alt_outlined),
                title: Text(l10n.filterTile),
                subtitle: Text(l10n.filterTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BackboneFilterScreen()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(l10n.mqttTile),
                subtitle: Text(l10n.mqttTileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MqttScreen()),
                ),
              ),
            ),
            if (settings.blePin != 0) _pinCard(l10n, theme, settings),
            _firmwareCard(l10n, theme),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.restart_alt),
              label: Text(l10n.restartNode),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nodeSettings)),
      body: body,
    );
  }
}

/// Region code shown with the area it covers
String regionTitle(String code) {
  switch (code) {
    case 'EU_868':
      return 'EU_868 · Европа / Europe, 869.525 MHz';
    case 'US_915':
      return 'US_915 · Америка / Americas, 906.875 MHz';
    case 'ANZ_915':
      return 'ANZ_915 · Аустралија, Н. Зеланд, 919.875 MHz';
    case 'IN_865':
      return 'IN_865 · Индија / India, 866.375 MHz';
    default:
      return code;
  }
}
