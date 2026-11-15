import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';

/// Message data model for the AI Assistant chat.
class _ChatMessage {
  final String text;
  final bool? isUser;
  final DateTime timestamp;
  final BatchHydratedCards? cards;
  final List<String>? suggestions;
  final bool? isLoading;
  final bool? isError;

  _ChatMessage({
    required this.text,
    this.isUser = false,
    DateTime? timestamp,
    this.cards,
    this.suggestions,
    this.isLoading = false,
    this.isError = false,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Independent AI Assistant Page Layout with Entity Reference & Batch Card Hydration.
///
/// Features:
/// - Real-time conversational AI integration with `/api/v1/customer/chatbot/message`
/// - Batch hydrated product, brand, category, and store branch cards via `/api/v1/customer/cards/batch`
/// - Interactive product cards with direct "View Details" and "Add to Cart" actions
/// - Dynamic as-you-chat follow-up suggestion chips
/// - New conversation and history reset
class AiLayout extends StatefulWidget {
  final Color brandColor;

  const AiLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<AiLayout> createState() => _AiLayoutState();
}

class _AiLayoutState extends State<AiLayout> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  bool _isSending = false;

  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text:
          'Hello! I am your Layatanahi AI assistant. I can help you discover products, compare prices across verified stores, track orders, or find business branches. What can I do for you today?',
      isUser: false,
    ),
  ];

  List<String> _currentSuggestions = [
    '🔥 Trending Tech Deals',
    '🏬 Verified Business Branches',
    '📱 Compare Smartphones',
    '📦 Track My Order',
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final query = text.trim();
    if (query.isEmpty || _isSending) return;

    _controller.clear();
    setState(() {
      _isSending = true;
      _messages.add(_ChatMessage(text: query, isUser: true));
      // Add thinking placeholder
      _messages.add(_ChatMessage(
        text: '',
        isUser: false,
        isLoading: true,
      ));
    });

    _scrollToBottom();

    try {
      final response = await AiChatService.instance.sendMessage(query);

      if (!mounted) return;

      setState(() {
        _isSending = false;
        // Remove loading placeholder
        if (_messages.isNotEmpty && _messages.last.isLoading == true) {
          _messages.removeLast();
        }

        if (response.success) {
          _messages.add(_ChatMessage(
            text: response.message,
            isUser: false,
            cards: response.cards,
            suggestions: response.suggestions,
          ));

          // Update dynamic suggestions if provided by server
          if (response.suggestions.isNotEmpty) {
            _currentSuggestions = response.suggestions;
          }
        } else {
          _messages.add(_ChatMessage(
            text: response.errorMessage ?? 'Failed to reach AI Assistant. Please check your connection.',
            isUser: false,
            isError: true,
          ));
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        if (_messages.isNotEmpty && _messages.last.isLoading == true) {
          _messages.removeLast();
        }
        _messages.add(_ChatMessage(
          text: 'Network error communicating with AI Assistant: $e',
          isUser: false,
          isError: true,
        ));
      });
    }

    _scrollToBottom();
  }

  Future<void> _startNewChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start New Conversation?'),
        content: const Text('This will clear the current chat history with the AI Assistant.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('New Chat'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AiChatService.instance.clearHistory();
      if (!mounted) return;
      setState(() {
        _messages.clear();
        _messages.add(_ChatMessage(
          text:
              'Hello! I am your Layatanahi AI assistant. I can help you discover products, compare prices across verified stores, track orders, or find business branches. What can I do for you today?',
          isUser: false,
        ));
        _currentSuggestions = [
          '🔥 Trending Tech Deals',
          '🏬 Verified Business Branches',
          '📱 Compare Smartphones',
          '📦 Track My Order',
        ];
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.brandColor.withValues(alpha: 0.15),
              child: Icon(Icons.auto_awesome, color: widget.brandColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.navAi ?? 'Layatanahi AI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online Assistant',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New Conversation',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _startNewChat,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Chat Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _ChatBubble(
                    message: msg,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                  );
                },
              ),
            ),

            // Dynamic Suggestions Chips Bar
            if (_currentSuggestions.isNotEmpty) ...[
              Container(
                height: 42,
                margin: const EdgeInsets.only(bottom: 6),
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppResponsive.horizontalPadding(context, defaultPadding: 16.0),
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: _currentSuggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final suggestion = _currentSuggestions[index];
                    return ActionChip(
                      label: Text(
                        suggestion,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.grey.shade200 : const Color(0xFF1B232D),
                        ),
                      ),
                      backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                      side: BorderSide(
                        color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: _isSending ? null : () => _sendMessage(suggestion),
                    );
                  },
                ),
              ),
            ],

            // Unified Bottom Chat Input positioned cleanly above bottom navigation in portrait
            ListenableBuilder(
              listenable: AppController.instance,
              builder: (context, _) {
                final isLandscape = AppResponsive.isLandscape(context);
                final isKeyboardOpen = AppController.instance.isKeyboardVisible ||
                    MediaQuery.viewInsetsOf(context).bottom > 0;
                final isNavShowing = !isLandscape &&
                    AppController.instance.isBottomNavVisible &&
                    !isKeyboardOpen;
                final bottomPadding = MediaQuery.paddingOf(context).bottom;
                final navHeight = isNavShowing ? (60.0 + bottomPadding) : 0.0;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppChatInput(
                      controller: _controller,
                      focusNode: _focusNode,
                      hintText: 'Ask Layatanahi AI anything...',
                      brandColor: widget.brandColor,
                      onSend: _sendMessage,
                      bottomSafeArea: !isNavShowing,
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      height: navHeight,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;
  final Color brandColor;
  final bool isDark;

  const _ChatBubble({
    required this.message,
    required this.brandColor,
    required this.isDark,
  });

  void _handleAppNavigation(BuildContext context, String href) {
    final cleanHref = href.trim();
    if (cleanHref.isEmpty) return;

    if (cleanHref.startsWith('http://') || cleanHref.startsWith('https://')) {
      ExternalLauncherService.openWebsite(context, cleanHref, brandColor: brandColor);
    } else if (cleanHref.startsWith('tel:')) {
      ExternalLauncherService.makePhoneCall(context, cleanHref.replaceFirst('tel:', ''));
    } else if (cleanHref.startsWith('mailto:')) {
      ExternalLauncherService.launchExternalUrl(context, cleanHref);
    } else {
      if (cleanHref.contains('.') && !cleanHref.startsWith('/')) {
        ExternalLauncherService.openWebsite(context, 'https://$cleanHref', brandColor: brandColor);
      } else {
        ExternalLauncherService.launchExternalUrl(context, cleanHref);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser == true;

    if (!isUser) {
      if (message.isLoading == true) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: brandColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Searching catalog & preparing answer...',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      }

      final cards = message.cards;
      final hasCards = cards != null && cards.isNotEmpty;
      final isErr = message.isError == true;
      final theme = Theme.of(context);

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isErr ? Icons.error_outline_rounded : Icons.auto_awesome,
                  size: 14,
                  color: isErr ? Colors.red : brandColor,
                ),
                const SizedBox(width: 6),
                Text(
                  isErr ? 'Error' : 'Layatanahi AI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isErr ? Colors.red : brandColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Native Markdown message rendering with rich tables, links, code, and list formatting
            MarkdownBody(
              data: message.text,
              onTapLink: (text, href, title) {
                if (href != null) {
                  _handleAppNavigation(context, href);
                }
              },
              styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                p: TextStyle(
                  color: isErr
                      ? Colors.red.shade300
                      : (isDark ? Colors.grey.shade100 : const Color(0xFF1B232D)),
                  fontSize: 15,
                  height: 1.55,
                ),
                a: TextStyle(
                  color: brandColor,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
                tableHead: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isDark ? Colors.white : const Color(0xFF1B232D),
                ),
                tableBody: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade200 : const Color(0xFF1B232D),
                ),
                tableBorder: TableBorder.all(
                  color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                  width: 1.0,
                  borderRadius: BorderRadius.circular(6),
                ),
                tableCellsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                tableHeadAlign: TextAlign.start,
                tableColumnWidth: const FlexColumnWidth(),
                code: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: isDark ? Colors.cyan.shade200 : const Color(0xFF007A8A),
                  backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.grey.shade200,
                ),
                codeblockDecoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                  ),
                ),
                codeblockPadding: const EdgeInsets.all(10.0),
                blockquoteDecoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border(
                    left: BorderSide(
                      color: brandColor,
                      width: 3.5,
                    ),
                  ),
                ),
                blockquotePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                h1: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1B232D),
                ),
                h2: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1B232D),
                ),
                h3: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1B232D),
                ),
                listBullet: TextStyle(
                  color: brandColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Hydrated Entity Cards Section
            if (hasCards) ...[
              const SizedBox(height: 14),

              // 1. Hydrated Product Cards
              if (cards.products.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    'RECOMMENDED PRODUCTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                SizedBox(
                  height: 396,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cards.products.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final product = cards.products[index];
                      return _buildProductCard(context, product);
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 2. Hydrated Brand Cards
              if (cards.brands.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Text(
                    'MATCHING BRANDS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: cards.brands.map((brand) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8.0),
                        child: ActionChip(
                          avatar: CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.green.withValues(alpha: 0.2),
                            child: const Icon(Icons.verified_rounded, size: 12, color: Colors.green),
                          ),
                          label: Text(brand.name, style: const TextStyle(fontSize: 12)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BrandProductsPage(
                                  brand: brand.toBrandItem(),
                                  brandColor: brandColor,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 3. Hydrated Category Cards (Matching main pages CategoryCard)
              if (cards.categories.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    'CATEGORIES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                SizedBox(
                  height: 160,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cards.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final cat = cards.categories[index];
                      final catItem = cat.toCategoryItem();
                      return SizedBox(
                        width: 120, // 3:4 aspect ratio => 120 x 160
                        child: CategoryCard(
                          category: catItem,
                          brandColor: brandColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryProductsPage(
                                  category: catItem,
                                  brandColor: brandColor,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 4. Hydrated Branch Cards (Matching main pages BusinessBranchCard)
              if (cards.branches.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    'BUSINESS BRANCHES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                ...cards.branches.map((hydratedBranch) {
                  final branch = hydratedBranch.toBusinessBranch();
                  // Resolve parent business if available
                  BusinessItem? parentBusiness;
                  final allBiz = AppDataManager.instance.businesses;
                  if (hydratedBranch.businessName != null) {
                    final searchName = hydratedBranch.businessName!.toLowerCase().trim();
                    try {
                      parentBusiness = allBiz.firstWhere(
                        (b) =>
                            b.name.toLowerCase().trim() == searchName ||
                            b.name.toLowerCase().contains(searchName) ||
                            searchName.contains(b.name.toLowerCase()),
                      );
                    } catch (_) {}
                  }
                  parentBusiness ??= hydratedBranch.toBusinessItem();

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: BusinessBranchCard(
                      branch: branch,
                      business: parentBusiness,
                      businessName: hydratedBranch.businessName,
                      brandColor: brandColor,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessBranchPage(
                              business: parentBusiness!,
                              branch: branch,
                              brandColor: brandColor,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ],
          ],
        ),
      );
    }

    // User prompt: compact, right-aligned
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: brandColor.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: brandColor.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            message.text,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF007A8A),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, HydratedProductCard product) {
    final stocksCount =
        product.stocksCount ??
        (product.branches.isNotEmpty
            ? product.branches.length
            : (product.available ? 1 : 0));
    final totalQuantity =
        product.totalQuantity ??
        (product.available ? (stocksCount > 0 ? stocksCount : 1) : 0);

    final variant = VariantSearchResult(
      id: product.variantIdentifier ?? product.id.toString(),
      rawId: product.variantId,
      title: product.name,
      brand: (product.brand?.trim().isNotEmpty ?? false)
          ? CatalogBrand(name: product.brand!.trim())
          : null,
      primaryPhoto: product.imageUrl,
      startingPrice: product.price.toDouble(),
      currency: product.currency,
      stocksCount: stocksCount,
      totalQuantity: totalQuantity,
      attributes: product.attributes,
      category: product.category,
    );

    return SizedBox(
      width: 200,
      child: VariantSearchCard(
        variant: variant,
        brandColor: brandColor,
        onTap: () => _openProductCard(context, product, variant),
        onViewOffers: () => _openProductCard(context, product, variant),
      ),
    );
  }

  /// Opens the variant details (all sellers) when available, otherwise the
  /// legacy single-stock product detail page.
  void _openProductCard(
    BuildContext context,
    HydratedProductCard product,
    VariantSearchResult variant,
  ) {
    final variantId = product.variantIdentifier;
    if (variantId != null && variantId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VariantDetailsPage(
            variantId: variantId,
            initialResult: variant,
            brandColor: brandColor,
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: product.toProduct(),
          brandColor: brandColor,
        ),
      ),
    );
  }
}
