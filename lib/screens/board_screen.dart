import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/bulletin_board.dart';
import '../providers/bluetooth_provider.dart';

/// The bulletin board this node hosts (firmware 0.11.0): turn it on, pick
/// its language and how long posts stay, and remove posts.
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  BulletinBoard? _board;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final b = await context.read<BluetoothProvider>().getBoard();
    if (!mounted) return;
    setState(() {
      _board = b;
      _loading = false;
    });
  }

  Future<void> _apply(Map<String, dynamic> changes) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final b = await context.read<BluetoothProvider>().applyBoard(changes);
      if (!mounted) return;
      setState(() => _board = b);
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
        content: Text(l10n.boardClearConfirm(_board?.count ?? 0)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.boardClear)),
        ],
      ),
    );
    if (yes == true) await _apply(const {'clear': true});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final b = _board;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.boardTitle),
        actions: [
          if (b != null)
            IconButton(icon: const Icon(Icons.refresh), tooltip: l10n.refresh, onPressed: _busy ? null : _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : b == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.boardNeedNewFirmware, textAlign: TextAlign.center),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: BoardView(
                board: b,
                busy: _busy,
                onChange: _apply,
                onDelete: (id) => _apply({'delete': id}),
                onClear: _confirmClear,
              ),
            ),
    );
  }
}

/// The settings and posts, kept apart so it can be tested without a node.
class BoardView extends StatelessWidget {
  final BulletinBoard board;
  final bool busy;
  final void Function(Map<String, dynamic> changes) onChange;
  final void Function(int id) onDelete;
  final VoidCallback onClear;

  const BoardView({
    super.key,
    required this.board,
    required this.onChange,
    required this.onDelete,
    required this.onClear,
    this.busy = false,
  });

  String _age(AppLocalizations l10n, int minutes) {
    if (minutes < 60) return l10n.boardAgeMinutes(minutes);
    if (minutes < 48 * 60) return l10n.boardAgeHours(minutes ~/ 60);
    return l10n.boardAgeDays(minutes ~/ 1440);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final b = board;
    final commands = BoardCommands.forLanguage(b.language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('board-enabled'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.boardEnabled),
          subtitle: Text(l10n.boardHint),
          value: b.enabled,
          onChanged: busy ? null : (v) => onChange({'enabled': v}),
        ),
        const SizedBox(height: 8),
        Text(l10n.boardLanguage, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        SegmentedButton<String>(
          key: const ValueKey('board-language'),
          segments: const [
            ButtonSegment(value: 'sr', label: Text('Српски')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {b.language},
          onSelectionChanged: busy ? null : (s) => onChange({'language': s.first}),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const ValueKey('board-age'),
          initialValue: b.maxAgeDays,
          decoration: InputDecoration(labelText: l10n.boardKeepPosts, border: const OutlineInputBorder()),
          items: [
            for (final d in b.ageOptions)
              DropdownMenuItem(value: d, child: Text(d == 0 ? l10n.boardKeepUntilFull : l10n.boardKeepDays(d))),
          ],
          onChanged: busy ? null : (d) => d == null || d == b.maxAgeDays ? null : onChange({'maxAgeDays': d}),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.boardHowTo(commands.list, commands.post.trim()),
          key: const ValueKey('board-howto'),
          style: theme.textTheme.bodySmall,
        ),
        if (b.answered > 0 || b.refused > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.boardAnswered(b.answered, b.refused),
              key: const ValueKey('board-answered'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        const Divider(height: 24),
        Text(l10n.boardPosts(b.count, b.max), style: theme.textTheme.titleMedium),
        if (b.topics.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [for (final t in b.topics) Chip(label: Text('#${t.key} (${t.value})'))],
            ),
          ),
        if (b.posts.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.boardEmpty)),
        for (final p in b.posts)
          ListTile(
            key: ValueKey('board-post-${p.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(p.text),
            subtitle: Text(
              ['#${p.id}', if (p.topic != null) '#${p.topic}', p.author, _age(l10n, p.ageMinutes)].join(' · '),
            ),
            trailing: IconButton(
              key: ValueKey('board-delete-${p.id}'),
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.boardDelete,
              onPressed: busy ? null : () => onDelete(p.id),
            ),
          ),
        if (!b.complete)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.boardPartly(b.posts.length, b.count), style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey('board-clear'),
          onPressed: busy || b.count == 0 ? null : onClear,
          child: Text(l10n.boardClear),
        ),
      ],
    );
  }
}
