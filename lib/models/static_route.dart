/// A static route on the node: messages for [pattern] go through the
/// neighbour [via] when no route was learned (firmware 0.7.0).
class StaticRoute {
  final String pattern;
  final String via;

  const StaticRoute({required this.pattern, required this.via});

  factory StaticRoute.fromJson(Map<String, dynamic> json) => StaticRoute(
        pattern: json['pattern']?.toString() ?? '',
        via: json['via']?.toString() ?? '',
      );

  RouteScope get scope {
    if (pattern == '*') return RouteScope.everything;
    if (pattern.startsWith('@')) return RouteScope.subdomain;
    return RouteScope.node;
  }

  /// The subdomain for a "@subdomain" pattern, else ''.
  String get subdomain => scope == RouteScope.subdomain ? pattern.substring(1) : '';

  static const maxRoutes = 8;

  /// The firmware's rules: lowercase, no spaces or ; > * , ", at most 40.
  static bool _plain(String s) =>
      s.isNotEmpty && s.length <= 40 && !RegExp(r'[;>\s*,"]').hasMatch(s);

  static String clean(String s) => s.trim().toLowerCase();

  /// name@subdomain with both parts present.
  static bool validAddress(String a) {
    final s = clean(a);
    if (!_plain(s)) return false;
    final at = s.indexOf('@');
    return at > 0 && at == s.lastIndexOf('@') && at < s.length - 1;
  }

  /// "*", "@subdomain" or "name@subdomain".
  static bool validPattern(String p) {
    final s = clean(p);
    if (s == '*') return true;
    if (s.startsWith('@')) return s.length > 1 && _plain(s) && !s.substring(1).contains('@');
    return validAddress(s);
  }

  /// Which route the node would use for [destination]: the most specific.
  static StaticRoute? pick(List<StaticRoute> routes, String destination) {
    final dest = clean(destination);
    final at = dest.indexOf('@');
    final sub = at >= 0 ? dest.substring(at) : '';
    StaticRoute? best;
    var bestRank = 0;
    for (final r in routes) {
      var rank = 0;
      if (r.pattern == dest) {
        rank = 3;
      } else if (r.pattern.startsWith('@') && r.pattern == sub) {
        rank = 2;
      } else if (r.pattern == '*') {
        rank = 1;
      }
      if (rank > bestRank) {
        best = r;
        bestRank = rank;
      }
    }
    return best;
  }

  static List<StaticRoute> listFromJson(dynamic data) {
    final list = data is Map ? data['routes'] : null;
    if (list is! List) return const [];
    return list.whereType<Map>().map((e) => StaticRoute.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}

enum RouteScope { everything, subdomain, node }
