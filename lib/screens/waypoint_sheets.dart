import 'dart:convert';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/waypoint.dart';

/// What the user filled in to share a place
class WaypointDraft {
  final String name;
  final String note;

  /// '' for svet, otherwise one node's address
  final String to;

  const WaypointDraft({required this.name, this.note = '', this.to = ''});
}

String waypointProblemText(AppLocalizations l10n, WaypointProblem p) {
  switch (p) {
    case WaypointProblem.noName:
      return l10n.waypointNoName;
    case WaypointProblem.nameTooLong:
      return l10n.waypointNameTooLong(Waypoint.maxName);
    case WaypointProblem.semicolon:
      return l10n.waypointSemicolon;
    case WaypointProblem.noteTooLong:
      return l10n.waypointNoteTooLong(Waypoint.maxNote);
    case WaypointProblem.controlCharacter:
      return l10n.waypointControlCharacter;
    case WaypointProblem.badPosition:
      return l10n.waypointBadPosition;
  }
}

/// The form for a new or moved waypoint at [latitude], [longitude].
class WaypointForm extends StatefulWidget {
  final double latitude;
  final double longitude;
  final Waypoint? editing;
  final bool busy;
  final void Function(WaypointDraft draft) onSave;

  const WaypointForm({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onSave,
    this.editing,
    this.busy = false,
  });

  @override
  State<WaypointForm> createState() => _WaypointFormState();
}

class _WaypointFormState extends State<WaypointForm> {
  late final TextEditingController _name;
  late final TextEditingController _note;
  late final TextEditingController _to;
  bool _direct = false;

  @override
  void initState() {
    super.initState();
    final w = widget.editing;
    _name = TextEditingController(text: w?.name ?? '');
    _note = TextEditingController(text: w?.note ?? '');
    _direct = w?.isDirect ?? false;
    _to = TextEditingController(text: w != null && w.isDirect ? w.to : '');
    for (final c in [_name, _note, _to]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _to.dispose();
    super.dispose();
  }

  bool get _toOk {
    if (!_direct) return true;
    final t = _to.text.trim();
    final at = t.indexOf('@');
    return at > 0 && at < t.length - 1 && !t.contains(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final position = Waypoint.positionProblem(widget.latitude, widget.longitude);
    final nameProblem = _name.text.isEmpty ? null : Waypoint.nameProblem(_name.text);
    final noteProblem = Waypoint.noteProblem(_note.text);
    final canSave =
        !widget.busy && position == null && Waypoint.nameProblem(_name.text) == null && noteProblem == null && _toOk;
    final nameLeft = Waypoint.maxName - utf8.encode(_name.text.trim()).length;
    final noteLeft = Waypoint.maxNote - utf8.encode(_note.text.trim()).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.editing == null ? l10n.waypointNewTitle : l10n.waypointMoveTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.latitude.toStringAsFixed(5)}, ${widget.longitude.toStringAsFixed(5)}',
          key: const ValueKey('waypoint-position'),
        ),
        if (position != null)
          Text(waypointProblemText(l10n, position), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('waypoint-name'),
          controller: _name,
          decoration: InputDecoration(
            labelText: l10n.waypointName,
            errorText: nameProblem == null ? null : waypointProblemText(l10n, nameProblem),
            helperText: nameProblem == null ? l10n.waypointBytesLeft(nameLeft) : null,
          ),
        ),
        TextField(
          key: const ValueKey('waypoint-note'),
          controller: _note,
          decoration: InputDecoration(
            labelText: l10n.waypointNote,
            errorText: noteProblem == null ? null : waypointProblemText(l10n, noteProblem),
            helperText: noteProblem == null ? l10n.waypointBytesLeft(noteLeft) : null,
          ),
        ),
        SwitchListTile(
          key: const ValueKey('waypoint-direct'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.waypointOnlyOneNode),
          subtitle: Text(_direct ? l10n.waypointOnlyOneNodeHint : l10n.waypointToEveryone),
          value: _direct,
          onChanged: widget.editing != null ? null : (v) => setState(() => _direct = v),
        ),
        if (_direct)
          TextField(
            key: const ValueKey('waypoint-to'),
            controller: _to,
            enabled: widget.editing == null,
            decoration: InputDecoration(
              labelText: l10n.waypointTo,
              hintText: 'ime@poddomen',
              errorText: _to.text.isNotEmpty && !_toOk ? l10n.waypointBadAddress : null,
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('waypoint-save'),
          icon: const Icon(Icons.share_location),
          label: Text(widget.editing == null ? l10n.waypointShare : l10n.waypointMove),
          onPressed: canSave
              ? () => widget.onSave(
                  WaypointDraft(name: _name.text.trim(), note: _note.text.trim(), to: _direct ? _to.text.trim() : ''),
                )
              : null,
        ),
      ],
    );
  }
}

/// What a waypoint's sheet shows: who shared it, where, the note and how
/// long it is shown. [onDelete] and [onMove] only for own points.
class WaypointDetails extends StatelessWidget {
  final Waypoint waypoint;
  final bool mine;
  final VoidCallback? onDelete;
  final VoidCallback? onMove;

  const WaypointDetails({super.key, required this.waypoint, required this.mine, this.onDelete, this.onMove});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final w = waypoint;
    final where = w.isDirect
        ? l10n.waypointSentDirect(w.to)
        : (w.isChannel ? l10n.waypointSentChannel(w.to.substring(1)) : l10n.waypointSentSvet);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(w.name, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(mine ? l10n.waypointByYou : l10n.waypointBy(w.author)),
        Text(where),
        if (w.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(w.note)),
        const SizedBox(height: 8),
        SelectableText('${w.latitude.toStringAsFixed(5)}, ${w.longitude.toStringAsFixed(5)}'),
        if (w.expires != 0)
          Text(
            l10n.waypointUntil(
              MaterialLocalizations.of(context).formatShortDate(DateTime.fromMillisecondsSinceEpoch(w.expires * 1000)),
            ),
          ),
        if (mine)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('waypoint-move'),
                  icon: const Icon(Icons.open_with),
                  label: Text(l10n.waypointMove),
                  onPressed: onMove,
                ),
                OutlinedButton.icon(
                  key: const ValueKey('waypoint-delete'),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.waypointDelete),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The neighbour list a node sent back, best signal first.
class NeighbourReportView extends StatelessWidget {
  final NeighbourReport report;

  const NeighbourReportView({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = [...report.neighbours]..sort((a, b) => b.snr.compareTo(a.snr));
    if (list.isEmpty) return Text(l10n.neighboursNone(report.from));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.neighboursOf(report.from), style: Theme.of(context).textTheme.titleSmall),
        for (final n in list)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.signal_cellular_alt,
              color: n.quality == 2 ? Colors.green : (n.quality == 1 ? Colors.orange : Colors.red),
            ),
            title: Text(n.address),
            subtitle: Text(l10n.neighbourSignal(n.snr.toStringAsFixed(1), n.rssi, n.ageMinutes)),
          ),
      ],
    );
  }
}

/// Node settings card: whether the node answers other nodes' neighbour
/// questions. Shows nothing on firmware before 0.15.0.
class NeighbourInfoTile extends StatefulWidget {
  final Future<NeighbourInfoState?> Function({bool? on}) load;

  const NeighbourInfoTile({super.key, required this.load});

  @override
  State<NeighbourInfoTile> createState() => _NeighbourInfoTileState();
}

class _NeighbourInfoTileState extends State<NeighbourInfoTile> {
  NeighbourInfoState? _state;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _run(null);
  }

  Future<void> _run(bool? on) async {
    setState(() => _busy = true);
    final state = await widget.load(on: on);
    if (!mounted) return;
    setState(() {
      _state = state ?? _state;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = _state;
    if (s == null) return const SizedBox.shrink();
    return Card(
      child: SwitchListTile(
        key: const ValueKey('neighbour-info-switch'),
        secondary: const Icon(Icons.hub_outlined),
        title: Text(l10n.neighbourInfoTile),
        subtitle: Text(l10n.neighbourInfoTileHint(s.own.neighbours.length, s.answered, s.refused)),
        value: s.on,
        onChanged: _busy ? null : (v) => _run(v),
      ),
    );
  }
}
