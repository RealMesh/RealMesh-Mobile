import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/mqtt_settings.dart';
import '../providers/bluetooth_provider.dart';

/// Connects the node to Home Assistant (or any MQTT server) over Wi-Fi.
class MqttScreen extends StatefulWidget {
  const MqttScreen({super.key});

  @override
  State<MqttScreen> createState() => _MqttScreenState();
}

class _MqttScreenState extends State<MqttScreen> {
  MqttSettings? _settings;
  bool _loading = true;
  bool _busy = false;
  bool _enabled = false;
  final _ssid = TextEditingController();
  final _wifiPass = TextEditingController();
  final _host = TextEditingController();
  final _port = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _prefix = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final c in [_ssid, _wifiPass, _host, _port, _user, _pass, _prefix]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(MqttSettings s) {
    _settings = s;
    _enabled = s.enabled;
    _ssid.text = s.ssid;
    _host.text = s.host;
    _port.text = s.port.toString();
    _user.text = s.user;
    _prefix.text = s.prefix;
    _wifiPass.clear();
    _pass.clear();
  }

  Future<void> _load() async {
    final settings = await context.read<BluetoothProvider>().getMqttSettings();
    if (!mounted) return;
    setState(() {
      if (settings != null) _fill(settings);
      _loading = false;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final port = int.tryParse(_port.text.trim()) ?? 0;
    if (port <= 0 || port > 65535) {
      _show(l10n.mqttBadPort);
      return;
    }
    if (!MqttSettings.validPrefix(_prefix.text.trim())) {
      _show(l10n.mqttBadPrefix);
      return;
    }
    if (_enabled && (_ssid.text.trim().isEmpty || _host.text.trim().isEmpty)) {
      _show(l10n.mqttNeedsWifiAndServer);
      return;
    }
    setState(() => _busy = true);
    try {
      final saved = await context.read<BluetoothProvider>().applyMqttSettings(MqttSettings.changes(
            enabled: _enabled,
            ssid: _ssid.text,
            wifiPass: _wifiPass.text,
            host: _host.text,
            port: port,
            user: _user.text,
            pass: _pass.text,
            prefix: _prefix.text,
          ));
      if (!mounted) return;
      setState(() => _fill(saved));
      _show(l10n.saved);
    } catch (e) {
      if (mounted) _show(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _stateText(AppLocalizations l10n, String state) {
    switch (state) {
      case 'online':
        return l10n.mqttStateOnline;
      case 'wifi':
        return l10n.mqttStateWifi;
      case 'broker':
        return l10n.mqttStateBroker;
      default:
        return l10n.mqttStateOff;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = _settings;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mqttTitle),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _busy ? null : _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : settings == null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.mqttNotSupported)))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(l10n.mqttHint, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        settings.online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                        color: settings.online ? Colors.green : null,
                      ),
                      title: Text(_stateText(l10n, settings.state)),
                      subtitle: settings.topic.isEmpty ? null : SelectableText('${settings.topic}/#'),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.mqttEnabled),
                      value: _enabled,
                      onChanged: _busy ? null : (v) => setState(() => _enabled = v),
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.mqttWifi, style: theme.textTheme.titleMedium),
                    TextField(
                      controller: _ssid,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l10n.mqttWifiName),
                    ),
                    TextField(
                      controller: _wifiPass,
                      obscureText: true,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.mqttWifiPassword,
                        helperText: settings.wifiPassSet ? l10n.mqttPasswordKept : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.mqttServer, style: theme.textTheme.titleMedium),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _host,
                            autocorrect: false,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(labelText: l10n.mqttHost),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _port,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: l10n.mqttPort),
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      controller: _user,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l10n.mqttUser),
                    ),
                    TextField(
                      controller: _pass,
                      obscureText: true,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.mqttPassword,
                        helperText: settings.passSet ? l10n.mqttPasswordKept : null,
                      ),
                    ),
                    TextField(
                      controller: _prefix,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l10n.mqttPrefix),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(l10n.save),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.mqttPowerNote, style: theme.textTheme.bodySmall),
                  ],
                ),
    );
  }
}
