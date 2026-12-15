import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/backbone_filter.dart';
import '../providers/bluetooth_provider.dart';

/// What this node stops passing on as a backbone node (firmware 0.10.0).
class BackboneFilterScreen extends StatefulWidget {
  const BackboneFilterScreen({super.key});

  @override
  State<BackboneFilterScreen> createState() => _BackboneFilterScreenState();
}

class _BackboneFilterScreenState extends State<BackboneFilterScreen> {
  BackboneFilter? _filter;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final f = await context.read<BluetoothProvider>().getFilter();
    if (!mounted) return;
    setState(() {
      _filter = f;
      _loading = false;
    });
  }

  Future<void> _apply(Map<String, dynamic> changes, {bool clear = false}) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final f = await context.read<BluetoothProvider>().applyFilter(changes, clear: clear);
      if (!mounted) return;
      setState(() => _filter = f);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final f = _filter;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.filterTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : f == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.filterNeedNewFirmware, textAlign: TextAlign.center),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: BackboneFilterView(
                filter: f,
                busy: _busy,
                onChange: _apply,
                onClear: () => _apply(const {}, clear: true),
              ),
            ),
    );
  }
}

/// The switches and blocked list, kept apart so it can be tested without a
/// node. Each change goes to the node at once through [onChange].
class BackboneFilterView extends StatefulWidget {
  final BackboneFilter filter;
  final bool busy;
  final void Function(Map<String, dynamic> changes) onChange;
  final VoidCallback onClear;

  const BackboneFilterView({
    super.key,
    required this.filter,
    required this.onChange,
    required this.onClear,
    this.busy = false,
  });

  @override
  State<BackboneFilterView> createState() => _BackboneFilterViewState();
}

class _BackboneFilterViewState extends State<BackboneFilterView> {
  final _pattern = TextEditingController();
  BlockProblem? _problem;

  @override
  void dispose() {
    _pattern.dispose();
    super.dispose();
  }

  void _block() {
    final problem = widget.filter.problemWith(_pattern.text);
    setState(() => _problem = problem);
    if (problem != null) return;
    widget.onChange({'block': BackboneFilter.clean(_pattern.text)});
    _pattern.clear();
  }

  String _typeLabel(AppLocalizations l10n, String type) {
    switch (type) {
      case 'public':
        return l10n.filterPublic;
      case 'channels':
        return l10n.filterChannels;
      case 'traces':
        return l10n.filterTraces;
      default:
        return l10n.filterAnnounces;
    }
  }

  String _problemText(AppLocalizations l10n, BlockProblem p) {
    switch (p) {
      case BlockProblem.invalid:
        return l10n.filterBadPattern;
      case BlockProblem.duplicate:
        return l10n.filterAlreadyBlocked;
      case BlockProblem.full:
        return l10n.filterListFull(widget.filter.max);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final f = widget.filter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!f.active)
          Card(
            key: const ValueKey('filter-inactive'),
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.filterInactive)),
                ],
              ),
            ),
          ),
        Text(l10n.filterHint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        for (final type in BackboneFilter.types)
          SwitchListTile(
            key: ValueKey('filter-$type'),
            contentPadding: EdgeInsets.zero,
            title: Text(_typeLabel(l10n, type)),
            value: f.drops(type),
            onChanged: widget.busy ? null : (v) => widget.onChange({type: v}),
          ),
        const Divider(),
        Text(l10n.filterBlockedTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.filterBlockedHint, style: theme.textTheme.bodySmall),
        if (f.blocked.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.noBlocked)),
        for (final pattern in f.blocked)
          ListTile(
            key: ValueKey('filter-blocked-$pattern'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(BackboneFilter.isSubdomain(pattern) ? Icons.lan_outlined : Icons.person_off_outlined),
            title: Text(pattern),
            trailing: TextButton(
              key: ValueKey('filter-unblock-$pattern'),
              onPressed: widget.busy ? null : () => widget.onChange({'unblock': pattern}),
              child: Text(l10n.unblockNode),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('filter-pattern'),
                controller: _pattern,
                enabled: !widget.busy && !f.full,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.filterPatternLabel,
                  hintText: 'ana@beograd, @zemun',
                  errorText: _problem == null ? null : _problemText(l10n, _problem!),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _block(),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: FilledButton(
                key: const ValueKey('filter-block'),
                onPressed: widget.busy || f.full ? null : _block,
                child: Text(l10n.blockNode),
              ),
            ),
          ],
        ),
        if (f.full)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.filterListFull(f.max), style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 16),
        if (f.kept > 0)
          Text(
            l10n.filterKept(f.keptSenders, f.keptTypes),
            key: const ValueKey('filter-kept'),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const ValueKey('filter-clear'),
          onPressed: widget.busy || f.isDefault ? null : widget.onClear,
          child: Text(l10n.filterClear),
        ),
      ],
    );
  }
}
