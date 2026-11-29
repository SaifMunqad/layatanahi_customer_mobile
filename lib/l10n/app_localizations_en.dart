// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Layatanahi';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navNotification => 'Notification';

  @override
  String get navAi => 'AI';

  @override
  String get navMessage => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get tabProducts => 'Products';

  @override
  String get tabCategories => 'Categories';

  @override
  String get tabBusinesses => 'Businesses';

  @override
  String get tabBrands => 'Brands';

  @override
  String get settings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get support => 'Support';

  @override
  String get supportAndHelp => 'Support & Help';

  @override
  String get supportDialogMessage =>
      'Need help with Layatanahi? Reach out to our 24/7 support team or email us at support@layatanahi.com';

  @override
  String get appearanceAndTheme => 'Appearance & Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get general => 'General';

  @override
  String get language => 'Language';

  @override
  String get securityAndPrivacy => 'Security & Privacy';

  @override
  String get security => 'Security';

  @override
  String get securitySubtitle =>
      'Two-factor authentication, Biometrics, Password';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacySubtitle => 'Data permissions, Activity log, Analytics';

  @override
  String get ordersAndPurchases => 'Orders & Purchases';

  @override
  String get myCart => 'My Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String cartItemsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting for checkout',
      one: '1 item waiting for checkout',
    );
    return '$_temp0';
  }

  @override
  String get selectLanguageDescription =>
      'Select your preferred application language. Changes will take effect immediately upon applying.';

  @override
  String applyAndReopen(String language) {
    return 'Apply & Re-open with $language';
  }

  @override
  String languageChangedTo(String language) {
    return 'Language changed to $language';
  }

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get guestUser => 'Guest User';

  @override
  String get myOrders => 'My Orders';

  @override
  String get myPayments => 'My Payments';

  @override
  String get shipmentInfo => 'Shipment Info';

  @override
  String get notifications => 'Notifications';

  @override
  String get guestMode => 'Guest Mode';

  @override
  String get login => 'Log In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signOut => 'Sign Out';

  @override
  String get search => 'Search';

  @override
  String get checkout => 'Checkout';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get discoverTitle => 'Discover';

  @override
  String get discoverSubtitle =>
      'Explore trending products, topics, and verified stores';

  @override
  String get searchDiscoverHint => 'Search products, businesses or brands...';

  @override
  String get popularTopics => 'Popular Topics';

  @override
  String get topicTrending => 'Trending';

  @override
  String get topicTechnology => 'Technology';

  @override
  String get topicDesign => 'Design';

  @override
  String get topicBusiness => 'Business';

  @override
  String get topicCommunity => 'Community';

  @override
  String get topicLifestyle => 'Lifestyle';

  @override
  String get topRatedTechDeals => 'Top Rated Tech Deals';

  @override
  String get topRatedTechDealsSubtitle =>
      'Exclusive discounts on verified hardware & gadgets';

  @override
  String get verifiedLocalBusinesses => 'Verified Local Businesses';

  @override
  String get verifiedLocalBusinessesSubtitle =>
      'Discover top merchants and trusted suppliers in Kabul';

  @override
  String get trendingBrandCollections => 'Trending Brand Collections';

  @override
  String get trendingBrandCollectionsSubtitle =>
      'Official stores and certified authentic brand outlets';

  @override
  String get tagFeatured => 'FEATURED';

  @override
  String get tagTopStores => 'TOP STORES';

  @override
  String get tagAuthentic => 'AUTHENTIC';

  @override
  String get markRead => 'Mark read';

  @override
  String get allNotificationsMarkedRead => 'All notifications marked as read';

  @override
  String get filterAll => 'All';

  @override
  String get filterOrders => 'Orders';

  @override
  String get filterPromos => 'Promos';

  @override
  String get filterSecurity => 'Security';

  @override
  String noNotificationsInFilter(String filter) {
    return 'No notifications in $filter';
  }

  @override
  String get clearAll => 'Clear All';

  @override
  String get clearedCartSuccess => 'Cleared all items from cart';

  @override
  String get cartEmptyTitle => 'Your cart is currently empty';

  @override
  String get cartEmptySubtitle =>
      'Tap the cart icon on any product to add it here.';

  @override
  String subtotal(int count) {
    return 'Subtotal ($count items):';
  }

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String itemCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get signInTitle => 'Sign In';

  @override
  String get createAccountTitle => 'Create Account';

  @override
  String get welcomeToLayatanahi => 'Welcome to Layatanahi';

  @override
  String get joinLayatanahi => 'Join Layatanahi';

  @override
  String get signInSubtitle =>
      'Sign in with your email and password to access your account';

  @override
  String get registerSubtitle =>
      'Fill in the details below to register a new account';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email Address';

  @override
  String get phone => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get signInWithPasskey => 'Sign In with Passkey';

  @override
  String get passkeyDialogMessage =>
      'Verifying your biometric credential (Fingerprint / Face ID)...';

  @override
  String get verifyAndContinue => 'Verify & Continue';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get reqFirstName => 'Please enter first name';

  @override
  String get reqLastName => 'Please enter last name';

  @override
  String get reqUsername => 'Please enter username';

  @override
  String get reqEmail => 'Please enter email';

  @override
  String get reqValidEmail => 'Please enter valid email';

  @override
  String get reqPhone => 'Please enter phone number';

  @override
  String get reqPassword => 'Please enter password';

  @override
  String get reqPasswordLength => 'Password must be at least 6 characters';

  @override
  String get reqConfirmPassword => 'Please confirm password';

  @override
  String get reqPasswordMatch => 'Passwords do not match';

  @override
  String get changeAndCropPhoto => 'Change & Crop Photo';

  @override
  String get profilePhotoOptions => 'Profile Photo Options';

  @override
  String get choosePhotoAndCrop => 'Choose Photo & Open Crop View';

  @override
  String get choosePhotoAndCropSubtitle =>
      'Pan, zoom, and crop non-square photo into square';

  @override
  String get usePresetAvatar => 'Use Preset Avatar';

  @override
  String get usePresetAvatarSubtitle => 'Select a clean graphic avatar';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get profileUpdatedSuccess => 'Profile updated successfully!';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get cropAndRotatePhoto => 'Crop & Rotate Photo';

  @override
  String get rotate => 'Rotate';

  @override
  String get reset => 'Reset';

  @override
  String get done => 'Done';

  @override
  String get profileInfoSubtitle => 'Name, username, phone, email & photo';

  @override
  String get profileGuestSubtitle => 'Sign in or register to edit profile';

  @override
  String get ordersSubtitle => 'Track active, completed & cancelled orders';

  @override
  String get paymentsSubtitle => 'Saved cards, wallet & billing receipts';

  @override
  String get shipmentSubtitle => 'Delivery addresses & shipping preferences';

  @override
  String get settingsSubtitle => 'Theme, language, security & privacy';

  @override
  String get notificationsSubtitle => 'Push notifications, alerts, and sounds';

  @override
  String get helpSubtitle => 'FAQs, contact us, and privacy policy';

  @override
  String get switchGuestMode => 'Switch to Guest Mode';

  @override
  String get simulateGuest => 'Simulate guest experience';

  @override
  String get signInToSync => 'Sign in to sync your profile';

  @override
  String get tapPhotoToSignIn => 'Tap photo to Sign In or Register';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get addedToCart => 'Added to Cart';

  @override
  String get profileInfo => 'Profile Info';

  @override
  String get orderHistoryMessage =>
      'Your order history and tracking details will appear here.';

  @override
  String get paymentsMessage =>
      'Saved payment methods, transaction receipts, and cards will be managed here.';

  @override
  String get shipmentMessage =>
      'Delivery addresses and shipment tracking preferences will be configured here.';

  @override
  String get notificationsMessage =>
      'Notification preferences and alert sounds will be customized here.';

  @override
  String get switchedToGuestToast =>
      'Switched to Guest Mode. Tap avatar to sign in!';

  @override
  String get viewProduct => 'View Product';

  @override
  String get saleTag => 'SALE';

  @override
  String get priceLabel => 'Price';

  @override
  String modelLabel(String model) {
    return 'Model: $model';
  }

  @override
  String get featuredProducts => 'Featured Products';

  @override
  String get trendingItems => 'Trending Items';

  @override
  String get viewAll => 'View All';

  @override
  String get visit => 'Visit';

  @override
  String get follow => 'Follow';

  @override
  String get discoverTabsSubtitle =>
      'Swipe left or right across tabs to discover Categories, Businesses, and Brands.';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get notificationSettingsSubtitle =>
      'Alerts, sound, vibration & banners';

  @override
  String get allowNotifications => 'Allow Notifications';

  @override
  String get allowNotificationsSubtitle =>
      'Enable or mute all notifications from Layatanahi';

  @override
  String get systemCoordination => 'System Coordination';

  @override
  String get systemNotificationSettings => 'Device System Settings';

  @override
  String get systemSettingsDescription =>
      'Manage system channels, lock screen privacy, and OS permissions in your device settings.';

  @override
  String get openDeviceSettings => 'Open Device Settings';

  @override
  String get systemStatusAllowed => 'System Permissions: Allowed';

  @override
  String get systemStatusBlocked => 'System Permissions: Restricted in OS';

  @override
  String get sendTestNotification => 'Send Test Alert';

  @override
  String get testNotificationSent => 'Test alert preview triggered!';

  @override
  String get testNotificationTitle => 'Layatanahi Alert Preview';

  @override
  String get testNotificationBody =>
      'Your notification settings are active: sound, vibration, and banner configured.';

  @override
  String get alertDeliveryAndBanners => 'Alert Delivery & Banners';

  @override
  String get inAppBanners => 'In-App Floating Banners';

  @override
  String get inAppBannersSubtitle =>
      'Show banner at the top of the screen when an alert arrives';

  @override
  String get bannerStyle => 'Banner Style';

  @override
  String get bannerStyleFloating => 'Floating';

  @override
  String get bannerStyleCompact => 'Compact';

  @override
  String get bannerStyleModal => 'Modal';

  @override
  String get lockScreenVisibility => 'Lock Screen Visibility';

  @override
  String get lockScreenFull => 'Show All';

  @override
  String get lockScreenSensitive => 'Hide Sensitive';

  @override
  String get lockScreenNone => 'Don\'t Show';

  @override
  String get badgesAndDots => 'Badges & Unread Dots';

  @override
  String get badgesAndDotsSubtitle =>
      'Display unread indicator on app icon and navigation bar';

  @override
  String get soundAndAudio => 'Sound & Audio';

  @override
  String get notificationSound => 'Notification Sound';

  @override
  String get notificationSoundSubtitle =>
      'Play chime or tone when receiving alerts';

  @override
  String get soundTone => 'Sound Tone';

  @override
  String get soundToneDefault => 'System Default';

  @override
  String get soundToneCrystal => 'Crystal';

  @override
  String get soundToneBell => 'Soft Bell';

  @override
  String get soundToneChime => 'Chime';

  @override
  String get soundToneSubdued => 'Subdued';

  @override
  String get vibrationAndHaptics => 'Vibration & Haptics';

  @override
  String get vibrateOnAlert => 'Vibrate on Alert';

  @override
  String get vibrateOnAlertSubtitle => 'Feel vibration when alerts arrive';

  @override
  String get vibrationPattern => 'Vibration Pattern';

  @override
  String get patternStandard => 'Standard';

  @override
  String get patternShortPulse => 'Short Pulse';

  @override
  String get patternDoublePulse => 'Double Pulse';

  @override
  String get patternHeartbeat => 'Heartbeat';

  @override
  String get notificationCategories => 'Notification Categories';

  @override
  String get categoryOrders => 'Orders & Delivery Updates';

  @override
  String get categoryOrdersSubtitle =>
      'Shipping progress, delivery tracking & courier updates';

  @override
  String get categoryPromos => 'Promotions & Discounts';

  @override
  String get categoryPromosSubtitle =>
      'Flash sales, coupon vouchers & seasonal deals';

  @override
  String get categorySecurity => 'Security & Account Alerts';

  @override
  String get categorySecuritySubtitle =>
      'Login attempts, password changes & passkey updates';

  @override
  String get categoryNews => 'Platform Announcements';

  @override
  String get categoryNewsSubtitle =>
      'New features, policy updates & merchant additions';

  @override
  String get categoryChat => 'Messages & Support';

  @override
  String get categoryChatSubtitle =>
      'Customer service replies & merchant direct messages';

  @override
  String get quietHours => 'Quiet Hours (Do Not Disturb)';

  @override
  String get quietHoursSubtitle =>
      'Silence alerts and banners during scheduled sleeping hours';

  @override
  String quietHoursActiveNotice(String start, String end) {
    return 'Alerts between $start and $end will be delivered silently';
  }

  @override
  String get startTime => 'Start Time';

  @override
  String get endTime => 'End Time';

  @override
  String get resetToDefault => 'Reset to Defaults';

  @override
  String get resetDefaultsSuccess => 'Notification settings reset to defaults';

  @override
  String get view => 'View';

  @override
  String get branches => 'Branches';

  @override
  String get branchLocations => 'Branches & Locations';

  @override
  String get contactInformation => 'Contact & Information';

  @override
  String get website => 'Website';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get activeStockProducts => 'Active Stock Products';

  @override
  String get country => 'Country';

  @override
  String originCountry(String country) {
    return 'Origin: $country';
  }

  @override
  String officialWebsite(String website) {
    return 'Official Website: $website';
  }

  @override
  String get visitWebsite => 'Visit Website';

  @override
  String get noProductsForBusiness =>
      'No products currently available for this business';

  @override
  String get noProductsForBrand =>
      'No products currently available for this brand';

  @override
  String get branchDetails => 'Branch Details';

  @override
  String get viewBranch => 'View Branch';

  @override
  String get callPhone => 'Call Phone';

  @override
  String get chatWhatsApp => 'WhatsApp Chat';

  @override
  String get openInBrowser => 'Open in Browser';

  @override
  String get browserPreview => 'Web Preview';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get linkCopied => 'Link copied to clipboard';

  @override
  String get phoneCopied => 'Phone number copied to clipboard';

  @override
  String get whatsAppCopied => 'WhatsApp number copied to clipboard';

  @override
  String get addressCopied => 'Address copied to clipboard';

  @override
  String get copyAddress => 'Copy Address';

  @override
  String get workingHours => 'Working Hours';

  @override
  String get branchProducts => 'Branch Products';

  @override
  String get noProductsForBranch =>
      'No products currently available at this branch';

  @override
  String get openNow => 'Open Now';

  @override
  String get closed => 'Closed';

  @override
  String get servicesAndAmenities => 'Services & Amenities';

  @override
  String get secureConnection => 'Secure 256-bit Encrypted Connection';

  @override
  String get verifiedDomain => 'Verified Official Domain';

  @override
  String get openInSystemBrowser => 'Open in System Browser';

  @override
  String get twoFactorAuthentication => 'Two-Factor Authentication';

  @override
  String get twoFactorSubtitle =>
      'Protect your account with an extra verification step';

  @override
  String get mfaSettings => 'Multi-Factor Authentication (MFA)';

  @override
  String get twoFactorStatusActive => 'Two-factor authentication is enabled';

  @override
  String get twoFactorStatusInactive =>
      'Two-factor authentication is not enabled';

  @override
  String get authenticatorApp => 'Authenticator App (TOTP)';

  @override
  String get authenticatorAppDesc =>
      'Use Google Authenticator, 1Password, or Authy';

  @override
  String get emailOtp => 'Email Verification Codes';

  @override
  String get emailOtpDesc => 'Receive one-time security codes via email';

  @override
  String get recoveryCodes => 'Recovery Codes';

  @override
  String get recoveryCodesDesc =>
      'Emergency backup codes if you lose access to your device';

  @override
  String get disableTwoFactor => 'Disable Two-Factor Authentication';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changePasswordSubtitle => 'Update your account password';

  @override
  String get activeDevices => 'Active Devices & Sessions';

  @override
  String get activeDevicesSubtitle =>
      'Manage devices currently logged into your account';

  @override
  String get revokeAllOtherSessions => 'Log Out All Other Devices';

  @override
  String get accountSection => 'Account';

  @override
  String get signInOrRegister => 'Sign In / Create Account';

  @override
  String get signInOrRegisterSubtitle =>
      'Sign in to place orders and sync your profile';

  @override
  String get signOutSubtitle => 'Sign out of your account on this device';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'You will need to sign in again to access your orders, payments and messages.';

  @override
  String get signedOutToast => 'You have been signed out.';

  @override
  String get signInRequiredToast =>
      'Please sign in or create an account to continue.';

  @override
  String get suggestStrongPassword => 'Suggest a strong password';

  @override
  String get strongPasswordGenerated =>
      'Strong password generated. Let your password manager save it.';

  @override
  String get ordersPageSubtitle =>
      'View, pay or cancel orders and track your deliveries';

  @override
  String get ordersTabOrders => 'Orders';

  @override
  String get ordersTabDelivery => 'Delivery Tracking';

  @override
  String get refreshOrders => 'Refresh orders';

  @override
  String get refreshPayments => 'Refresh payments';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusProcessed => 'Processed';

  @override
  String get statusShipped => 'Shipped';

  @override
  String get statusInTransit => 'In Transit';

  @override
  String get statusOutForDelivery => 'Out for Delivery';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get paymentStatusPaid => 'PAID';

  @override
  String get paymentStatusUnpaid => 'UNPAID';

  @override
  String get paymentStatusPending => 'PENDING';

  @override
  String get paymentStatusPartial => 'PARTIAL';

  @override
  String get paymentStatusRefunded => 'REFUNDED';

  @override
  String get paymentStatusFailed => 'FAILED';

  @override
  String get filterPaid => 'Paid';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterPartial => 'Partial';

  @override
  String get filterRefunded => 'Refunded';

  @override
  String get filterFailed => 'Failed';

  @override
  String get orderNumberLabel => 'Order #';

  @override
  String get invoiceNumberLabel => 'Invoice #';

  @override
  String get trackingNumberLabel => 'Tracking #';

  @override
  String get shipmentMethodLabel => 'Shipment Method';

  @override
  String get deliveryStateLabel => 'Delivery State';

  @override
  String get currentPositionLabel => 'Current Position';

  @override
  String get sellerLabel => 'Seller';

  @override
  String get totalLabel => 'Total:';

  @override
  String get totalAmountLabel => 'Total Amount';

  @override
  String get grandTotalLabel => 'Grand Total';

  @override
  String get amountPaidLabel => 'Amount Paid';

  @override
  String get balanceDueLabel => 'Balance Due';

  @override
  String orderedItemsCount(int count) {
    return 'Ordered Items ($count)';
  }

  @override
  String get deliveryAddressLabel => 'Delivery Address';

  @override
  String get paymentMethodLabel => 'Payment Method';

  @override
  String get paymentStatusLabel => 'Payment Status';

  @override
  String get orderStatusLabel => 'Order Status';

  @override
  String get orderReferenceLabel => 'Order Reference';

  @override
  String get businessNameLabel => 'Business Name';

  @override
  String get branchLabel => 'Branch';

  @override
  String get purchaseDescriptionLabel => 'Purchase Description';

  @override
  String get dateTimeLabel => 'Date & Time';

  @override
  String get receiptIdLabel => 'Receipt ID';

  @override
  String get paymentsHistoryLabel => 'Payments History';

  @override
  String get details => 'Details';

  @override
  String get viewDetails => 'View Details';

  @override
  String get closeDetails => 'Close Details';

  @override
  String get cancelOrder => 'Cancel Order';

  @override
  String get cancelOrderTitle => 'Cancel Order?';

  @override
  String cancelOrderConfirmMessage(String orderNumber) {
    return 'Are you sure you want to cancel order $orderNumber? If the order is still pending, this action will cancel it.';
  }

  @override
  String get confirmCancelOrder => 'Yes, Cancel Order';

  @override
  String get keepOrder => 'Keep Order';

  @override
  String get orderCancelledSuccess => 'Order cancelled successfully.';

  @override
  String get orderCancelNotAllowed => 'This order can no longer be cancelled.';

  @override
  String get trackOrder => 'Track Order';

  @override
  String get deliveryTracking => 'Delivery Tracking';

  @override
  String get trackingTimeline => 'Tracking Timeline';

  @override
  String get noTrackingUpdates => 'No tracking updates available yet.';

  @override
  String get notAssignedYet => 'Not assigned yet';

  @override
  String get pay => 'Pay';

  @override
  String get payWithHesabPay => 'Pay with HesabPay';

  @override
  String get renewAndPay => 'Renew & Pay';

  @override
  String get renewLink => 'Renew Link';

  @override
  String get checkStatus => 'Check Status';

  @override
  String get hesabPaySecureCheckout => 'HesabPay Secure Checkout';

  @override
  String get paymentSessionStarted => 'Opening HesabPay checkout session...';

  @override
  String get paymentSessionFailed =>
      'Could not start HesabPay payment session.';

  @override
  String get verifyingPayment => 'Verifying payment with HesabPay...';

  @override
  String get paymentConfirmedPaid => 'Payment confirmed! Order marked as Paid.';

  @override
  String get paymentStillPending => 'Payment still pending / unpaid.';

  @override
  String get paymentLinkExpired => 'Payment link expired (30 min limit)';

  @override
  String paymentExpiresIn(String time) {
    return 'Expires in: $time (30 min max)';
  }

  @override
  String get expiredLabel => 'Expired';

  @override
  String get paymentReceipt => 'Payment Receipt';

  @override
  String get closeReceipt => 'Close Receipt';

  @override
  String get totalPaidLabel => 'Total Paid';

  @override
  String get transactionsLabel => 'Transactions';

  @override
  String get paymentsPageSubtitle =>
      'Transaction history, payment statuses & billing receipts';

  @override
  String get loadingOrdersFromServer => 'Loading your orders from server...';

  @override
  String get loadingPaymentsFromServer =>
      'Loading your payments from server...';

  @override
  String noOrdersFound(String filter) {
    return 'No $filter orders found';
  }

  @override
  String noPaymentsFound(String filter) {
    return 'No $filter payments found';
  }

  @override
  String get pullDownToRefresh => 'Pull down to refresh or check back later.';

  @override
  String get searchDeliveriesHint => 'Search order #, tracking #, seller...';

  @override
  String get searchPaymentsHint => 'Search invoice #, order #, reference...';

  @override
  String get loadMore => 'Load More';

  @override
  String get loadingMore => 'Loading more...';

  @override
  String paginationSummary(int current, int last, int total) {
    return 'Page $current of $last ($total total)';
  }

  @override
  String get pagesCustomerChatbotModeAsk => 'Ask';

  @override
  String get pagesCustomerChatbotModeAgent => 'Agent';

  @override
  String get pagesCustomerChatbotModeAskDescription =>
      'Ask from docs or web (read-only)';

  @override
  String get pagesCustomerChatbotModeAgentDescription =>
      'Full AI assistant with product search';

  @override
  String get pagesCustomerChatbotAskModePlaceholder =>
      'Ask from docs or web (read-only)...';

  @override
  String get pagesCustomerChatbotSourcesLabel => 'Sources';

  @override
  String get pagesCustomerChatbotDocsSource => 'Docs';

  @override
  String get pagesCustomerChatbotWebSource => 'Web';

  @override
  String get sales15dayView => '15 Days Sales';

  @override
  String get actionsBack => 'Back';

  @override
  String get actionsCancel => 'Cancel';

  @override
  String get actionsClose => 'Close';

  @override
  String get actionsConfirmDelete => 'Yes, Delete';

  @override
  String get actionsCopy => 'Copy';

  @override
  String get actionsDelete => 'Delete';

  @override
  String get actionsEdit => 'Edit';

  @override
  String get actionsRemove => 'Remove';

  @override
  String get actionsResendCode => 'Resend Code';

  @override
  String get actionsSave => 'Save';

  @override
  String get actionsSaveChanges => 'Save Changes';

  @override
  String get actionsSaving => 'Saving...';

  @override
  String get actionsSendCode => 'Send Code';

  @override
  String get actionsVerify => 'Verify';

  @override
  String get actionsWarning => 'Warning';

  @override
  String get amount => 'Amount';

  @override
  String get commonComingSoonDays => 'days';

  @override
  String get commonComingSoonDescription =>
      'Get ready for an extraordinary experience!';

  @override
  String get commonComingSoonFa => 'Coming soon...';

  @override
  String get commonComingSoonHours => 'hrs';

  @override
  String get commonComingSoonMinutes => 'mins';

  @override
  String get commonComingSoonSeconds => 'secs';

  @override
  String get commonComingSoonTitle => 'Coming Soon';

  @override
  String get commonFormErrorsTitle => 'Please fix the following before saving:';

  @override
  String get commonNa => 'N/A';

  @override
  String get commonNotification => 'Notification';

  @override
  String get commonUnsavedChangesConfirm => 'Discard changes';

  @override
  String get commonUnsavedChangesMessage =>
      'You have edits that were not saved yet. Leave this page and lose them?';

  @override
  String get commonUnsavedChangesTitle => 'Discard unsaved changes?';

  @override
  String get componentsCartConfirmAddToCartCancelButton => 'Cancel';

  @override
  String get componentsCartConfirmAddToCartConfirmButton => 'Confirm';

  @override
  String get componentsCartConfirmAddToCartMessage =>
      'Are you sure you want to add this item to your cart?';

  @override
  String get componentsCartConfirmAddToCartTitle => 'Confirm Add to Cart';

  @override
  String get componentsFeaturedSliderAriaLabel => 'Featured promotions';

  @override
  String componentsFeaturedSliderDotLabel(String index) {
    return 'Show promotion $index';
  }

  @override
  String get componentsFeaturedSliderViewProduct => 'View product';

  @override
  String get componentsIdentityCardVerifiedBadgeLabel => 'Verified business';

  @override
  String get componentsIdentityCardVerifiedModalCloseButton => 'Close';

  @override
  String componentsIdentityCardVerifiedModalMessage(String date) {
    return 'This business has been verified since $date.';
  }

  @override
  String get componentsIdentityCardVerifiedModalTitle => 'Verified business';

  @override
  String get componentsIdentityCardVerifiedModalUnknownDate =>
      'an unknown date';

  @override
  String get componentsMediaImageChange => 'Change';

  @override
  String get componentsMediaImageRemove => 'Remove image';

  @override
  String get componentsMediaImageRemoveConfirmButton => 'Remove';

  @override
  String get componentsMediaImageRemoveConfirmMessage =>
      'This will remove the current image.';

  @override
  String get componentsMediaImageRemoveConfirmTitle => 'Remove image?';

  @override
  String get componentsMediaImageSaveFailed =>
      'Failed to save. Please try again.';

  @override
  String get componentsMediaImageUploadFailed =>
      'Upload failed. Please try again.';

  @override
  String get componentsMediaImageUploading => 'Uploading...';

  @override
  String get componentsNotificationsAdded => 'added';

  @override
  String get componentsNotificationsDelete => 'Delete';

  @override
  String get componentsNotificationsDeleteAllRead =>
      'Delete all read notifications';

  @override
  String get componentsNotificationsDeleted => 'deleted';

  @override
  String get componentsNotificationsEmpty => 'No notifications yet.';

  @override
  String get componentsNotificationsLoading => 'Loading...';

  @override
  String get componentsNotificationsLoadingMore => 'Loading more...';

  @override
  String get componentsNotificationsMarkAllRead => 'Mark all as read';

  @override
  String get componentsNotificationsNotifications => 'Notifications';

  @override
  String get componentsNotificationsReturned => 'returned';

  @override
  String get componentsNotificationsSectionsOrder => 'Order';

  @override
  String componentsNotificationsTypesOrderCreatedBody(
    String fromBranch,
    String amount,
    String currencyCode,
  ) {
    return 'From $fromBranch around $amount $currencyCode';
  }

  @override
  String get componentsNotificationsTypesOrderCreatedTitle => 'New Order';

  @override
  String get componentsNotificationsUpdating => 'updating...';

  @override
  String get componentsPhotoBrowseAuthRequired =>
      'Authentication required. Please log in.';

  @override
  String get componentsPhotoBrowseDelete => 'Delete';

  @override
  String get componentsPhotoBrowseDragAndDrop => 'Drag and drop';

  @override
  String get componentsPhotoBrowseFileTypes =>
      'PNG, JPG, GIF up to 200KB / Photo';

  @override
  String get componentsPhotoBrowseOrBrowse => 'or browse';

  @override
  String get componentsPhotoBrowsePermissionDenied =>
      'You do not have permission to change this image.';

  @override
  String get componentsPhotoBrowseSessionExpired =>
      'Session expired. Refreshing page...';

  @override
  String get componentsPhotoBrowseToUpload => 'to upload';

  @override
  String get componentsPhotoBrowseUnsupportedFileType =>
      'The uploaded file type is not supported.';

  @override
  String get componentsPhotoBrowseUploadFailed => 'Upload failed';

  @override
  String get componentsPhotoBrowseUploading => 'Uploading...';

  @override
  String get componentsShareCopied => 'Link copied';

  @override
  String get componentsShareCopyLink => 'Copy this link';

  @override
  String get componentsShareLabel => 'Share';

  @override
  String get componentsSidebarHide => 'Hide';

  @override
  String get componentsTabsMore => 'More';

  @override
  String get customerAboutAboutPlatform =>
      'This is an advanced e-commerce platform designed to meet the business needs of merchants and customers across Afghanistan. The website offers extensive, user-friendly features to simplify and expedite the buying and selling process for shops and merchants. Through this platform, merchants can showcase their products online, communicate with customers, and conduct secure transactions. This website represents a significant step in developing e-commerce in Afghanistan and will greatly contribute to the country\'s economic growth. Additionally, the platform is tailored to the specific needs of the Afghan market.';

  @override
  String get customerAboutBackToSales => 'Back to Sales';

  @override
  String get customerAboutDownloadAppDownloadOn => 'Download on';

  @override
  String get customerAboutDownloadAppGetOn => 'Get on';

  @override
  String get customerAboutDownloadAppUseAnywhere => 'Use anywhere';

  @override
  String get customerAboutDownloadAppUseAnywhereNote =>
      'Enjoy seamless use of the Layatanahi app on your mobile device.';

  @override
  String get customerAboutEmailDescription =>
      'Subscribe to receive the latest news, updates, and developments across various fields.';

  @override
  String get customerAboutEmailTitle => 'Subscribe';

  @override
  String get customerAboutPrivacyNote =>
      'To learn more about your information. Please read our privacy policy ';

  @override
  String get customerAboutRead => 'Read';

  @override
  String get customerAboutSubscribe => 'Subscribe';

  @override
  String get customerAboutTableOrderedQuantity => 'Quantity';

  @override
  String get customerAboutTableProductName => 'Product';

  @override
  String get customerAboutTableSku => 'Model';

  @override
  String get customerAboutTableTotalPrice => 'Total';

  @override
  String get customerAboutTableUnitPrice => 'Price';

  @override
  String get customerAboutTargetPlatform =>
      'By creating a secure and efficient business environment, we aim to provide new opportunities for merchants and sellers nationwide and facilitate access to larger markets. With this website, commerce in Afghanistan enters a new phase where speed, security, and ease are prioritized.';

  @override
  String get customerAboutViewBranchLabel => 'Branch:';

  @override
  String get customerAboutViewCurrencyLabel => 'Currency:';

  @override
  String get customerAboutViewCustomerContactLabel => 'Customer Contact:';

  @override
  String get customerAboutViewCustomerInfo => 'Customer Info';

  @override
  String get customerAboutViewCustomerInvoice => 'Customer Sale Invoice';

  @override
  String get customerAboutViewCustomerLabel => 'Customer:';

  @override
  String get customerAboutViewCustomerSale => 'Customer Sale';

  @override
  String get customerAboutViewDateLabel => 'Date:';

  @override
  String get customerAboutViewExternalLabel => 'External';

  @override
  String get customerAboutViewGrandTotalLabel => 'Grand Total:';

  @override
  String get customerAboutViewInternalInvoice => 'Internal Sale Invoice';

  @override
  String get customerAboutViewInternalLabel => 'Internal';

  @override
  String get customerAboutViewInternalSale => 'Internal Sale';

  @override
  String get customerAboutViewInvoiceNumberLabel => 'Invoice #:';

  @override
  String get customerAboutViewInvoiceTypeLabel => 'Invoice Type:';

  @override
  String get customerAboutViewIssuingBranchLabel => 'Issuing Branch:';

  @override
  String get customerAboutViewNa => 'N/A';

  @override
  String get customerAboutViewNotFound => 'Sale Not Found';

  @override
  String get customerAboutViewNotFoundMessage =>
      'The sale you are looking for does not exist or was deleted or you don\'t have permission to access it.';

  @override
  String get customerAboutViewPaymentInfo => 'Payment Info';

  @override
  String get customerAboutViewReceivingBranchInfo => 'Receiving Branch Info';

  @override
  String get customerAboutViewReceivingBranchLabel => 'Receiving Branch:';

  @override
  String get customerAboutViewSaleIdLabel => 'Sale ID:';

  @override
  String get customerAboutViewSaleInfo => 'Sale Info';

  @override
  String get customerAboutViewStatusLabel => 'Status:';

  @override
  String get customerAboutViewSubTotalLabel => 'Sub Total:';

  @override
  String get customerAboutViewTaxLabel => 'Tax:';

  @override
  String get customerAboutViewTitle => 'View Sale';

  @override
  String get customerAboutViewTotalAmountLabel => 'Total Amount:';

  @override
  String get customerAboutWhatIs => 'What is it?';

  @override
  String get customerAboutWhyCreated => 'Why was it created?';

  @override
  String get customerComingSoon => 'Coming soon...';

  @override
  String get customerContactDescription =>
      'Our contact page serves as a bridge between users, sellers, and the support team, designed to make communication simpler and more effective. Through this page, you can share your questions, suggestions, or concerns with us. We are always ready to address your needs and provide you with a better experience. This page reflects our commitment to transparency and improving e-commerce in Afghanistan. For any questions or suggestions, our support team is ready to assist.';

  @override
  String get customerContactFormDescription =>
      'Fill out this form to contact our support team';

  @override
  String get customerContactWhy => 'Why?';

  @override
  String get customerGoToLoginPage => 'Go to login page';

  @override
  String get customerProfile => 'Your Profile';

  @override
  String get customerSearchPlaceholder => 'Search';

  @override
  String get customerWelcome => 'Welcome, Customer!';

  @override
  String get customerList => 'Customers';

  @override
  String get customerNavAbout => 'About Us';

  @override
  String get customerNavBackToTop => 'Back to top';

  @override
  String get customerNavContact => 'Contact Us';

  @override
  String get customerNavDiscover => 'Discover';

  @override
  String get customerNavGoToBusiness => 'Go to Business';

  @override
  String get customerNavGoToCart => 'Go to Cart';

  @override
  String get customerNavGoToLoginPage => 'Go to login page';

  @override
  String get customerNavHome => 'Home';

  @override
  String get customerNavLanguage => 'Language';

  @override
  String get customerNavLogin => 'Login';

  @override
  String get customerNavMarketplace => 'Marketplace';

  @override
  String get customerNavProducts => 'Products';

  @override
  String get dailyActivity => 'Daily User Activity';

  @override
  String get dailySales => 'Daily Sales Chart';

  @override
  String get dailySalesViews => 'Daily Sales views';

  @override
  String get dailyView => 'Daily Views';

  @override
  String get description =>
      'Explore a world of customizable products with beautiful designs and user-friendly experiences, crafted to enhance your shopping journey.';

  @override
  String get footerCompanyAbout => 'About Us';

  @override
  String get footerCompanyCompany => 'Company';

  @override
  String get footerCompanyJobs => 'Career Opportunities';

  @override
  String get footerCompanyJoinB2b => 'Join as a Supplier';

  @override
  String get footerCompanyJoinStore => 'Join as a Store';

  @override
  String get footerCopyright => '© 2026 ';

  @override
  String get footerHelpContact => 'Contact Us';

  @override
  String get footerHelpDari => 'Dari';

  @override
  String get footerHelpFaqs => 'FAQs';

  @override
  String get footerHelpHelp => 'Support';

  @override
  String get footerHelpLiveChat => 'Live Chat';

  @override
  String get footerLanguagesDari => 'Dari';

  @override
  String get footerLanguagesEnglish => 'English';

  @override
  String get footerLanguagesLanguages => 'Languages';

  @override
  String get footerLanguagesPashto => 'Pashto';

  @override
  String get footerLegalAccessibility => 'Accessibility';

  @override
  String get footerLegalLegal => 'Legal';

  @override
  String get footerLegalPrivacy => 'Privacy Policy';

  @override
  String get footerLegalReturns => 'Return Policy';

  @override
  String get footerLegalTerms => 'Terms of Service';

  @override
  String get footerServicesCompanyReview => 'Company Review';

  @override
  String get footerServicesECommerce => 'E-commerce';

  @override
  String get footerServicesOptimisations => 'Return Policy';

  @override
  String get footerServicesServices => 'Services';

  @override
  String get formCompany => 'Company';

  @override
  String get formEmail => 'Email';

  @override
  String get formErrPhoneRequired =>
      'Please enter a complete and valid phone number!';

  @override
  String get formErrRequired => 'Required!';

  @override
  String get formFirstname => 'First Name';

  @override
  String get formLastname => 'Last Name';

  @override
  String get formMessage => 'Message';

  @override
  String get formMessagesErrorsRequiredCompany => 'Company name is required.';

  @override
  String get formMessagesErrorsRequiredEmail => 'Email address is required.';

  @override
  String get formMessagesErrorsRequiredFirstname => 'First name is required.';

  @override
  String get formMessagesErrorsRequiredLastname => 'Last name is required.';

  @override
  String get formMessagesErrorsRequiredPhone => 'Phone number is required.';

  @override
  String get formPhone => 'Phone Number';

  @override
  String get formPrivacyNote =>
      'To learn more about your information, please read our privacy policy ';

  @override
  String get formRead => 'Read';

  @override
  String get formSend => 'Send';

  @override
  String get generalFinalTotal => 'Final Total';

  @override
  String get generalLoadingMore => 'Loading more...';

  @override
  String get generalTotal => 'Total';

  @override
  String get inventoryList => 'Inventory';

  @override
  String get layatanahi => 'Layatanahi';

  @override
  String get monthlyActivity => '30 Days User Activity';

  @override
  String get pagesAuth2faChallengeAppDesc =>
      'Please enter the 6-digit verification code from your authenticator app.';

  @override
  String get pagesAuth2faChallengeCodeLabel => 'Verification Code';

  @override
  String get pagesAuth2faChallengeEmailDesc =>
      'Please enter the 6-digit verification code sent to your email address.';

  @override
  String get pagesAuth2faChallengeRecoveryCodeLabel => 'Recovery Code';

  @override
  String get pagesAuth2faChallengeRecoveryDesc =>
      'Please enter one of your emergency recovery codes.';

  @override
  String get pagesAuth2faChallengeSelectMethod => 'Select Method';

  @override
  String get pagesAuth2faChallengeTitle => 'Two-Factor Verification';

  @override
  String get pagesAuth2faChallengeTrustDevice =>
      'Trust this device for 30 days';

  @override
  String get pagesAuth2faChallengeUseAuthCode => 'Use an authentication code';

  @override
  String get pagesAuth2faChallengeUseRecoveryCode => 'Use a recovery code';

  @override
  String get pagesAuthFieldsConfirmPassword => 'Confirm Password';

  @override
  String get pagesAuthFieldsEmail => 'Email';

  @override
  String get pagesAuthFieldsPassword => 'Password';

  @override
  String get pagesAuthForgotPasswordBackToLogin => 'Back to login';

  @override
  String get pagesAuthForgotPasswordEmailHelp =>
      'Enter the email address for your account.';

  @override
  String get pagesAuthForgotPasswordInstructions =>
      'Forgot your password? Enter your email address and we will send you a reset link.';

  @override
  String get pagesAuthForgotPasswordSendLink => 'Email Password Reset Link';

  @override
  String get pagesAuthForgotPasswordTitle => 'Forgot Password?';

  @override
  String get pagesAuthJoinUsToday => 'Join us today';

  @override
  String get pagesAuthLayoutBackToHome => 'Back to home';

  @override
  String get pagesAuthLoginAccountDeactivated =>
      'Your account has been deactivated. Please contact support for assistance.';

  @override
  String get pagesAuthLoginEmailHelp =>
      'Enter the email address associated with your account.';

  @override
  String get pagesAuthLoginFacebook => 'Facebook';

  @override
  String get pagesAuthLoginGoToLoginPage => 'Go to login page';

  @override
  String get pagesAuthLoginGoogle => 'Google';

  @override
  String get pagesAuthLoginInvalidCredentials => 'Invalid credentials!';

  @override
  String get pagesAuthLoginNotMember => 'Not a member yet?';

  @override
  String get pagesAuthLoginPasskey => 'Continue with Passkey';

  @override
  String get pagesAuthLoginPasskeyInvalid =>
      'The provided passkey is not recognized or is invalid.';

  @override
  String get pagesAuthLoginPasswordHelp => 'Enter your password to continue.';

  @override
  String get pagesAuthLoginProcessing => 'Signing in...';

  @override
  String get pagesAuthLoginSubmit => 'Sign In';

  @override
  String get pagesAuthLoginSuccess => 'You are employee';

  @override
  String get pagesAuthLoginTitle => 'Login';

  @override
  String get pagesAuthLoginWelcomeBack =>
      'Welcome back! Please sign in to continue.';

  @override
  String get pagesAuthLoginWrongCredentials =>
      'The provided credentials are incorrect.';

  @override
  String get pagesAuthLogout => 'Logout';

  @override
  String get pagesAuthOr => 'Or';

  @override
  String get pagesAuthRateLimit =>
      'Too many attempts. Please try again in 10 minutes.';

  @override
  String get pagesAuthRegisterAlreadyRegistered => 'Already have an account?';

  @override
  String get pagesAuthRegisterEmailHelp => 'Enter a valid email address.';

  @override
  String get pagesAuthRegisterFirstNameHelp => 'Enter your first name.';

  @override
  String get pagesAuthRegisterLastNameHelp => 'Enter your last name.';

  @override
  String get pagesAuthRegisterNameHelp =>
      'Use your real name as it appears on official documents.';

  @override
  String get pagesAuthRegisterPasswordConfirmationHelp =>
      'Re-enter your password to confirm it.';

  @override
  String get pagesAuthRegisterPasswordHelp =>
      'Use a strong password with at least 8 characters.';

  @override
  String get pagesAuthRegisterProcessing => 'Creating account...';

  @override
  String get pagesAuthRegisterSubmit => 'Register';

  @override
  String get pagesAuthRegisterTitle => 'Register';

  @override
  String get pagesAuthRegisterWelcome => 'Create your account to get started.';

  @override
  String get pagesAuthRememberMe => 'Remember me';

  @override
  String get pagesAuthResetPasswordEmailHelp =>
      'Please enter your account email.';

  @override
  String get pagesAuthResetPasswordPasswordHelp =>
      'Use at least 8 characters with one uppercase letter and one number.';

  @override
  String get pagesAuthResetPasswordProcessing => 'Resetting...';

  @override
  String get pagesAuthResetPasswordSubmit => 'Reset Password';

  @override
  String get pagesAuthResetPasswordSubtitle =>
      'Set a new password for your account.';

  @override
  String get pagesAuthResetPasswordTitle => 'Reset Password';

  @override
  String get pagesAuthSuccess => 'You are employee';

  @override
  String get pagesAuthVerifyEmailInstructions =>
      'Please verify your email address by clicking on the link we just emailed to you. If you didn\'t receive the email, we will gladly send you another.';

  @override
  String get pagesAuthVerifyEmailLogoutButton => 'Log Out';

  @override
  String get pagesAuthVerifyEmailResendButton => 'Resend Verification Email';

  @override
  String get pagesAuthVerifyEmailTitle => 'Verify Email';

  @override
  String get pagesAuthVerifyEmailVerificationLinkSent =>
      'A new verification link has been sent to the email address you provided during registration.';

  @override
  String get pagesCustomer2faChallengeAppDesc =>
      'Please enter the 6-digit verification code from your authenticator app.';

  @override
  String get pagesCustomer2faChallengeCodeLabel => 'Verification Code';

  @override
  String get pagesCustomer2faChallengeEmailDesc =>
      'Please enter the 6-digit verification code sent to your email address.';

  @override
  String get pagesCustomer2faChallengeRecoveryCodeLabel => 'Recovery Code';

  @override
  String get pagesCustomer2faChallengeRecoveryDesc =>
      'Please enter one of your emergency recovery codes.';

  @override
  String get pagesCustomer2faChallengeSelectMethod => 'Select Method';

  @override
  String get pagesCustomer2faChallengeTitle => 'Two-Factor Verification';

  @override
  String get pagesCustomer2faChallengeTrustDevice =>
      'Trust this device for 30 days';

  @override
  String get pagesCustomer2faChallengeUseAuthCode =>
      'Use an authentication code';

  @override
  String get pagesCustomer2faChallengeUseRecoveryCode => 'Use a recovery code';

  @override
  String get pagesCustomerAbout => 'About Us';

  @override
  String get pagesCustomerChatbotAiWorking => 'AI is working';

  @override
  String get pagesCustomerChatbotAskPlaceholder =>
      'Ask anything about products, brands or services...';

  @override
  String get pagesCustomerChatbotAssistantName =>
      'Layatanahi Shopping Assistant';

  @override
  String get pagesCustomerChatbotClearHistoryButton => 'Clear chat history';

  @override
  String get pagesCustomerChatbotClearHistoryConfirm =>
      'Are you sure you want to clear all chat history?';

  @override
  String get pagesCustomerChatbotCloseHistory => 'Close';

  @override
  String get pagesCustomerChatbotGenericError =>
      'Something went wrong. Please try again later.';

  @override
  String get pagesCustomerChatbotGreeting =>
      'Hello! I am your Layatanahi Shopping Assistant. How can I help you today?';

  @override
  String get pagesCustomerChatbotGuest => 'Guest';

  @override
  String get pagesCustomerChatbotHistory => 'History';

  @override
  String get pagesCustomerChatbotHistoryEarlier => 'Earlier';

  @override
  String get pagesCustomerChatbotHistoryPinned => 'Pinned';

  @override
  String get pagesCustomerChatbotHistoryToday => 'Today';

  @override
  String get pagesCustomerChatbotHistoryYesterday => 'Yesterday';

  @override
  String get pagesCustomerChatbotKeyboardHint =>
      'Enter to send · Shift+Enter for a new line';

  @override
  String get pagesCustomerChatbotListening => 'Listening...';

  @override
  String get pagesCustomerChatbotLiveActive => 'Live voice on';

  @override
  String get pagesCustomerChatbotLiveConnecting => 'Connecting live voice...';

  @override
  String get pagesCustomerChatbotLiveError => 'Live voice is unavailable.';

  @override
  String get pagesCustomerChatbotLiveLeave => 'Leave live voice';

  @override
  String get pagesCustomerChatbotLiveListening => 'Listening to you...';

  @override
  String get pagesCustomerChatbotLiveMode => 'Live voice';

  @override
  String get pagesCustomerChatbotLiveSpeaking => 'Speaking...';

  @override
  String get pagesCustomerChatbotLiveStarted => 'Live voice started';

  @override
  String get pagesCustomerChatbotLiveUnsupported =>
      'This browser does not support live voice.';

  @override
  String get pagesCustomerChatbotMessageCopied => 'Message copied to clipboard';

  @override
  String get pagesCustomerChatbotMicError => 'Could not access microphone';

  @override
  String get pagesCustomerChatbotMoveToEnd => 'Move to end';

  @override
  String get pagesCustomerChatbotMoveToStart => 'Move to start';

  @override
  String get pagesCustomerChatbotNewChat => 'New Chat';

  @override
  String get pagesCustomerChatbotNoHistory => 'No conversation history';

  @override
  String get pagesCustomerChatbotNoSearchResults => 'No matching chats';

  @override
  String get pagesCustomerChatbotOnlineStatus => 'Online & Ready to help';

  @override
  String get pagesCustomerChatbotPinChat => 'Pin chat';

  @override
  String get pagesCustomerChatbotProcessError =>
      'Sorry, I had trouble processing that.';

  @override
  String get pagesCustomerChatbotQuickBrowseBrands => 'Show me popular brands';

  @override
  String get pagesCustomerChatbotQuickCheckPrice =>
      'How much does the latest phone cost?';

  @override
  String get pagesCustomerChatbotQuickFindBusiness =>
      'Where is the nearest branch?';

  @override
  String get pagesCustomerChatbotQuickSearchProduct => 'Find a product';

  @override
  String get pagesCustomerChatbotRecentChats => 'Recent Chats';

  @override
  String get pagesCustomerChatbotRenameChat => 'Rename chat';

  @override
  String get pagesCustomerChatbotScrollToBottom => 'Scroll to latest';

  @override
  String get pagesCustomerChatbotSearchHistory => 'Search...';

  @override
  String get pagesCustomerChatbotSearchingProducts => 'Searching products...';

  @override
  String get pagesCustomerChatbotSeeAllOnDiscover => 'See all results';

  @override
  String get pagesCustomerChatbotSendMessage => 'Send';

  @override
  String get pagesCustomerChatbotStartVoice => 'Start voice command';

  @override
  String get pagesCustomerChatbotStopRecording => 'Stop recording';

  @override
  String get pagesCustomerChatbotSuggestedFollowups => 'Suggested';

  @override
  String get pagesCustomerChatbotThinking => 'Thinking...';

  @override
  String get pagesCustomerChatbotUnpinChat => 'Unpin chat';

  @override
  String get pagesCustomerChatbotUntitledChat => 'Untitled Chat';

  @override
  String get pagesCustomerChatbotVoiceMessage => 'Voice message';

  @override
  String get pagesCustomerChatbotWelcomeSubtitle =>
      'Ask me about a product, a brand, a category or a branch of any store on Layatanahi.';

  @override
  String get pagesCustomerChatbotWelcomeTitle =>
      'Find products, brands and stores';

  @override
  String get pagesCustomerCompanyJoinAdminDeptNotConfigured =>
      'Administration department is not configured.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployee =>
      'You are already registered as an employee and cannot create a new business join request.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployeeStore =>
      'You are already an employee in another business branch and cannot submit this request.';

  @override
  String get pagesCustomerCompanyJoinBranchNotFound =>
      'Branch not found for this request.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationLangRequired =>
      'Branch translation language is required.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationNotFound =>
      'Branch translation not found.';

  @override
  String get pagesCustomerCompanyJoinBranchUsernameTaken =>
      'The branch username is already taken.';

  @override
  String get pagesCustomerCompanyJoinBusinessNotFound =>
      'Business not found for this request.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationLangRequired =>
      'Business translation language is required.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationNotFound =>
      'Business translation not found.';

  @override
  String get pagesCustomerCompanyJoinCompleted => 'Completed';

  @override
  String get pagesCustomerCompanyJoinErrorMessage =>
      'Something went wrong while submitting your request. Please try again or contact support.';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplier =>
      'Business and main branches are the same';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplierDesc =>
      'Check this if your business and main branch details are the same. We will automatically create the main branch using your business details so you don\'t have to fill them.';

  @override
  String get pagesCustomerCompanyJoinNoEmployeeManager =>
      'No employee exists to assign as a temporary branch manager.';

  @override
  String get pagesCustomerCompanyJoinPhoneNumber => 'Phone Number';

  @override
  String get pagesCustomerCompanyJoinSectionUpdatedSuccess =>
      'Section updated successfully.';

  @override
  String get pagesCustomerCompanyJoinStep => 'Step';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetails => 'Branch Details';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetailsDesc =>
      'Configure your main branch details';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslations =>
      'Branch Translations';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslationsDesc =>
      'Add translations for your main branch';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetails => 'Business Details';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetailsDesc =>
      'Enter your business profile and information';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslations =>
      'Business Translations';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslationsDesc =>
      'Add translations for different languages';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmit => 'Review & Submit';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmitDesc =>
      'Accept terms and submit your application';

  @override
  String get pagesCustomerCompanyJoinSuccessMessage =>
      'Your business join request has been submitted and is waiting for support review. Please log in again later to check its status.';

  @override
  String get pagesCustomerContact => 'Contact Us';

  @override
  String get pagesCustomerDiscoverBranchListPageTitle => 'Branches';

  @override
  String get pagesCustomerDiscoverBranchListResourceName => 'Branches';

  @override
  String get pagesCustomerDiscoverBranchViewBrowseBranches => 'Browse Branches';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsAmount => 'Amount';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCategory => 'Category';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCustomer => 'Customer';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsDate => 'Date';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsInvoiceNumber =>
      'Invoice Number';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsRef => 'Ref';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsSource => 'Source';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsStatus => 'Status';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsTotal => 'Total';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsType => 'Type';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsAddress => 'Address';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsBranchCode => 'Branch Code';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsCity => 'City';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsEmail => 'Email';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsPhone => 'Phone';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsWebsite => 'Website';

  @override
  String get pagesCustomerDiscoverBranchViewIncomingPayments =>
      'Incoming Payments';

  @override
  String get pagesCustomerDiscoverBranchViewNoIncomingTransactions =>
      'No incoming transactions found';

  @override
  String get pagesCustomerDiscoverBranchViewNoOutgoingTransactions =>
      'No outgoing transactions found';

  @override
  String get pagesCustomerDiscoverBranchViewNoPurchases => 'No purchases found';

  @override
  String get pagesCustomerDiscoverBranchViewNoSales => 'No sales found';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundMessage =>
      'Sorry, this branch is not available right now.';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundTitle => 'Branch not found';

  @override
  String get pagesCustomerDiscoverBranchViewOutgoingPayments =>
      'Outgoing Payments';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsCall => 'Call';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsEmail => 'Email';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWebsite => 'Website';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWhatsapp =>
      'WhatsApp';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessProvidedBy =>
      'Provided by';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessViewProfile =>
      'View business profile';

  @override
  String get pagesCustomerDiscoverBranchViewTabsIntro => 'Intro';

  @override
  String get pagesCustomerDiscoverBranchViewTabsPurchases => 'Purchases';

  @override
  String get pagesCustomerDiscoverBranchViewTabsSales => 'Sales';

  @override
  String get pagesCustomerDiscoverBranchViewTabsTransactions => 'Transactions';

  @override
  String get pagesCustomerDiscoverBrandListCountry => 'Country';

  @override
  String get pagesCustomerDiscoverBrandListLoadingMore =>
      'Loading more brands...';

  @override
  String get pagesCustomerDiscoverBrandListPageDescription =>
      'Explore brands and discover products from trusted sellers.';

  @override
  String get pagesCustomerDiscoverBrandListPageTitle => 'Brands';

  @override
  String get pagesCustomerDiscoverBrandListViewProducts => 'View Products';

  @override
  String get pagesCustomerDiscoverBrandListWebsite => 'Website';

  @override
  String get pagesCustomerDiscoverBusinessListBranches => 'Branches';

  @override
  String get pagesCustomerDiscoverBusinessListBranchesError =>
      'Couldn\'t load branches.';

  @override
  String get pagesCustomerDiscoverBusinessListEmployee => 'Employee';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingBranches =>
      'Loading branches...';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingMore =>
      'Loading more businesses...';

  @override
  String get pagesCustomerDiscoverBusinessListNoBranches =>
      'No branches listed.';

  @override
  String get pagesCustomerDiscoverBusinessListNoBusinesses =>
      'No businesses found.';

  @override
  String get pagesCustomerDiscoverBusinessListPageDescription =>
      'Discover businesses, their branches, and products available from local sellers.';

  @override
  String get pagesCustomerDiscoverBusinessListPageTitle => 'Businesses';

  @override
  String get pagesCustomerDiscoverBusinessListRetry => 'Retry';

  @override
  String get pagesCustomerDiscoverBusinessListVerified => 'Verified business';

  @override
  String get pagesCustomerDiscoverBusinessListViewAllBranches =>
      'View all branches';

  @override
  String get pagesCustomerDiscoverBusinessListYourBusiness => 'Your business';

  @override
  String get pagesCustomerDiscoverBusinessViewContactCity => 'City';

  @override
  String get pagesCustomerDiscoverBusinessViewContactDistrict => 'District';

  @override
  String get pagesCustomerDiscoverBusinessViewContactEmailAddress =>
      'Email Address';

  @override
  String get pagesCustomerDiscoverBusinessViewContactHome => 'Home';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLiveContact =>
      'Live Contact';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLocation => 'Location';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhoneNumber =>
      'Phone Number';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhysicalAddress =>
      'Physical Address';

  @override
  String get pagesCustomerDiscoverBusinessViewContactProvince => 'Province';

  @override
  String get pagesCustomerDiscoverBusinessViewContactWebsite => 'Website';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsAboutUs => 'About Us';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessFullName =>
      'Business Full Name';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessName =>
      'Business Name';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsMission => 'Mission';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsStartDate => 'Start Date';

  @override
  String get pagesCustomerDiscoverBusinessViewMissionText =>
      'Our mission is to deliver exceptional [products/services] that add real value to our customers\' lives. We aim to grow with integrity, embrace innovation, and maintain a strong commitment to quality and customer satisfaction. By putting our customers first, we strive to build trust, create impact, and contribute positively to the community.';

  @override
  String get pagesCustomerDiscoverBusinessViewNoProducts =>
      'No products available.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsCall => 'Call';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsEmail => 'Email';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts =>
      'View all products';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewBranch =>
      'View branch';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWebsite =>
      'Website';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp =>
      'WhatsApp';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsAbout => 'About';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsBranches =>
      'Branches';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsContact =>
      'Contact';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions =>
      'Get in touch';

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusBranchesCount(
    String count,
  ) {
    return '$count branches';
  }

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusMemberSince(
    String date,
  ) {
    return 'Member since $date';
  }

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoBranches =>
      'No branches listed yet.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoDescription =>
      'This business has not added a description yet.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusUnverified =>
      'Unverified';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusVerified =>
      'Verified business';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsBranches => 'Branches';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsContact => 'Contact';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsIntro => 'Intro';

  @override
  String get pagesCustomerDiscoverBusinessViewUnnamedBranch => 'Unnamed Branch';

  @override
  String get pagesCustomerDiscoverCategoryListPageDescription =>
      'Browse product categories and find products from businesses and sellers.';

  @override
  String get pagesCustomerDiscoverCategoryListPageTitle => 'Categories';

  @override
  String get pagesCustomerDiscoverFallbacksBranch => 'Branch';

  @override
  String get pagesCustomerDiscoverFallbacksNoAddress => 'No address available';

  @override
  String get pagesCustomerDiscoverPageTitle => 'Discover';

  @override
  String pagesCustomerDiscoverProductBrandProductsCount(String count) {
    return '$count products from this brand';
  }

  @override
  String get pagesCustomerDiscoverProductBrandRemove => 'Remove brand filter';

  @override
  String get pagesCustomerDiscoverProductBrandViewWebsite => 'Visit website';

  @override
  String get pagesCustomerDiscoverProductFiltersApply => 'Apply filters';

  @override
  String get pagesCustomerDiscoverProductFiltersApplying => 'Applying...';

  @override
  String get pagesCustomerDiscoverProductFiltersClear => 'Clear filters';

  @override
  String get pagesCustomerDiscoverProductFiltersInStockOnly => 'In stock only';

  @override
  String get pagesCustomerDiscoverProductFiltersNewest => 'Newest';

  @override
  String get pagesCustomerDiscoverProductFiltersPrice => 'Price';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceHighLow =>
      'Price: High to Low';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceLowHigh =>
      'Price: Low to High';

  @override
  String get pagesCustomerDiscoverProductFiltersRelevance => 'Relevance';

  @override
  String pagesCustomerDiscoverProductFiltersResultsCount(String count) {
    return '$count products found';
  }

  @override
  String get pagesCustomerDiscoverProductFiltersSearch => 'Search';

  @override
  String get pagesCustomerDiscoverProductFiltersSort => 'Sort by';

  @override
  String get pagesCustomerDiscoverProductFiltersTitle => 'Filters';

  @override
  String get pagesCustomerDiscoverProductListLoadingMore =>
      'Loading more products...';

  @override
  String get pagesCustomerDiscoverProductListNoFilteredProducts =>
      'No products matched your filters. Here are some other products you may like.';

  @override
  String get pagesCustomerDiscoverProductListPageDescription =>
      'Discover products from local businesses and compare options from trusted sellers.';

  @override
  String get pagesCustomerDiscoverProductListPageTitle => 'Products';

  @override
  String get pagesCustomerDiscoverProductListSearchPlaceholder =>
      'Search products by name, sku, barcode, code...';

  @override
  String get pagesCustomerDiscoverProductListSimilarItems => 'Similar items';

  @override
  String get pagesCustomerDiscoverProductVariantBrand => 'Brand';

  @override
  String get pagesCustomerDiscoverProductVariantDescription => 'Description';

  @override
  String get pagesCustomerDiscoverProductVariantModel => 'Model';

  @override
  String get pagesCustomerDiscoverProductVariantOtherVariants =>
      'Other variants of this product';

  @override
  String pagesCustomerDiscoverProductVariantPageDescription(
    String product,
    String brand,
    String model,
  ) {
    return 'Explore details, attributes, reviews, and sellers for $product$brand$model.';
  }

  @override
  String get pagesCustomerDiscoverProductVariantSellers => 'Available Sellers';

  @override
  String get pagesCustomerDiscoverProductVariantSku => 'SKU';

  @override
  String get pagesCustomerDiscoverProductVariantUnavailable =>
      'This product is not currently available from any business, branch, or vendor.';

  @override
  String get pagesCustomerDiscoverProductVariantViewProduct => 'View product';

  @override
  String get pagesCustomerDiscoverProductViewGoToProducts => 'Go to Products';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundMessage =>
      'Sorry, the page you are looking for is not available right now. or might be deleted.';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundTitle =>
      'Product not found';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAddReview => 'Add Review';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary =>
      'AI-generated summary';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyMessage =>
      'Get started by creating a new review.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyTitle => 'No Reviews';

  @override
  String get pagesCustomerDiscoverProductViewReviewsLoadingMore =>
      'Loading more reviews...';

  @override
  String get pagesCustomerDiscoverProductViewReviewsMissingVariant =>
      'Product variant id is missing. Please reload the page and try again.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyLink =>
      'privacy policy';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyNote =>
      'Your privacy will be changed after review. Read our';

  @override
  String get pagesCustomerDiscoverProductViewReviewsScrollForMore =>
      'Scroll for more';

  @override
  String get pagesCustomerDiscoverProductViewReviewsSubtitle =>
      'Read reviews to learn more about this product.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsTitle => 'Reviews';

  @override
  String get pagesCustomerDiscoverProductViewReviewsViewMore => 'View more';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWriteLabel =>
      'Write your review';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWritePlaceholder =>
      'Write your review here...';

  @override
  String get pagesCustomerDiscoverPurchaseCartAfnSummary => 'AFN cart summary';

  @override
  String get pagesCustomerDiscoverPurchaseCartItems => 'items';

  @override
  String get pagesCustomerDiscoverPurchaseCartLineTotal => 'Line total';

  @override
  String get pagesCustomerDiscoverPurchaseCartOrderThisProduct =>
      'Order this product';

  @override
  String get pagesCustomerDiscoverPurchaseCartQuantity => 'Quantity';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton =>
      'Yes, remove';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage =>
      'This product will be removed from your cart.';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle =>
      'Remove this item?';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveItem => 'Remove from cart';

  @override
  String get pagesCustomerDiscoverPurchaseCartReviewCheckout =>
      'Review checkout';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnavailableItems =>
      'Some items are unavailable and were not loaded:';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnitPrice => 'Unit price';

  @override
  String get pagesCustomerDiscoverPurchaseCartViewProduct => 'View product';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote =>
      'All selected products are paid in AFN after conversion.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutBackToCart => 'Back to cart';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutClearAll => 'Clear all';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton =>
      'Yes, place all orders';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage =>
      'Review all invoice details below before placing your orders.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle =>
      'Confirm Checkout';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutCreatedManyOrders(String count) {
    return 'This checkout created $count orders (grouped by business).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder =>
      'This checkout created one order.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCurrency => 'Currency';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDelivery => 'Delivery';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress =>
      'Delivery Address';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod =>
      'Delivery Method';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed =>
      'Checkout failed. Please review your data.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency =>
      'Selected currency is invalid.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable =>
      'Only HesabPay is available for orders.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured =>
      'HesabPay payment method is not configured.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable =>
      'Product is not available for purchase.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound =>
      'Product not found.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct =>
      'Please select at least one product for checkout.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress =>
      'Please select a delivery address.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired =>
      'Shipment info is required for delivery orders.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExchangeRate =>
      'Exchange rate';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExcluded => 'Excluded';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutIncluded => 'Included';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrderLabel(
    String index,
  ) {
    return 'Order $index';
  }

  @override
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrdersCount(
    String count,
  ) {
    return 'This checkout will create $count order(s) (one order per business).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint =>
      'Products are grouped by business into separate invoices and orders before payment.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness =>
      'Unknown business';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutItems => 'items';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutLineTotal => 'Line total';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOrderReference => 'Order';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginal => 'Original';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginalTotal =>
      'Original total';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPageTitle =>
      'Cart Order Checkout';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentDetails =>
      'Payment Details';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentMethod =>
      'Payment Method';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPlaceOrder =>
      'Place order for selected products';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPreparingPayment =>
      'Preparing payment...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutProcessing => 'Processing...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutQuantity => 'Quantity';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRateUsed => 'Rate used';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton =>
      'Yes, remove';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage =>
      'This product will be removed from your cart and checkout list.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle =>
      'Remove this item?';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveItem =>
      'Remove from cart';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAddress =>
      'Select address';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAll => 'Select all';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency =>
      'Selected currency';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedProducts =>
      'Selected products';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew =>
      '+ Add New Address';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1 =>
      'Address Line 1';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2 =>
      'Address Line 2';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType =>
      'Address Type';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity => 'City';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions =>
      'Delivery Instructions';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome => 'Home';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber =>
      'House Number';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark =>
      'Landmark';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses =>
      'No delivery addresses found. Add one to continue delivery checkout.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice =>
      'Office';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress =>
      'Save Address';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress =>
      'Saving Address...';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType =>
      'Select Address Type';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity =>
      'Select City';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode =>
      'Zip Code';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription =>
      'Deliver selected products to your saved address.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription =>
      'Priority delivery in 2-7 days.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel =>
      'Expert Delivery';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription =>
      'Pick up your products from the store.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription =>
      'Delivery in 5-15 days.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel =>
      'Standard Delivery';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutStorePickup => 'Store Pickup';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSubtotal => 'Subtotal';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutTotal => 'Total';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnavailableItems =>
      'Some items are unavailable and were not loaded:';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnitPrice => 'Unit price';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutViewProduct => 'View product';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress =>
      'Add Your First Address';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation =>
      '+ Add Location';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart =>
      'Add to cart';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist =>
      'Add to wishlist';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart =>
      'Already in cart';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder =>
      'Create New Order';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase =>
      'Going to purchase';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder =>
      'Place Order';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist =>
      'Remove from wishlist';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod =>
      'Please select a delivery method';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress =>
      'Please select a delivery address or add a new one';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton =>
      'Yes, place order';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress =>
      'Delivery address';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage =>
      'Review the invoice details below and confirm if you want to place this order.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod =>
      'Payment method';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice =>
      'Product price';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity =>
      'Quantity';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod =>
      'Delivery method';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping =>
      'Shipping';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal =>
      'Subtotal';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle =>
      'Confirm Purchase';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal =>
      'Total amount';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice =>
      'Exchanged Price';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice =>
      'Original Price';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress =>
      'Address';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint =>
      'Original';

  @override
  String
  pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryIncludesShipping(
    String amount,
  ) {
    return 'Includes $amount AFN shipping';
  }

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup =>
      'No shipping cost - Store pickup';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle =>
      'Order Summary';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment =>
      'Preparing payment...';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation =>
      'Add your location';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable =>
      'to see available delivery methods.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods =>
      'No delivery methods available';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew =>
      'or add a new one.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress =>
      'Please select a delivery address';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup =>
      'for your location. Please try store pickup.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory =>
      'More from this category';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness =>
      'Other products from this business';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants =>
      'Other variants from this business';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches =>
      'all branches';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle =>
      'Seller';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered =>
      'Already ordered';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable =>
      'Not available';

  @override
  String pagesCustomerDiscoverResultsFor(String search) {
    return 'Results for \" $search\"';
  }

  @override
  String get pagesCustomerDiscoverSearchHint =>
      'Type in search to find products, brands, categories, and branches.';

  @override
  String get pagesCustomerDiscoverSearchPlaceholder => 'e.g. apple...';

  @override
  String get pagesCustomerDiscoverSectionsBranches => 'Branches';

  @override
  String get pagesCustomerDiscoverSectionsBrands => 'Brands';

  @override
  String get pagesCustomerDiscoverSectionsCategories => 'Categories';

  @override
  String get pagesCustomerDiscoverSectionsProducts => 'Products';

  @override
  String get pagesCustomerDiscoverVariantSellers => 'Available sellers';

  @override
  String get pagesCustomerGoToLoginPage => 'Go to login page';

  @override
  String get pagesCustomerHomeDescription =>
      'Browse top products and categories.';

  @override
  String get pagesCustomerHomeTopBrands => 'Top Brands';

  @override
  String get pagesCustomerHomeTopBusinesses => 'Top Businesses';

  @override
  String get pagesCustomerHomeTopProducts => 'Top Products';

  @override
  String get pagesCustomerMarketplace => 'Marketplace';

  @override
  String get pagesCustomerPaymentModalDone => 'Done';

  @override
  String get pagesCustomerPaymentModalLoading =>
      'Loading the secure payment page…';

  @override
  String get pagesCustomerPaymentModalOpenNewTab => 'Open in a new tab';

  @override
  String get pagesCustomerPaymentModalSecureNote =>
      'Payments are processed securely by HesabPay.';

  @override
  String get pagesCustomerPaymentModalTitle => 'Complete your payment';

  @override
  String get pagesCustomerProfileUpdated => 'Profile updated successfully.';

  @override
  String pagesCustomerSecurity2faEnabledDesc(String typeValue) {
    return 'Your account is secured with $typeValue authentication.';
  }

  @override
  String get pagesCustomerSecurity2faIsEnabled =>
      'Two-Factor Authentication is Enabled';

  @override
  String get pagesCustomerSecurityAccountAlreadyRegistered =>
      'Account already registered';

  @override
  String pagesCustomerSecurityAccountAlreadyRegisteredTip(String email) {
    return 'The Google account $email is already linked to another account.';
  }

  @override
  String get pagesCustomerSecurityAccountUnsecuredWarning =>
      'Your account is currently less secure. We highly recommend enabling two-factor authentication.';

  @override
  String get pagesCustomerSecurityAddNewPasskey => 'Add New Passkey';

  @override
  String get pagesCustomerSecurityAddPasskey => 'Add Passkey';

  @override
  String get pagesCustomerSecurityAddedOn => 'Added on';

  @override
  String get pagesCustomerSecurityApp => 'Authenticator App';

  @override
  String get pagesCustomerSecurityAppAuth => 'Authenticator App';

  @override
  String get pagesCustomerSecurityAppAuthDesc =>
      'Use an app like Google Authenticator or Authy to generate codes.';

  @override
  String get pagesCustomerSecurityAuthCode => 'Authentication Code';

  @override
  String get pagesCustomerSecurityChangePassword => 'Change Password';

  @override
  String get pagesCustomerSecurityChoose2faMethod =>
      'Choose how you want to receive your authentication codes:';

  @override
  String get pagesCustomerSecurityCloseSession => 'Close Session';

  @override
  String pagesCustomerSecurityCodeSentToEmail(String email) {
    return 'We\'ve sent a code to $email.';
  }

  @override
  String pagesCustomerSecurityCodeWillBeSent(String email) {
    return 'A 6-digit verification code will be sent to $email.';
  }

  @override
  String get pagesCustomerSecurityComingSoon => 'Coming Soon';

  @override
  String get pagesCustomerSecurityConfigured => 'Configured';

  @override
  String get pagesCustomerSecurityConfirmAppCode =>
      'Enter the 6-digit code from your authenticator app to confirm.';

  @override
  String get pagesCustomerSecurityConfirmCloseSession =>
      'Are you sure you want to close this session?';

  @override
  String pagesCustomerSecurityConfirmEmailCode(String email) {
    return 'We\'ve sent a 6-digit code to $email. Please enter it below to confirm.';
  }

  @override
  String get pagesCustomerSecurityConfirmNewPassword => 'Confirm New Password';

  @override
  String get pagesCustomerSecurityConfirmNewPasswordTitle =>
      'Re-enter your new password';

  @override
  String get pagesCustomerSecurityConnect => 'Connect';

  @override
  String get pagesCustomerSecurityConnected => 'Connected';

  @override
  String get pagesCustomerSecurityConnectedAccounts => 'Connected Accounts';

  @override
  String pagesCustomerSecurityCurrentMethod(String typeValue) {
    return 'Currently secured via: $typeValue';
  }

  @override
  String get pagesCustomerSecurityCurrentPassword => 'Current Password';

  @override
  String get pagesCustomerSecurityCurrentPasswordTitle =>
      'Enter your current password';

  @override
  String get pagesCustomerSecurityCurrentSession => 'Current Session';

  @override
  String get pagesCustomerSecurityDisable2fa =>
      'Disable Two-Factor Authentication';

  @override
  String get pagesCustomerSecurityDisable2faConfirm =>
      'Are you sure you want to disable 2FA? This will make your account less secure.';

  @override
  String get pagesCustomerSecurityEmail => 'Email';

  @override
  String get pagesCustomerSecurityEmailAuth => 'Email Authentication';

  @override
  String get pagesCustomerSecurityEmailAuthDesc =>
      'Receive a 6-digit code via your registered email address.';

  @override
  String get pagesCustomerSecurityEnable2fa => 'Enable 2FA';

  @override
  String get pagesCustomerSecurityEnable2faAria =>
      'Enable two-factor authentication';

  @override
  String get pagesCustomerSecurityEnter6DigitCode =>
      'Please enter the 6-digit code sent to your email.';

  @override
  String get pagesCustomerSecurityFacebook => 'Facebook';

  @override
  String get pagesCustomerSecurityFacebookConnectAria =>
      'Connect with Facebook';

  @override
  String get pagesCustomerSecurityGeneratingSecret => 'Generating Secret...';

  @override
  String get pagesCustomerSecurityGoogle => 'Google';

  @override
  String get pagesCustomerSecurityGoogleConnectAria => 'Connect with Google';

  @override
  String get pagesCustomerSecurityKeyCopied => 'Setup key copied to clipboard.';

  @override
  String get pagesCustomerSecurityLastActive => 'Last active';

  @override
  String get pagesCustomerSecurityLastUsed => 'Last used';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuth => 'Layatanahi Mobile App';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuthDesc =>
      'Use the Layatanahi app on your mobile device to secure your account.';

  @override
  String get pagesCustomerSecurityLessSecure => 'Less Secure';

  @override
  String get pagesCustomerSecurityLoginDevices => 'Login Devices';

  @override
  String get pagesCustomerSecurityLoginDevicesTip =>
      'Manage your active sessions on different devices and browsers.';

  @override
  String get pagesCustomerSecurityLoginWithAnotherAccount =>
      'Login with another account';

  @override
  String get pagesCustomerSecurityLoginWithThisAccount =>
      'Login with this account';

  @override
  String get pagesCustomerSecurityManage2fa => 'Manage 2FA';

  @override
  String get pagesCustomerSecurityManagePasskeys => 'Manage Passkeys';

  @override
  String get pagesCustomerSecurityManualEntryOrScan =>
      'Scan the QR code above or manually enter the key into your authenticator app.';

  @override
  String get pagesCustomerSecurityManualEntryTip =>
      'If you cannot scan the QR code, you can manually enter this key into your app.';

  @override
  String get pagesCustomerSecurityMostSecure => 'Most Secure';

  @override
  String get pagesCustomerSecurityNewPassword => 'New Password';

  @override
  String get pagesCustomerSecurityNewPasswordTitle =>
      '8-20 characters, one uppercase letter, one number';

  @override
  String get pagesCustomerSecurityNoSessionsFound =>
      'No active sessions found.';

  @override
  String get pagesCustomerSecurityNotConfigured => 'Not Configured';

  @override
  String get pagesCustomerSecurityNotConfiguredAny => 'Not configured yet';

  @override
  String get pagesCustomerSecurityOpenPasswordDialog =>
      'Open password change dialog';

  @override
  String get pagesCustomerSecurityOtherSession => 'Other Session';

  @override
  String get pagesCustomerSecurityPasskeyAuth => 'Passkey Authentication';

  @override
  String get pagesCustomerSecurityPasskeyDeletedNote =>
      'Note: To completely clear this passkey from your device\'s login prompts, please remove it from your device settings (e.g., iCloud Keychain, Google Password Manager, or Windows Hello).';

  @override
  String get pagesCustomerSecurityPasskeyDeletedTitle =>
      'Passkey deleted from your account!';

  @override
  String get pagesCustomerSecurityPasskeyFailed =>
      'Failed to register passkey. Please try again.';

  @override
  String get pagesCustomerSecurityPasskeyInvalidDomain =>
      'Passkeys require a secure website. For local development, open this page using http://localhost instead of an IP address.';

  @override
  String get pagesCustomerSecurityPasskeyName => 'Passkey Name';

  @override
  String get pagesCustomerSecurityPasskeyNamePlaceholder =>
      'e.g. My Phone, Macbook';

  @override
  String get pagesCustomerSecurityPasskeySetupDesc =>
      'Use your fingerprint, face, or screen lock to sign in to your account.';

  @override
  String get pagesCustomerSecurityPasskeySetupTitle =>
      'Secure your account with a Passkey';

  @override
  String get pagesCustomerSecurityPasskeys => 'Passkeys';

  @override
  String pagesCustomerSecurityPasskeysCount(String count) {
    return 'You have $count passkey(s) configured.';
  }

  @override
  String get pagesCustomerSecurityPasskeysDescription =>
      'Passkeys allow you to sign in securely without needing a password, using your device\'s biometrics or screen lock.';

  @override
  String get pagesCustomerSecurityPasskeysTip =>
      'Passkeys are a safer and easier alternative to passwords.';

  @override
  String get pagesCustomerSecurityPasswordTip =>
      'Update your password regularly to keep your account secure';

  @override
  String get pagesCustomerSecurityPhone => 'Phone';

  @override
  String get pagesCustomerSecurityPhoneAuth => 'Phone SMS Authentication';

  @override
  String get pagesCustomerSecurityPhoneAuthDesc =>
      'Receive a 6-digit code via SMS to your registered phone number.';

  @override
  String get pagesCustomerSecurityRecommended => 'Recommended';

  @override
  String get pagesCustomerSecurityRecoveryCodes => 'Recovery Codes';

  @override
  String get pagesCustomerSecurityRecoveryCodesDesc =>
      'Store these emergency recovery codes in a secure place. They can be used to access your account if you lose your authentication device.';

  @override
  String get pagesCustomerSecurityScanWithApp =>
      'Scan with your Authenticator App';

  @override
  String get pagesCustomerSecuritySecuritySettings => 'Security Settings';

  @override
  String get pagesCustomerSecuritySessionRestrictionTip =>
      'For security reasons, you can only close other sessions after 2 days of activity on this device.';

  @override
  String get pagesCustomerSecuritySetupKey => 'Setup Key (Manual Code)';

  @override
  String get pagesCustomerSecurityTwoFactorAuth => 'Two-Factor Authentication';

  @override
  String get pagesCustomerSecurityTwoFactorTip =>
      'Add an extra layer of security to your account';

  @override
  String get pagesCustomerSecurityUnknownLocation => 'Unknown Location';

  @override
  String get pagesCustomerSecurityUnsecured => 'Unsecured';

  @override
  String get pagesCustomerSecurityUpdatePassword => 'Update Password';

  @override
  String get pagesCustomerSecurityUpdatePasswordTooltip =>
      'Update your account password';

  @override
  String get pagesCustomerSecurityUpdating => 'Updating...';

  @override
  String get pagesCustomerSecurityVerifyEmail => 'Verify Email';

  @override
  String get pagesCustomerServicesComingSoonMessage =>
      'We\'re working hard to bring you something amazing. Stay tuned!';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingAnswer =>
      'Yes, Layatanahi ships worldwide. Shipping costs and delivery times vary depending on your location.';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingQuestion =>
      'Does Layatanahi offer international shipping?';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyAnswer =>
      'Layatanahi offers a 30-day return policy for unused items in their original packaging. Please contact our customer service team to initiate a return.';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyQuestion =>
      'What is Layatanahi\'s return policy?';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderAnswer =>
      'Once your Layatanahi order ships, you\'ll receive a confirmation email with a tracking number that you can use to monitor your delivery status.';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderQuestion =>
      'How can I track my Layatanahi order?';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer =>
      'Layatanahi is a premium fashion store offering unique, high-quality clothing and accessories that blend traditional craftsmanship with contemporary design.';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion =>
      'What is Layatanahi?';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeAnswer =>
      'All Layatanahi products are ethically sourced and handmade by skilled artisans using sustainable materials and practices.';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeQuestion =>
      'Where are Layatanahi products made?';

  @override
  String get pagesCustomerSupportFaqPageTitle => 'Frequently Asked Questions';

  @override
  String get pagesCustomerSupportTicketsBack => 'Back to tickets';

  @override
  String get pagesCustomerSupportTicketsCreateTitle =>
      'Create a support ticket';

  @override
  String get pagesCustomerSupportTicketsCreated =>
      'Your support ticket was created.';

  @override
  String get pagesCustomerSupportTicketsEmpty =>
      'You have not created any support tickets yet.';

  @override
  String get pagesCustomerSupportTicketsMessage => 'Describe your issue';

  @override
  String get pagesCustomerSupportTicketsNew => 'New ticket';

  @override
  String get pagesCustomerSupportTicketsReference => 'Reference';

  @override
  String get pagesCustomerSupportTicketsReply => 'Add a reply';

  @override
  String get pagesCustomerSupportTicketsReplySent => 'Your reply was sent.';

  @override
  String get pagesCustomerSupportTicketsSendReply => 'Send reply';

  @override
  String get pagesCustomerSupportTicketsSending => 'Sending...';

  @override
  String get pagesCustomerSupportTicketsStatusClosed => 'Closed';

  @override
  String get pagesCustomerSupportTicketsStatusInProgress => 'In progress';

  @override
  String get pagesCustomerSupportTicketsStatusOpen => 'Open';

  @override
  String get pagesCustomerSupportTicketsStatusResolved => 'Resolved';

  @override
  String get pagesCustomerSupportTicketsStatusWaitingOnCustomer =>
      'Waiting on you';

  @override
  String get pagesCustomerSupportTicketsStatusLabel => 'Status';

  @override
  String get pagesCustomerSupportTicketsSubject => 'Subject';

  @override
  String get pagesCustomerSupportTicketsSubmit => 'Submit ticket';

  @override
  String get pagesCustomerSupportTicketsSupportTeam => 'Support team';

  @override
  String get pagesCustomerSupportTicketsTitle => 'My support tickets';

  @override
  String get pagesCustomerSupportTicketsUpdatedAt => 'Last updated';

  @override
  String get productList => 'Products';

  @override
  String get recordsDate => 'date';

  @override
  String get recordsNumber => 'invoice number';

  @override
  String get recordsSupplier => 'supplier';

  @override
  String get recordsTotal => 'total';

  @override
  String get searchBusinessBranch => 'search business branches...';

  @override
  String get searchEssential => 'search store essentials...';

  @override
  String get searchInventoryBranch => 'search inventory branches...';

  @override
  String get storeCart => 'Your Cart';

  @override
  String get storeProductCardAddToCart => 'Add to Cart';

  @override
  String get storeProductCardBuyNow => 'Order Now';

  @override
  String get storeProductCardLike => 'Like';

  @override
  String get storeProductCardProduct => 'Product';

  @override
  String get storeProductCardRemoveFromCart => 'Remove from Cart';

  @override
  String get storeProductCardView => 'View Details';

  @override
  String get storeProductCardViewBusiness => 'View business profile';

  @override
  String get storeProducts => 'Our Products';

  @override
  String get tableActions => 'Actions';

  @override
  String get tableNoData => 'No Data Found';

  @override
  String get userActivity => 'Activities';

  @override
  String get userRole => 'Role';

  @override
  String get view_2 => 'view';

  @override
  String get viewAll_2 => 'View all';

  @override
  String get welcome => 'Welcome';

  @override
  String get organizationName => 'Organization Name';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get chooseFromGallerySubtitle =>
      'Select a photo and crop it into a square (1:1)';

  @override
  String get squareCropBadge => '1:1 Square';

  @override
  String get galleryPermissionDenied =>
      'Gallery permission is required to choose a profile photo.';

  @override
  String get galleryPermissionTitle => 'Gallery Permission Required';

  @override
  String get galleryPermissionSettingsBody =>
      'Please enable photo library access in Settings so you can pick a profile photo from your gallery.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get avatarUpdatedSuccess => 'Profile photo updated!';

  @override
  String get uploadingPhoto => 'Uploading photo...';

  @override
  String get accountFieldReadOnlyHint =>
      'Email and username cannot be changed here.';
}
