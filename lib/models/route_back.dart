import 'mesh_message.dart';

/// Nodes the mesh could not reach that can be reached again (the node's
/// "routeBack" event, firmware 0.9.0). The app offers to send the failed
/// messages to them once more.
class RouteBackTracker {
  /// How long the offer stays: after this the route may be gone again.
  static const Duration keep = Duration(minutes: 30);

  final Map<String, ({int hops, DateTime at})> _back = {};

  /// Notes a "routeBack" event. Returns the address, or null for a broken event.
  String? record(Map<String, dynamic> json, {DateTime? now}) {
    final address = json['address']?.toString().trim().toLowerCase() ?? '';
    if (address.isEmpty || !address.contains('@')) return null;
    final hops = (json['hops'] as num?)?.toInt() ?? 0;
    _back[address] = (hops: hops, at: now ?? DateTime.now());
    return address;
  }

  /// The hop count if [peer] was reported reachable lately, else null.
  int? hopsTo(String peer, {DateTime? now}) {
    final key = peer.trim().toLowerCase();
    final entry = _back[key];
    if (entry == null) return null;
    if ((now ?? DateTime.now()).difference(entry.at) > keep) {
      _back.remove(key);
      return null;
    }
    return entry.hops;
  }

  void dismiss(String peer) => _back.remove(peer.trim().toLowerCase());

  void clear() => _back.clear();

  /// Failed direct messages to [peer] that can be sent again, oldest first.
  static List<MeshMessage> failedTo(Iterable<MeshMessage> messages, String peer) {
    final key = peer.trim().toLowerCase();
    final list = messages.where((m) => m.canRetry && m.to.trim().toLowerCase() == key).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }
}
