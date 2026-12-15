import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sr'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'RealMesh'**
  String get appTitle;

  /// Button text for scanning Bluetooth devices
  ///
  /// In en, this message translates to:
  /// **'Scan for Devices'**
  String get scanForDevices;

  /// Button text for stopping Bluetooth scan
  ///
  /// In en, this message translates to:
  /// **'Stop Scan'**
  String get stopScan;

  /// Status text when connecting to device
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// Status text when connected to device
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Status text when disconnected from device
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// Status text when connection fails
  ///
  /// In en, this message translates to:
  /// **'Connection Failed'**
  String get connectionFailed;

  /// Label for device name
  ///
  /// In en, this message translates to:
  /// **'Device Name'**
  String get deviceName;

  /// Label for device address
  ///
  /// In en, this message translates to:
  /// **'Device Address'**
  String get deviceAddress;

  /// Label for signal strength
  ///
  /// In en, this message translates to:
  /// **'Signal Strength'**
  String get rssi;

  /// Button text for connecting to device
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Button text for disconnecting from device
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Node settings screen title
  ///
  /// In en, this message translates to:
  /// **'Node Settings'**
  String get nodeSettings;

  /// Node status section title
  ///
  /// In en, this message translates to:
  /// **'Node Status'**
  String get nodeStatus;

  /// Node information section title
  ///
  /// In en, this message translates to:
  /// **'Node Information'**
  String get nodeInformation;

  /// Network statistics section title
  ///
  /// In en, this message translates to:
  /// **'Network Statistics'**
  String get networkStatistics;

  /// Label for messages sent count
  ///
  /// In en, this message translates to:
  /// **'Messages Sent'**
  String get messagesSent;

  /// Label for messages received count
  ///
  /// In en, this message translates to:
  /// **'Messages Received'**
  String get messagesReceived;

  /// Label for messages dropped count
  ///
  /// In en, this message translates to:
  /// **'Messages Dropped'**
  String get messagesDropped;

  /// Label for known nodes count
  ///
  /// In en, this message translates to:
  /// **'Known Nodes'**
  String get knownNodes;

  /// Label for node uptime
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get uptime;

  /// Button text for sending message
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get sendMessage;

  /// Label for message input
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// Label for target address input
  ///
  /// In en, this message translates to:
  /// **'Target Address'**
  String get targetAddress;

  /// Generic send button text
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Error message when Bluetooth is not available
  ///
  /// In en, this message translates to:
  /// **'Bluetooth not available'**
  String get bluetoothNotAvailable;

  /// Error message when Bluetooth is not enabled
  ///
  /// In en, this message translates to:
  /// **'Bluetooth not enabled'**
  String get bluetoothNotEnabled;

  /// Error message when permission is denied
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// Message when no devices are found during scan
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get noDevicesFound;

  /// Status text when scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// Button text for refreshing
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Generic cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Generic error title
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Generic success title
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// Language settings label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Serbian language option
  ///
  /// In en, this message translates to:
  /// **'Serbian'**
  String get serbian;

  /// Status text when scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Looking for RealMesh devices...'**
  String get lookingForRealMeshDevices;

  /// Help text when no devices are found
  ///
  /// In en, this message translates to:
  /// **'Make sure your RealMesh device is powered on and nearby'**
  String get makeSureDeviceIsPowered;

  /// Text shown when not connected to any node
  ///
  /// In en, this message translates to:
  /// **'Connect to a RealMesh node to view its status'**
  String get connectToViewStatus;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Version label
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Main app description
  ///
  /// In en, this message translates to:
  /// **'A Flutter app for connecting to and managing RealMesh nodes via Bluetooth.'**
  String get aboutAppDescription;

  /// Technical description
  ///
  /// In en, this message translates to:
  /// **'Built with Flutter and supports Serbian Cyrillic and English languages.'**
  String get aboutTechDescription;

  /// Kosovo is Serbia statement
  ///
  /// In en, this message translates to:
  /// **'Kosovo is Serbia! 🇷🇸'**
  String get kosovoJeSrbija;

  /// Messages screen title
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// Home screen title
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Ready to scan status
  ///
  /// In en, this message translates to:
  /// **'Ready to scan'**
  String get readyToScan;

  /// Scanning status message
  ///
  /// In en, this message translates to:
  /// **'Looking for RealMesh nodes'**
  String get lookingForRealMeshNodes;

  /// Instruction to start scanning
  ///
  /// In en, this message translates to:
  /// **'Tap scan to find nearby nodes'**
  String get tapScanToFindNodes;

  /// Scan button text
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// Searching status message
  ///
  /// In en, this message translates to:
  /// **'Searching for devices...'**
  String get searchingForDevices;

  /// Help text when no devices found
  ///
  /// In en, this message translates to:
  /// **'Make sure your RealMesh node is powered on'**
  String get makeSureNodeIsPowered;

  /// Signal strength label
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get signal;

  /// Connected confirmation message
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String connectedTo(String name);

  /// Node identity section title
  ///
  /// In en, this message translates to:
  /// **'Node Identity'**
  String get nodeIdentity;

  /// Domain label
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domain;

  /// Type label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Backbone node type
  ///
  /// In en, this message translates to:
  /// **'Stationary'**
  String get stationary;

  /// Mobile node type
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// Network section title
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// Battery label
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// Radio section title
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get radio;

  /// Frequency label
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// Bandwidth label
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get bandwidth;

  /// Spreading factor label
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor'**
  String get spreadingFactor;

  /// Transmit power label
  ///
  /// In en, this message translates to:
  /// **'TX Power'**
  String get txPower;

  /// Sent messages label
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// Received messages label
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Errors label
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errors;

  /// Not connected status
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get notConnected;

  /// Message when not connected
  ///
  /// In en, this message translates to:
  /// **'Connect to a node to send and receive messages'**
  String get connectToSendMessages;

  /// No messages placeholder
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// Hint about public channel
  ///
  /// In en, this message translates to:
  /// **'Broadcast to \"svet\" to reach everyone'**
  String get broadcastToSvet;

  /// Input hint for public channel
  ///
  /// In en, this message translates to:
  /// **'Broadcast to svet...'**
  String get broadcastToSvetHint;

  /// No direct messages placeholder
  ///
  /// In en, this message translates to:
  /// **'No direct messages'**
  String get noDirectMessages;

  /// Hint about direct messages
  ///
  /// In en, this message translates to:
  /// **'Send a message to a specific node'**
  String get sendMessageToNode;

  /// Input hint for direct message
  ///
  /// In en, this message translates to:
  /// **'Message to node...'**
  String get messageToNode;

  /// Dialog title for recipient selection
  ///
  /// In en, this message translates to:
  /// **'Select Recipient'**
  String get selectRecipient;

  /// Public channel name
  ///
  /// In en, this message translates to:
  /// **'Svet'**
  String get svet;

  /// Direct messages tab
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get direct;

  /// Your messages label
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// Search bar hint
  ///
  /// In en, this message translates to:
  /// **'Search nodes...'**
  String get searchNodes;

  /// Section header for nodes with messages
  ///
  /// In en, this message translates to:
  /// **'Recent Conversations'**
  String get recentConversations;

  /// Section header for nodes without messages
  ///
  /// In en, this message translates to:
  /// **'Available Nodes'**
  String get availableNodes;

  /// Empty state when no nodes discovered
  ///
  /// In en, this message translates to:
  /// **'No nodes available'**
  String get noNodesAvailable;

  /// Help text when no nodes
  ///
  /// In en, this message translates to:
  /// **'Wait for network discovery to find nearby nodes'**
  String get waitForNodeDiscovery;

  /// Direct message label
  ///
  /// In en, this message translates to:
  /// **'Direct Message'**
  String get directMessage;

  /// Empty conversation placeholder
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// Message input placeholder
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// Error message when message sending fails
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get failedToSendMessage;

  /// Message is waiting in the node radio queue
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get messageQueued;

  /// The destination confirmed the message
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get messageDelivered;

  /// No confirmation after all retries
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get messageFailed;

  /// Label on emergency messages
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY'**
  String get emergency;

  /// Node heard directly by the radio
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get nearby;

  /// Suffix after a hop count, e.g. 2 hops
  ///
  /// In en, this message translates to:
  /// **'hops'**
  String get hopsAway;

  /// Label of the emergency button
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;

  /// Title of the SOS confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Send SOS?'**
  String get sosTitle;

  /// Body of the SOS confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Everyone in the mesh gets an emergency message with your phone\'s position. It goes out 3 times, 30 seconds apart.'**
  String get sosBody;

  /// Confirm button of the SOS dialog
  ///
  /// In en, this message translates to:
  /// **'Send SOS'**
  String get sosSend;

  /// Shown after the SOS was queued
  ///
  /// In en, this message translates to:
  /// **'SOS sent'**
  String get sosSent;

  /// SOS sent but no position could be read
  ///
  /// In en, this message translates to:
  /// **'SOS sent without a position: the phone\'s location is not available'**
  String get sosSentNoPosition;

  /// SOS could not be sent
  ///
  /// In en, this message translates to:
  /// **'SOS was not sent'**
  String get sosFailed;

  /// Hint under the SOS button
  ///
  /// In en, this message translates to:
  /// **'Without the phone: hold the node\'s button for 3 seconds.'**
  String get sosHint;

  /// Opens the position from an SOS in a map app
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// Shown in node settings without a connection
  ///
  /// In en, this message translates to:
  /// **'Connect to a node to change its settings.'**
  String get nodeSettingsNotConnected;

  /// Node name field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nodeName;

  /// Node subdomain field
  ///
  /// In en, this message translates to:
  /// **'Subdomain'**
  String get nodeSubdomain;

  /// Button that stores a new node name
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get saveName;

  /// Hint under the name fields
  ///
  /// In en, this message translates to:
  /// **'The new name is used after a restart.'**
  String get nameRebootHint;

  /// Switch for the stationary role
  ///
  /// In en, this message translates to:
  /// **'Backbone node'**
  String get roleStationary;

  /// Explains the stationary role
  ///
  /// In en, this message translates to:
  /// **'Always on and powered, in a fixed place (a roof, at home). It carries messages for others, so phones\' nodes nearby can rest. Off: client node.'**
  String get roleStationaryHint;

  /// Transmit power setting
  ///
  /// In en, this message translates to:
  /// **'Transmit power'**
  String get transmitPower;

  /// Hint under the power slider
  ///
  /// In en, this message translates to:
  /// **'Lower power saves battery, higher power reaches further.'**
  String get transmitPowerHint;

  /// Radio profile setting
  ///
  /// In en, this message translates to:
  /// **'Radio profile'**
  String get radioProfile;

  /// SF12 profile
  ///
  /// In en, this message translates to:
  /// **'Long range (SF12)'**
  String get profileLong;

  /// SF10 profile
  ///
  /// In en, this message translates to:
  /// **'Medium (SF10)'**
  String get profileMedium;

  /// SF9 profile
  ///
  /// In en, this message translates to:
  /// **'Fast (SF9)'**
  String get profileFast;

  /// SF12 description
  ///
  /// In en, this message translates to:
  /// **'Reaches furthest, slowest.'**
  String get profileLongHint;

  /// SF10 description
  ///
  /// In en, this message translates to:
  /// **'About 4 times faster, a little less range.'**
  String get profileMediumHint;

  /// SF9 description
  ///
  /// In en, this message translates to:
  /// **'About 8 times faster, shorter range.'**
  String get profileFastHint;

  /// Warning about changing the radio profile
  ///
  /// In en, this message translates to:
  /// **'Every node in your network must use the same profile, or they won\'t hear each other. The change applies after a restart.'**
  String get profileWarning;

  /// Button that restarts the node
  ///
  /// In en, this message translates to:
  /// **'Restart node'**
  String get restartNode;

  /// Shown when a setting needs a restart
  ///
  /// In en, this message translates to:
  /// **'Restart the node to use the new settings.'**
  String get restartRequired;

  /// A setting was stored
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get settingsSaved;

  /// After asking the node to restart
  ///
  /// In en, this message translates to:
  /// **'The node is restarting. Connect again in a few seconds.'**
  String get nodeRestarting;

  /// Subtitle of the node settings entry
  ///
  /// In en, this message translates to:
  /// **'Name, role, power and radio of the connected node'**
  String get openNodeSettings;

  /// Node runs without a battery
  ///
  /// In en, this message translates to:
  /// **'USB power, no battery'**
  String get batteryUsb;

  /// Low battery banner title
  ///
  /// In en, this message translates to:
  /// **'Node battery is low'**
  String get batteryLowTitle;

  /// Critical battery banner title
  ///
  /// In en, this message translates to:
  /// **'Node battery is almost empty'**
  String get batteryCriticalTitle;

  /// Low battery banner text
  ///
  /// In en, this message translates to:
  /// **'Charge the node so it keeps relaying messages.'**
  String get batteryChargeHint;

  /// Bottom tab with the nodes the connected node knows
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkTab;

  /// Network tab without a connection
  ///
  /// In en, this message translates to:
  /// **'Connect to a node to see who it hears.'**
  String get networkNotConnected;

  /// No known nodes yet
  ///
  /// In en, this message translates to:
  /// **'The node hasn\'t heard anyone yet. Nodes show up when they send something or relay a message.'**
  String get networkEmpty;

  /// Group of 1-hop nodes
  ///
  /// In en, this message translates to:
  /// **'In direct range'**
  String get directNeighbours;

  /// Group of nodes reached via relays
  ///
  /// In en, this message translates to:
  /// **'Through other nodes'**
  String get hopsGroup;

  /// Button that starts a traceroute
  ///
  /// In en, this message translates to:
  /// **'Trace route'**
  String get traceRoute;

  /// Traceroute in progress
  ///
  /// In en, this message translates to:
  /// **'Tracing the path...'**
  String get tracing;

  /// Traceroute timed out
  ///
  /// In en, this message translates to:
  /// **'No answer. The node may be off or out of range.'**
  String get traceNoAnswer;

  /// Forward path heading
  ///
  /// In en, this message translates to:
  /// **'Path there'**
  String get traceThere;

  /// Return path heading
  ///
  /// In en, this message translates to:
  /// **'Path back'**
  String get traceBack;

  /// Weakest hop label
  ///
  /// In en, this message translates to:
  /// **'Weakest link'**
  String get traceWeakest;

  /// Before the time since a node was heard
  ///
  /// In en, this message translates to:
  /// **'heard'**
  String get heardAgo;

  /// Unit after a hop count
  ///
  /// In en, this message translates to:
  /// **'hops'**
  String get hopsCount;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Firmware update'**
  String get firmwareUpdate;

  /// Current firmware version label
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get firmwareCurrent;

  /// Explains the firmware update
  ///
  /// In en, this message translates to:
  /// **'Choose realmesh-ota.bin. The node keeps its name and settings, checks the file and restarts into the new version.'**
  String get firmwareUpdateHint;

  /// Button that picks a .bin file
  ///
  /// In en, this message translates to:
  /// **'Choose file and update'**
  String get firmwareChoose;

  /// Confirm dialog title
  ///
  /// In en, this message translates to:
  /// **'Update the node?'**
  String get firmwareConfirmTitle;

  /// Confirm dialog text
  ///
  /// In en, this message translates to:
  /// **'Keep the phone close to the node until it finishes. All nodes in the network should run the same version.'**
  String get firmwareConfirmBody;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get firmwareUpdateStart;

  /// Progress label
  ///
  /// In en, this message translates to:
  /// **'Sending firmware'**
  String get firmwareSending;

  /// Update finished
  ///
  /// In en, this message translates to:
  /// **'Firmware sent and checked. The node is restarting with the new version.'**
  String get firmwareDone;

  /// Node without OTA support
  ///
  /// In en, this message translates to:
  /// **'This node\'s firmware is too old for updates over Bluetooth. Install 0.3.0 or newer once over USB.'**
  String get firmwareNotSupported;

  /// Wrong file picked
  ///
  /// In en, this message translates to:
  /// **'This is not a RealMesh app image. Choose realmesh-ota.bin, not realmesh-full.bin.'**
  String get firmwareNotApp;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Shown while connecting
  ///
  /// In en, this message translates to:
  /// **'The first time, your phone asks for a PIN. It is on the node\'s info screen (press the USR button).'**
  String get pairingHint;

  /// Pairing was cancelled or the PIN was wrong
  ///
  /// In en, this message translates to:
  /// **'Pairing failed. Check the PIN on the node\'s info screen and try again.'**
  String get pairingFailed;

  /// Extra hint after a failed connection
  ///
  /// In en, this message translates to:
  /// **'If the node was reflashed or forgot this phone, remove it in the phone\'s Bluetooth settings and connect again.'**
  String get pairingResetHint;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Pairing PIN'**
  String get blePinTitle;

  /// Card help
  ///
  /// In en, this message translates to:
  /// **'A new phone must enter this PIN once. Phones already paired keep working when you change it.'**
  String get blePinHelp;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newPin;

  /// PIN rules
  ///
  /// In en, this message translates to:
  /// **'6 digits, not starting with 0'**
  String get pinRules;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Forget paired phones'**
  String get forgetPhones;

  /// Confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Every paired phone, this one included, will have to enter the PIN again.'**
  String get forgetPhonesConfirm;

  /// After forgetting phones
  ///
  /// In en, this message translates to:
  /// **'Done. Phones must pair again with the PIN.'**
  String get forgetPhonesDone;

  /// Screen title and button
  ///
  /// In en, this message translates to:
  /// **'Range test'**
  String get rangeTest;

  /// Help text
  ///
  /// In en, this message translates to:
  /// **'Your node sends probes to this node and counts the answers. Leave the other node in place and carry this phone and your node around.'**
  String get rangeTestHelp;

  /// Slider label: number of probes
  ///
  /// In en, this message translates to:
  /// **'Probes'**
  String get rangeProbes;

  /// Slider label: interval
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get rangeInterval;

  /// Hint
  ///
  /// In en, this message translates to:
  /// **'Each probe uses airtime on the shared channel, so keep tests short.'**
  String get rangeAirtimeHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get rangeStart;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get rangeStop;

  /// State
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get rangeRunning;

  /// State
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get rangeDone;

  /// State
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get rangeStopped;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get rangeAnswered;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get rangeLoss;

  /// Stat word
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get rangeAverage;

  /// Probe lost
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get rangeLost;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Copy as CSV'**
  String get rangeCopyCsv;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into a spreadsheet.'**
  String get rangeCsvCopied;

  /// Close a dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Label for an encrypted message
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get encrypted;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Encrypt direct messages'**
  String get encryptDirect;

  /// Hint under the encryption switch
  ///
  /// In en, this message translates to:
  /// **'Only the other node can read them. Public messages on svet stay open.'**
  String get encryptDirectHint;

  /// Label before the node's key fingerprint
  ///
  /// In en, this message translates to:
  /// **'This node\'s key'**
  String get ownKeyFingerprint;

  /// Title of the security code dialog
  ///
  /// In en, this message translates to:
  /// **'Security code'**
  String get securityCode;

  /// Explains the security code
  ///
  /// In en, this message translates to:
  /// **'Compare this code with the other person, in person or on a call. If both phones show the same code, nobody is reading in between.'**
  String get securityCodeHelp;

  /// Shown when no key is known
  ///
  /// In en, this message translates to:
  /// **'The node doesn\'t have this node\'s key yet. It asks for it with the first message.'**
  String get noKeyYet;

  /// Button that asks the other node for its key
  ///
  /// In en, this message translates to:
  /// **'Ask for key'**
  String get requestKey;

  /// Button that drops a stored key
  ///
  /// In en, this message translates to:
  /// **'Forget key'**
  String get forgetKey;

  /// Button after a key change
  ///
  /// In en, this message translates to:
  /// **'Accept new key'**
  String get acceptNewKey;

  /// Warning after a key change
  ///
  /// In en, this message translates to:
  /// **'This node\'s key changed. Its messages are blocked until you compare the security code and accept the new key.'**
  String get keyChangedWarning;

  /// Button in the key change banner
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get checkSecurityCode;

  /// Banner when the key request got no answer
  ///
  /// In en, this message translates to:
  /// **'The other node didn\'t send its key, so encrypted messages can\'t go out yet.'**
  String get keyNoAnswer;

  /// Snackbar after sending the first encrypted message
  ///
  /// In en, this message translates to:
  /// **'Encrypted. The first message takes a little longer while the nodes swap keys.'**
  String get waitingForKey;

  /// Yes
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Row label: node role
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get nodeRole;

  /// Role name
  ///
  /// In en, this message translates to:
  /// **'Backbone'**
  String get roleBackbone;

  /// Role name
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// Row label
  ///
  /// In en, this message translates to:
  /// **'Backbone node near'**
  String get backboneNearby;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Hint under the notifications switch
  ///
  /// In en, this message translates to:
  /// **'New messages while the app is in the background. An SOS always comes through.'**
  String get notificationsHint;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Also public messages (svet)'**
  String get notifyPublic;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Save battery'**
  String get powerSave;

  /// Hint under the power switch
  ///
  /// In en, this message translates to:
  /// **'Slower processor, Bluetooth advertises less often, the LED doesn\'t blink. Messages arrive as before.'**
  String get powerSaveHint;

  /// Hint for backbone nodes
  ///
  /// In en, this message translates to:
  /// **'A backbone node always runs at full power. This applies when it is a client node.'**
  String get powerSaveBackbone;

  /// A neighbouring node passed the message on
  ///
  /// In en, this message translates to:
  /// **'Relayed'**
  String get messageRelayed;

  /// Button on a failed message
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resendMessage;

  /// Settings card title
  ///
  /// In en, this message translates to:
  /// **'Radio region'**
  String get radioRegion;

  /// Region card hint
  ///
  /// In en, this message translates to:
  /// **'Frequency and the limits of your country. Every node in the network needs the same region; applied after a restart.'**
  String get radioRegionHint;

  /// Region limits
  ///
  /// In en, this message translates to:
  /// **'Up to {power} dBm, {percent}% of each hour on air'**
  String regionLimits(int power, int percent);

  /// Messages tab
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channels;

  /// Empty channels list
  ///
  /// In en, this message translates to:
  /// **'No private channels'**
  String get noChannels;

  /// Empty channels explanation
  ///
  /// In en, this message translates to:
  /// **'A private channel is a group chat only people with its key can read. Make one and share its key, or join with a key you got.'**
  String get channelsHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add channel'**
  String get addChannel;

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Channel name'**
  String get channelName;

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Key (empty = new channel)'**
  String get channelKey;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'22 characters you got from a member'**
  String get channelKeyHint;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'2-16 lowercase letters, digits, _ or -'**
  String get channelNameRules;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'The key has 22 characters'**
  String get channelKeyRules;

  /// Subtitle
  ///
  /// In en, this message translates to:
  /// **'Private channel'**
  String get privateChannel;

  /// Menu item
  ///
  /// In en, this message translates to:
  /// **'Leave channel'**
  String get leaveChannel;

  /// Confirm
  ///
  /// In en, this message translates to:
  /// **'The node stops reading {channel}. You can join again with its key.'**
  String leaveChannelText(String channel);

  /// Empty channel
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Only nodes with this channel\'s key can read what you write here.'**
  String get channelEmpty;

  /// Copies text to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Shown after copying
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// Title of the channel QR dialog
  ///
  /// In en, this message translates to:
  /// **'Share {channel}'**
  String shareChannel(String channel);

  /// Warning under the channel QR
  ///
  /// In en, this message translates to:
  /// **'Anyone with this code or key can read and write in the channel.'**
  String get shareChannelWarning;

  /// Menu item that shows a QR
  ///
  /// In en, this message translates to:
  /// **'Share (QR)'**
  String get shareQr;

  /// Shows the node's own address as QR
  ///
  /// In en, this message translates to:
  /// **'My QR code'**
  String get myQr;

  /// Opens the camera to read a QR
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQr;

  /// Hint on the scan screen
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a RealMesh QR code for a channel or a contact.'**
  String get scanQrHint;

  /// Shown for other QR codes
  ///
  /// In en, this message translates to:
  /// **'This is not a RealMesh code.'**
  String get notRealMeshQr;

  /// Camera error on the scan screen
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Allow camera access in the phone settings.'**
  String get cameraUnavailable;

  /// Title of the remote admin screen
  ///
  /// In en, this message translates to:
  /// **'Remote admin'**
  String get remoteAdmin;

  /// Explains how remote admin is allowed
  ///
  /// In en, this message translates to:
  /// **'The other node takes commands only when {address} is on its admin list. On that node: admin add {address} (or in the app: Node settings, Admins).'**
  String remoteAdminHint(String address);

  /// Reads the other node's status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get remoteStatus;

  /// Reads the other node's settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get remoteSettings;

  /// Restarts the other node
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get remoteReboot;

  /// Asks before a remote restart
  ///
  /// In en, this message translates to:
  /// **'Restart {address}? It will be off the air for about a minute.'**
  String remoteRebootText(String address);

  /// Heading of the remote set form
  ///
  /// In en, this message translates to:
  /// **'Change a setting'**
  String get remoteChange;

  /// Sends the set command
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get remoteApply;

  /// Shown while a command travels
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answer to \"{command}\"…'**
  String remoteWaiting(String command);

  /// Remote command timed out
  ///
  /// In en, this message translates to:
  /// **'No answer in 2 minutes. The node may be out of reach.'**
  String get remoteTimeout;

  /// Remote node refused
  ///
  /// In en, this message translates to:
  /// **'Refused: this node is not on its admin list.'**
  String get remoteNotAllowed;

  /// After a remote restart
  ///
  /// In en, this message translates to:
  /// **'The node restarts in 20 seconds.'**
  String get remoteRebooting;

  /// Command done without data
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get remoteDone;

  /// Power mode full
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get remotePowerFull;

  /// Power mode save
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get remotePowerSave;

  /// Tx queue length
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get adminQueue;

  /// Share of the hourly airtime budget
  ///
  /// In en, this message translates to:
  /// **'Airtime used'**
  String get adminAirtime;

  /// Card title in node settings
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// Explains the admin list
  ///
  /// In en, this message translates to:
  /// **'These nodes may read and change this node through the mesh. Commands are encrypted.'**
  String get adminsHint;

  /// Empty admin list
  ///
  /// In en, this message translates to:
  /// **'Nobody yet.'**
  String get noAdmins;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add admin'**
  String get addAdmin;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Address (name@subdomain)'**
  String get adminAddress;

  /// Messages a backbone keeps (store and forward)
  ///
  /// In en, this message translates to:
  /// **'Kept for nodes out of reach'**
  String get adminHeld;

  /// Shown after settings are stored
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Title of the MQTT bridge screen
  ///
  /// In en, this message translates to:
  /// **'Home Assistant (MQTT)'**
  String get mqttTitle;

  /// Node settings entry for the MQTT bridge
  ///
  /// In en, this message translates to:
  /// **'Home Assistant and MQTT'**
  String get mqttTile;

  /// Subtitle of the MQTT entry
  ///
  /// In en, this message translates to:
  /// **'Connect this node to your home Wi-Fi and an MQTT server'**
  String get mqttTileHint;

  /// Explanation on the MQTT screen
  ///
  /// In en, this message translates to:
  /// **'The node joins your Wi-Fi, sends every message it receives to the MQTT server and shows battery and network sensors in Home Assistant by itself. Messages published to the send topic go out over the mesh.'**
  String get mqttHint;

  /// Shown when the node does not know the mqtt command
  ///
  /// In en, this message translates to:
  /// **'This node\'s firmware has no MQTT bridge. Update it to 0.5.0 or newer.'**
  String get mqttNotSupported;

  /// Switch for the MQTT bridge
  ///
  /// In en, this message translates to:
  /// **'Bridge on'**
  String get mqttEnabled;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get mqttWifi;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi name'**
  String get mqttWifiName;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi password'**
  String get mqttWifiPassword;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'MQTT server'**
  String get mqttServer;

  /// Server host field
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get mqttHost;

  /// Server port field
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get mqttPort;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'User (optional)'**
  String get mqttUser;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Password (optional)'**
  String get mqttPassword;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Topic prefix'**
  String get mqttPrefix;

  /// Helper under a password field
  ///
  /// In en, this message translates to:
  /// **'Stored. Leave empty to keep it.'**
  String get mqttPasswordKept;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535'**
  String get mqttBadPort;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'The prefix can\'t be empty or hold # + / or spaces'**
  String get mqttBadPrefix;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'To turn the bridge on, fill in the Wi-Fi name and the server address'**
  String get mqttNeedsWifiAndServer;

  /// Bridge state
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get mqttStateOff;

  /// Bridge state
  ///
  /// In en, this message translates to:
  /// **'Joining Wi-Fi…'**
  String get mqttStateWifi;

  /// Bridge state
  ///
  /// In en, this message translates to:
  /// **'On Wi-Fi, reaching the server…'**
  String get mqttStateBroker;

  /// Bridge state
  ///
  /// In en, this message translates to:
  /// **'Connected to the server'**
  String get mqttStateOnline;

  /// Note at the bottom of the MQTT screen
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi uses much more power than LoRa, so use the bridge on a node that is plugged in.'**
  String get mqttPowerNote;

  /// Title of the map screen
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// Tooltip of the announce button
  ///
  /// In en, this message translates to:
  /// **'Send my battery and position now'**
  String get mapAnnounce;

  /// After an announce was queued
  ///
  /// In en, this message translates to:
  /// **'Sent to the nodes nearby'**
  String get mapAnnounced;

  /// Old firmware
  ///
  /// In en, this message translates to:
  /// **'This node\'s firmware has no map. Update it to 0.5.0 or newer.'**
  String get mapNotSupported;

  /// Empty map
  ///
  /// In en, this message translates to:
  /// **'No node shares a position yet. Turn it on in node settings, under Map.'**
  String get mapNobodyPlaced;

  /// Note under the map
  ///
  /// In en, this message translates to:
  /// **'Nodes send their battery, temperature and, if the owner allows it, position when they join and then every 6 hours. Only nodes up to 2 hops away are heard.'**
  String get mapHint;

  /// Node does not share a position
  ///
  /// In en, this message translates to:
  /// **'no position'**
  String get mapNoPosition;

  /// Own position not shared
  ///
  /// In en, this message translates to:
  /// **'only you see this position'**
  String get mapOnlyYouSee;

  /// Marks the connected node
  ///
  /// In en, this message translates to:
  /// **'this node'**
  String get mapThisNode;

  /// When the announce was heard
  ///
  /// In en, this message translates to:
  /// **'heard {age} ago'**
  String mapHeardAgo(String age);

  /// Explains the temperature
  ///
  /// In en, this message translates to:
  /// **'The temperature comes from the node\'s chip, so it reads a few degrees above the air.'**
  String get mapChipTemperature;

  /// Tooltip of the map button on the network screen
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapOpen;

  /// Node settings card title
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapCard;

  /// Switch
  ///
  /// In en, this message translates to:
  /// **'Show this node on the map'**
  String get mapShare;

  /// Explains sharing
  ///
  /// In en, this message translates to:
  /// **'Nodes nearby will see the position stored on this node. Useful for fixed nodes; on a node you carry it shows where you are.'**
  String get mapShareHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Set the position to where I am'**
  String get mapSetHere;

  /// After setting the position
  ///
  /// In en, this message translates to:
  /// **'Position stored on the node'**
  String get mapPositionSet;

  /// Location failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the phone\'s position'**
  String get mapNoPhonePosition;

  /// Shown under the switch
  ///
  /// In en, this message translates to:
  /// **'The node has no position yet'**
  String get mapNoStoredPosition;

  /// Battery of another node in the list
  ///
  /// In en, this message translates to:
  /// **'battery {percent}%'**
  String nodeSensors(int percent);

  /// A public message the node missed and got later from a backbone node
  ///
  /// In en, this message translates to:
  /// **'missed, {minutes} min ago'**
  String missedEarlier(int minutes);

  /// Button: ask a backbone node for missed public messages
  ///
  /// In en, this message translates to:
  /// **'Missed messages'**
  String get missedMessages;

  /// After asking for missed public messages
  ///
  /// In en, this message translates to:
  /// **'Asked a backbone node; missed messages will appear here'**
  String get missedAsked;

  /// Asking for missed messages was refused
  ///
  /// In en, this message translates to:
  /// **'No backbone node nearby, or asked less than 30 s ago'**
  String get missedAskFailed;

  /// Card title in node settings
  ///
  /// In en, this message translates to:
  /// **'Blocked nodes'**
  String get blockedNodes;

  /// Explains blocking
  ///
  /// In en, this message translates to:
  /// **'Their messages are not shown. Your node still passes their packets on for others, and an SOS always gets through.'**
  String get blockedHint;

  /// Empty block list
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked'**
  String get noBlocked;

  /// Button: block a node
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockNode;

  /// Button: unblock a node
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockNode;

  /// Confirm blocking
  ///
  /// In en, this message translates to:
  /// **'Block {address}? Its messages will no longer show on this node.'**
  String blockConfirm(String address);

  /// How many messages from blocked nodes were hidden
  ///
  /// In en, this message translates to:
  /// **'{count} messages hidden since the node started'**
  String blockedCount(int count);

  /// Snackbar after blocking
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get nodeBlocked;

  /// Remote admin button: radio neighbourhood stats
  ///
  /// In en, this message translates to:
  /// **'Air'**
  String get remoteAir;

  /// Background radio level, dBm
  ///
  /// In en, this message translates to:
  /// **'Noise floor'**
  String get adminNoise;

  /// Average RSSI of received packets
  ///
  /// In en, this message translates to:
  /// **'Average signal'**
  String get adminRssi;

  /// Counter
  ///
  /// In en, this message translates to:
  /// **'Packets received'**
  String get adminReceived;

  /// Counter
  ///
  /// In en, this message translates to:
  /// **'Receive errors'**
  String get adminRxErrors;

  /// How often a send waited because someone else was on air
  ///
  /// In en, this message translates to:
  /// **'Channel busy'**
  String get adminBusy;

  /// Counter
  ///
  /// In en, this message translates to:
  /// **'Packets sent'**
  String get adminSent;

  /// Counter
  ///
  /// In en, this message translates to:
  /// **'Send errors'**
  String get adminSendErrors;

  /// Seconds on air in the last hour
  ///
  /// In en, this message translates to:
  /// **'Airtime, last hour'**
  String get adminAirtimeHour;

  /// Relayed packets
  ///
  /// In en, this message translates to:
  /// **'Passed on'**
  String get adminForwarded;

  /// Relays cancelled
  ///
  /// In en, this message translates to:
  /// **'Skipped (others passed it on)'**
  String get adminSkipped;

  /// Hop-by-hop resends
  ///
  /// In en, this message translates to:
  /// **'Sent again on a hop'**
  String get adminAgain;

  /// Copies heard again
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get adminDuplicates;

  /// Warning when the noise floor is high
  ///
  /// In en, this message translates to:
  /// **'The background is loud here; something nearby may be interfering'**
  String get noisyHere;

  /// Probe sheet title
  ///
  /// In en, this message translates to:
  /// **'Who hears me?'**
  String get probeTitle;

  /// Probe explanation
  ///
  /// In en, this message translates to:
  /// **'Neighbours one hop away answer with how well they hear this node. Takes up to about three minutes.'**
  String get probeHint;

  /// Probe running
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answers…'**
  String get probeWaiting;

  /// Probe running with end time
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answers, done by {time}'**
  String probeWaitingUntil(String time);

  /// No probe yet
  ///
  /// In en, this message translates to:
  /// **'Not asked yet.'**
  String get probeNone;

  /// Probe without answers
  ///
  /// In en, this message translates to:
  /// **'Nobody answered. The node may be out of reach of others, or the neighbours run older firmware.'**
  String get probeNobody;

  /// Probe summary
  ///
  /// In en, this message translates to:
  /// **'{count} heard this node, {backbones} of them backbone'**
  String probeSummary(int count, int backbones);

  /// Start probe
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get probeAsk;

  /// Restart probe
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get probeAskAgain;

  /// Signal the neighbour got
  ///
  /// In en, this message translates to:
  /// **'Hears us: {rssi} dBm, SNR {snr} dB'**
  String probeHearsUs(int rssi, String snr);

  /// Signal we got
  ///
  /// In en, this message translates to:
  /// **'We hear it: {rssi} dBm, SNR {snr} dB'**
  String probeWeHear(int rssi, String snr);

  /// Asymmetric link
  ///
  /// In en, this message translates to:
  /// **'One way is much weaker: check the antenna or transmit power'**
  String get probeLopsided;

  /// Link quality
  ///
  /// In en, this message translates to:
  /// **'good'**
  String get linkGood;

  /// Link quality
  ///
  /// In en, this message translates to:
  /// **'fair'**
  String get linkFair;

  /// Link quality
  ///
  /// In en, this message translates to:
  /// **'weak'**
  String get linkWeak;

  /// Network screen button
  ///
  /// In en, this message translates to:
  /// **'Who hears me?'**
  String get probeTooltip;

  /// Name taken card title
  ///
  /// In en, this message translates to:
  /// **'The name {address} is taken'**
  String nameTakenTitle(String address);

  /// Name taken explanation
  ///
  /// In en, this message translates to:
  /// **'Another node uses this name, so messages to it would go astray. Only SOS can be sent until you pick another name.'**
  String get nameTakenBody;

  /// Who reported the conflict
  ///
  /// In en, this message translates to:
  /// **'Reported by {node}'**
  String nameTakenToldBy(String node);

  /// When the name frees up
  ///
  /// In en, this message translates to:
  /// **'If that node stays silent, the name frees up in about {hours} h'**
  String nameTakenFreeIn(int hours);

  /// Rename button
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get nameTakenRename;

  /// Notification text
  ///
  /// In en, this message translates to:
  /// **'Name {address} is taken by another node'**
  String nameTakenNotification(String address);

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Static routes'**
  String get staticRoutes;

  /// Card hint
  ///
  /// In en, this message translates to:
  /// **'Where to send messages when the node knows no route yet, e.g. everything through a backbone node on a hill. Learned routes come first.'**
  String get staticRoutesHint;

  /// Empty list
  ///
  /// In en, this message translates to:
  /// **'No static routes.'**
  String get noStaticRoutes;

  /// Route via
  ///
  /// In en, this message translates to:
  /// **'via {node}'**
  String routeVia(String node);

  /// Pattern *
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get routeEverything;

  /// Pattern @sub
  ///
  /// In en, this message translates to:
  /// **'Everyone in @{sub}'**
  String routeSubdomain(String sub);

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove route'**
  String get removeRoute;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add route'**
  String get addRoute;

  /// Usage count
  ///
  /// In en, this message translates to:
  /// **'{count} messages sent this way since the node started'**
  String staticRoutedCount(int count);

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get routePatternLabel;

  /// Field help
  ///
  /// In en, this message translates to:
  /// **'* (everything), @subdomain or name@subdomain'**
  String get routePatternHelp;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Through neighbour'**
  String get routeViaLabel;

  /// Stats row
  ///
  /// In en, this message translates to:
  /// **'Sent by static route'**
  String get statsStaticRouted;

  /// Stats row
  ///
  /// In en, this message translates to:
  /// **'Told their name is taken'**
  String get statsNameConflicts;

  /// Remote admin button
  ///
  /// In en, this message translates to:
  /// **'Who hears it?'**
  String get remoteProbe;

  /// Remote admin button
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get remoteHeard;

  /// Remote admin button
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get remoteRoutes;

  /// Label on an important direct message
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get importantLabel;

  /// Tooltip of the important toggle when on
  ///
  /// In en, this message translates to:
  /// **'Important: on (goes ahead of other messages)'**
  String get importantOn;

  /// Tooltip of the important toggle when off
  ///
  /// In en, this message translates to:
  /// **'Mark as important'**
  String get importantOff;

  /// Stats row for route-lost notices
  ///
  /// In en, this message translates to:
  /// **'Vanished relays reported (sent / heard)'**
  String get statsRoutesLost;

  /// Stats row for capped priorities
  ///
  /// In en, this message translates to:
  /// **'Other subdomains\' priority lowered'**
  String get statsPrioritiesCapped;

  /// Stats row: notices that a lost node is reachable again
  ///
  /// In en, this message translates to:
  /// **'Routes back (told / heard)'**
  String get statsRoutesBack;

  /// Title of the priorities screen
  ///
  /// In en, this message translates to:
  /// **'Message priorities'**
  String get prioritiesTitle;

  /// Node settings tile that opens the priorities screen
  ///
  /// In en, this message translates to:
  /// **'Message priorities'**
  String get prioritiesTile;

  /// Subtitle of the priorities tile
  ///
  /// In en, this message translates to:
  /// **'Which messages this node sends first'**
  String get prioritiesTileHint;

  /// Explanation on the priorities screen
  ///
  /// In en, this message translates to:
  /// **'A higher number goes first. {important} and up stay for important messages and SOS.'**
  String prioritiesHint(int important);

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Public (svet)'**
  String get priorityPublic;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Private channels'**
  String get priorityChannel;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Direct messages'**
  String get priorityDirect;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Node announces'**
  String get priorityAnnounce;

  /// Field label for the backbone cap
  ///
  /// In en, this message translates to:
  /// **'Limit for other subdomains'**
  String get priorityGlobalCap;

  /// Helper text under the cap field
  ///
  /// In en, this message translates to:
  /// **'As a backbone node, this node lowers other subdomains\' messages to this'**
  String get priorityGlobalCapHint;

  /// Error under a priority field
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String priorityRange(int min, int max);

  /// Count shown on the priorities screen
  ///
  /// In en, this message translates to:
  /// **'Lowered for other subdomains so far: {count}'**
  String prioritiesCappedCount(int count);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get prioritiesReset;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Priorities saved on the node'**
  String get prioritiesSaved;

  /// Shown when the node does not know the priorities command
  ///
  /// In en, this message translates to:
  /// **'This node can\'t change priorities yet. Update it to firmware 0.9.0 or later.'**
  String get prioritiesNeedNewFirmware;

  /// Banner in a conversation after a routeBack event
  ///
  /// In en, this message translates to:
  /// **'This node can be reached again. {count, plural, =1{1 message failed earlier.} other{{count} messages failed earlier.}}'**
  String reachableAgain(int count);

  /// Banner button
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resendFailed;

  /// Banner button
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Snackbar after resending
  ///
  /// In en, this message translates to:
  /// **'Sent again: {count}'**
  String resentCount(int count);

  /// Notification text after a routeBack event
  ///
  /// In en, this message translates to:
  /// **'{address} can be reached again'**
  String routeBackNotice(String address);

  /// Stats row: packets a backbone node kept back
  ///
  /// In en, this message translates to:
  /// **'Filtered (blocked senders / types)'**
  String get statsFiltered;

  /// Node settings tile
  ///
  /// In en, this message translates to:
  /// **'Backbone filter'**
  String get filterTile;

  /// Node settings tile subtitle
  ///
  /// In en, this message translates to:
  /// **'What this node won\'t pass on between subdomains'**
  String get filterTileHint;

  /// Backbone filter screen title
  ///
  /// In en, this message translates to:
  /// **'Backbone filter'**
  String get filterTitle;

  /// Shown when the node does not know the filter command
  ///
  /// In en, this message translates to:
  /// **'This node needs firmware 0.10.0 or later for the backbone filter.'**
  String get filterNeedNewFirmware;

  /// Shown when the node is not a backbone node
  ///
  /// In en, this message translates to:
  /// **'This node is a client, so it keeps these settings but uses them only once it becomes a backbone node.'**
  String get filterInactive;

  /// Explains the filter switches
  ///
  /// In en, this message translates to:
  /// **'Messages inside your own subdomain and SOS always pass. These switches stop other subdomains\' traffic from going through this node.'**
  String get filterHint;

  /// Filter switch
  ///
  /// In en, this message translates to:
  /// **'Stop the public channel from other subdomains'**
  String get filterPublic;

  /// Filter switch
  ///
  /// In en, this message translates to:
  /// **'Stop private channels from other subdomains'**
  String get filterChannels;

  /// Filter switch
  ///
  /// In en, this message translates to:
  /// **'Stop route tests from other subdomains'**
  String get filterTraces;

  /// Filter switch
  ///
  /// In en, this message translates to:
  /// **'Stop announces from other subdomains'**
  String get filterAnnounces;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Blocked senders'**
  String get filterBlockedTitle;

  /// Section hint
  ///
  /// In en, this message translates to:
  /// **'This node won\'t pass on anything they send to other subdomains or to everyone.'**
  String get filterBlockedHint;

  /// Text field label
  ///
  /// In en, this message translates to:
  /// **'Node or subdomain'**
  String get filterPatternLabel;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'Use name@subdomain or @subdomain, with a-z, 0-9, _ and -'**
  String get filterBadPattern;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'Already on the list'**
  String get filterAlreadyBlocked;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'The list is full ({max} at most)'**
  String filterListFull(int max);

  /// Counts of filtered packets
  ///
  /// In en, this message translates to:
  /// **'Kept back so far: {senders} from blocked senders, {types} by type'**
  String filterKept(int senders, int types);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Remove all filtering'**
  String get filterClear;

  /// Title of the bulletin board screen
  ///
  /// In en, this message translates to:
  /// **'Bulletin board'**
  String get boardTitle;

  /// Node settings tile for the bulletin board
  ///
  /// In en, this message translates to:
  /// **'Bulletin board'**
  String get boardTile;

  /// Subtitle of the board tile
  ///
  /// In en, this message translates to:
  /// **'Posts others read with short messages'**
  String get boardTileHint;

  /// Shown when the node has no board
  ///
  /// In en, this message translates to:
  /// **'This node needs firmware 0.11.0 or newer for the bulletin board.'**
  String get boardNeedNewFirmware;

  /// Switch that turns the board on
  ///
  /// In en, this message translates to:
  /// **'Host a bulletin board'**
  String get boardEnabled;

  /// Explains how the board works
  ///
  /// In en, this message translates to:
  /// **'Anyone can send this node a command such as list or post, and the node answers.'**
  String get boardHint;

  /// Label for the language choice
  ///
  /// In en, this message translates to:
  /// **'Language of the answers'**
  String get boardLanguage;

  /// Label for how long posts stay
  ///
  /// In en, this message translates to:
  /// **'Keep posts'**
  String get boardKeepPosts;

  /// Max age 0
  ///
  /// In en, this message translates to:
  /// **'Until the board is full'**
  String get boardKeepUntilFull;

  /// Max age in days
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String boardKeepDays(int days);

  /// Short how-to for the board
  ///
  /// In en, this message translates to:
  /// **'People send \"{list}\" to read and \"{post} text\" to post.'**
  String boardHowTo(String list, String post);

  /// Board counters
  ///
  /// In en, this message translates to:
  /// **'Answered {answered} commands, held back {refused} over the limit.'**
  String boardAnswered(int answered, int refused);

  /// Post count
  ///
  /// In en, this message translates to:
  /// **'Posts: {count} of {max}'**
  String boardPosts(int count, int max);

  /// Empty board
  ///
  /// In en, this message translates to:
  /// **'No posts yet.'**
  String get boardEmpty;

  /// Not all posts loaded
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {count} posts.'**
  String boardPartly(int shown, int count);

  /// Delete button tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get boardDelete;

  /// Clear button
  ///
  /// In en, this message translates to:
  /// **'Delete all posts'**
  String get boardClear;

  /// Confirm clearing
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} posts from the board?'**
  String boardClearConfirm(int count);

  /// Post age in minutes
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String boardAgeMinutes(int n);

  /// Post age in hours
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String boardAgeHours(int n);

  /// Post age in days
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String boardAgeDays(int n);

  /// Badge on a node in the network list
  ///
  /// In en, this message translates to:
  /// **'bulletin board'**
  String get boardBadge;

  /// Tooltip in the conversation command bar
  ///
  /// In en, this message translates to:
  /// **'This node hosts a bulletin board'**
  String get boardHostedHere;

  /// Title of the archive screen
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveTitle;

  /// Node settings tile for the archive
  ///
  /// In en, this message translates to:
  /// **'Archive of svet'**
  String get archiveTile;

  /// Subtitle of the archive tile
  ///
  /// In en, this message translates to:
  /// **'Keeps the public channel; anyone can search it'**
  String get archiveTileHint;

  /// Shown when the node has no archive
  ///
  /// In en, this message translates to:
  /// **'This node needs firmware 0.12.0 or newer for the archive.'**
  String get archiveNeedNewFirmware;

  /// Switch that turns the archive on
  ///
  /// In en, this message translates to:
  /// **'Keep an archive of svet'**
  String get archiveEnabled;

  /// Explains the archive
  ///
  /// In en, this message translates to:
  /// **'Messages on the public channel are kept in the node\'s flash, and anyone can ask for them with a direct message.'**
  String get archiveHint;

  /// Label for the scope choice
  ///
  /// In en, this message translates to:
  /// **'Keep messages from'**
  String get archiveKeeps;

  /// Scope: own subdomain
  ///
  /// In en, this message translates to:
  /// **'Own subdomain'**
  String get archiveOwnSubdomain;

  /// Scope: everything
  ///
  /// In en, this message translates to:
  /// **'Everything heard'**
  String get archiveEverything;

  /// How to ask the archive
  ///
  /// In en, this message translates to:
  /// **'People send \"{archive}\", \"{find} words\" or \"{from} name\".'**
  String archiveHowTo(String archive, String find, String from);

  /// Archive size
  ///
  /// In en, this message translates to:
  /// **'{count} messages, {used} of {max}'**
  String archiveUsage(int count, String used, String max);

  /// Write errors
  ///
  /// In en, this message translates to:
  /// **'{count} messages could not be written to flash.'**
  String archiveWriteErrors(int count);

  /// Search field label
  ///
  /// In en, this message translates to:
  /// **'Search words'**
  String get archiveSearchWords;

  /// Search field label in sender mode
  ///
  /// In en, this message translates to:
  /// **'Sender (name or name@subdomain)'**
  String get archiveSearchSender;

  /// Checkbox for sender search
  ///
  /// In en, this message translates to:
  /// **'Search by sender'**
  String get archiveBySender;

  /// Search result count
  ///
  /// In en, this message translates to:
  /// **'Found: {count}'**
  String archiveFound(int count);

  /// List title without a search
  ///
  /// In en, this message translates to:
  /// **'Newest messages'**
  String get archiveNewest;

  /// Empty archive
  ///
  /// In en, this message translates to:
  /// **'The archive is empty.'**
  String get archiveEmpty;

  /// Empty search
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get archiveNothingFound;

  /// Marks this node's own message
  ///
  /// In en, this message translates to:
  /// **'sent from here'**
  String get archiveOwn;

  /// Load more button
  ///
  /// In en, this message translates to:
  /// **'Load more ({shown} of {total})'**
  String archiveMore(int shown, int total);

  /// Clear button
  ///
  /// In en, this message translates to:
  /// **'Delete the whole archive'**
  String get archiveClear;

  /// Confirm clearing
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} messages from the archive?'**
  String archiveClearConfirm(int count);

  /// Badge on a node in the network list
  ///
  /// In en, this message translates to:
  /// **'archive'**
  String get archiveBadge;

  /// Tooltip in the conversation command bar
  ///
  /// In en, this message translates to:
  /// **'This node keeps an archive of svet'**
  String get archiveHostedHere;

  /// Title of the node clock card
  ///
  /// In en, this message translates to:
  /// **'Node time'**
  String get timeTitle;

  /// Node too old for time
  ///
  /// In en, this message translates to:
  /// **'This firmware has no clock (needs 0.13.0)'**
  String get timeUnsupported;

  /// Node has no time
  ///
  /// In en, this message translates to:
  /// **'The node doesn\'t know the time yet'**
  String get timeUnknown;

  /// Time source
  ///
  /// In en, this message translates to:
  /// **'phone'**
  String get timeSourcePhone;

  /// Time source
  ///
  /// In en, this message translates to:
  /// **'mesh'**
  String get timeSourceMesh;

  /// Time source
  ///
  /// In en, this message translates to:
  /// **'console'**
  String get timeSourceManual;

  /// Time source
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get timeSourceNone;

  /// Where the node's time came from
  ///
  /// In en, this message translates to:
  /// **'From: {source} · stratum {stratum} · set {age} min ago'**
  String timeSourceLine(String source, int stratum, int age);

  /// Node time differs from phone
  ///
  /// In en, this message translates to:
  /// **'{minutes} min away from this phone'**
  String timeOffBy(int minutes);

  /// Clock counters
  ///
  /// In en, this message translates to:
  /// **'Set from phone {phone}, from mesh {mesh}, refused {refused}, answered {answers}'**
  String timeCounters(int phone, int mesh, int refused, int answers);

  /// Catch-up after restart
  ///
  /// In en, this message translates to:
  /// **'Board and archive caught up {minutes} min after the restart'**
  String timeCaughtUp(int minutes);

  /// Button that gives the node the phone's time
  ///
  /// In en, this message translates to:
  /// **'Set from phone'**
  String get timeSetFromPhone;

  /// Snackbar after setting time
  ///
  /// In en, this message translates to:
  /// **'Node time set'**
  String get timeSetDone;

  /// Network list: the node knows the time
  ///
  /// In en, this message translates to:
  /// **'time (stratum {stratum})'**
  String timeBadge(int stratum);

  /// Node settings tile for the quick message editor
  ///
  /// In en, this message translates to:
  /// **'Quick messages'**
  String get quickTile;

  /// Subtitle of the quick messages tile
  ///
  /// In en, this message translates to:
  /// **'Ready texts the node\'s button sends without a phone'**
  String get quickTileHint;

  /// Quick messages screen title
  ///
  /// In en, this message translates to:
  /// **'Quick messages'**
  String get quickTitle;

  /// Shown when the node is too old
  ///
  /// In en, this message translates to:
  /// **'Quick messages need firmware 0.14.0 or newer on the node.'**
  String get quickNeedNewFirmware;

  /// Explains how the button uses the texts
  ///
  /// In en, this message translates to:
  /// **'On the node\'s quick message screen, a short press of the button shows the next text and a long press sends it to everyone. The screen shows letters without marks, so Đorđe shows as Djordje.'**
  String get quickHint;

  /// Label of one quick text field
  ///
  /// In en, this message translates to:
  /// **'Text {number}'**
  String quickTextLabel(int number);

  /// Counter under a quick text
  ///
  /// In en, this message translates to:
  /// **'{count} bytes left'**
  String quickBytesLeft(int count);

  /// Error for a too long text
  ///
  /// In en, this message translates to:
  /// **'At most {max} bytes (Cyrillic letters take two)'**
  String quickTooLong(int max);

  /// Error for an empty text
  ///
  /// In en, this message translates to:
  /// **'Write something or remove this text'**
  String get quickEmpty;

  /// Error for a text with control characters
  ///
  /// In en, this message translates to:
  /// **'One line only, without tabs'**
  String get quickLineBreak;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get quickMoveUp;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get quickRemove;

  /// Button that adds a text
  ///
  /// In en, this message translates to:
  /// **'Add a text'**
  String get quickAdd;

  /// Shown instead of Add when the list is full
  ///
  /// In en, this message translates to:
  /// **'At most {max} texts'**
  String quickFull(int max);

  /// Resets the list
  ///
  /// In en, this message translates to:
  /// **'Back to the node\'s own texts'**
  String get quickReset;

  /// Snackbar after saving
  ///
  /// In en, this message translates to:
  /// **'Quick messages saved on the node'**
  String get quickSaved;

  /// Waypoint form: empty name
  ///
  /// In en, this message translates to:
  /// **'A waypoint needs a name'**
  String get waypointNoName;

  /// Waypoint form: name too long
  ///
  /// In en, this message translates to:
  /// **'Name longer than {max} bytes'**
  String waypointNameTooLong(int max);

  /// Waypoint form: semicolon in name
  ///
  /// In en, this message translates to:
  /// **'The name cannot hold ;'**
  String get waypointSemicolon;

  /// Waypoint form: note too long
  ///
  /// In en, this message translates to:
  /// **'Note longer than {max} bytes'**
  String waypointNoteTooLong(int max);

  /// Waypoint form: control character
  ///
  /// In en, this message translates to:
  /// **'Line breaks and tabs are not allowed'**
  String get waypointControlCharacter;

  /// Waypoint form: bad position
  ///
  /// In en, this message translates to:
  /// **'Not a usable position'**
  String get waypointBadPosition;

  /// Waypoint form title for a new point
  ///
  /// In en, this message translates to:
  /// **'Share this place'**
  String get waypointNewTitle;

  /// Waypoint form title when moving
  ///
  /// In en, this message translates to:
  /// **'Move the waypoint here'**
  String get waypointMoveTitle;

  /// Waypoint name field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get waypointName;

  /// Waypoint note field
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get waypointNote;

  /// Bytes left in a waypoint field
  ///
  /// In en, this message translates to:
  /// **'{left} bytes left'**
  String waypointBytesLeft(int left);

  /// Switch: send the waypoint directly
  ///
  /// In en, this message translates to:
  /// **'Only to one node'**
  String get waypointOnlyOneNode;

  /// Subtitle when sending directly
  ///
  /// In en, this message translates to:
  /// **'Only that node gets it'**
  String get waypointOnlyOneNodeHint;

  /// Subtitle when sending to svet
  ///
  /// In en, this message translates to:
  /// **'Everyone on svet sees it'**
  String get waypointToEveryone;

  /// Waypoint direct address field
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get waypointTo;

  /// Bad address for a waypoint
  ///
  /// In en, this message translates to:
  /// **'Use name@subdomain'**
  String get waypointBadAddress;

  /// Button: share a waypoint
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get waypointShare;

  /// Button: move a waypoint
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get waypointMove;

  /// Button: delete a waypoint
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get waypointDelete;

  /// Snackbar after sending a waypoint
  ///
  /// In en, this message translates to:
  /// **'Waypoint sent'**
  String get waypointShared;

  /// Snackbar after deleting a waypoint
  ///
  /// In en, this message translates to:
  /// **'Waypoint deleted'**
  String get waypointDeleted;

  /// Hint when moving a waypoint
  ///
  /// In en, this message translates to:
  /// **'Long press on the map where it should go'**
  String get waypointMoveHint;

  /// Hint for adding waypoints
  ///
  /// In en, this message translates to:
  /// **'Long press on the map to share a place'**
  String get waypointAddHint;

  /// Waypoint list header
  ///
  /// In en, this message translates to:
  /// **'Waypoints ({count})'**
  String waypointsTitle(int count);

  /// Waypoint details: own point
  ///
  /// In en, this message translates to:
  /// **'Shared by you'**
  String get waypointByYou;

  /// Waypoint details: author
  ///
  /// In en, this message translates to:
  /// **'Shared by {author}'**
  String waypointBy(String author);

  /// Waypoint details: direct
  ///
  /// In en, this message translates to:
  /// **'Sent only to {address}'**
  String waypointSentDirect(String address);

  /// Waypoint details: channel
  ///
  /// In en, this message translates to:
  /// **'Sent on channel {name}'**
  String waypointSentChannel(String name);

  /// Waypoint details: public
  ///
  /// In en, this message translates to:
  /// **'Sent to svet'**
  String get waypointSentSvet;

  /// Waypoint details: expiry
  ///
  /// In en, this message translates to:
  /// **'Shown until {date}'**
  String waypointUntil(String date);

  /// Notification title for a waypoint
  ///
  /// In en, this message translates to:
  /// **'New waypoint from {author}'**
  String waypointNoticeTitle(String author);

  /// Neighbour report: empty
  ///
  /// In en, this message translates to:
  /// **'{address} hears no other node directly'**
  String neighboursNone(String address);

  /// Neighbour report header
  ///
  /// In en, this message translates to:
  /// **'Nodes {address} hears directly'**
  String neighboursOf(String address);

  /// Neighbour line
  ///
  /// In en, this message translates to:
  /// **'SNR {snr} dB · {rssi} dBm · {minutes} min ago'**
  String neighbourSignal(String snr, int rssi, int minutes);

  /// Button: ask a node for its neighbours
  ///
  /// In en, this message translates to:
  /// **'Ask whom it hears'**
  String get neighboursAsk;

  /// Snackbar after asking for neighbours
  ///
  /// In en, this message translates to:
  /// **'Asked {address}; the answer shows here and as lines on the map'**
  String neighboursAsked(String address);

  /// Node settings: neighbour info switch
  ///
  /// In en, this message translates to:
  /// **'Tell others whom this node hears'**
  String get neighbourInfoTile;

  /// Node settings: neighbour info subtitle
  ///
  /// In en, this message translates to:
  /// **'Hears {count} nodes directly · answered {answered}, refused {refused}'**
  String neighbourInfoTileHint(int count, int answered, int refused);

  /// Node settings tile opening the packet log
  ///
  /// In en, this message translates to:
  /// **'Packet log'**
  String get packetLogTile;

  /// Subtitle of the packet log tile
  ///
  /// In en, this message translates to:
  /// **'What the node heard, sent and dropped'**
  String get packetLogTileHint;

  /// Packet log screen title
  ///
  /// In en, this message translates to:
  /// **'Packet log'**
  String get packetLogTitle;

  /// Shown when the node does not answer packetLog
  ///
  /// In en, this message translates to:
  /// **'This node\'s firmware has no packet log (it needs 0.16.0).'**
  String get packetLogUnsupported;

  /// Switch that turns the node's packet log on or off
  ///
  /// In en, this message translates to:
  /// **'Keep a log'**
  String get packetLogOn;

  /// Under the log switch
  ///
  /// In en, this message translates to:
  /// **'The last {capacity} packets, kept in the node\'s memory until it restarts'**
  String packetLogOnHint(int capacity);

  /// Packet counters since the node started
  ///
  /// In en, this message translates to:
  /// **'Received {received} · sent {sent} · dropped {dropped}'**
  String packetLogCounters(int received, int sent, int dropped);

  /// Warning about entries the phone missed
  ///
  /// In en, this message translates to:
  /// **'{count} entries were overwritten before the phone read them'**
  String packetLogLost(int count);

  /// Filter: every entry
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get packetLogAll;

  /// Filter: received packets
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get packetLogReceived;

  /// Filter: sent packets
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get packetLogSent;

  /// Filter: dropped packets
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get packetLogDropped;

  /// Filter chip hiding non-message packets
  ///
  /// In en, this message translates to:
  /// **'Hide ACKs and control'**
  String get packetLogHideControl;

  /// Empty packet log
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get packetLogEmpty;

  /// Stop reading new entries
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get packetLogPause;

  /// Start reading new entries again
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get packetLogResume;

  /// Action that empties the node's packet log
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get packetLogClear;

  /// Confirmation before clearing
  ///
  /// In en, this message translates to:
  /// **'Clear the node\'s packet log? The counters stay.'**
  String get packetLogClearConfirm;

  /// Hop count of a packet
  ///
  /// In en, this message translates to:
  /// **'hop {hops}/{max}'**
  String packetLogHops(int hops, int max);

  /// Segment number of a long message
  ///
  /// In en, this message translates to:
  /// **'part {part}'**
  String packetLogPart(int part);

  /// Age of an entry in seconds
  ///
  /// In en, this message translates to:
  /// **'{n} s ago'**
  String packetLogAgeSeconds(int n);

  /// Age of an entry in minutes
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String packetLogAgeMinutes(int n);

  /// Age of an entry in hours
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String packetLogAgeHours(int n);

  /// Drop reason
  ///
  /// In en, this message translates to:
  /// **'duplicate'**
  String get packetLogDropDuplicate;

  /// Drop reason: our own packet relayed back
  ///
  /// In en, this message translates to:
  /// **'own echo'**
  String get packetLogDropOwnEcho;

  /// Drop reason
  ///
  /// In en, this message translates to:
  /// **'invalid'**
  String get packetLogDropInvalid;

  /// Drop reason
  ///
  /// In en, this message translates to:
  /// **'blocked sender'**
  String get packetLogDropBlocked;

  /// Drop reason: backbone filter
  ///
  /// In en, this message translates to:
  /// **'filtered'**
  String get packetLogDropFiltered;

  /// Drop reason: send queue full
  ///
  /// In en, this message translates to:
  /// **'queue full'**
  String get packetLogDropQueueFull;

  /// Drop reason: gave up sending
  ///
  /// In en, this message translates to:
  /// **'not sent'**
  String get packetLogDropSendFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sr':
      return AppLocalizationsSr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
