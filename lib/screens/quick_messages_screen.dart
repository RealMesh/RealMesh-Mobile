import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/quick_messages.dart';
import '../providers/bluetooth_provider.dart';

/// The ready texts the node's button sends without a phone (firmware 0.14.0
/// and later).
class QuickMessagesScreen extends StatefulWidget {
  const QuickMessagesScreen({super.key});

  @override
  State<QuickMessagesScreen> createState() => _QuickMessagesScreenState();
}

class _QuickMessagesScreenState extends State<QuickMessagesScreen> {
  QuickMessages? _quick;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final q = await context.read<BluetoothProvider>().getQuickMessages();
    if (!mounted) return;
    setState(() {
      _quick = q;
      _loading = false;
    });
  }

  Future<void> _save(List<String> texts, {bool reset = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final q = await context.read<BluetoothProvider>().saveQuickMessages(texts, reset: reset);
      if (!mounted) return;
      setState(() => _quick = q);
      messenger.showSnackBar(SnackBar(content: Text(l10n.quickSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final q = _quick;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : q == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.quickNeedNewFirmware, textAlign: TextAlign.center),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: QuickMessagesForm(
                key: ValueKey(q),
                quick: q,
                busy: _busy,
                onSave: (texts) => _save(texts),
                onReset: () => _save(const [], reset: true),
              ),
            ),
    );
  }
}

/// The editor of the quick message screen, kept apart so it can be tested
/// without a node.
class QuickMessagesForm extends StatefulWidget {
  final QuickMessages quick;
  final bool busy;
  final void Function(List<String> texts) onSave;
  final VoidCallback onReset;

  const QuickMessagesForm({
    super.key,
    required this.quick,
    required this.onSave,
    required this.onReset,
    this.busy = false,
  });

  @override
  State<QuickMessagesForm> createState() => _QuickMessagesFormState();
}

class _QuickMessagesFormState extends State<QuickMessagesForm> {
  late final List<TextEditingController> _fields = [for (final t in widget.quick.texts) _controller(t)];
  bool _checked = false;

  TextEditingController _controller(String text) {
    final c = TextEditingController(text: text);
    c.addListener(() => setState(() {}));
    return c;
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _typed => [for (final c in _fields) c.text];

  void _add() {
    setState(() => _fields.add(_controller('')));
  }

  void _remove(int i) {
    setState(() => _fields.removeAt(i).dispose());
  }

  void _move(int i, int by) {
    setState(() {
      final c = _fields.removeAt(i);
      _fields.insert(i + by, c);
    });
  }

  void _save() {
    setState(() => _checked = true);
    final cleaned = widget.quick.cleaned(_typed);
    if (cleaned == null || widget.quick.sameAs(cleaned)) return;
    widget.onSave(cleaned);
  }

  String? _error(AppLocalizations l10n, String text) {
    final q = widget.quick;
    final problem = q.problemWith(text);
    // Too long shows at once; an empty text only after Save
    if (problem == QuickTextProblem.tooLong) return l10n.quickTooLong(q.maxBytes);
    if (!_checked) return null;
    switch (problem) {
      case QuickTextProblem.empty:
        return l10n.quickEmpty;
      case QuickTextProblem.lineBreak:
        return l10n.quickLineBreak;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final q = widget.quick;
    final busy = widget.busy;
    final changed = !q.sameAs(_typed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.quickHint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (var i = 0; i < _fields.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey('quick-$i'),
                  controller: _fields[i],
                  enabled: !busy,
                  maxLines: 1,
                  decoration: InputDecoration(
                    labelText: l10n.quickTextLabel(i + 1),
                    helperText: l10n.quickBytesLeft(q.bytesLeft(_fields[i].text)),
                    errorText: _error(l10n, _fields[i].text),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Column(
                children: [
                  IconButton(
                    key: ValueKey('quick-up-$i'),
                    tooltip: l10n.quickMoveUp,
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: busy || i == 0 ? null : () => _move(i, -1),
                  ),
                  IconButton(
                    key: ValueKey('quick-remove-$i'),
                    tooltip: l10n.quickRemove,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: busy || _fields.length <= 1 ? null : () => _remove(i),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('quick-add'),
            onPressed: busy || _fields.length >= q.max ? null : _add,
            icon: const Icon(Icons.add),
            label: Text(_fields.length >= q.max ? l10n.quickFull(q.max) : l10n.quickAdd),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey('quick-save'),
          onPressed: busy || !changed ? null : _save,
          child: Text(l10n.save),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const ValueKey('quick-reset'),
          onPressed: busy || q.isDefault ? null : widget.onReset,
          child: Text(l10n.quickReset),
        ),
      ],
    );
  }
}
