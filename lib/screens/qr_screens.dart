import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/app_localizations.dart';
import '../models/private_channel.dart';
import '../providers/bluetooth_provider.dart';
import '../services/share_link.dart';
import 'channels_view.dart';
import 'messages_screen.dart';

/// Shows [link] as a QR code, with [secret] as text that can be copied
/// (the channel key, or the address for a contact).
Future<void> showShareQrDialog(
  BuildContext context, {
  required String title,
  required ShareLink link,
  required String text,
  String? warning,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: QrImageView(data: link.toString(), size: 220, backgroundColor: Colors.white),
            ),
            const SizedBox(height: 12),
            SelectableText(text, style: const TextStyle(fontFamily: 'monospace')),
            if (warning != null) ...[
              const SizedBox(height: 8),
              Text(warning, style: TextStyle(fontSize: 12, color: Colors.orange[800])),
            ],
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.copy, size: 18),
          label: Text(l10n.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
          },
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close)),
      ],
    ),
  );
}

Future<void> showChannelQr(BuildContext context, PrivateChannel channel) {
  final l10n = AppLocalizations.of(context)!;
  return showShareQrDialog(
    context,
    title: l10n.shareChannel(channel.address),
    link: ShareLink.channel(channel.name, channel.key),
    text: channel.key,
    warning: l10n.shareChannelWarning,
  );
}

Future<void> showMyAddressQr(BuildContext context, String address) {
  final l10n = AppLocalizations.of(context)!;
  return showShareQrDialog(
    context,
    title: l10n.myQr,
    link: ShareLink.contact(address),
    text: address,
  );
}

/// Reads a RealMesh QR code and opens what it points to: the add-channel
/// dialog filled in, or a conversation with the node.
Future<void> scanShareQr(BuildContext context) async {
  final link = await Navigator.push<ShareLink>(
    context,
    MaterialPageRoute(builder: (_) => const QrScanScreen()),
  );
  if (link == null || !context.mounted) return;
  if (link.isChannel) {
    final provider = Provider.of<BluetoothProvider>(context, listen: false);
    if (!provider.isConnected) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.connectToSendMessages)));
      return;
    }
    await showAddChannelDialog(context, name: link.name, key: link.key);
  } else {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ConversationScreen(nodeAddress: link.name)),
    );
  }
}

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;
  String? _rejected;

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final code in capture.barcodes) {
      final value = code.rawValue;
      if (value == null) continue;
      final link = ShareLink.parse(value);
      if (link != null) {
        _done = true;
        Navigator.pop(context, link);
        return;
      }
      if (_rejected != value) setState(() => _rejected = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanQr)),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.cameraUnavailable, textAlign: TextAlign.center),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _rejected == null ? l10n.scanQrHint : l10n.notRealMeshQr,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
