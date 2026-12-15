/// The node's own counters, from the "stats" command.
class NetworkStats {
  final int sent;
  final int received;
  final int forwarded;
  final int relaysSkipped;
  final int hopResends;
  final int delivered;
  final int failed;
  final int duplicates;
  final int routes;
  final int airtimeSeconds; // in the last hour
  final int dutyPercent; // share of the hourly airtime budget
  final double? averageRssi;
  final int? noiseFloor; // dBm, null until the node has measured it
  final int receiveErrors;
  final int channelBusy;
  final int staticRouted; // messages sent along a static route
  final int nameConflicts; // nodes told their name is taken
  final int prioritiesCapped; // other subdomains' messages lowered by this backbone node
  final int routesLostSent; // notices sent back that a relay vanished
  final int routesLostHeard; // such notices that reached this node
  final int routesBackSent; // notices sent that a lost destination is reachable again
  final int routesBackHeard; // such notices that reached this node
  final int filteredSenders; // backbone: blocked senders' packets kept here
  final int filteredTypes; // backbone: other subdomains' filtered types kept here

  const NetworkStats({
    this.sent = 0,
    this.received = 0,
    this.forwarded = 0,
    this.relaysSkipped = 0,
    this.hopResends = 0,
    this.delivered = 0,
    this.failed = 0,
    this.duplicates = 0,
    this.routes = 0,
    this.airtimeSeconds = 0,
    this.dutyPercent = 0,
    this.averageRssi,
    this.noiseFloor,
    this.receiveErrors = 0,
    this.channelBusy = 0,
    this.staticRouted = 0,
    this.nameConflicts = 0,
    this.prioritiesCapped = 0,
    this.routesLostSent = 0,
    this.routesLostHeard = 0,
    this.routesBackSent = 0,
    this.routesBackHeard = 0,
    this.filteredSenders = 0,
    this.filteredTypes = 0,
  });

  factory NetworkStats.fromJson(Map<String, dynamic> json) {
    int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    final rssi = (json['avgRSSI'] as num?)?.toDouble();
    return NetworkStats(
      sent: n('messagesSent'),
      received: n('messagesReceived'),
      forwarded: n('messagesForwarded'),
      relaysSkipped: n('relaysCancelled'),
      hopResends: n('hopResends'),
      delivered: n('messagesDelivered'),
      failed: n('messagesFailed'),
      duplicates: n('messagesDropped'),
      routes: n('routingTableSize'),
      airtimeSeconds: n('airtimeUsedMs') ~/ 1000,
      dutyPercent: n('dutyCycleUsed'),
      // 0 means nothing received yet
      averageRssi: rssi == null || rssi == 0 ? null : rssi,
      noiseFloor: (json['noiseFloor'] as num?)?.toInt(),
      receiveErrors: n('receiveErrors'),
      channelBusy: n('channelBusy'),
      staticRouted: n('staticRouted'),
      nameConflicts: n('nameConflicts'),
      prioritiesCapped: n('prioritiesCapped'),
      routesLostSent: n('routesLostSent'),
      routesLostHeard: n('routesLostHeard'),
      routesBackSent: n('routesBackSent'),
      routesBackHeard: n('routesBackHeard'),
      filteredSenders: n('filteredSenders'),
      filteredTypes: n('filteredTypes'),
    );
  }

  /// How much louder an average packet is than the background, in dB.
  /// LoRa decodes well below the noise, so a negative margin is normal far
  /// away; a noise floor well above -110 dBm points to local interference.
  int? get margin => averageRssi == null || noiseFloor == null ? null : (averageRssi! - noiseFloor!).round();

  /// A noise floor this high usually means something nearby is interfering
  bool get noisy => noiseFloor != null && noiseFloor! > -100;
}
