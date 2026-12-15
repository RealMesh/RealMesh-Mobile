import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/message_archive.dart';
import '../providers/bluetooth_provider.dart';

/// The archive of the public channel this node keeps (firmware 0.12.0):
/// turn it on, choose what it keeps, read and search it.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  MessageArchive? _archive;
  bool _loading = true;
  bool _busy = false;
  String _search = '';
  bool _bySender = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<MessageArchive?> _page(int offset) => context.read<BluetoothProvider>().getArchivePage(
    offset: offset,
    find: _bySender ? null : _search,
    from: _bySender ? _search : null,
  );

  Future<void> _load() async {
    setState(() => _busy = true);
    final a = await _page(0);
    if (!mounted) return;
    setState(() {
      // A failed search keeps what was shown; a failed first load shows the firmware note
      _archive = a ?? _archive;
      _loading = false;
      _busy = false;
    });
  }

  Future<void> _more() async {
    final current = _archive;
    if (current == null) return;
    setState(() => _busy = true);
    final page = await _page(current.messages.length);
    if (!mounted) return;
    setState(() {
      if (page != null) _archive = current.withMore(page);
      _busy = false;
    });
  }

  Future<void> _apply(Map<String, dynamic> changes) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      var a = await context.read<BluetoothProvider>().applyArchive(changes);
      // Keep the search the person is looking at
      if (_search.trim().isNotEmpty && mounted) a = await _page(0) ?? a;
      if (mounted) setState(() => _archive = a);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.archiveClearConfirm(_archive?.count ?? 0)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.archiveClear)),
        ],
      ),
    );
    if (yes == true) await _apply(const {'clear': true});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final a = _archive;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.archiveTitle),
        actions: [
          if (a != null)
            IconButton(icon: const Icon(Icons.refresh), tooltip: l10n.refresh, onPressed: _busy ? null : _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : a == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.archiveNeedNewFirmware, textAlign: TextAlign.center),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ArchiveView(
                archive: a,
                busy: _busy,
                search: _search,
                bySender: _bySender,
                onChange: _apply,
                onSearch: (text, bySender) {
                  setState(() {
                    _search = text;
                    _bySender = bySender;
                  });
                  _load();
                },
                onMore: _more,
                onClear: _confirmClear,
              ),
            ),
    );
  }
}

/// Settings, search and messages, kept apart so it can be tested without a node.
class ArchiveView extends StatefulWidget {
  final MessageArchive archive;
  final bool busy;
  final String search;
  final bool bySender;
  final void Function(Map<String, dynamic> changes) onChange;
  final void Function(String text, bool bySender) onSearch;
  final VoidCallback onMore;
  final VoidCallback onClear;

  const ArchiveView({
    super.key,
    required this.archive,
    required this.onChange,
    required this.onSearch,
    required this.onMore,
    required this.onClear,
    this.busy = false,
    this.search = '',
    this.bySender = false,
  });

  @override
  State<ArchiveView> createState() => _ArchiveViewState();
}

class _ArchiveViewState extends State<ArchiveView> {
  late final TextEditingController _search = TextEditingController(text: widget.search);
  late bool _bySender = widget.bySender;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _age(AppLocalizations l10n, int minutes) {
    if (minutes < 60) return l10n.boardAgeMinutes(minutes);
    if (minutes < 48 * 60) return l10n.boardAgeHours(minutes ~/ 60);
    return l10n.boardAgeDays(minutes ~/ 1440);
  }

  static String _size(int bytes) => bytes < 1024 ? '$bytes B' : '${(bytes / 1024).round()} KB';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final a = widget.archive;
    final busy = widget.busy;
    final commands = ArchiveCommands.forLanguage(a.language);
    final searching = widget.search.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('archive-enabled'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.archiveEnabled),
          subtitle: Text(l10n.archiveHint),
          value: a.enabled,
          onChanged: busy ? null : (v) => widget.onChange({'enabled': v}),
        ),
        const SizedBox(height: 8),
        Text(l10n.archiveKeeps, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        SegmentedButton<bool>(
          key: const ValueKey('archive-scope'),
          segments: [
            ButtonSegment(value: false, label: Text(l10n.archiveOwnSubdomain)),
            ButtonSegment(value: true, label: Text(l10n.archiveEverything)),
          ],
          selected: {a.everything},
          onSelectionChanged: busy ? null : (s) => widget.onChange({'scope': s.first ? 'all' : 'sub'}),
        ),
        const SizedBox(height: 12),
        Text(l10n.boardLanguage, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        SegmentedButton<String>(
          key: const ValueKey('archive-language'),
          segments: const [
            ButtonSegment(value: 'sr', label: Text('Српски')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {a.language},
          onSelectionChanged: busy ? null : (s) => widget.onChange({'language': s.first}),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.archiveHowTo(commands.archive, commands.find.trim(), commands.from.trim()),
          key: const ValueKey('archive-howto'),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(key: const ValueKey('archive-used'), value: a.used),
        const SizedBox(height: 4),
        Text(
          l10n.archiveUsage(a.count, _size(a.bytes), _size(a.maxBytes)),
          key: const ValueKey('archive-usage'),
          style: theme.textTheme.bodySmall,
        ),
        if (a.answered > 0 || a.refused > 0)
          Text(l10n.boardAnswered(a.answered, a.refused), style: theme.textTheme.bodySmall),
        if (a.errors > 0)
          Text(
            l10n.archiveWriteErrors(a.errors),
            key: const ValueKey('archive-errors'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
          ),
        const Divider(height: 24),
        TextField(
          key: const ValueKey('archive-search'),
          controller: _search,
          enabled: !busy,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: _bySender ? l10n.archiveSearchSender : l10n.archiveSearchWords,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('archive-search-clear'),
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      widget.onSearch('', _bySender);
                    },
                  ),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (text) => widget.onSearch(text.trim(), _bySender),
        ),
        CheckboxListTile(
          key: const ValueKey('archive-by-sender'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.archiveBySender),
          value: _bySender,
          onChanged: busy
              ? null
              : (v) {
                  setState(() => _bySender = v ?? false);
                  if (_search.text.trim().isNotEmpty) widget.onSearch(_search.text.trim(), _bySender);
                },
        ),
        Text(
          searching ? l10n.archiveFound(a.total) : l10n.archiveNewest,
          key: const ValueKey('archive-list-title'),
          style: theme.textTheme.titleMedium,
        ),
        if (a.messages.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(searching ? l10n.archiveNothingFound : l10n.archiveEmpty),
          ),
        for (final m in a.messages)
          ListTile(
            key: ValueKey('archive-msg-${m.id}'),
            contentPadding: EdgeInsets.zero,
            leading: m.sos ? Icon(Icons.sos, color: theme.colorScheme.error) : null,
            title: Text(m.text),
            subtitle: Text(['#${m.id}', m.author, if (m.own) l10n.archiveOwn, _age(l10n, m.ageMinutes)].join(' · ')),
          ),
        if (!a.complete)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton(
              key: const ValueKey('archive-more'),
              onPressed: busy ? null : widget.onMore,
              child: Text(l10n.archiveMore(a.messages.length, a.total)),
            ),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey('archive-clear'),
          onPressed: busy || a.count == 0 ? null : widget.onClear,
          child: Text(l10n.archiveClear),
        ),
      ],
    );
  }
}
