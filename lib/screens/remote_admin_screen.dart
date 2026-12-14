import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/admin_answer.dart';
import '../providers/bluetooth_provider.dart';

/// Reads and changes another node (usually a backbone node on a roof)
/// through the mesh. The other node must have this node's address on its
/// admin list.
class RemoteAdminScreen extends StatefulWidget {
  final String target;

  const RemoteAdminScreen({super.key, required this.target});

  @override
  State<RemoteAdminScreen> createState() => _RemoteAdminScreenState();
}

class _Entry {
  final String command;
  final DateTime at;
  final AdminAnswer answer;
  _Entry(this.command, this.answer) : at = DateTime.now();
}

class _RemoteAdminScreenState extends State<RemoteAdminScreen> {
  static const _regions = ['EU_868', 'US_915', 'ANZ_915', 'IN_865'];

  final List<_Entry> _log = [];
  final _txController = TextEditingController(text: '14');
  String? _busy;
  String _setting = 'tx';
  String _role = 'backbone';
  String _power = 'full';
  String _region = 'EU_868';

  @override
  void dispose() {
    _txController.dispose();
    super.dispose();
  }

  Future<void> _run(String command) async {
    if (_busy != null) return;
    setState(() => _busy = command);
    final provider = Provider.of<BluetoothProvider>(context, listen: false);
    final answer = await provider.adminCommand(widget.target, command);
    if (!mounted) return;
    setState(() {
      _busy = null;
      _log.insert(0, _Entry(command, answer));
    });
  }

  String get _setValue {
    switch (_setting) {
      case 'role':
        return _role;
      case 'power':
        return _power;
      case 'region':
        return _region;
      default:
        return _txController.text.trim();
    }
  }

  Future<void> _reboot() async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.remoteReboot),
        content: Text(l10n.remoteRebootText(widget.target)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.remoteReboot)),
        ],
      ),
    );
    if (yes == true) await _run('reboot');
  }

  String _label(AppLocalizations l10n, String key) {
    switch (key) {
      case 'v':
        return l10n.version;
      case 'role':
        return l10n.nodeRole;
      case 'region':
        return l10n.radioRegion;
      case 'tx':
        return l10n.txPower;
      case 'power':
        return l10n.powerSave;
      case 'encrypt':
        return l10n.encryptDirect;
      case 'bat':
      case 'mv':
        return l10n.battery;
      case 'up':
        return l10n.uptime;
      case 'nodes':
        return l10n.knownNodes;
      case 'queue':
        return l10n.adminQueue;
      case 'duty':
        return l10n.adminAirtime;
      case 'held':
        return l10n.adminHeld;
      case 'nf':
        return l10n.adminNoise;
      case 'rssi':
        return l10n.adminRssi;
      case 'airS':
        return l10n.adminAirtimeHour;
      case 'rx':
        return l10n.adminReceived;
      case 'rxErr':
        return l10n.adminRxErrors;
      case 'busy':
        return l10n.adminBusy;
      case 'sent':
        return l10n.adminSent;
      case 'sendErr':
        return l10n.adminSendErrors;
      case 'fwd':
        return l10n.adminForwarded;
      case 'skip':
        return l10n.adminSkipped;
      case 'again':
        return l10n.adminAgain;
      case 'dup':
        return l10n.adminDuplicates;
      case 'reboot':
        return l10n.restartRequired;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = Provider.of<BluetoothProvider>(context);
    final own = provider.nodeStatus?.address ?? '';
    final canSend = provider.isConnected && _busy == null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.target),
            Text(l10n.remoteAdmin, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.remoteAdminHint(own.isEmpty ? '…' : own), style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: canSend ? () => _run('status') : null,
                icon: const Icon(Icons.monitor_heart_outlined),
                label: Text(l10n.remoteStatus),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? () => _run('air') : null,
                icon: const Icon(Icons.cell_tower),
                label: Text(l10n.remoteAir),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? () => _run('probe') : null,
                icon: const Icon(Icons.wifi_tethering),
                label: Text(l10n.remoteProbe),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? () => _run('heard') : null,
                icon: const Icon(Icons.list_alt),
                label: Text(l10n.remoteHeard),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? () => _run('routes') : null,
                icon: const Icon(Icons.alt_route),
                label: Text(l10n.remoteRoutes),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? () => _run('get') : null,
                icon: const Icon(Icons.tune),
                label: Text(l10n.remoteSettings),
              ),
              OutlinedButton.icon(
                onPressed: canSend ? _reboot : null,
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.remoteReboot),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.remoteChange, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _setting,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(value: 'tx', child: Text(l10n.txPower)),
                      DropdownMenuItem(value: 'role', child: Text(l10n.nodeRole)),
                      DropdownMenuItem(value: 'power', child: Text(l10n.powerSave)),
                      DropdownMenuItem(value: 'region', child: Text(l10n.radioRegion)),
                    ],
                    onChanged: (v) => setState(() => _setting = v ?? 'tx'),
                  ),
                  _valueField(l10n),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: canSend && _setValue.isNotEmpty ? () => _run('set $_setting $_setValue') : null,
                      child: Text(l10n.remoteApply),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_busy != null) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 4),
            Text(l10n.remoteWaiting(_busy!), style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          ..._log.map((e) => _answerCard(l10n, theme, e)),
        ],
      ),
    );
  }

  Widget _valueField(AppLocalizations l10n) {
    switch (_setting) {
      case 'role':
        return SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'client', label: Text(l10n.roleClient)),
            ButtonSegment(value: 'backbone', label: Text(l10n.roleBackbone)),
          ],
          selected: {_role},
          onSelectionChanged: (v) => setState(() => _role = v.first),
        );
      case 'power':
        return SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'full', label: Text(l10n.remotePowerFull)),
            ButtonSegment(value: 'save', label: Text(l10n.remotePowerSave)),
          ],
          selected: {_power},
          onSelectionChanged: (v) => setState(() => _power = v.first),
        );
      case 'region':
        return DropdownButton<String>(
          value: _region,
          isExpanded: true,
          items: _regions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) => setState(() => _region = v ?? _region),
        );
      default:
        return TextField(
          controller: _txController,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          decoration: const InputDecoration(suffixText: 'dBm'),
          onChanged: (_) => setState(() {}),
        );
    }
  }

  Widget _answerCard(AppLocalizations l10n, ThemeData theme, _Entry e) {
    final a = e.answer;
    final time = '${e.at.hour.toString().padLeft(2, '0')}:${e.at.minute.toString().padLeft(2, '0')}';
    String? problem;
    if (a.error == 'timeout') {
      problem = l10n.remoteTimeout;
    } else if (a.error != null) {
      problem = a.error;
    } else if (a.refused == 'not allowed') {
      problem = l10n.remoteNotAllowed;
    } else if (a.refused != null) {
      problem = a.refused;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(a.ok ? Icons.check_circle : Icons.error_outline,
                    size: 18, color: a.ok ? Colors.green : theme.colorScheme.error),
                const SizedBox(width: 6),
                Expanded(child: Text(e.command, style: theme.textTheme.titleSmall)),
                Text(time, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 6),
            if (problem != null)
              Text(problem, style: TextStyle(color: theme.colorScheme.error))
            else if (e.command == 'reboot')
              Text(l10n.remoteRebooting)
            else if (a.fields.isEmpty)
              Text(l10n.remoteDone)
            else
              ...a.fields.map((f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Row(
                      children: [
                        Expanded(child: Text(_label(l10n, f.key), style: theme.textTheme.bodySmall)),
                        Text(f.value),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
