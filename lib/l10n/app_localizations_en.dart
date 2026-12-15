// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RealMesh';

  @override
  String get scanForDevices => 'Scan for Devices';

  @override
  String get stopScan => 'Stop Scan';

  @override
  String get connecting => 'Connecting...';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connectionFailed => 'Connection Failed';

  @override
  String get deviceName => 'Device Name';

  @override
  String get deviceAddress => 'Device Address';

  @override
  String get rssi => 'Signal Strength';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get settings => 'Settings';

  @override
  String get nodeSettings => 'Node Settings';

  @override
  String get nodeStatus => 'Node Status';

  @override
  String get nodeInformation => 'Node Information';

  @override
  String get networkStatistics => 'Network Statistics';

  @override
  String get messagesSent => 'Messages Sent';

  @override
  String get messagesReceived => 'Messages Received';

  @override
  String get messagesDropped => 'Messages Dropped';

  @override
  String get knownNodes => 'Known Nodes';

  @override
  String get uptime => 'Uptime';

  @override
  String get sendMessage => 'Send Message';

  @override
  String get message => 'Message';

  @override
  String get targetAddress => 'Target Address';

  @override
  String get send => 'Send';

  @override
  String get bluetoothNotAvailable => 'Bluetooth not available';

  @override
  String get bluetoothNotEnabled => 'Bluetooth not enabled';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get noDevicesFound => 'No devices found';

  @override
  String get scanning => 'Scanning...';

  @override
  String get refresh => 'Refresh';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get serbian => 'Serbian';

  @override
  String get lookingForRealMeshDevices => 'Looking for RealMesh devices...';

  @override
  String get makeSureDeviceIsPowered =>
      'Make sure your RealMesh device is powered on and nearby';

  @override
  String get connectToViewStatus =>
      'Connect to a RealMesh node to view its status';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get aboutAppDescription =>
      'A Flutter app for connecting to and managing RealMesh nodes via Bluetooth.';

  @override
  String get aboutTechDescription =>
      'Built with Flutter and supports Serbian Cyrillic and English languages.';

  @override
  String get kosovoJeSrbija => 'Kosovo is Serbia! 🇷🇸';

  @override
  String get messages => 'Messages';

  @override
  String get home => 'Home';

  @override
  String get readyToScan => 'Ready to scan';

  @override
  String get lookingForRealMeshNodes => 'Looking for RealMesh nodes';

  @override
  String get tapScanToFindNodes => 'Tap scan to find nearby nodes';

  @override
  String get scan => 'Scan';

  @override
  String get searchingForDevices => 'Searching for devices...';

  @override
  String get makeSureNodeIsPowered =>
      'Make sure your RealMesh node is powered on';

  @override
  String get signal => 'Signal';

  @override
  String connectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String get nodeIdentity => 'Node Identity';

  @override
  String get domain => 'Domain';

  @override
  String get type => 'Type';

  @override
  String get stationary => 'Stationary';

  @override
  String get mobile => 'Mobile';

  @override
  String get network => 'Network';

  @override
  String get battery => 'Battery';

  @override
  String get radio => 'Radio';

  @override
  String get frequency => 'Frequency';

  @override
  String get bandwidth => 'Bandwidth';

  @override
  String get spreadingFactor => 'Spreading Factor';

  @override
  String get txPower => 'TX Power';

  @override
  String get sent => 'Sent';

  @override
  String get received => 'Received';

  @override
  String get errors => 'Errors';

  @override
  String get notConnected => 'Not Connected';

  @override
  String get connectToSendMessages =>
      'Connect to a node to send and receive messages';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get broadcastToSvet => 'Broadcast to \"svet\" to reach everyone';

  @override
  String get broadcastToSvetHint => 'Broadcast to svet...';

  @override
  String get noDirectMessages => 'No direct messages';

  @override
  String get sendMessageToNode => 'Send a message to a specific node';

  @override
  String get messageToNode => 'Message to node...';

  @override
  String get selectRecipient => 'Select Recipient';

  @override
  String get svet => 'Svet';

  @override
  String get direct => 'Direct';

  @override
  String get you => 'You';

  @override
  String get searchNodes => 'Search nodes...';

  @override
  String get recentConversations => 'Recent Conversations';

  @override
  String get availableNodes => 'Available Nodes';

  @override
  String get noNodesAvailable => 'No nodes available';

  @override
  String get waitForNodeDiscovery =>
      'Wait for network discovery to find nearby nodes';

  @override
  String get directMessage => 'Direct Message';

  @override
  String get startConversation => 'Start a conversation';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get failedToSendMessage => 'Failed to send message';

  @override
  String get messageQueued => 'Sending…';

  @override
  String get messageDelivered => 'Delivered';

  @override
  String get messageFailed => 'Not delivered';

  @override
  String get emergency => 'EMERGENCY';

  @override
  String get nearby => 'In range';

  @override
  String get hopsAway => 'hops';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'Send SOS?';

  @override
  String get sosBody =>
      'Everyone in the mesh gets an emergency message with your phone\'s position. It goes out 3 times, 30 seconds apart.';

  @override
  String get sosSend => 'Send SOS';

  @override
  String get sosSent => 'SOS sent';

  @override
  String get sosSentNoPosition =>
      'SOS sent without a position: the phone\'s location is not available';

  @override
  String get sosFailed => 'SOS was not sent';

  @override
  String get sosHint =>
      'Without the phone: hold the node\'s button for 3 seconds.';

  @override
  String get openMap => 'Open map';

  @override
  String get nodeSettingsNotConnected =>
      'Connect to a node to change its settings.';

  @override
  String get nodeName => 'Name';

  @override
  String get nodeSubdomain => 'Subdomain';

  @override
  String get saveName => 'Save name';

  @override
  String get nameRebootHint => 'The new name is used after a restart.';

  @override
  String get roleStationary => 'Backbone node';

  @override
  String get roleStationaryHint =>
      'Always on and powered, in a fixed place (a roof, at home). It carries messages for others, so phones\' nodes nearby can rest. Off: client node.';

  @override
  String get transmitPower => 'Transmit power';

  @override
  String get transmitPowerHint =>
      'Lower power saves battery, higher power reaches further.';

  @override
  String get radioProfile => 'Radio profile';

  @override
  String get profileLong => 'Long range (SF12)';

  @override
  String get profileMedium => 'Medium (SF10)';

  @override
  String get profileFast => 'Fast (SF9)';

  @override
  String get profileLongHint => 'Reaches furthest, slowest.';

  @override
  String get profileMediumHint => 'About 4 times faster, a little less range.';

  @override
  String get profileFastHint => 'About 8 times faster, shorter range.';

  @override
  String get profileWarning =>
      'Every node in your network must use the same profile, or they won\'t hear each other. The change applies after a restart.';

  @override
  String get restartNode => 'Restart node';

  @override
  String get restartRequired => 'Restart the node to use the new settings.';

  @override
  String get settingsSaved => 'Saved';

  @override
  String get nodeRestarting =>
      'The node is restarting. Connect again in a few seconds.';

  @override
  String get openNodeSettings =>
      'Name, role, power and radio of the connected node';

  @override
  String get batteryUsb => 'USB power, no battery';

  @override
  String get batteryLowTitle => 'Node battery is low';

  @override
  String get batteryCriticalTitle => 'Node battery is almost empty';

  @override
  String get batteryChargeHint =>
      'Charge the node so it keeps relaying messages.';

  @override
  String get networkTab => 'Network';

  @override
  String get networkNotConnected => 'Connect to a node to see who it hears.';

  @override
  String get networkEmpty =>
      'The node hasn\'t heard anyone yet. Nodes show up when they send something or relay a message.';

  @override
  String get directNeighbours => 'In direct range';

  @override
  String get hopsGroup => 'Through other nodes';

  @override
  String get traceRoute => 'Trace route';

  @override
  String get tracing => 'Tracing the path...';

  @override
  String get traceNoAnswer => 'No answer. The node may be off or out of range.';

  @override
  String get traceThere => 'Path there';

  @override
  String get traceBack => 'Path back';

  @override
  String get traceWeakest => 'Weakest link';

  @override
  String get heardAgo => 'heard';

  @override
  String get hopsCount => 'hops';

  @override
  String get firmwareUpdate => 'Firmware update';

  @override
  String get firmwareCurrent => 'Installed version';

  @override
  String get firmwareUpdateHint =>
      'Choose realmesh-ota.bin. The node keeps its name and settings, checks the file and restarts into the new version.';

  @override
  String get firmwareChoose => 'Choose file and update';

  @override
  String get firmwareConfirmTitle => 'Update the node?';

  @override
  String get firmwareConfirmBody =>
      'Keep the phone close to the node until it finishes. All nodes in the network should run the same version.';

  @override
  String get firmwareUpdateStart => 'Update';

  @override
  String get firmwareSending => 'Sending firmware';

  @override
  String get firmwareDone =>
      'Firmware sent and checked. The node is restarting with the new version.';

  @override
  String get firmwareNotSupported =>
      'This node\'s firmware is too old for updates over Bluetooth. Install 0.3.0 or newer once over USB.';

  @override
  String get firmwareNotApp =>
      'This is not a RealMesh app image. Choose realmesh-ota.bin, not realmesh-full.bin.';

  @override
  String get save => 'Save';

  @override
  String get pairingHint =>
      'The first time, your phone asks for a PIN. It is on the node\'s info screen (press the USR button).';

  @override
  String get pairingFailed =>
      'Pairing failed. Check the PIN on the node\'s info screen and try again.';

  @override
  String get pairingResetHint =>
      'If the node was reflashed or forgot this phone, remove it in the phone\'s Bluetooth settings and connect again.';

  @override
  String get blePinTitle => 'Pairing PIN';

  @override
  String get blePinHelp =>
      'A new phone must enter this PIN once. Phones already paired keep working when you change it.';

  @override
  String get changePin => 'Change PIN';

  @override
  String get newPin => 'New PIN';

  @override
  String get pinRules => '6 digits, not starting with 0';

  @override
  String get forgetPhones => 'Forget paired phones';

  @override
  String get forgetPhonesConfirm =>
      'Every paired phone, this one included, will have to enter the PIN again.';

  @override
  String get forgetPhonesDone => 'Done. Phones must pair again with the PIN.';

  @override
  String get rangeTest => 'Range test';

  @override
  String get rangeTestHelp =>
      'Your node sends probes to this node and counts the answers. Leave the other node in place and carry this phone and your node around.';

  @override
  String get rangeProbes => 'Probes';

  @override
  String get rangeInterval => 'Every';

  @override
  String get rangeAirtimeHint =>
      'Each probe uses airtime on the shared channel, so keep tests short.';

  @override
  String get rangeStart => 'Start';

  @override
  String get rangeStop => 'Stop';

  @override
  String get rangeRunning => 'Running';

  @override
  String get rangeDone => 'Finished';

  @override
  String get rangeStopped => 'Stopped';

  @override
  String get rangeAnswered => 'Answered';

  @override
  String get rangeLoss => 'Lost';

  @override
  String get rangeAverage => 'average';

  @override
  String get rangeLost => 'No answer';

  @override
  String get rangeCopyCsv => 'Copy as CSV';

  @override
  String get rangeCsvCopied => 'Copied. Paste it into a spreadsheet.';

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get encrypted => 'Encrypted';

  @override
  String get encryptDirect => 'Encrypt direct messages';

  @override
  String get encryptDirectHint =>
      'Only the other node can read them. Public messages on svet stay open.';

  @override
  String get ownKeyFingerprint => 'This node\'s key';

  @override
  String get securityCode => 'Security code';

  @override
  String get securityCodeHelp =>
      'Compare this code with the other person, in person or on a call. If both phones show the same code, nobody is reading in between.';

  @override
  String get noKeyYet =>
      'The node doesn\'t have this node\'s key yet. It asks for it with the first message.';

  @override
  String get requestKey => 'Ask for key';

  @override
  String get forgetKey => 'Forget key';

  @override
  String get acceptNewKey => 'Accept new key';

  @override
  String get keyChangedWarning =>
      'This node\'s key changed. Its messages are blocked until you compare the security code and accept the new key.';

  @override
  String get checkSecurityCode => 'Check code';

  @override
  String get keyNoAnswer =>
      'The other node didn\'t send its key, so encrypted messages can\'t go out yet.';

  @override
  String get waitingForKey =>
      'Encrypted. The first message takes a little longer while the nodes swap keys.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get nodeRole => 'Role';

  @override
  String get roleBackbone => 'Backbone';

  @override
  String get roleClient => 'Client';

  @override
  String get backboneNearby => 'Backbone node near';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsHint =>
      'New messages while the app is in the background. An SOS always comes through.';

  @override
  String get notifyPublic => 'Also public messages (svet)';

  @override
  String get powerSave => 'Save battery';

  @override
  String get powerSaveHint =>
      'Slower processor, Bluetooth advertises less often, the LED doesn\'t blink. Messages arrive as before.';

  @override
  String get powerSaveBackbone =>
      'A backbone node always runs at full power. This applies when it is a client node.';

  @override
  String get messageRelayed => 'Relayed';

  @override
  String get resendMessage => 'Send again';

  @override
  String get radioRegion => 'Radio region';

  @override
  String get radioRegionHint =>
      'Frequency and the limits of your country. Every node in the network needs the same region; applied after a restart.';

  @override
  String regionLimits(int power, int percent) {
    return 'Up to $power dBm, $percent% of each hour on air';
  }

  @override
  String get channels => 'Channels';

  @override
  String get noChannels => 'No private channels';

  @override
  String get channelsHint =>
      'A private channel is a group chat only people with its key can read. Make one and share its key, or join with a key you got.';

  @override
  String get addChannel => 'Add channel';

  @override
  String get channelName => 'Channel name';

  @override
  String get channelKey => 'Key (empty = new channel)';

  @override
  String get channelKeyHint => '22 characters you got from a member';

  @override
  String get channelNameRules => '2-16 lowercase letters, digits, _ or -';

  @override
  String get channelKeyRules => 'The key has 22 characters';

  @override
  String get privateChannel => 'Private channel';

  @override
  String get leaveChannel => 'Leave channel';

  @override
  String leaveChannelText(String channel) {
    return 'The node stops reading $channel. You can join again with its key.';
  }

  @override
  String get channelEmpty =>
      'No messages yet. Only nodes with this channel\'s key can read what you write here.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String shareChannel(String channel) {
    return 'Share $channel';
  }

  @override
  String get shareChannelWarning =>
      'Anyone with this code or key can read and write in the channel.';

  @override
  String get shareQr => 'Share (QR)';

  @override
  String get myQr => 'My QR code';

  @override
  String get scanQr => 'Scan QR code';

  @override
  String get scanQrHint =>
      'Point the camera at a RealMesh QR code for a channel or a contact.';

  @override
  String get notRealMeshQr => 'This is not a RealMesh code.';

  @override
  String get cameraUnavailable =>
      'The camera is not available. Allow camera access in the phone settings.';

  @override
  String get remoteAdmin => 'Remote admin';

  @override
  String remoteAdminHint(String address) {
    return 'The other node takes commands only when $address is on its admin list. On that node: admin add $address (or in the app: Node settings, Admins).';
  }

  @override
  String get remoteStatus => 'Status';

  @override
  String get remoteSettings => 'Settings';

  @override
  String get remoteReboot => 'Restart';

  @override
  String remoteRebootText(String address) {
    return 'Restart $address? It will be off the air for about a minute.';
  }

  @override
  String get remoteChange => 'Change a setting';

  @override
  String get remoteApply => 'Apply';

  @override
  String remoteWaiting(String command) {
    return 'Waiting for the answer to \"$command\"…';
  }

  @override
  String get remoteTimeout =>
      'No answer in 2 minutes. The node may be out of reach.';

  @override
  String get remoteNotAllowed => 'Refused: this node is not on its admin list.';

  @override
  String get remoteRebooting => 'The node restarts in 20 seconds.';

  @override
  String get remoteDone => 'Done.';

  @override
  String get remotePowerFull => 'Full';

  @override
  String get remotePowerSave => 'Saving';

  @override
  String get adminQueue => 'Waiting to send';

  @override
  String get adminAirtime => 'Airtime used';

  @override
  String get admins => 'Admins';

  @override
  String get adminsHint =>
      'These nodes may read and change this node through the mesh. Commands are encrypted.';

  @override
  String get noAdmins => 'Nobody yet.';

  @override
  String get addAdmin => 'Add admin';

  @override
  String get adminAddress => 'Address (name@subdomain)';

  @override
  String get adminHeld => 'Kept for nodes out of reach';

  @override
  String get saved => 'Saved';

  @override
  String get mqttTitle => 'Home Assistant (MQTT)';

  @override
  String get mqttTile => 'Home Assistant and MQTT';

  @override
  String get mqttTileHint =>
      'Connect this node to your home Wi-Fi and an MQTT server';

  @override
  String get mqttHint =>
      'The node joins your Wi-Fi, sends every message it receives to the MQTT server and shows battery and network sensors in Home Assistant by itself. Messages published to the send topic go out over the mesh.';

  @override
  String get mqttNotSupported =>
      'This node\'s firmware has no MQTT bridge. Update it to 0.5.0 or newer.';

  @override
  String get mqttEnabled => 'Bridge on';

  @override
  String get mqttWifi => 'Wi-Fi';

  @override
  String get mqttWifiName => 'Wi-Fi name';

  @override
  String get mqttWifiPassword => 'Wi-Fi password';

  @override
  String get mqttServer => 'MQTT server';

  @override
  String get mqttHost => 'Address';

  @override
  String get mqttPort => 'Port';

  @override
  String get mqttUser => 'User (optional)';

  @override
  String get mqttPassword => 'Password (optional)';

  @override
  String get mqttPrefix => 'Topic prefix';

  @override
  String get mqttPasswordKept => 'Stored. Leave empty to keep it.';

  @override
  String get mqttBadPort => 'The port must be a number from 1 to 65535';

  @override
  String get mqttBadPrefix =>
      'The prefix can\'t be empty or hold # + / or spaces';

  @override
  String get mqttNeedsWifiAndServer =>
      'To turn the bridge on, fill in the Wi-Fi name and the server address';

  @override
  String get mqttStateOff => 'Off';

  @override
  String get mqttStateWifi => 'Joining Wi-Fi…';

  @override
  String get mqttStateBroker => 'On Wi-Fi, reaching the server…';

  @override
  String get mqttStateOnline => 'Connected to the server';

  @override
  String get mqttPowerNote =>
      'Wi-Fi uses much more power than LoRa, so use the bridge on a node that is plugged in.';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapAnnounce => 'Send my battery and position now';

  @override
  String get mapAnnounced => 'Sent to the nodes nearby';

  @override
  String get mapNotSupported =>
      'This node\'s firmware has no map. Update it to 0.5.0 or newer.';

  @override
  String get mapNobodyPlaced =>
      'No node shares a position yet. Turn it on in node settings, under Map.';

  @override
  String get mapHint =>
      'Nodes send their battery, temperature and, if the owner allows it, position when they join and then every 6 hours. Only nodes up to 2 hops away are heard.';

  @override
  String get mapNoPosition => 'no position';

  @override
  String get mapOnlyYouSee => 'only you see this position';

  @override
  String get mapThisNode => 'this node';

  @override
  String mapHeardAgo(String age) {
    return 'heard $age ago';
  }

  @override
  String get mapChipTemperature =>
      'The temperature comes from the node\'s chip, so it reads a few degrees above the air.';

  @override
  String get mapOpen => 'Map';

  @override
  String get mapCard => 'Map';

  @override
  String get mapShare => 'Show this node on the map';

  @override
  String get mapShareHint =>
      'Nodes nearby will see the position stored on this node. Useful for fixed nodes; on a node you carry it shows where you are.';

  @override
  String get mapSetHere => 'Set the position to where I am';

  @override
  String get mapPositionSet => 'Position stored on the node';

  @override
  String get mapNoPhonePosition => 'Couldn\'t get the phone\'s position';

  @override
  String get mapNoStoredPosition => 'The node has no position yet';

  @override
  String nodeSensors(int percent) {
    return 'battery $percent%';
  }

  @override
  String missedEarlier(int minutes) {
    return 'missed, $minutes min ago';
  }

  @override
  String get missedMessages => 'Missed messages';

  @override
  String get missedAsked =>
      'Asked a backbone node; missed messages will appear here';

  @override
  String get missedAskFailed =>
      'No backbone node nearby, or asked less than 30 s ago';

  @override
  String get blockedNodes => 'Blocked nodes';

  @override
  String get blockedHint =>
      'Their messages are not shown. Your node still passes their packets on for others, and an SOS always gets through.';

  @override
  String get noBlocked => 'Nobody is blocked';

  @override
  String get blockNode => 'Block';

  @override
  String get unblockNode => 'Unblock';

  @override
  String blockConfirm(String address) {
    return 'Block $address? Its messages will no longer show on this node.';
  }

  @override
  String blockedCount(int count) {
    return '$count messages hidden since the node started';
  }

  @override
  String get nodeBlocked => 'Blocked';

  @override
  String get remoteAir => 'Air';

  @override
  String get adminNoise => 'Noise floor';

  @override
  String get adminRssi => 'Average signal';

  @override
  String get adminReceived => 'Packets received';

  @override
  String get adminRxErrors => 'Receive errors';

  @override
  String get adminBusy => 'Channel busy';

  @override
  String get adminSent => 'Packets sent';

  @override
  String get adminSendErrors => 'Send errors';

  @override
  String get adminAirtimeHour => 'Airtime, last hour';

  @override
  String get adminForwarded => 'Passed on';

  @override
  String get adminSkipped => 'Skipped (others passed it on)';

  @override
  String get adminAgain => 'Sent again on a hop';

  @override
  String get adminDuplicates => 'Duplicates';

  @override
  String get noisyHere =>
      'The background is loud here; something nearby may be interfering';

  @override
  String get probeTitle => 'Who hears me?';

  @override
  String get probeHint =>
      'Neighbours one hop away answer with how well they hear this node. Takes up to about three minutes.';

  @override
  String get probeWaiting => 'Waiting for the answers…';

  @override
  String probeWaitingUntil(String time) {
    return 'Waiting for the answers, done by $time';
  }

  @override
  String get probeNone => 'Not asked yet.';

  @override
  String get probeNobody =>
      'Nobody answered. The node may be out of reach of others, or the neighbours run older firmware.';

  @override
  String probeSummary(int count, int backbones) {
    return '$count heard this node, $backbones of them backbone';
  }

  @override
  String get probeAsk => 'Ask';

  @override
  String get probeAskAgain => 'Ask again';

  @override
  String probeHearsUs(int rssi, String snr) {
    return 'Hears us: $rssi dBm, SNR $snr dB';
  }

  @override
  String probeWeHear(int rssi, String snr) {
    return 'We hear it: $rssi dBm, SNR $snr dB';
  }

  @override
  String get probeLopsided =>
      'One way is much weaker: check the antenna or transmit power';

  @override
  String get linkGood => 'good';

  @override
  String get linkFair => 'fair';

  @override
  String get linkWeak => 'weak';

  @override
  String get probeTooltip => 'Who hears me?';

  @override
  String nameTakenTitle(String address) {
    return 'The name $address is taken';
  }

  @override
  String get nameTakenBody =>
      'Another node uses this name, so messages to it would go astray. Only SOS can be sent until you pick another name.';

  @override
  String nameTakenToldBy(String node) {
    return 'Reported by $node';
  }

  @override
  String nameTakenFreeIn(int hours) {
    return 'If that node stays silent, the name frees up in about $hours h';
  }

  @override
  String get nameTakenRename => 'Change name';

  @override
  String nameTakenNotification(String address) {
    return 'Name $address is taken by another node';
  }

  @override
  String get staticRoutes => 'Static routes';

  @override
  String get staticRoutesHint =>
      'Where to send messages when the node knows no route yet, e.g. everything through a backbone node on a hill. Learned routes come first.';

  @override
  String get noStaticRoutes => 'No static routes.';

  @override
  String routeVia(String node) {
    return 'via $node';
  }

  @override
  String get routeEverything => 'Everything else';

  @override
  String routeSubdomain(String sub) {
    return 'Everyone in @$sub';
  }

  @override
  String get removeRoute => 'Remove route';

  @override
  String get addRoute => 'Add route';

  @override
  String staticRoutedCount(int count) {
    return '$count messages sent this way since the node started';
  }

  @override
  String get routePatternLabel => 'For';

  @override
  String get routePatternHelp => '* (everything), @subdomain or name@subdomain';

  @override
  String get routeViaLabel => 'Through neighbour';

  @override
  String get statsStaticRouted => 'Sent by static route';

  @override
  String get statsNameConflicts => 'Told their name is taken';

  @override
  String get remoteProbe => 'Who hears it?';

  @override
  String get remoteHeard => 'Answers';

  @override
  String get remoteRoutes => 'Routes';

  @override
  String get importantLabel => 'Important';

  @override
  String get importantOn => 'Important: on (goes ahead of other messages)';

  @override
  String get importantOff => 'Mark as important';

  @override
  String get statsRoutesLost => 'Vanished relays reported (sent / heard)';

  @override
  String get statsPrioritiesCapped => 'Other subdomains\' priority lowered';

  @override
  String get statsRoutesBack => 'Routes back (told / heard)';

  @override
  String get prioritiesTitle => 'Message priorities';

  @override
  String get prioritiesTile => 'Message priorities';

  @override
  String get prioritiesTileHint => 'Which messages this node sends first';

  @override
  String prioritiesHint(int important) {
    return 'A higher number goes first. $important and up stay for important messages and SOS.';
  }

  @override
  String get priorityPublic => 'Public (svet)';

  @override
  String get priorityChannel => 'Private channels';

  @override
  String get priorityDirect => 'Direct messages';

  @override
  String get priorityAnnounce => 'Node announces';

  @override
  String get priorityGlobalCap => 'Limit for other subdomains';

  @override
  String get priorityGlobalCapHint =>
      'As a backbone node, this node lowers other subdomains\' messages to this';

  @override
  String priorityRange(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String prioritiesCappedCount(int count) {
    return 'Lowered for other subdomains so far: $count';
  }

  @override
  String get prioritiesReset => 'Restore defaults';

  @override
  String get prioritiesSaved => 'Priorities saved on the node';

  @override
  String get prioritiesNeedNewFirmware =>
      'This node can\'t change priorities yet. Update it to firmware 0.9.0 or later.';

  @override
  String reachableAgain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages failed earlier.',
      one: '1 message failed earlier.',
    );
    return 'This node can be reached again. $_temp0';
  }

  @override
  String get resendFailed => 'Send again';

  @override
  String get notNow => 'Not now';

  @override
  String resentCount(int count) {
    return 'Sent again: $count';
  }

  @override
  String routeBackNotice(String address) {
    return '$address can be reached again';
  }

  @override
  String get statsFiltered => 'Filtered (blocked senders / types)';

  @override
  String get filterTile => 'Backbone filter';

  @override
  String get filterTileHint =>
      'What this node won\'t pass on between subdomains';

  @override
  String get filterTitle => 'Backbone filter';

  @override
  String get filterNeedNewFirmware =>
      'This node needs firmware 0.10.0 or later for the backbone filter.';

  @override
  String get filterInactive =>
      'This node is a client, so it keeps these settings but uses them only once it becomes a backbone node.';

  @override
  String get filterHint =>
      'Messages inside your own subdomain and SOS always pass. These switches stop other subdomains\' traffic from going through this node.';

  @override
  String get filterPublic => 'Stop the public channel from other subdomains';

  @override
  String get filterChannels => 'Stop private channels from other subdomains';

  @override
  String get filterTraces => 'Stop route tests from other subdomains';

  @override
  String get filterAnnounces => 'Stop announces from other subdomains';

  @override
  String get filterBlockedTitle => 'Blocked senders';

  @override
  String get filterBlockedHint =>
      'This node won\'t pass on anything they send to other subdomains or to everyone.';

  @override
  String get filterPatternLabel => 'Node or subdomain';

  @override
  String get filterBadPattern =>
      'Use name@subdomain or @subdomain, with a-z, 0-9, _ and -';

  @override
  String get filterAlreadyBlocked => 'Already on the list';

  @override
  String filterListFull(int max) {
    return 'The list is full ($max at most)';
  }

  @override
  String filterKept(int senders, int types) {
    return 'Kept back so far: $senders from blocked senders, $types by type';
  }

  @override
  String get filterClear => 'Remove all filtering';

  @override
  String get boardTitle => 'Bulletin board';

  @override
  String get boardTile => 'Bulletin board';

  @override
  String get boardTileHint => 'Posts others read with short messages';

  @override
  String get boardNeedNewFirmware =>
      'This node needs firmware 0.11.0 or newer for the bulletin board.';

  @override
  String get boardEnabled => 'Host a bulletin board';

  @override
  String get boardHint =>
      'Anyone can send this node a command such as list or post, and the node answers.';

  @override
  String get boardLanguage => 'Language of the answers';

  @override
  String get boardKeepPosts => 'Keep posts';

  @override
  String get boardKeepUntilFull => 'Until the board is full';

  @override
  String boardKeepDays(int days) {
    return '$days days';
  }

  @override
  String boardHowTo(String list, String post) {
    return 'People send \"$list\" to read and \"$post text\" to post.';
  }

  @override
  String boardAnswered(int answered, int refused) {
    return 'Answered $answered commands, held back $refused over the limit.';
  }

  @override
  String boardPosts(int count, int max) {
    return 'Posts: $count of $max';
  }

  @override
  String get boardEmpty => 'No posts yet.';

  @override
  String boardPartly(int shown, int count) {
    return 'Showing $shown of $count posts.';
  }

  @override
  String get boardDelete => 'Delete post';

  @override
  String get boardClear => 'Delete all posts';

  @override
  String boardClearConfirm(int count) {
    return 'Delete all $count posts from the board?';
  }

  @override
  String boardAgeMinutes(int n) {
    return '$n min ago';
  }

  @override
  String boardAgeHours(int n) {
    return '$n h ago';
  }

  @override
  String boardAgeDays(int n) {
    return '$n days ago';
  }

  @override
  String get boardBadge => 'bulletin board';

  @override
  String get boardHostedHere => 'This node hosts a bulletin board';

  @override
  String get archiveTitle => 'Archive';

  @override
  String get archiveTile => 'Archive of svet';

  @override
  String get archiveTileHint =>
      'Keeps the public channel; anyone can search it';

  @override
  String get archiveNeedNewFirmware =>
      'This node needs firmware 0.12.0 or newer for the archive.';

  @override
  String get archiveEnabled => 'Keep an archive of svet';

  @override
  String get archiveHint =>
      'Messages on the public channel are kept in the node\'s flash, and anyone can ask for them with a direct message.';

  @override
  String get archiveKeeps => 'Keep messages from';

  @override
  String get archiveOwnSubdomain => 'Own subdomain';

  @override
  String get archiveEverything => 'Everything heard';

  @override
  String archiveHowTo(String archive, String find, String from) {
    return 'People send \"$archive\", \"$find words\" or \"$from name\".';
  }

  @override
  String archiveUsage(int count, String used, String max) {
    return '$count messages, $used of $max';
  }

  @override
  String archiveWriteErrors(int count) {
    return '$count messages could not be written to flash.';
  }

  @override
  String get archiveSearchWords => 'Search words';

  @override
  String get archiveSearchSender => 'Sender (name or name@subdomain)';

  @override
  String get archiveBySender => 'Search by sender';

  @override
  String archiveFound(int count) {
    return 'Found: $count';
  }

  @override
  String get archiveNewest => 'Newest messages';

  @override
  String get archiveEmpty => 'The archive is empty.';

  @override
  String get archiveNothingFound => 'Nothing found.';

  @override
  String get archiveOwn => 'sent from here';

  @override
  String archiveMore(int shown, int total) {
    return 'Load more ($shown of $total)';
  }

  @override
  String get archiveClear => 'Delete the whole archive';

  @override
  String archiveClearConfirm(int count) {
    return 'Delete all $count messages from the archive?';
  }

  @override
  String get archiveBadge => 'archive';

  @override
  String get archiveHostedHere => 'This node keeps an archive of svet';

  @override
  String get timeTitle => 'Node time';

  @override
  String get timeUnsupported => 'This firmware has no clock (needs 0.13.0)';

  @override
  String get timeUnknown => 'The node doesn\'t know the time yet';

  @override
  String get timeSourcePhone => 'phone';

  @override
  String get timeSourceMesh => 'mesh';

  @override
  String get timeSourceManual => 'console';

  @override
  String get timeSourceNone => 'unknown';

  @override
  String timeSourceLine(String source, int stratum, int age) {
    return 'From: $source · stratum $stratum · set $age min ago';
  }

  @override
  String timeOffBy(int minutes) {
    return '$minutes min away from this phone';
  }

  @override
  String timeCounters(int phone, int mesh, int refused, int answers) {
    return 'Set from phone $phone, from mesh $mesh, refused $refused, answered $answers';
  }

  @override
  String timeCaughtUp(int minutes) {
    return 'Board and archive caught up $minutes min after the restart';
  }

  @override
  String get timeSetFromPhone => 'Set from phone';

  @override
  String get timeSetDone => 'Node time set';

  @override
  String timeBadge(int stratum) {
    return 'time (stratum $stratum)';
  }

  @override
  String get quickTile => 'Quick messages';

  @override
  String get quickTileHint =>
      'Ready texts the node\'s button sends without a phone';

  @override
  String get quickTitle => 'Quick messages';

  @override
  String get quickNeedNewFirmware =>
      'Quick messages need firmware 0.14.0 or newer on the node.';

  @override
  String get quickHint =>
      'On the node\'s quick message screen, a short press of the button shows the next text and a long press sends it to everyone. The screen shows letters without marks, so Đorđe shows as Djordje.';

  @override
  String quickTextLabel(int number) {
    return 'Text $number';
  }

  @override
  String quickBytesLeft(int count) {
    return '$count bytes left';
  }

  @override
  String quickTooLong(int max) {
    return 'At most $max bytes (Cyrillic letters take two)';
  }

  @override
  String get quickEmpty => 'Write something or remove this text';

  @override
  String get quickLineBreak => 'One line only, without tabs';

  @override
  String get quickMoveUp => 'Move up';

  @override
  String get quickRemove => 'Remove';

  @override
  String get quickAdd => 'Add a text';

  @override
  String quickFull(int max) {
    return 'At most $max texts';
  }

  @override
  String get quickReset => 'Back to the node\'s own texts';

  @override
  String get quickSaved => 'Quick messages saved on the node';

  @override
  String get waypointNoName => 'A waypoint needs a name';

  @override
  String waypointNameTooLong(int max) {
    return 'Name longer than $max bytes';
  }

  @override
  String get waypointSemicolon => 'The name cannot hold ;';

  @override
  String waypointNoteTooLong(int max) {
    return 'Note longer than $max bytes';
  }

  @override
  String get waypointControlCharacter => 'Line breaks and tabs are not allowed';

  @override
  String get waypointBadPosition => 'Not a usable position';

  @override
  String get waypointNewTitle => 'Share this place';

  @override
  String get waypointMoveTitle => 'Move the waypoint here';

  @override
  String get waypointName => 'Name';

  @override
  String get waypointNote => 'Note (optional)';

  @override
  String waypointBytesLeft(int left) {
    return '$left bytes left';
  }

  @override
  String get waypointOnlyOneNode => 'Only to one node';

  @override
  String get waypointOnlyOneNodeHint => 'Only that node gets it';

  @override
  String get waypointToEveryone => 'Everyone on svet sees it';

  @override
  String get waypointTo => 'Address';

  @override
  String get waypointBadAddress => 'Use name@subdomain';

  @override
  String get waypointShare => 'Share';

  @override
  String get waypointMove => 'Move';

  @override
  String get waypointDelete => 'Delete';

  @override
  String get waypointShared => 'Waypoint sent';

  @override
  String get waypointDeleted => 'Waypoint deleted';

  @override
  String get waypointMoveHint => 'Long press on the map where it should go';

  @override
  String get waypointAddHint => 'Long press on the map to share a place';

  @override
  String waypointsTitle(int count) {
    return 'Waypoints ($count)';
  }

  @override
  String get waypointByYou => 'Shared by you';

  @override
  String waypointBy(String author) {
    return 'Shared by $author';
  }

  @override
  String waypointSentDirect(String address) {
    return 'Sent only to $address';
  }

  @override
  String waypointSentChannel(String name) {
    return 'Sent on channel $name';
  }

  @override
  String get waypointSentSvet => 'Sent to svet';

  @override
  String waypointUntil(String date) {
    return 'Shown until $date';
  }

  @override
  String waypointNoticeTitle(String author) {
    return 'New waypoint from $author';
  }

  @override
  String neighboursNone(String address) {
    return '$address hears no other node directly';
  }

  @override
  String neighboursOf(String address) {
    return 'Nodes $address hears directly';
  }

  @override
  String neighbourSignal(String snr, int rssi, int minutes) {
    return 'SNR $snr dB · $rssi dBm · $minutes min ago';
  }

  @override
  String get neighboursAsk => 'Ask whom it hears';

  @override
  String neighboursAsked(String address) {
    return 'Asked $address; the answer shows here and as lines on the map';
  }

  @override
  String get neighbourInfoTile => 'Tell others whom this node hears';

  @override
  String neighbourInfoTileHint(int count, int answered, int refused) {
    return 'Hears $count nodes directly · answered $answered, refused $refused';
  }

  @override
  String get packetLogTile => 'Packet log';

  @override
  String get packetLogTileHint => 'What the node heard, sent and dropped';

  @override
  String get packetLogTitle => 'Packet log';

  @override
  String get packetLogUnsupported =>
      'This node\'s firmware has no packet log (it needs 0.16.0).';

  @override
  String get packetLogOn => 'Keep a log';

  @override
  String packetLogOnHint(int capacity) {
    return 'The last $capacity packets, kept in the node\'s memory until it restarts';
  }

  @override
  String packetLogCounters(int received, int sent, int dropped) {
    return 'Received $received · sent $sent · dropped $dropped';
  }

  @override
  String packetLogLost(int count) {
    return '$count entries were overwritten before the phone read them';
  }

  @override
  String get packetLogAll => 'All';

  @override
  String get packetLogReceived => 'Received';

  @override
  String get packetLogSent => 'Sent';

  @override
  String get packetLogDropped => 'Dropped';

  @override
  String get packetLogHideControl => 'Hide ACKs and control';

  @override
  String get packetLogEmpty => 'Nothing logged yet';

  @override
  String get packetLogPause => 'Pause';

  @override
  String get packetLogResume => 'Resume';

  @override
  String get packetLogClear => 'Clear log';

  @override
  String get packetLogClearConfirm =>
      'Clear the node\'s packet log? The counters stay.';

  @override
  String packetLogHops(int hops, int max) {
    return 'hop $hops/$max';
  }

  @override
  String packetLogPart(int part) {
    return 'part $part';
  }

  @override
  String packetLogAgeSeconds(int n) {
    return '$n s ago';
  }

  @override
  String packetLogAgeMinutes(int n) {
    return '$n min ago';
  }

  @override
  String packetLogAgeHours(int n) {
    return '$n h ago';
  }

  @override
  String get packetLogDropDuplicate => 'duplicate';

  @override
  String get packetLogDropOwnEcho => 'own echo';

  @override
  String get packetLogDropInvalid => 'invalid';

  @override
  String get packetLogDropBlocked => 'blocked sender';

  @override
  String get packetLogDropFiltered => 'filtered';

  @override
  String get packetLogDropQueueFull => 'queue full';

  @override
  String get packetLogDropSendFailed => 'not sent';
}
