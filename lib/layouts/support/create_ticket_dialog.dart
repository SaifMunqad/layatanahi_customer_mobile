import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays a dialog for creating a new customer support ticket.
///
/// Returns `true` if the ticket was created successfully.
Future<bool> showCreateSupportTicketDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final subjectCtrl = TextEditingController();
  final messageCtrl = TextEditingController();
  var submitting = false;
  var created = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(
          l10n?.pagesCustomerSupportTicketsCreateTitle ??
              'Create Support Ticket',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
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
              decoration: InputDecoration(
                labelText:
                    l10n?.pagesCustomerSupportTicketsMessage ?? 'Message',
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
                    final res = await ApiService.instance.post(
                      '/v1/customer/support-tickets',
                      body: {'subject': subject, 'message': message},
                    );
                    if (!ctx.mounted) {
                      return;
                    }
                    if (res.isSuccess) {
                      created = true;
                      Navigator.of(ctx).pop();
                      AppToast.success(
                        l10n?.pagesCustomerSupportTicketsCreated ??
                            'Support ticket created.',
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
                  : (l10n?.pagesCustomerSupportTicketsSubmit ?? 'Submit'),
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
