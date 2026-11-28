import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/support/ticket_thread_screen.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Full-screen form for creating a customer support ticket via
/// `POST /api/v1/customer/tickets`.
///
/// On `201 Created`, navigates directly to [TicketThreadScreen] for the newly
/// created ticket ID.
class CreateSupportTicketPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [CreateSupportTicketPage].
  const CreateSupportTicketPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<CreateSupportTicketPage> createState() =>
      _CreateSupportTicketPageState();
}

class _CreateSupportTicketPageState extends State<CreateSupportTicketPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectCtrl = TextEditingController();
  final TextEditingController _messageCtrl = TextEditingController();

  bool _submitting = false;
  Map<String, String> _serverErrors = const {};

  @override
  void initState() {
    super.initState();
    if (CustomerSupportService.instance.helpConfig == null) {
      CustomerSupportService.instance.fetchHelpFaq().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _serverErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _submitting = true);
    final result = await CustomerSupportService.instance.createTicket(
      subject: _subjectCtrl.text,
      message: _messageCtrl.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.success) {
      AppToast.success(
        result.message ??
            (l10n?.pagesCustomerSupportTicketsCreated ??
                'Your support ticket was created.'),
      );
      final ticket = result.ticket;
      if (ticket != null && ticket.id > 0) {
        Navigator.of(context).pushReplacement(
          RtlSlideRoute(
            page: TicketThreadScreen(
              ticketId: ticket.id,
              initialTicket: ticket.toRawMap(),
              brandColor: widget.brandColor,
            ),
          ),
        );
      } else {
        Navigator.of(context).pop(true);
      }
      return;
    }

    if (result.statusCode == 422 && result.fieldErrors.isNotEmpty) {
      setState(() => _serverErrors = result.fieldErrors);
      AppToast.error(result.message ?? 'Please review the highlighted fields.');
      return;
    }

    AppToast.error(result.message ?? 'Could not create ticket.');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);
    final maxMessageLength =
        CustomerSupportService.instance.helpConfig?.ticketMessageMaxLength ??
        10000;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.pagesCustomerSupportTicketsCreateTitle ??
              'Create a support ticket',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 32),
          children: [
            TextFormField(
              key: const ValueKey('create_ticket_subject_field'),
              controller: _subjectCtrl,
              maxLength: 255,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText:
                    '${l10n?.pagesCustomerSupportTicketsSubject ?? 'Subject'} *',
                hintText: 'Order #1234 issue',
                border: const OutlineInputBorder(),
                errorText: _serverErrors['subject'],
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.isEmpty) {
                  return l10n?.formErrRequired ?? 'Required!';
                }
                if (val.length > 255) {
                  return 'Subject cannot exceed 255 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('create_ticket_message_field'),
              controller: _messageCtrl,
              maxLines: 6,
              maxLength: maxMessageLength,
              decoration: InputDecoration(
                labelText:
                    '${l10n?.pagesCustomerSupportTicketsMessage ?? 'Describe your issue'} *',
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                errorText: _serverErrors['message'],
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.isEmpty) {
                  return l10n?.formErrRequired ?? 'Required!';
                }
                if (val.length > maxMessageLength) {
                  return 'Message cannot exceed $maxMessageLength characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('create_ticket_submit_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: widget.brandColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  _submitting
                      ? (l10n?.pagesCustomerSupportTicketsSending ??
                          'Sending...')
                      : (l10n?.pagesCustomerSupportTicketsSubmit ??
                          'Submit ticket'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
