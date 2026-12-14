/// Answer to the "settings" command: what the user can change on the node.
class NodeSettings {
  final String name;
  final String subdomain;
  final bool stationary;
  final int txPower;
  final int txPowerMin;
  final int txPowerMax;

  /// Profile stored for the next start, and the one the radio uses now
  final String radioProfile;
  final String activeRadioProfile;
  final List<String> profiles;

  /// Radio region (frequency, power limit, duty cycle): stored for the next
  /// start and in use now. Empty [regions] means firmware too old.
  final String region;
  final String activeRegion;
  final List<String> regions;

  /// Highest power and share of each hour the region allows
  final int regionMaxTxPower;
  final int dutyPercent;

  /// Pairing PIN the node asks of a new phone (0 = node too old to say)
  final int blePin;
  final int pairedPhones;

  /// Direct messages are end-to-end encrypted (null: firmware too old)
  final bool? encryptDirect;

  /// Power saving setting (null: firmware too old) and whether it is in
  /// effect now (only client nodes save power)
  final bool? powerSave;
  final bool powerSaveActive;

  /// The node puts its stored position in its announces (null: firmware too
  /// old), and whether it has a position at all
  final bool? sharePosition;
  final bool hasPosition;

  /// This node's key fingerprint and how many other nodes' keys it knows
  final String keyFingerprint;
  final int knownKeys;

  const NodeSettings({
    required this.name,
    required this.subdomain,
    required this.stationary,
    required this.txPower,
    required this.txPowerMin,
    required this.txPowerMax,
    required this.radioProfile,
    required this.activeRadioProfile,
    required this.profiles,
    this.region = '',
    this.activeRegion = '',
    this.regions = const [],
    this.regionMaxTxPower = 22,
    this.dutyPercent = 0,
    this.blePin = 0,
    this.pairedPhones = 0,
    this.encryptDirect,
    this.powerSave,
    this.powerSaveActive = false,
    this.sharePosition,
    this.hasPosition = false,
    this.keyFingerprint = '',
    this.knownKeys = 0,
  });

  /// Six digits, first not zero
  static bool isValidPin(String text) => RegExp(r'^[1-9][0-9]{5}$').hasMatch(text.trim());

  String get blePinText => blePin == 0 ? '' : blePin.toString().padLeft(6, '0');

  bool get restartNeeded => radioProfile != activeRadioProfile || region != activeRegion;

  factory NodeSettings.fromJson(Map<String, dynamic> json) {
    int i(String key, int fallback) => (json[key] as num?)?.toInt() ?? fallback;
    return NodeSettings(
      name: json['name']?.toString() ?? '',
      subdomain: json['subdomain']?.toString() ?? '',
      stationary: json['stationary'] == true,
      txPower: i('txPower', 20),
      txPowerMin: i('txPowerMin', 2),
      txPowerMax: i('txPowerMax', 22),
      radioProfile: json['radioProfile']?.toString() ?? 'long',
      activeRadioProfile: json['activeRadioProfile']?.toString() ?? 'long',
      profiles: (json['profiles'] is List ? json['profiles'] as List : const ['long', 'medium', 'fast'])
          .map((e) => e.toString())
          .toList(),
      region: json['region']?.toString() ?? '',
      activeRegion: json['activeRegion']?.toString() ?? json['region']?.toString() ?? '',
      regions: (json['regions'] is List ? json['regions'] as List : const []).map((e) => e.toString()).toList(),
      regionMaxTxPower: i('regionMaxTxPower', 22),
      dutyPercent: i('dutyPercent', 0),
      blePin: i('blePin', 0),
      pairedPhones: i('pairedPhones', 0),
      encryptDirect: json['encryptDirect'] is bool ? json['encryptDirect'] as bool : null,
      powerSave: json['powerSave'] is bool ? json['powerSave'] as bool : null,
      powerSaveActive: json['powerSaveActive'] == true,
      sharePosition: json['sharePosition'] is bool ? json['sharePosition'] as bool : null,
      hasPosition: json['hasPosition'] == true,
      keyFingerprint: json['keyFingerprint']?.toString() ?? '',
      knownKeys: i('knownKeys', 0),
    );
  }

  NodeSettings copyWith(
          {bool? stationary,
          int? txPower,
          String? radioProfile,
          String? region,
          bool? encryptDirect,
          bool? powerSave,
          bool? sharePosition,
          bool? hasPosition}) =>
      NodeSettings(
        name: name,
        subdomain: subdomain,
        stationary: stationary ?? this.stationary,
        txPower: txPower ?? this.txPower,
        txPowerMin: txPowerMin,
        txPowerMax: txPowerMax,
        radioProfile: radioProfile ?? this.radioProfile,
        activeRadioProfile: activeRadioProfile,
        profiles: profiles,
        region: region ?? this.region,
        activeRegion: activeRegion,
        regions: regions,
        regionMaxTxPower: regionMaxTxPower,
        dutyPercent: dutyPercent,
        blePin: blePin,
        pairedPhones: pairedPhones,
        encryptDirect: encryptDirect ?? this.encryptDirect,
        powerSave: powerSave ?? this.powerSave,
        powerSaveActive: (powerSave ?? this.powerSave ?? false) && !(stationary ?? this.stationary),
        sharePosition: sharePosition ?? this.sharePosition,
        hasPosition: hasPosition ?? this.hasPosition,
        keyFingerprint: keyFingerprint,
        knownKeys: knownKeys,
      );
}
