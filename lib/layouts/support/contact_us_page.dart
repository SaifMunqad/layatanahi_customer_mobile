import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/profile/privacy_policy_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Public Contact Us page (`POST /api/v1/customer/contact`) available to both
/// guests and authenticated customers.
class ContactUsPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [ContactUsPage].
  const ContactUsPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _messageCtrl;

  bool _agreed = false;
  bool _submitting = false;
  String? _agreedError;
  String? _rateLimitWarning;
  Map<String, String> _serverErrors = const {};

  @override
  void initState() {
    super.initState();
    final controller = AppController.instance;
    final profile = controller.userProfile;
    final loggedIn = controller.isLoggedIn;

    _firstNameCtrl = TextEditingController(
      text: loggedIn ? profile.firstName : '',
    );
    _lastNameCtrl = TextEditingController(
      text: loggedIn ? profile.lastName : '',
    );
    _companyCtrl = TextEditingController();
    _emailCtrl = TextEditingController(text: loggedIn ? profile.email : '');
    _phoneCtrl = TextEditingController(text: loggedIn ? profile.phone : '');
    _messageCtrl = TextEditingController();

    if (CustomerSupportService.instance.helpConfig == null) {
      CustomerSupportService.instance.fetchHelpFaq().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  String? _fieldError(List<String> keys) {
    for (final k in keys) {
      final err = _serverErrors[k];
      if (err != null && err.isNotEmpty) return err;
    }
    return null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _serverErrors = const {};
      _rateLimitWarning = null;
      _agreedError = _agreed
          ? null
          : 'You must agree to the privacy policy & terms to continue.';
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_agreed) {
      return;
    }

    setState(() => _submitting = true);

    final result = await CustomerSupportService.instance.submitContact(
      firstName: _firstNameCtrl.text,
      lastName: _lastNameCtrl.text,
      company: _companyCtrl.text,
      email: _emailCtrl.text,
      phoneNumber: _phoneCtrl.text,
      message: _messageCtrl.text,
      agreed: _agreed,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.success) {
      AppToast.success(
        result.message ??
            (l10n?.pagesCustomerCompanyJoinCompleted ??
                'Your message has been sent to our support team.'),
      );
      _messageCtrl.clear();
      _companyCtrl.clear();
      Navigator.of(context).pop(true);
      return;
    }

    if (result.isRateLimited) {
      final msg =
          result.message ??
          'Too many submissions. Please wait a few minutes before trying again.';
      setState(() => _rateLimitWarning = msg);
      AppToast.error(msg);
      return;
    }

    if (result.statusCode == 422 && result.fieldErrors.isNotEmpty) {
      setState(() {
        _serverErrors = result.fieldErrors;
        _agreedError = _fieldError(const ['agreed']);
      });
      _formKey.currentState?.validate();
      AppToast.error(result.message ?? 'Please review the highlighted fields.');
      return;
    }

    AppToast.error(
      result.message ?? 'Could not send your message. Please try again.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);
    final helpCfg = CustomerSupportService.instance.helpConfig;
    final maxMessageLength = helpCfg?.contactMessageMaxLength ?? 500;
    final regions =
        (helpCfg?.supportedPhoneRegions.isNotEmpty == true
                ? helpCfg!.supportedPhoneRegions
                : const ['AF', 'US', 'GB'])
            .join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.pagesCustomerContact ?? 'Contact Us',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 32),
          children: [
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.customerContactFormDescription ??
                        'Fill out this form to contact our support team',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n?.customerContactDescription ??
                        'Share your questions, suggestions, or concerns with us.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: isDark
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            if (_rateLimitWarning != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _rateLimitWarning!,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const ValueKey('contact_first_name_field'),
                    controller: _firstNameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: '${l10n?.formFirstname ?? 'First Name'} *',
                      border: const OutlineInputBorder(),
                      errorText: _fieldError(const ['first_name', 'firstName']),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n?.formMessagesErrorsRequiredFirstname ??
                            'First name is required.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const ValueKey('contact_last_name_field'),
                    controller: _lastNameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: '${l10n?.formLastname ?? 'Last Name'} *',
                      border: const OutlineInputBorder(),
                      errorText: _fieldError(const ['last_name', 'lastName']),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n?.formMessagesErrorsRequiredLastname ??
                            'Last name is required.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('contact_company_field'),
              controller: _companyCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${l10n?.formCompany ?? 'Company'} (Optional)',
                border: const OutlineInputBorder(),
                errorText: _fieldError(const ['company']),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('contact_email_field'),
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${l10n?.formEmail ?? 'Email'} *',
                border: const OutlineInputBorder(),
                errorText: _fieldError(const ['email']),
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.isEmpty) {
                  return l10n?.formMessagesErrorsRequiredEmail ??
                      'Email address is required.';
                }
                if (!val.contains('@') || !val.contains('.')) {
                  return 'Please enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('contact_phone_field'),
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${l10n?.formPhone ?? 'Phone Number'} (Optional)',
                hintText: '+93700123456',
                helperText: 'Supported regions: $regions',
                border: const OutlineInputBorder(),
                errorText: _fieldError(const ['phone_number', 'phoneNumber']),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('contact_message_field'),
              controller: _messageCtrl,
              maxLines: 5,
              maxLength: maxMessageLength,
              decoration: InputDecoration(
                labelText: '${l10n?.formMessage ?? 'Message'} *',
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                errorText: _fieldError(const ['message']),
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.isEmpty) {
                  return l10n?.formErrRequired ?? 'Message is required.';
                }
                if (val.length > maxMessageLength) {
                  return 'Message cannot exceed $maxMessageLength characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              key: const ValueKey('contact_agreed_checkbox'),
              value: _agreed,
              activeColor: widget.brandColor,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n?.formPrivacyNote ??
                    'I agree to the privacy policy and terms of service.',
                style: const TextStyle(fontSize: 13),
              ),
              onChanged: _submitting
                  ? null
                  : (val) {
                      setState(() {
                        _agreed = val ?? false;
                        if (_agreed) _agreedError = null;
                      });
                    },
            ),
            if (_agreedError != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, bottom: 8),
                child: Text(
                  _agreedError!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  key: const ValueKey('contact_privacy_policy_link'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      RtlSlideRoute(
                        page: PrivacyPolicyPage(brandColor: widget.brandColor),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.privacy_tip_outlined,
                    size: 16,
                    color: widget.brandColor,
                  ),
                  label: Text(
                    l10n?.footerLegalPrivacy ?? 'Privacy Policy',
                    style: TextStyle(fontSize: 12, color: widget.brandColor),
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('contact_terms_link'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    ExternalLauncherService.openWebsite(
                      context,
                      PrivacyPolicyPage.termsOfServiceUrlFor(context),
                      title: l10n?.footerLegalTerms ?? 'Terms of Service',
                      brandColor: widget.brandColor,
                    );
                  },
                  icon: Icon(
                    Icons.gavel_outlined,
                    size: 16,
                    color: widget.brandColor,
                  ),
                  label: Text(
                    l10n?.footerLegalTerms ?? 'Terms of Service',
                    style: TextStyle(fontSize: 12, color: widget.brandColor),
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('contact_return_policy_link'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    ExternalLauncherService.openWebsite(
                      context,
                      PrivacyPolicyPage.returnPolicyUrlFor(context),
                      title: l10n?.footerLegalReturns ?? 'Return Policy',
                      brandColor: widget.brandColor,
                    );
                  },
                  icon: Icon(
                    Icons.assignment_return_outlined,
                    size: 16,
                    color: widget.brandColor,
                  ),
                  label: Text(
                    l10n?.footerLegalReturns ?? 'Return Policy',
                    style: TextStyle(fontSize: 12, color: widget.brandColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('contact_submit_button'),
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
                      : (l10n?.formSend ?? 'Send'),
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
