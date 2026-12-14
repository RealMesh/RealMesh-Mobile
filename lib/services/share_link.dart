/// Links that QR codes carry, so another phone can join a channel or
/// write to a node:
///   realmesh://channel?name=porodica&key=<22 characters>
///   realmesh://contact?addr=ana@beograd
class ShareLink {
  final String kind; // 'channel' or 'contact'
  final String name; // channel name, or node address
  final String key; // channel key; empty for a contact

  const ShareLink._(this.kind, this.name, this.key);

  const ShareLink.channel(String name, String key) : this._('channel', name, key);
  const ShareLink.contact(String address) : this._('contact', address, '');

  bool get isChannel => kind == 'channel';

  @override
  String toString() {
    final query = isChannel
        ? {'name': name, 'key': key}
        : {'addr': name};
    return Uri(scheme: 'realmesh', host: kind, queryParameters: query).toString();
  }

  static final _address = RegExp(r'^[A-Za-z0-9_-]{3,20}@[A-Za-z0-9_-]{2,20}$');

  /// Null when the text is not a RealMesh link (or not a valid one)
  static ShareLink? parse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || uri.scheme != 'realmesh') return null;
    final q = uri.queryParameters;
    if (uri.host == 'channel') {
      final name = (q['name'] ?? '').toLowerCase();
      final key = q['key'] ?? '';
      if (!RegExp(r'^[a-z0-9_-]{2,16}$').hasMatch(name)) return null;
      if (!RegExp(r'^[A-Za-z0-9_\-+/]{22}(==)?$').hasMatch(key)) return null;
      return ShareLink.channel(name, key);
    }
    if (uri.host == 'contact') {
      final addr = q['addr'] ?? '';
      if (!_address.hasMatch(addr)) return null;
      return ShareLink.contact(addr);
    }
    return null;
  }
}
