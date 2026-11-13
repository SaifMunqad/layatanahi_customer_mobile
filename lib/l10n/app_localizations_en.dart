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
}
