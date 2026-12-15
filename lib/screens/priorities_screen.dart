import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/node_priorities.dart';
import '../providers/bluetooth_provider.dart';

/// Which message type goes first on this node (firmware 0.9.0 and later).
class PrioritiesScreen extends StatefulWidget {
  const PrioritiesScreen({super.key});

  @override
  State<PrioritiesScreen> createState() => _PrioritiesScreenState();
}

class _PrioritiesScreenState extends State<PrioritiesScreen> {
  NodePriorities? _priorities;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final p = await context.read<BluetoothProvider>().getPriorities();
    if (!mounted) return;
    setState(() {
      _priorities = p;
      _loading = false;
    });
  }

  Future<void> _apply(Map<String, dynamic> changes, {bool reset = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final p = await context.read<BluetoothProvider>().applyPriorities(changes, reset: reset);
      if (!mounted) return;
      setState(() => _priorities = p);
      messenger.showSnackBar(SnackBar(content: Text(l10n.prioritiesSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = _priorities;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.prioritiesTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : p == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.prioritiesNeedNewFirmware, textAlign: TextAlign.center),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: PrioritiesForm(
                    key: ValueKey(p),
                    priorities: p,
                    busy: _busy,
                    onSave: (changes) => _apply(changes),
                    onReset: () => _apply(const {}, reset: true),
                  ),
                ),
    );
  }
}

/// The fields of the priorities screen, kept apart so it can be tested
/// without a node.
class PrioritiesForm extends StatefulWidget {
  final NodePriorities priorities;
  final bool busy;
  final void Function(Map<String, dynamic> changes) onSave;
  final VoidCallback onReset;

  const PrioritiesForm({
    super.key,
    required this.priorities,
    required this.onSave,
    required this.onReset,
    this.busy = false,
  });

  @override
  State<PrioritiesForm> createState() => _PrioritiesFormState();
}

class _PrioritiesFormState extends State<PrioritiesForm> {
  late final Map<String, TextEditingController> _fields = {
    for (final key in NodePriorities.keys)
      key: TextEditingController(text: widget.priorities.valueOf(key).toString()),
  };
  List<String> _bad = const [];

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _typed => {for (final e in _fields.entries) e.key: e.value.text};

  void _save() {
    final bad = widget.priorities.invalid(_typed);
    setState(() => _bad = bad);
    if (bad.isNotEmpty) return;
    final changes = widget.priorities.changes(_typed);
    if (changes.isEmpty) return;
    widget.onSave(changes);
  }

  String _label(AppLocalizations l10n, String key) {
    switch (key) {
      case 'public':
        return l10n.priorityPublic;
      case 'channel':
        return l10n.priorityChannel;
      case 'direct':
        return l10n.priorityDirect;
      case 'announce':
        return l10n.priorityAnnounce;
      default:
        return l10n.priorityGlobalCap;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final p = widget.priorities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.prioritiesHint(p.important), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final key in NodePriorities.keys) ...[
          TextField(
            key: ValueKey('priority-$key'),
            controller: _fields[key],
            enabled: !widget.busy,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: _label(l10n, key),
              helperText: key == 'globalCap' ? l10n.priorityGlobalCapHint : null,
              errorText: _bad.contains(key) ? l10n.priorityRange(p.rangeOf(key).$1, p.rangeOf(key).$2) : null,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (p.capped > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.prioritiesCappedCount(p.capped), style: theme.textTheme.bodySmall),
          ),
        FilledButton(
          key: const ValueKey('priorities-save'),
          onPressed: widget.busy ? null : _save,
          child: Text(l10n.save),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const ValueKey('priorities-reset'),
          onPressed: widget.busy || p.isDefault ? null : widget.onReset,
          child: Text(l10n.prioritiesReset),
        ),
      ],
    );
  }
}
