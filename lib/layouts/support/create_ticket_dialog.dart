import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays a dialog for creating a new customer support ticket.
///
/// Returns the created [SupportTicket] if creation succeeded, or `null` when
/// cancelled.
Future<SupportTicket?> showCreateSupportTicketDialog(
  BuildContext context,
) async {
  final l10n = AppLocalizations.of(context);
  final subjectCtrl = TextEditingController();
  final messageCtrl = TextEditingController();
  var submitting = false;
  SupportTicket? created;
  final maxMessageLen =
      CustomerSupportService.instance.helpConfig?.ticketMessageMaxLength ??
      10000;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(
          l10n?.pagesCustomerSupportTicketsCreateTitle ??
              'Create a support ticket',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              maxLength: 255,
              decoration: InputDecoration(
                labelText:
                    l10n?.pagesCustomerSupportTicketsSubject ?? 'Subject',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageCtrl,
              maxLines: 4,
              maxLength: maxMessageLen,
              decoration: InputDecoration(
                labelText:
                    l10n?.pagesCustomerSupportTicketsMessage ??
                    'Describe your issue',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: submitting ? null : () => Navigator.of(ctx).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: submitting
                ? null
                : () async {
                    final subject = subjectCtrl.text.trim();
                    final message = messageCtrl.text.trim();
                    if (subject.isEmpty || message.isEmpty) {
                      return;
                    }
                    setDialogState(() => submitting = true);
                    final res = await CustomerSupportService.instance
                        .createTicket(subject: subject, message: message);
                    if (!ctx.mounted) {
                      return;
                    }
                    if (res.success) {
                      created = res.ticket;
                      Navigator.of(ctx).pop();
                      AppToast.success(
                        l10n?.pagesCustomerSupportTicketsCreated ??
                            'Your support ticket was created.',
                      );
                    } else {
                      setDialogState(() => submitting = false);
                      AppToast.error(
                        res.message ?? 'Could not create ticket.',
                      );
                    }
                  },
            child: Text(
              submitting
                  ? (l10n?.pagesCustomerSupportTicketsSending ?? 'Sending...')
                  : (l10n?.pagesCustomerSupportTicketsSubmit ??
                      'Submit ticket'),
            ),
          ),
        ],
      ),
    ),
  );

  subjectCtrl.dispose();
  messageCtrl.dispose();
  return created;
}
