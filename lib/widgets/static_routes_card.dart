import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/static_route.dart';

/// The node's static routes, with remove and add.
class StaticRoutesCard extends StatelessWidget {
  final List<StaticRoute> routes;
  final int used;
  final void Function(String pattern) onRemove;
  final VoidCallback? onAdd;

  const StaticRoutesCard({super.key, required this.routes, required this.onRemove, this.used = 0, this.onAdd});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.staticRoutes, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.staticRoutesHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            if (routes.isEmpty) Text(l10n.noStaticRoutes),
            ...routes.map((r) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.alt_route),
                  title: Text(_describe(l10n, r)),
                  subtitle: Text(l10n.routeVia(r.via)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.removeRoute,
                    onPressed: () => onRemove(r.pattern),
                  ),
                )),
            if (used > 0) Text(l10n.staticRoutedCount(used), style: theme.textTheme.bodySmall),
            if (onAdd != null && routes.length < StaticRoute.maxRoutes)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addRoute),
                  onPressed: onAdd,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _describe(AppLocalizations l10n, StaticRoute r) => switch (r.scope) {
        RouteScope.everything => l10n.routeEverything,
        RouteScope.subdomain => l10n.routeSubdomain(r.subdomain),
        RouteScope.node => r.pattern,
      };
}

/// Dialog that asks for a pattern and a neighbour. Returns (pattern, via).
Future<(String, String)?> askStaticRoute(BuildContext context, {List<String> neighbours = const []}) {
  return showDialog<(String, String)>(
    context: context,
    builder: (_) => _AddRouteDialog(neighbours: neighbours),
  );
}

class _AddRouteDialog extends StatefulWidget {
  final List<String> neighbours;
  const _AddRouteDialog({required this.neighbours});

  @override
  State<_AddRouteDialog> createState() => _AddRouteDialogState();
}

class _AddRouteDialogState extends State<_AddRouteDialog> {
  final _pattern = TextEditingController(text: '*');
  final _via = TextEditingController();

  @override
  void dispose() {
    _pattern.dispose();
    _via.dispose();
    super.dispose();
  }

  bool get _valid => StaticRoute.validPattern(_pattern.text) && StaticRoute.validAddress(_via.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.addRoute),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('routePattern'),
            controller: _pattern,
            decoration: InputDecoration(labelText: l10n.routePatternLabel, helperText: l10n.routePatternHelp),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            key: const Key('routeVia'),
            controller: _via,
            decoration: InputDecoration(labelText: l10n.routeViaLabel, hintText: 'kula@divcibare'),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.neighbours.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final n in widget.neighbours.take(6))
                  ActionChip(
                    label: Text(n),
                    onPressed: () => setState(() => _via.text = n),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _valid
              ? () => Navigator.pop(context, (StaticRoute.clean(_pattern.text), StaticRoute.clean(_via.text)))
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
