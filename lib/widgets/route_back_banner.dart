import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Shown in a conversation when the node says the other side can be reached
/// again and some messages to it failed.
class RouteBackBanner extends StatelessWidget {
  final int failed;
  final bool busy;
  final VoidCallback onResend;
  final VoidCallback onDismiss;

  const RouteBackBanner({
    super.key,
    required this.failed,
    required this.onResend,
    required this.onDismiss,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MaterialBanner(
      key: const ValueKey('route-back-banner'),
      backgroundColor: Colors.green[50],
      leading: const Icon(Icons.alt_route, color: Colors.green),
      content: Text(l10n.reachableAgain(failed)),
      actions: [
        TextButton(onPressed: busy ? null : onDismiss, child: Text(l10n.notNow)),
        TextButton(
          key: const ValueKey('route-back-resend'),
          onPressed: busy ? null : onResend,
          child: Text(l10n.resendFailed),
        ),
      ],
    );
  }
}
