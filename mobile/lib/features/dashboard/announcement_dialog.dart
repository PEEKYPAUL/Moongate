import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/announcement_service.dart';

/// v0.9.89: one announcement as a dialog (design approved by Paul from the
/// mock-up, 18/12/2026): a small label (News / Important), the title, the
/// text, then an optional link button and "Got it". Returns true when the
/// user tapped the link button, so the caller opens the address; any way of
/// closing counts as seen.
///
/// An AlertDialog, so the system insets and the keyboard are handled by the
/// framework; the text scrolls when a long message meets a short screen.
Future<bool> showAnnouncementDialog(
    BuildContext context, Announcement a) async {
  final l  = AppLocalizations.of(context);
  final cs = Theme.of(context).colorScheme;
  final tagBg = a.important ? cs.errorContainer : cs.primaryContainer;
  final tagFg = a.important ? cs.onErrorContainer : cs.onPrimaryContainer;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color:        tagBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              a.important ? l.announcementTagImportant : l.announcementTagNews,
              style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                    color:      tagFg,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          Text(a.title),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360, maxWidth: 360),
        child: SingleChildScrollView(child: Text(a.body)),
      ),
      actions: [
        if (a.buttonLabel != null && a.buttonUrl != null)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(a.buttonLabel!),
          ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.dashboardIdentityLostDismiss), // "Got it"
        ),
      ],
    ),
  );
  return result ?? false;
}
