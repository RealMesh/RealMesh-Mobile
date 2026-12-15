import 'dart:convert';

/// A named place shared over the mesh (firmware 0.15.0+): sent to svet, a
/// private channel or one node. The same author and id is the same point,
/// so sending it again moves it.
class Waypoint {
  final int id;
  final String author;
  final double latitude;
  final double longitude;
  final String name;
  final String note;

  /// One letter a-z picked by the sender, or '-' for none
  final String icon;

  /// Unix time it stops being shown, 0 for never
  final int expires;

  /// '' for svet, '#name' for a private channel, an address when it was sent
  /// to one node
  final String to;

  /// Seconds since the node heard it
  final int ageSeconds;

  const Waypoint({
    required this.id,
    required this.author,
    required this.latitude,
    required this.longitude,
    required this.name,
    this.note = '',
    this.icon = '-',
    this.expires = 0,
    this.to = '',
    this.ageSeconds = 0,
  });

  static const maxName = 30;
  static const maxNote = 100;

  /// Reads a waypoint from the node ("waypoints" list or a "waypoint"
  /// event). Returns null when something it needs is missing or wrong.
  static Waypoint? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final lat = json['lat'];
    final lon = json['lon'];
    final author = json['author']?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    if (id is! num || lat is! num || lon is! num || !author.contains('@') || name.isEmpty) return null;
    if (id < 1 || id > 0xFFFF || lat.abs() > 90 || lon.abs() > 180) return null;
    final icon = json['icon']?.toString() ?? '-';
    return Waypoint(
      id: id.toInt(),
      author: author,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
      name: name,
      note: json['note']?.toString() ?? '',
      icon: RegExp(r'^[a-z]$').hasMatch(icon) ? icon : '-',
      expires: (json['expires'] as num?)?.toInt() ?? 0,
      to: json['to']?.toString() ?? '',
      ageSeconds: (json['ageSec'] as num?)?.toInt() ?? 0,
    );
  }

  String get key => '$author/$id';
  bool get isDirect => to.isNotEmpty && !to.startsWith('#');
  bool get isChannel => to.startsWith('#');

  /// Whether it has run out at [nowUnix] (0 when the time is not known)
  bool expiredAt(int nowUnix) => expires != 0 && nowUnix != 0 && expires <= nowUnix;

  /// Why a name cannot be sent, or null when it can
  static WaypointProblem? nameProblem(String name) {
    final n = name.trim();
    if (n.isEmpty) return WaypointProblem.noName;
    if (utf8.encode(n).length > maxName) return WaypointProblem.nameTooLong;
    if (n.contains(';')) return WaypointProblem.semicolon;
    if (_hasControl(n)) return WaypointProblem.controlCharacter;
    return null;
  }

  /// Why a note cannot be sent, or null when it can
  static WaypointProblem? noteProblem(String note) {
    final n = note.trim();
    if (utf8.encode(n).length > maxNote) return WaypointProblem.noteTooLong;
    if (_hasControl(n)) return WaypointProblem.controlCharacter;
    return null;
  }

  /// Why a position cannot be sent, or null when it can
  static WaypointProblem? positionProblem(double lat, double lon) {
    if (lat.isNaN || lon.isNaN || lat.abs() > 90 || lon.abs() > 180) return WaypointProblem.badPosition;
    if (lat == 0 && lon == 0) return WaypointProblem.badPosition;
    return null;
  }

  static bool _hasControl(String s) => s.codeUnits.any((c) => c < 0x20 || c == 0x7F);
}

enum WaypointProblem { noName, nameTooLong, semicolon, noteTooLong, controlCharacter, badPosition }

/// The waypoints the connected node knows, kept up to date from its
/// "waypoint" events.
class WaypointBook {
  final Map<String, Waypoint> _points = {};

  List<Waypoint> get all {
    final list = _points.values.toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  bool get isEmpty => _points.isEmpty;
  int get length => _points.length;

  List<Waypoint> mine(String ownAddress) => all.where((w) => w.author == ownAddress).toList();

  /// Replaces everything with the node's "waypoints" answer
  void replaceFrom(Map<String, dynamic> data) {
    _points.clear();
    final list = data['waypoints'];
    if (list is! List) return;
    for (final item in list) {
      if (item is! Map) continue;
      final w = Waypoint.fromJson(Map<String, dynamic>.from(item));
      if (w != null) _points[w.key] = w;
    }
  }

  /// Applies a "waypoint" event. Returns the point when it is new to us and
  /// from someone else (worth a notice), null otherwise.
  Waypoint? apply(Map<String, dynamic> event, {String ownAddress = ''}) {
    final w = Waypoint.fromJson(event);
    if (w == null) return null;
    if (event['deleted'] == true) {
      _points.remove(w.key);
      return null;
    }
    final isNew = !_points.containsKey(w.key);
    _points[w.key] = w;
    return isNew && w.author != ownAddress ? w : null;
  }

  /// Drops the ones that ran out at [nowUnix]
  void dropExpired(int nowUnix) => _points.removeWhere((_, w) => w.expiredAt(nowUnix));
}

/// One node in another node's neighbour list
class NeighbourLink {
  final String address;
  final double snr;
  final int rssi;
  final int ageMinutes;

  const NeighbourLink({required this.address, required this.snr, required this.rssi, this.ageMinutes = 0});

  static NeighbourLink? fromJson(Map<String, dynamic> json) {
    final address = json['address']?.toString() ?? '';
    final snr = json['snr'];
    if (!address.contains('@') || snr is! num) return null;
    return NeighbourLink(
      address: address,
      snr: snr.toDouble(),
      rssi: (json['rssi'] as num?)?.toInt() ?? 0,
      ageMinutes: (json['ageMin'] as num?)?.toInt() ?? 0,
    );
  }

  /// How good the link is, for colouring a line: 0 weak, 1 fair, 2 good
  int get quality => snr >= 5 ? 2 : (snr >= -5 ? 1 : 0);
}

/// Which nodes one node hears directly, from its answer to "askNeighbours"
/// (a "neighbours" event) or from the connected node's own "neighbourInfo".
class NeighbourReport {
  final String from;
  final bool backbone;
  final List<NeighbourLink> neighbours;
  final DateTime at;

  const NeighbourReport({required this.from, required this.backbone, required this.neighbours, required this.at});

  static NeighbourReport? fromJson(Map<String, dynamic> json, {String? from, DateTime? at}) {
    final who = from ?? json['from']?.toString() ?? '';
    if (!who.contains('@')) return null;
    final list = json['neighbours'];
    return NeighbourReport(
      from: who,
      backbone: json['backbone'] == true,
      neighbours: list is List
          ? list
                .whereType<Map>()
                .map((m) => NeighbourLink.fromJson(Map<String, dynamic>.from(m)))
                .whereType<NeighbourLink>()
                .toList()
          : const [],
      at: at ?? DateTime.now(),
    );
  }
}

/// A line to draw between two placed nodes
class MeshLine {
  final String a;
  final String b;

  /// The better of the two directions, when both nodes reported
  final double snr;

  const MeshLine(this.a, this.b, this.snr);

  int get quality => snr >= 5 ? 2 : (snr >= -5 ? 1 : 0);
}

/// Lines between nodes that hear each other, one per pair, from all
/// reports we have.
List<MeshLine> meshLines(Iterable<NeighbourReport> reports) {
  final best = <String, MeshLine>{};
  for (final r in reports) {
    for (final n in r.neighbours) {
      if (n.address == r.from) continue;
      final pair = [r.from, n.address]..sort();
      final key = pair.join('|');
      final had = best[key];
      if (had == null || n.snr > had.snr) best[key] = MeshLine(pair[0], pair[1], n.snr);
    }
  }
  final lines = best.values.toList();
  lines.sort((x, y) => '${x.a}|${x.b}'.compareTo('${y.a}|${y.b}'));
  return lines;
}

/// What the connected node says about answering neighbour questions
class NeighbourInfoState {
  final bool on;
  final int answered;
  final int refused;
  final NeighbourReport own;

  const NeighbourInfoState({required this.on, required this.answered, required this.refused, required this.own});

  static NeighbourInfoState? fromJson(Map<String, dynamic> data, {required String ownAddress}) {
    final own = NeighbourReport.fromJson(data, from: ownAddress.contains('@') ? ownAddress : 'node@self');
    if (own == null) return null;
    return NeighbourInfoState(
      on: data['on'] != false,
      answered: (data['answered'] as num?)?.toInt() ?? 0,
      refused: (data['refused'] as num?)?.toInt() ?? 0,
      own: own,
    );
  }
}
