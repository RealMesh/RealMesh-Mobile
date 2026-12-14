import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/private_channel.dart';
import '../providers/bluetooth_provider.dart';
import 'messages_screen.dart';
import 'qr_screens.dart';

/// Third tab of Messages: private channels of the connected node.
class ChannelsView extends StatelessWidget {
  const ChannelsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<BluetoothProvider>(context);
    final channels = provider.channels;

    return Scaffold(
      body: channels.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(l10n.noChannels, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(l10n.channelsHint, textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => provider.refreshChannels(),
              child: ListView(
                children: [
                  for (final c in channels)
                    ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.lock_outline)),
                      title: Text(c.address),
                      subtitle: Text(_lastLine(provider, c, l10n)),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ChannelScreen(channel: c)),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: provider.isConnected
          ? FloatingActionButton.extended(
              onPressed: () => showAddChannelDialog(context),
              icon: const Icon(Icons.group_add),
              label: Text(l10n.addChannel),
            )
          : null,
    );
  }

  String _lastLine(BluetoothProvider provider, PrivateChannel c, AppLocalizations l10n) {
    final messages = provider.channelMessages(c.name);
    if (messages.isEmpty) return l10n.noMessagesYet;
    final last = messages.last;
    return '${last.isOutgoing ? l10n.you : last.from}: ${last.text}';
  }
}

/// Make a new channel or join one with its key. Returns the channel name.
Future<String?> showAddChannelDialog(BuildContext context, {String? name, String? key}) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController(text: name ?? '');
  final keyController = TextEditingController(text: key ?? '');
  final provider = context.read<BluetoothProvider>();
  String? error;

  final result = await showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.addChannel),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.channelName, prefixText: '#'),
              autocorrect: false,
            ),
            TextField(
              controller: keyController,
              decoration: InputDecoration(labelText: l10n.channelKey, helperText: l10n.channelKeyHint),
              autocorrect: false,
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () async {
              final n = nameController.text.trim().toLowerCase().replaceFirst('#', '');
              final k = keyController.text.trim();
              if (!PrivateChannel.isValidName(n)) {
                setState(() => error = l10n.channelNameRules);
                return;
              }
              if (k.isNotEmpty && !PrivateChannel.isValidKey(k)) {
                setState(() => error = l10n.channelKeyRules);
                return;
              }
              final list = await provider.addChannel(n, key: k.isEmpty ? null : k);
              if (!context.mounted) return;
              if (list == null) {
                setState(() => error = provider.lastError.isNotEmpty ? provider.lastError : l10n.channelKeyRules);
                return;
              }
              Navigator.pop(context, n);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  return result;
}

/// Group chat of one private channel.
class ChannelScreen extends StatefulWidget {
  final PrivateChannel channel;

  const ChannelScreen({super.key, required this.channel});

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(BluetoothProvider provider, String text) async {
    final l10n = AppLocalizations.of(context)!;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    final result = await provider.sendMessage(widget.channel.address, text.trim());
    if (!mounted) return;
    setState(() => _sending = false);
    if (result.ok) {
      _controller.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToSendMessage}: ${result.error ?? ''}')),
      );
    }
  }

  Future<void> _leave(BluetoothProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveChannel),
        content: Text(l10n.leaveChannelText(widget.channel.address)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.leaveChannel)),
        ],
      ),
    );
    if (go != true) return;
    final list = await provider.removeChannel(widget.channel.name);
    if (!mounted) return;
    if (list != null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<BluetoothProvider>(
      builder: (context, provider, _) {
        final messages = provider.channelMessages(widget.channel.name);
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.channel.address),
                Text(l10n.privateChannel, style: const TextStyle(fontSize: 12)),
              ],
            ),
            actions: [
              if (provider.isConnected)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'share') showChannelQr(context, widget.channel);
                    if (v == 'leave') _leave(provider);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'share', child: Text(l10n.shareQr)),
                    PopupMenuItem(value: 'leave', child: Text(l10n.leaveChannel)),
                  ],
                ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(child: Text(l10n.channelEmpty, textAlign: TextAlign.center))
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) => MessageBubble(
                          message: messages[messages.length - 1 - index],
                          showSender: true,
                        ),
                      ),
              ),
              if (provider.isConnected)
                MessageInput(
                  controller: _controller,
                  hintText: l10n.typeMessage,
                  maxLength: provider.channelMaxLength > 0 ? provider.channelMaxLength : null,
                  sending: _sending,
                  onSend: (text) => _send(provider, text),
                ),
            ],
          ),
        );
      },
    );
  }
}
