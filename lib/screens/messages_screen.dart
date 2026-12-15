import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/bulletin_board.dart';
import '../models/message_archive.dart';
import '../models/known_node.dart';
import '../models/mesh_message.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/archive_command_bar.dart';
import '../widgets/board_command_bar.dart';
import '../widgets/route_back_banner.dart';
import 'channels_view.dart';
import 'qr_screens.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _messageController = TextEditingController();
  String _search = '';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bluetoothProvider = Provider.of<BluetoothProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messages),
        actions: [
          if (bluetoothProvider.isConnected)
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: l10n.missedMessages,
              onPressed: () => _askMissed(context, bluetoothProvider),
            ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: l10n.scanQr,
            onPressed: () => scanShareQr(context),
          ),
          if ((bluetoothProvider.nodeStatus?.address ?? '').isNotEmpty)
            IconButton(
              icon: const Icon(Icons.qr_code),
              tooltip: l10n.myQr,
              onPressed: () => showMyAddressQr(context, bluetoothProvider.nodeStatus!.address),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: const Icon(Icons.public), text: l10n.svet),
            Tab(icon: const Icon(Icons.person), text: l10n.direct),
            Tab(icon: const Icon(Icons.group), text: l10n.channels),
          ],
        ),
      ),
      // History stays readable without a connection; sending needs one.
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPublicChannelView(context, bluetoothProvider),
          _buildDirectMessagesView(context, bluetoothProvider),
          const ChannelsView(),
        ],
      ),
    );
  }

  Future<void> _askMissed(BuildContext context, BluetoothProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final error = await provider.requestMissedMessages();
    messenger.showSnackBar(SnackBar(content: Text(error == null ? l10n.missedAsked : l10n.missedAskFailed)));
  }

  Widget _buildNotConnectedBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      color: Colors.orange[50],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.bluetooth_disabled, color: Colors.orange[700], size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.connectToSendMessages)),
        ],
      ),
    );
  }

  Widget _buildPublicChannelView(BuildContext context, BluetoothProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    final messages = provider.publicMessages;

    return Column(
      children: [
        if (!provider.isConnected) _buildNotConnectedBanner(context),
        Expanded(
          child: messages.isEmpty
              ? _buildEmptyState(context, Icons.public, l10n.noMessagesYet, l10n.broadcastToSvet)
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    return MessageBubble(message: message, showSender: true);
                  },
                ),
        ),
        if (provider.isConnected)
          MessageInput(
            controller: _messageController,
            hintText: l10n.broadcastToSvetHint,
            maxLength: provider.nodeStatus?.maxPublicLength,
            sending: _sending,
            onSend: (text) => _send(context, provider, 'svet', text),
          ),
      ],
    );
  }

  Future<void> _send(BuildContext context, BluetoothProvider provider, String to, String text) async {
    final l10n = AppLocalizations.of(context)!;
    if (text.trim().isEmpty || _sending) return;

    setState(() => _sending = true);
    final result = await provider.sendMessage(to, text.trim());
    if (!mounted) return;
    setState(() => _sending = false);

    if (result.ok) {
      _messageController.clear();
      if (result.waitingForKey) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.waitingForKey)));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToSendMessage}: ${result.error ?? ''}')),
      );
    }
  }

  Widget _buildEmptyState(BuildContext context, IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectMessagesView(BuildContext context, BluetoothProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    final ownAddress = provider.nodeStatus?.address;
    final query = _search.toLowerCase();
    bool matches(String address) => query.isEmpty || address.toLowerCase().contains(query);

    final partners = provider.conversationPartners.where(matches).toList();
    final nodesByAddress = {for (final n in provider.knownNodes) n.address: n};
    final otherNodes = provider.knownNodes
        .where((n) => n.address != ownAddress && !partners.contains(n.address) && matches(n.address))
        .toList();

    return Column(
      children: [
        if (!provider.isConnected) _buildNotConnectedBanner(context),
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.grey[100],
          child: TextField(
            decoration: InputDecoration(
              hintText: l10n.searchNodes,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onChanged: (value) => setState(() => _search = value.trim()),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              if (provider.isConnected) await provider.refreshKnownNodes();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (partners.isNotEmpty) ...[
                  _sectionTitle(context, l10n.recentConversations),
                  ...partners.map((address) => _buildNodeListItem(
                        context,
                        provider,
                        address,
                        node: nodesByAddress[address],
                      )),
                ],
                if (otherNodes.isNotEmpty) ...[
                  _sectionTitle(context, l10n.availableNodes),
                  ...otherNodes.map((node) => _buildNodeListItem(
                        context,
                        provider,
                        node.address,
                        node: node,
                      )),
                ],
                if (partners.isEmpty && otherNodes.isEmpty)
                  _buildEmptyState(
                    context,
                    Icons.people_outline,
                    l10n.noNodesAvailable,
                    l10n.waitForNodeDiscovery,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildNodeListItem(
    BuildContext context,
    BluetoothProvider provider,
    String address, {
    KnownNode? node,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final conversation = provider.conversationWith(address);
    final lastMessage = conversation.isNotEmpty ? conversation.last : null;
    final hasConversation = lastMessage != null;

    String subtitle;
    if (lastMessage != null) {
      subtitle = lastMessage.text;
    } else if (node != null) {
      subtitle = node.isNeighbour
          ? '${l10n.nearby} · ${node.rssi} dBm'
          : '${node.hops} ${l10n.hopsAway}';
    } else {
      subtitle = l10n.noMessagesYet;
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: hasConversation ? Colors.blue[100] : Colors.grey[200],
        child: Icon(
          node?.stationary == true ? Icons.cell_tower : Icons.person,
          color: hasConversation ? Colors.blue[700] : Colors.grey[600],
        ),
      ),
      title: Text(
        address,
        style: TextStyle(fontWeight: hasConversation ? FontWeight.bold : FontWeight.normal),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.grey[600]),
      ),
      trailing: lastMessage != null
          ? Text(formatMessageTime(lastMessage.timestamp),
              style: TextStyle(fontSize: 12, color: Colors.grey[500]))
          : Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey[400]),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ConversationScreen(nodeAddress: address)),
      ),
    );
  }
}

String formatMessageTime(DateTime time) {
  final now = DateTime.now();
  final hm = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  if (time.year == now.year && time.month == now.month && time.day == now.day) {
    return hm;
  }
  return '${time.day}.${time.month}. $hm';
}

/// One message bubble with sender, time and, for own messages, the
/// delivery status reported by the node.
class MessageBubble extends StatelessWidget {
  final MeshMessage message;
  final bool showSender;

  const MessageBubble({super.key, required this.message, this.showSender = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOwn = message.isOutgoing;
    final Color background = message.isEmergency
        ? Colors.red[100]!
        : (isOwn ? Colors.blue[500]! : Colors.grey[200]!);
    final Color textColor = isOwn && !message.isEmergency ? Colors.white : Colors.black87;
    final Color metaColor = isOwn && !message.isEmergency ? Colors.white70 : Colors.black54;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.isEmergency)
                    Text(
                      l10n.emergency,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[800],
                      ),
                    ),
                  if (message.isImportant && !message.isEmergency)
                    Row(
                      key: const ValueKey('important-label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.priority_high, size: 13, color: isOwn ? Colors.amber[200] : Colors.orange[800]),
                        Text(
                          l10n.importantLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isOwn ? Colors.amber[200] : Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                  if (showSender && !isOwn)
                    Text(
                      message.from,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  const SizedBox(height: 2),
                  Text(message.text, style: TextStyle(color: textColor)),
                  if (message.isEmergency && positionInText(message.text) != null)
                    TextButton.icon(
                      onPressed: () => openPositionInMap(positionInText(message.text)!),
                      icon: const Icon(Icons.map, size: 18),
                      label: Text(l10n.openMap),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red[800],
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.canRetry) ...[
                        InkWell(
                          onTap: () => _retry(context),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.refresh, size: 13, color: metaColor),
                                const SizedBox(width: 2),
                                Text(
                                  l10n.resendMessage,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (message.isEncrypted) ...[
                        Icon(Icons.lock, size: 11, color: metaColor, semanticLabel: l10n.encrypted),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        _meta(l10n),
                        style: TextStyle(fontSize: 10, color: metaColor),
                      ),
                      if (isOwn) ...[
                        const SizedBox(width: 4),
                        _statusIcon(metaColor),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _retry(BuildContext context) async {
    final provider = Provider.of<BluetoothProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final result = await provider.retryMessage(message);
    if (!result.ok) {
      messenger.showSnackBar(SnackBar(content: Text('${l10n.messageFailed}: ${result.error ?? ''}')));
    }
  }

  String _meta(AppLocalizations l10n) {
    final time = formatMessageTime(message.timestamp);
    if (message.isOutgoing) {
      switch (message.status) {
        case MessageStatus.queued:
          return '$time · ${l10n.messageQueued}';
        case MessageStatus.relayed:
          return '$time · ${l10n.messageRelayed}';
        case MessageStatus.delivered:
          return '$time · ${l10n.messageDelivered}';
        case MessageStatus.failed:
          return '$time · ${l10n.messageFailed}';
        default:
          return time;
      }
    }
    if (message.lateMinutes != null) return '$time · ${l10n.missedEarlier(message.lateMinutes!)}';
    final hops = message.hops;
    if (hops != null) {
      // Distance in radio hops: 1 means the node heard the sender itself.
      return hops <= 1 ? '$time · ${l10n.nearby}' : '$time · $hops ${l10n.hopsAway}';
    }
    return time;
  }

  Widget _statusIcon(Color color) {
    switch (message.status) {
      case MessageStatus.queued:
        return Icon(Icons.schedule, size: 12, color: color);
      case MessageStatus.relayed:
        return Icon(Icons.call_made, size: 12, color: color);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 12, color: color);
      case MessageStatus.failed:
        return Icon(Icons.error_outline, size: 12, color: Colors.red[200]);
      default:
        return Icon(Icons.done, size: 12, color: color);
    }
  }
}

/// Refuses edits that would make the text longer than [maxBytes] in UTF-8.
class Utf8LengthLimitingTextInputFormatter extends TextInputFormatter {
  final int maxBytes;

  Utf8LengthLimitingTextInputFormatter(this.maxBytes);

  static int byteLength(String text) => utf8.encode(text).length;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (byteLength(newValue.text) <= maxBytes) return newValue;
    // Pasted text: keep as much of it as fits
    final runes = newValue.text.runes.toList();
    var kept = '';
    for (final r in runes) {
      final next = kept + String.fromCharCode(r);
      if (byteLength(next) > maxBytes) break;
      kept = next;
    }
    if (byteLength(oldValue.text) <= maxBytes && kept.length < oldValue.text.length) return oldValue;
    return TextEditingValue(text: kept, selection: TextSelection.collapsed(offset: kept.length));
  }
}

/// Text field with a send button.
class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int? maxLength;
  final bool sending;
  final void Function(String) onSend;

  /// When set, a button before the text field marks the next message as
  /// important; [important] is its current state.
  final VoidCallback? onToggleImportant;
  final bool important;

  const MessageInput({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSend,
    this.maxLength,
    this.sending = false,
    this.onToggleImportant,
    this.important = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (onToggleImportant != null)
              IconButton(
                key: const ValueKey('important-toggle'),
                icon: Icon(important ? Icons.priority_high : Icons.low_priority),
                color: important ? Colors.orange[800] : Colors.grey[500],
                tooltip: important
                    ? AppLocalizations.of(context)!.importantOn
                    : AppLocalizations.of(context)!.importantOff,
                onPressed: onToggleImportant,
              ),
            Expanded(
              child: TextField(
                controller: controller,
                // The node counts bytes, and Cyrillic letters take two, so
                // the limit is on UTF-8 bytes, not on letters
                inputFormatters: [
                  if (maxLength != null) Utf8LengthLimitingTextInputFormatter(maxLength!),
                ],
                decoration: InputDecoration(
                  hintText: hintText,
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: sending ? null : onSend,
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.blue[500],
              child: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: () => onSend(controller.text),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Direct conversation with one address. Stays open after sending and
/// updates as replies and delivery receipts arrive.
class ConversationScreen extends StatefulWidget {
  final String nodeAddress;

  const ConversationScreen({super.key, required this.nodeAddress});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _sending = false;

  /// The next message goes ahead of ordinary traffic. Turns off after one
  /// message, so it isn't left on by mistake.
  bool _important = false;
  bool _resending = false;

  Future<void> _resendFailed(BluetoothProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _resending = true);
    final sent = await provider.resendFailedTo(widget.nodeAddress);
    if (!mounted) return;
    setState(() => _resending = false);
    messenger.showSnackBar(SnackBar(content: Text(sent > 0 ? l10n.resentCount(sent) : provider.lastError)));
  }

  @override
  void initState() {
    super.initState();
    // To show Block or Unblock in the menu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BluetoothProvider>();
      if (mounted && provider.isConnected) provider.refreshBlocked();
    });
  }

  Future<void> _toggleBlock(BuildContext context, BluetoothProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (provider.isBlocked(widget.nodeAddress)) {
      await provider.unblockNode(widget.nodeAddress);
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.blockConfirm(widget.nodeAddress)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.blockNode)),
        ],
      ),
    );
    if (yes != true) return;
    final result = await provider.blockNode(widget.nodeAddress);
    messenger.showSnackBar(SnackBar(content: Text(result == null ? provider.lastError : l10n.nodeBlocked)));
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  /// [fromInput] is false for a board command sent from a chip, which
  /// leaves whatever the person was typing in place.
  Future<void> _send(BluetoothProvider provider, String text, {bool fromInput = true}) async {
    final l10n = AppLocalizations.of(context)!;
    if (text.trim().isEmpty || _sending) return;

    setState(() => _sending = true);
    final result =
        await provider.sendMessage(widget.nodeAddress, text.trim(), important: fromInput && _important);
    if (!mounted) return;
    setState(() => _sending = false);

    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToSendMessage}: ${result.error ?? ''}')),
      );
    } else if (fromInput) {
      _messageController.clear();
      if (_important) setState(() => _important = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<BluetoothProvider>(
      builder: (context, provider, _) {
        final messages = provider.conversationWith(widget.nodeAddress);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.nodeAddress),
                Text(l10n.directMessage, style: const TextStyle(fontSize: 12)),
              ],
            ),
            actions: [
              if (provider.isConnected)
                IconButton(
                  icon: Icon(provider.keyChanged(widget.nodeAddress) ? Icons.gpp_maybe : Icons.verified_user),
                  color: provider.keyChanged(widget.nodeAddress) ? Colors.orange[300] : null,
                  tooltip: l10n.securityCode,
                  onPressed: () => showSecurityDialog(context, widget.nodeAddress),
                ),
              if (provider.isConnected)
                PopupMenuButton<String>(
                  onSelected: (_) => _toggleBlock(context, provider),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(provider.isBlocked(widget.nodeAddress) ? l10n.unblockNode : l10n.blockNode),
                    ),
                  ],
                ),
            ],
          ),
          body: Column(
            children: [
              if (provider.keyChanged(widget.nodeAddress))
                MaterialBanner(
                  backgroundColor: Colors.orange[50],
                  leading: const Icon(Icons.gpp_maybe, color: Colors.orange),
                  content: Text(l10n.keyChangedWarning),
                  actions: [
                    TextButton(
                      onPressed: () => showSecurityDialog(context, widget.nodeAddress),
                      child: Text(l10n.checkSecurityCode),
                    ),
                  ],
                )
              else if (provider.keyNoAnswer(widget.nodeAddress))
                MaterialBanner(
                  leading: const Icon(Icons.lock_clock),
                  content: Text(l10n.keyNoAnswer),
                  actions: [
                    TextButton(
                      onPressed: () => provider.securityInfo(widget.nodeAddress, request: true),
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              if (provider.isConnected &&
                  provider.reachableAgain(widget.nodeAddress) != null &&
                  provider.failedTo(widget.nodeAddress).isNotEmpty)
                RouteBackBanner(
                  failed: provider.failedTo(widget.nodeAddress).length,
                  busy: _resending,
                  onResend: () => _resendFailed(provider),
                  onDismiss: () => provider.dismissReachableAgain(widget.nodeAddress),
                ),
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              l10n.startConversation,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) =>
                            MessageBubble(message: messages[messages.length - 1 - index]),
                      ),
              ),
              if (provider.isConnected && provider.hostsBoard(widget.nodeAddress))
                BoardCommandBar(
                  commands: BoardCommands.forLanguage(Localizations.localeOf(context).languageCode),
                  enabled: !_sending,
                  onSend: (command) => _send(provider, command, fromInput: false),
                  onStartPost: (start) {
                    _messageController.text = start;
                    _messageController.selection = TextSelection.collapsed(offset: start.length);
                  },
                ),
              if (provider.isConnected && provider.hostsArchive(widget.nodeAddress))
                ArchiveCommandBar(
                  commands: ArchiveCommands.forLanguage(Localizations.localeOf(context).languageCode),
                  enabled: !_sending,
                  onSend: (command) => _send(provider, command, fromInput: false),
                  onStart: (start) {
                    _messageController.text = start;
                    _messageController.selection = TextSelection.collapsed(offset: start.length);
                  },
                ),
              if (provider.isConnected)
                MessageInput(
                  controller: _messageController,
                  hintText: l10n.typeMessage,
                  // Long texts go out in parts; the limit is the same as on svet
                  maxLength: provider.nodeStatus?.maxPublicLength,
                  sending: _sending,
                  onSend: (text) => _send(provider, text),
                  important: _important,
                  onToggleImportant: () => setState(() => _important = !_important),
                )
              else
                Container(
                  width: double.infinity,
                  color: Colors.orange[50],
                  padding: const EdgeInsets.all(12),
                  child: SafeArea(child: Text(l10n.connectToSendMessages)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Shows the security code shared with [address]: both people should see
/// the same code on their phones. After a key change the old key can be
/// dropped here, so the node learns the new one.
Future<void> showSecurityDialog(BuildContext context, String address) async {
  final l10n = AppLocalizations.of(context)!;
  final provider = context.read<BluetoothProvider>();
  var info = await provider.securityInfo(address);
  if (!context.mounted) return;
  if (info == null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.lastError.isEmpty ? l10n.error : provider.lastError)));
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) {
        final current = info!;
        final changed = provider.keyChanged(address);
        return AlertDialog(
          title: Text(l10n.securityCode),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (current.haveKey && current.code.isNotEmpty) ...[
                SelectableText(current.code,
                    style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(l10n.securityCodeHelp),
              ] else
                Text(l10n.noKeyYet),
              if (changed) ...[
                const SizedBox(height: 12),
                Text(l10n.keyChangedWarning, style: TextStyle(color: Colors.orange[800])),
              ],
              const SizedBox(height: 12),
              Text('${l10n.ownKeyFingerprint}: ${current.ownFingerprint}',
                  style: Theme.of(dialogContext).textTheme.bodySmall),
            ],
          ),
          actions: [
            if (!current.haveKey)
              TextButton(
                onPressed: () async {
                  final next = await provider.securityInfo(address, request: true);
                  if (next != null) setState(() => info = next);
                },
                child: Text(l10n.requestKey),
              ),
            if (changed || current.haveKey)
              TextButton(
                onPressed: () async {
                  final next = await provider.securityInfo(address, forget: true, request: true);
                  if (next != null) setState(() => info = next);
                },
                child: Text(changed ? l10n.acceptNewKey : l10n.forgetKey),
              ),
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.close)),
          ],
        );
      },
    ),
  );
}

/// Opens a position in the phone's map app (or the browser).
Future<void> openPositionInMap(({double lat, double lon}) position) async {
  final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${position.lat},${position.lon}');
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
