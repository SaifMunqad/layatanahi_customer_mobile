import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/customer_support_tickets_page.dart';
import 'package:layatanahi_mobile/layouts/profile/privacy_policy_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/support/contact_us_page.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';

/// Public Help & FAQ screen (`GET /api/v1/customer/support/help`).
///
/// Renders localized FAQs as an expandable accordion list, stores
/// `ticket_statuses` in [CustomerSupportService], and exposes bottom actions
/// for **Contact Us** and **My Support Tickets**.
class HelpFaqPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [HelpFaqPage].
  const HelpFaqPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<HelpFaqPage> createState() => _HelpFaqPageState();
}

class _HelpFaqPageState extends State<HelpFaqPage> {
  SupportHelpConfig? _config;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadHelp();
  }

  Future<void> _loadHelp({bool forceRefresh = false}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final fetched = await CustomerSupportService.instance.fetchHelpFaq(
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;

    setState(() {
      _config = fetched;
      _isLoading = false;
      _hasError = fetched == null;
    });
  }

  void _openContactUs() {
    Navigator.of(context).push(
      RtlSlideRoute(page: ContactUsPage(brandColor: widget.brandColor)),
    );
  }

  Future<void> _openMyTickets() async {
    await pushSignedIn<void>(
      context,
      CustomerSupportTicketsPage(brandColor: widget.brandColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);
    final faqs = _config?.faqs ?? const <FaqItem>[];
    final title = (_config?.pageTitle.isNotEmpty == true)
        ? _config!.pageTitle
        : (l10n?.pagesCustomerSupportFaqPageTitle ??
            l10n?.supportAndHelp ??
            'Frequently Asked Questions');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.supportAndHelp ?? 'Help & Support',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined),
            tooltip: l10n?.pagesCustomerSupportTicketsTitle ??
                'My Support Tickets',
            onPressed: _openMyTickets,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: widget.brandColor,
        onRefresh: () => _loadHelp(forceRefresh: true),
        child: ListView(
          padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.brandColor.withValues(alpha: 0.14),
                    widget.brandColor.withValues(alpha: 0.04),
                  ],
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.brandColor.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: widget.brandColor.withValues(alpha: 0.16),
                    child: Icon(
                      Icons.help_outline_rounded,
                      color: widget.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.helpSubtitle ??
                              'FAQs, contact us, and support tickets',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading && faqs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_hasError && faqs.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 40,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Could not load FAQs right now.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _loadHelp(forceRefresh: true),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        l10n?.pagesCustomerDiscoverBusinessListRetry ?? 'Retry',
                      ),
                    ),
                  ],
                ),
              )
            else if (faqs.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n?.tableNoData ?? 'No FAQs available yet.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: Column(
                  children: [
                    for (var i = 0; i < faqs.length; i++) ...[
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          key: ValueKey('faq_item_${faqs[i].key}'),
                          initiallyExpanded: i == 0,
                          iconColor: widget.brandColor,
                          collapsedIconColor: widget.brandColor,
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          title: Text(
                            faqs[i].question,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                faqs[i].answer,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    key: const ValueKey('help_privacy_policy_button'),
                    onPressed: () {
                      Navigator.of(context).push(
                        RtlSlideRoute(
                          page: PrivacyPolicyPage(
                            brandColor: widget.brandColor,
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.privacy_tip_outlined,
                      size: 18,
                      color: widget.brandColor,
                    ),
                    label: Text(
                      l10n?.footerLegalPrivacy ?? 'Privacy Policy',
                      style: TextStyle(color: widget.brandColor),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('help_terms_button'),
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
                      size: 18,
                      color: widget.brandColor,
                    ),
                    label: Text(
                      l10n?.footerLegalTerms ?? 'Terms of Service',
                      style: TextStyle(color: widget.brandColor),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('help_return_policy_button'),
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
                      size: 18,
                      color: widget.brandColor,
                    ),
                    label: Text(
                      l10n?.footerLegalReturns ?? 'Return Policy',
                      style: TextStyle(color: widget.brandColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(
                color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('help_contact_us_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: widget.brandColor,
                    side: BorderSide(color: widget.brandColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _openContactUs,
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: Text(
                    l10n?.pagesCustomerContact ?? 'Contact Us',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('help_my_tickets_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _openMyTickets,
                  icon: const Icon(Icons.headset_mic_outlined, size: 18),
                  label: Text(
                    l10n?.pagesCustomerSupportTicketsTitle ??
                        'My Support Tickets',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
