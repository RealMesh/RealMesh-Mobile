import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/node_settings.dart';
import '../providers/bluetooth_provider.dart';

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

  Future<void> _load() async {
    final provider = context.read<BluetoothProvider>();
    if (!provider.isConnected) {
      setState(() => _loading = false);
      return;
    }
    final settings = await provider.getNodeSettings();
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
        absorbing: _busy,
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
