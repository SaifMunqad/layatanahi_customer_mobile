import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_ps.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
    Locale('fa', 'AF'),
    Locale('ps'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Layatanahi'**
  String get appTitle;

  /// Navigation label for Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Navigation label for Discover
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get navDiscover;

  /// Navigation label for Notification
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get navNotification;

  /// Navigation label for AI
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get navAi;

  /// Navigation label for Messages with business branches
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessage;

  /// Navigation label for Profile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Home tab: Products
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get tabProducts;

  /// Home tab: Categories
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get tabCategories;

  /// Home tab: Businesses
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get tabBusinesses;

  /// Home tab: Brands
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get tabBrands;

  /// Settings title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Back button tooltip/text
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Support button tooltip
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Support & Help title
  ///
  /// In en, this message translates to:
  /// **'Support & Help'**
  String get supportAndHelp;

  /// Support dialog description
  ///
  /// In en, this message translates to:
  /// **'Need help with Layatanahi? Reach out to our 24/7 support team or email us at support@layatanahi.com'**
  String get supportDialogMessage;

  /// Section header: Appearance & Theme
  ///
  /// In en, this message translates to:
  /// **'Appearance & Theme'**
  String get appearanceAndTheme;

  /// Theme mode option: Light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme mode option: System
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme mode option: Dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Section header: General
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// Language label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Section header: Security & Privacy
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get securityAndPrivacy;

  /// Security menu title
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// Security menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication, Biometrics, Password'**
  String get securitySubtitle;

  /// Privacy menu title
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// Privacy menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Data permissions, Activity log, Analytics'**
  String get privacySubtitle;

  /// Section header: Orders & Purchases
  ///
  /// In en, this message translates to:
  /// **'Orders & Purchases'**
  String get ordersAndPurchases;

  /// My cart menu title
  ///
  /// In en, this message translates to:
  /// **'My Cart'**
  String get myCart;

  /// Empty cart text
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// Number of items waiting for checkout in cart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item waiting for checkout} other{{count} items waiting for checkout}}'**
  String cartItemsWaiting(int count);

  /// Language selector screen description
  ///
  /// In en, this message translates to:
  /// **'Select your preferred application language. Changes will take effect immediately upon applying.'**
  String get selectLanguageDescription;

  /// Apply language button label
  ///
  /// In en, this message translates to:
  /// **'Apply & Re-open with {language}'**
  String applyAndReopen(String language);

  /// Toast message when language changes
  ///
  /// In en, this message translates to:
  /// **'Language changed to {language}'**
  String languageChangedTo(String language);

  /// Edit profile title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Guest user placeholder
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// My orders menu item
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// My payments menu item
  ///
  /// In en, this message translates to:
  /// **'My Payments'**
  String get myPayments;

  /// Shipment info menu item
  ///
  /// In en, this message translates to:
  /// **'Shipment Info'**
  String get shipmentInfo;

  /// Notifications title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Guest mode switch label
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// Log in button/title
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// Sign up button/title
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// Search placeholder
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Checkout button
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Title on Discover page
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTitle;

  /// Subtitle on Discover page
  ///
  /// In en, this message translates to:
  /// **'Explore trending products, topics, and verified stores'**
  String get discoverSubtitle;

  /// Search bar placeholder on Discover page
  ///
  /// In en, this message translates to:
  /// **'Search products, businesses or brands...'**
  String get searchDiscoverHint;

  /// Section header on Discover page
  ///
  /// In en, this message translates to:
  /// **'Popular Topics'**
  String get popularTopics;

  /// Trending topic chip
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get topicTrending;

  /// Technology topic chip
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get topicTechnology;

  /// Design topic chip
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get topicDesign;

  /// Business topic chip
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get topicBusiness;

  /// Community topic chip
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get topicCommunity;

  /// Lifestyle topic chip
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get topicLifestyle;

  /// Featured card title
  ///
  /// In en, this message translates to:
  /// **'Top Rated Tech Deals'**
  String get topRatedTechDeals;

  /// Featured card subtitle
  ///
  /// In en, this message translates to:
  /// **'Exclusive discounts on verified hardware & gadgets'**
  String get topRatedTechDealsSubtitle;

  /// Featured card title
  ///
  /// In en, this message translates to:
  /// **'Verified Local Businesses'**
  String get verifiedLocalBusinesses;

  /// Featured card subtitle
  ///
  /// In en, this message translates to:
  /// **'Discover top merchants and trusted suppliers in Kabul'**
  String get verifiedLocalBusinessesSubtitle;

  /// Featured card title
  ///
  /// In en, this message translates to:
  /// **'Trending Brand Collections'**
  String get trendingBrandCollections;

  /// Featured card subtitle
  ///
  /// In en, this message translates to:
  /// **'Official stores and certified authentic brand outlets'**
  String get trendingBrandCollectionsSubtitle;

  /// Badge tag
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get tagFeatured;

  /// Badge tag
  ///
  /// In en, this message translates to:
  /// **'TOP STORES'**
  String get tagTopStores;

  /// Badge tag
  ///
  /// In en, this message translates to:
  /// **'AUTHENTIC'**
  String get tagAuthentic;

  /// Mark all notifications as read button
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get markRead;

  /// Toast message
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get allNotificationsMarkedRead;

  /// Notification filter chip: All
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Notification filter chip: Orders
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get filterOrders;

  /// Notification filter chip: Promos
  ///
  /// In en, this message translates to:
  /// **'Promos'**
  String get filterPromos;

  /// Notification filter chip: Security
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get filterSecurity;

  /// Empty state text in notifications
  ///
  /// In en, this message translates to:
  /// **'No notifications in {filter}'**
  String noNotificationsInFilter(String filter);

  /// Clear all cart items button
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// Toast message when cart is cleared
  ///
  /// In en, this message translates to:
  /// **'Cleared all items from cart'**
  String get clearedCartSuccess;

  /// Title when cart is empty
  ///
  /// In en, this message translates to:
  /// **'Your cart is currently empty'**
  String get cartEmptyTitle;

  /// Subtitle when cart is empty
  ///
  /// In en, this message translates to:
  /// **'Tap the cart icon on any product to add it here.'**
  String get cartEmptySubtitle;

  /// Subtotal label with items count
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({count} items):'**
  String subtotal(int count);

  /// Proceed to checkout button
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// Items count badge
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCountLabel(int count);

  /// Sign in page title
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// Create account page title
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountTitle;

  /// Welcome header for sign in
  ///
  /// In en, this message translates to:
  /// **'Welcome to Layatanahi'**
  String get welcomeToLayatanahi;

  /// Header for registration
  ///
  /// In en, this message translates to:
  /// **'Join Layatanahi'**
  String get joinLayatanahi;

  /// Sign in subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email and password to access your account'**
  String get signInSubtitle;

  /// Register subtitle
  ///
  /// In en, this message translates to:
  /// **'Fill in the details below to register a new account'**
  String get registerSubtitle;

  /// First name form field label
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// Last name form field label
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// Username form field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// Email address form field label
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// Phone number form field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// Password form field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Confirm password form field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// Button to sign in with passkey
  ///
  /// In en, this message translates to:
  /// **'Sign In with Passkey'**
  String get signInWithPasskey;

  /// Biometric verification description
  ///
  /// In en, this message translates to:
  /// **'Verifying your biometric credential (Fingerprint / Face ID)...'**
  String get passkeyDialogMessage;

  /// Passkey verify button
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// Divider text for social logins
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter first name'**
  String get reqFirstName;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter last name'**
  String get reqLastName;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter username'**
  String get reqUsername;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get reqEmail;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter valid email'**
  String get reqValidEmail;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number'**
  String get reqPhone;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get reqPassword;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get reqPasswordLength;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please confirm password'**
  String get reqConfirmPassword;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get reqPasswordMatch;

  /// Button to change profile photo
  ///
  /// In en, this message translates to:
  /// **'Change & Crop Photo'**
  String get changeAndCropPhoto;

  /// Bottom sheet title for photo
  ///
  /// In en, this message translates to:
  /// **'Profile Photo Options'**
  String get profilePhotoOptions;

  /// Option in photo bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Choose Photo & Open Crop View'**
  String get choosePhotoAndCrop;

  /// Option subtitle in photo bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Pan, zoom, and crop non-square photo into square'**
  String get choosePhotoAndCropSubtitle;

  /// Option in photo bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Use Preset Avatar'**
  String get usePresetAvatar;

  /// Option subtitle in photo bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Select a clean graphic avatar'**
  String get usePresetAvatarSubtitle;

  /// Option in photo bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// Toast message after saving profile
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccess;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Image cropper dialog title
  ///
  /// In en, this message translates to:
  /// **'Crop & Rotate Photo'**
  String get cropAndRotatePhoto;

  /// Rotate image button
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// Reset crop button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Profile menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Name, username, phone, email & photo'**
  String get profileInfoSubtitle;

  /// Profile menu subtitle for guests
  ///
  /// In en, this message translates to:
  /// **'Sign in or register to edit profile'**
  String get profileGuestSubtitle;

  /// My orders menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Track active, completed & cancelled orders'**
  String get ordersSubtitle;

  /// My payments menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Saved cards, wallet & billing receipts'**
  String get paymentsSubtitle;

  /// Shipment info menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Delivery addresses & shipping preferences'**
  String get shipmentSubtitle;

  /// Settings menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Theme, language, security & privacy'**
  String get settingsSubtitle;

  /// Notifications menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Push notifications, alerts, and sounds'**
  String get notificationsSubtitle;

  /// Help menu subtitle
  ///
  /// In en, this message translates to:
  /// **'FAQs, contact us, and privacy policy'**
  String get helpSubtitle;

  /// Menu title to switch to guest
  ///
  /// In en, this message translates to:
  /// **'Switch to Guest Mode'**
  String get switchGuestMode;

  /// Menu subtitle for guest mode switch
  ///
  /// In en, this message translates to:
  /// **'Simulate guest experience'**
  String get simulateGuest;

  /// Menu subtitle for sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your profile'**
  String get signInToSync;

  /// Prompt on guest avatar
  ///
  /// In en, this message translates to:
  /// **'Tap photo to Sign In or Register'**
  String get tapPhotoToSignIn;

  /// Add to cart button
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// Added to cart state
  ///
  /// In en, this message translates to:
  /// **'Added to Cart'**
  String get addedToCart;

  /// Profile info section title
  ///
  /// In en, this message translates to:
  /// **'Profile Info'**
  String get profileInfo;

  /// Order history dialog message
  ///
  /// In en, this message translates to:
  /// **'Your order history and tracking details will appear here.'**
  String get orderHistoryMessage;

  /// Payments dialog message
  ///
  /// In en, this message translates to:
  /// **'Saved payment methods, transaction receipts, and cards will be managed here.'**
  String get paymentsMessage;

  /// Shipment info dialog message
  ///
  /// In en, this message translates to:
  /// **'Delivery addresses and shipment tracking preferences will be configured here.'**
  String get shipmentMessage;

  /// Notifications dialog message
  ///
  /// In en, this message translates to:
  /// **'Notification preferences and alert sounds will be customized here.'**
  String get notificationsMessage;

  /// Toast when switching to guest mode
  ///
  /// In en, this message translates to:
  /// **'Switched to Guest Mode. Tap avatar to sign in!'**
  String get switchedToGuestToast;

  /// View product button
  ///
  /// In en, this message translates to:
  /// **'View Product'**
  String get viewProduct;

  /// Sale badge tag
  ///
  /// In en, this message translates to:
  /// **'SALE'**
  String get saleTag;

  /// Price label
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// Model label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Model: {model}'**
  String modelLabel(String model);

  /// Featured products header
  ///
  /// In en, this message translates to:
  /// **'Featured Products'**
  String get featuredProducts;

  /// Trending items header
  ///
  /// In en, this message translates to:
  /// **'Trending Items'**
  String get trendingItems;

  /// View all action text
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// Visit button label
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// Follow button label
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// Banner subtitle describing tabs
  ///
  /// In en, this message translates to:
  /// **'Swipe left or right across tabs to discover Categories, Businesses, and Brands.'**
  String get discoverTabsSubtitle;

  /// Notification settings page title
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// Notification settings subtitle
  ///
  /// In en, this message translates to:
  /// **'Alerts, sound, vibration & banners'**
  String get notificationSettingsSubtitle;

  /// Master switch to enable/disable notifications
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get allowNotifications;

  /// Master switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Enable or mute all notifications from Layatanahi'**
  String get allowNotificationsSubtitle;

  /// System coordination section header
  ///
  /// In en, this message translates to:
  /// **'System Coordination'**
  String get systemCoordination;

  /// Device system settings button title
  ///
  /// In en, this message translates to:
  /// **'Device System Settings'**
  String get systemNotificationSettings;

  /// Description of device system settings
  ///
  /// In en, this message translates to:
  /// **'Manage system channels, lock screen privacy, and OS permissions in your device settings.'**
  String get systemSettingsDescription;

  /// Button to open Android/iOS notification settings
  ///
  /// In en, this message translates to:
  /// **'Open Device Settings'**
  String get openDeviceSettings;

  /// Badge showing system notification permission allowed
  ///
  /// In en, this message translates to:
  /// **'System Permissions: Allowed'**
  String get systemStatusAllowed;

  /// Badge showing system notification permission restricted
  ///
  /// In en, this message translates to:
  /// **'System Permissions: Restricted in OS'**
  String get systemStatusBlocked;

  /// Button to trigger a test notification
  ///
  /// In en, this message translates to:
  /// **'Send Test Alert'**
  String get sendTestNotification;

  /// Toast message when test alert is triggered
  ///
  /// In en, this message translates to:
  /// **'Test alert preview triggered!'**
  String get testNotificationSent;

  /// Title of test alert
  ///
  /// In en, this message translates to:
  /// **'Layatanahi Alert Preview'**
  String get testNotificationTitle;

  /// Body of test alert
  ///
  /// In en, this message translates to:
  /// **'Your notification settings are active: sound, vibration, and banner configured.'**
  String get testNotificationBody;

  /// Section header for delivery and banners
  ///
  /// In en, this message translates to:
  /// **'Alert Delivery & Banners'**
  String get alertDeliveryAndBanners;

  /// In-app banners switch
  ///
  /// In en, this message translates to:
  /// **'In-App Floating Banners'**
  String get inAppBanners;

  /// In-app banners subtitle
  ///
  /// In en, this message translates to:
  /// **'Show banner at the top of the screen when an alert arrives'**
  String get inAppBannersSubtitle;

  /// Banner style label
  ///
  /// In en, this message translates to:
  /// **'Banner Style'**
  String get bannerStyle;

  /// Floating banner style
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get bannerStyleFloating;

  /// Compact banner style
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get bannerStyleCompact;

  /// Modal banner style
  ///
  /// In en, this message translates to:
  /// **'Modal'**
  String get bannerStyleModal;

  /// Lock screen visibility setting
  ///
  /// In en, this message translates to:
  /// **'Lock Screen Visibility'**
  String get lockScreenVisibility;

  /// Show all content on lock screen
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get lockScreenFull;

  /// Hide sensitive details on lock screen
  ///
  /// In en, this message translates to:
  /// **'Hide Sensitive'**
  String get lockScreenSensitive;

  /// Don't show on lock screen
  ///
  /// In en, this message translates to:
  /// **'Don\'t Show'**
  String get lockScreenNone;

  /// Badges and unread dots switch
  ///
  /// In en, this message translates to:
  /// **'Badges & Unread Dots'**
  String get badgesAndDots;

  /// Badges and unread dots subtitle
  ///
  /// In en, this message translates to:
  /// **'Display unread indicator on app icon and navigation bar'**
  String get badgesAndDotsSubtitle;

  /// Sound and audio section header
  ///
  /// In en, this message translates to:
  /// **'Sound & Audio'**
  String get soundAndAudio;

  /// Notification sound switch
  ///
  /// In en, this message translates to:
  /// **'Notification Sound'**
  String get notificationSound;

  /// Notification sound subtitle
  ///
  /// In en, this message translates to:
  /// **'Play chime or tone when receiving alerts'**
  String get notificationSoundSubtitle;

  /// Sound tone label
  ///
  /// In en, this message translates to:
  /// **'Sound Tone'**
  String get soundTone;

  /// Default system tone
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get soundToneDefault;

  /// Crystal sound tone
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get soundToneCrystal;

  /// Soft bell sound tone
  ///
  /// In en, this message translates to:
  /// **'Soft Bell'**
  String get soundToneBell;

  /// Chime sound tone
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundToneChime;

  /// Subdued sound tone
  ///
  /// In en, this message translates to:
  /// **'Subdued'**
  String get soundToneSubdued;

  /// Vibration and haptics section header
  ///
  /// In en, this message translates to:
  /// **'Vibration & Haptics'**
  String get vibrationAndHaptics;

  /// Vibrate on alert switch
  ///
  /// In en, this message translates to:
  /// **'Vibrate on Alert'**
  String get vibrateOnAlert;

  /// Vibrate on alert subtitle
  ///
  /// In en, this message translates to:
  /// **'Feel vibration when alerts arrive'**
  String get vibrateOnAlertSubtitle;

  /// Vibration pattern label
  ///
  /// In en, this message translates to:
  /// **'Vibration Pattern'**
  String get vibrationPattern;

  /// Standard vibration pattern
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get patternStandard;

  /// Short pulse vibration pattern
  ///
  /// In en, this message translates to:
  /// **'Short Pulse'**
  String get patternShortPulse;

  /// Double pulse vibration pattern
  ///
  /// In en, this message translates to:
  /// **'Double Pulse'**
  String get patternDoublePulse;

  /// Heartbeat vibration pattern
  ///
  /// In en, this message translates to:
  /// **'Heartbeat'**
  String get patternHeartbeat;

  /// Notification categories section header
  ///
  /// In en, this message translates to:
  /// **'Notification Categories'**
  String get notificationCategories;

  /// Orders and delivery category
  ///
  /// In en, this message translates to:
  /// **'Orders & Delivery Updates'**
  String get categoryOrders;

  /// Orders and delivery category subtitle
  ///
  /// In en, this message translates to:
  /// **'Shipping progress, delivery tracking & courier updates'**
  String get categoryOrdersSubtitle;

  /// Promotions and discounts category
  ///
  /// In en, this message translates to:
  /// **'Promotions & Discounts'**
  String get categoryPromos;

  /// Promotions and discounts category subtitle
  ///
  /// In en, this message translates to:
  /// **'Flash sales, coupon vouchers & seasonal deals'**
  String get categoryPromosSubtitle;

  /// Security and account category
  ///
  /// In en, this message translates to:
  /// **'Security & Account Alerts'**
  String get categorySecurity;

  /// Security and account category subtitle
  ///
  /// In en, this message translates to:
  /// **'Login attempts, password changes & passkey updates'**
  String get categorySecuritySubtitle;

  /// Platform announcements category
  ///
  /// In en, this message translates to:
  /// **'Platform Announcements'**
  String get categoryNews;

  /// Platform announcements category subtitle
  ///
  /// In en, this message translates to:
  /// **'New features, policy updates & merchant additions'**
  String get categoryNewsSubtitle;

  /// Messages and support category
  ///
  /// In en, this message translates to:
  /// **'Messages & Support'**
  String get categoryChat;

  /// Messages and support category subtitle
  ///
  /// In en, this message translates to:
  /// **'Customer service replies & merchant direct messages'**
  String get categoryChatSubtitle;

  /// Quiet hours section header
  ///
  /// In en, this message translates to:
  /// **'Quiet Hours (Do Not Disturb)'**
  String get quietHours;

  /// Quiet hours subtitle
  ///
  /// In en, this message translates to:
  /// **'Silence alerts and banners during scheduled sleeping hours'**
  String get quietHoursSubtitle;

  /// Notice when quiet hours are active
  ///
  /// In en, this message translates to:
  /// **'Alerts between {start} and {end} will be delivered silently'**
  String quietHoursActiveNotice(String start, String end);

  /// Start time label
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// End time label
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// Reset to defaults button
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get resetToDefault;

  /// Success message after resetting notification settings
  ///
  /// In en, this message translates to:
  /// **'Notification settings reset to defaults'**
  String get resetDefaultsSuccess;

  /// View button label
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// Branches label
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branches;

  /// Branches and locations section title
  ///
  /// In en, this message translates to:
  /// **'Branches & Locations'**
  String get branchLocations;

  /// Contact and information section title
  ///
  /// In en, this message translates to:
  /// **'Contact & Information'**
  String get contactInformation;

  /// Website label
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// WhatsApp label
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// Active stock products section title
  ///
  /// In en, this message translates to:
  /// **'Active Stock Products'**
  String get activeStockProducts;

  /// Country label
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// Origin country label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Origin: {country}'**
  String originCountry(String country);

  /// Official website label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Official Website: {website}'**
  String officialWebsite(String website);

  /// Visit website button label
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get visitWebsite;

  /// Empty state text for business with no products
  ///
  /// In en, this message translates to:
  /// **'No products currently available for this business'**
  String get noProductsForBusiness;

  /// Empty state text for brand with no products
  ///
  /// In en, this message translates to:
  /// **'No products currently available for this brand'**
  String get noProductsForBrand;

  /// Branch details page title
  ///
  /// In en, this message translates to:
  /// **'Branch Details'**
  String get branchDetails;

  /// View branch button
  ///
  /// In en, this message translates to:
  /// **'View Branch'**
  String get viewBranch;

  /// Call phone action button
  ///
  /// In en, this message translates to:
  /// **'Call Phone'**
  String get callPhone;

  /// WhatsApp chat action button
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Chat'**
  String get chatWhatsApp;

  /// Open in browser action
  ///
  /// In en, this message translates to:
  /// **'Open in Browser'**
  String get openInBrowser;

  /// Overlay browser title
  ///
  /// In en, this message translates to:
  /// **'Web Preview'**
  String get browserPreview;

  /// Copy link button
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// Toast when link copied
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopied;

  /// Toast when phone copied
  ///
  /// In en, this message translates to:
  /// **'Phone number copied to clipboard'**
  String get phoneCopied;

  /// Toast when WhatsApp number copied
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number copied to clipboard'**
  String get whatsAppCopied;

  /// Toast when address copied
  ///
  /// In en, this message translates to:
  /// **'Address copied to clipboard'**
  String get addressCopied;

  /// Copy address button
  ///
  /// In en, this message translates to:
  /// **'Copy Address'**
  String get copyAddress;

  /// Working hours section header
  ///
  /// In en, this message translates to:
  /// **'Working Hours'**
  String get workingHours;

  /// Branch products section header
  ///
  /// In en, this message translates to:
  /// **'Branch Products'**
  String get branchProducts;

  /// Empty state for branch products
  ///
  /// In en, this message translates to:
  /// **'No products currently available at this branch'**
  String get noProductsForBranch;

  /// Branch open now status badge
  ///
  /// In en, this message translates to:
  /// **'Open Now'**
  String get openNow;

  /// Branch closed status badge
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// Services and amenities section header
  ///
  /// In en, this message translates to:
  /// **'Services & Amenities'**
  String get servicesAndAmenities;

  /// Browser overlay security message
  ///
  /// In en, this message translates to:
  /// **'Secure 256-bit Encrypted Connection'**
  String get secureConnection;

  /// Browser overlay verified domain badge
  ///
  /// In en, this message translates to:
  /// **'Verified Official Domain'**
  String get verifiedDomain;

  /// Open in system external browser button
  ///
  /// In en, this message translates to:
  /// **'Open in System Browser'**
  String get openInSystemBrowser;

  /// Two-Factor Authentication title
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get twoFactorAuthentication;

  /// Two-Factor Authentication subtitle
  ///
  /// In en, this message translates to:
  /// **'Protect your account with an extra verification step'**
  String get twoFactorSubtitle;

  /// Multi-Factor Authentication title
  ///
  /// In en, this message translates to:
  /// **'Multi-Factor Authentication (MFA)'**
  String get mfaSettings;

  /// Two-factor authentication enabled message
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is enabled'**
  String get twoFactorStatusActive;

  /// Two-factor authentication disabled message
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is not enabled'**
  String get twoFactorStatusInactive;

  /// Authenticator app title
  ///
  /// In en, this message translates to:
  /// **'Authenticator App (TOTP)'**
  String get authenticatorApp;

  /// Authenticator app description
  ///
  /// In en, this message translates to:
  /// **'Use Google Authenticator, 1Password, or Authy'**
  String get authenticatorAppDesc;

  /// Email OTP title
  ///
  /// In en, this message translates to:
  /// **'Email Verification Codes'**
  String get emailOtp;

  /// Email OTP description
  ///
  /// In en, this message translates to:
  /// **'Receive one-time security codes via email'**
  String get emailOtpDesc;

  /// Recovery codes title
  ///
  /// In en, this message translates to:
  /// **'Recovery Codes'**
  String get recoveryCodes;

  /// Recovery codes description
  ///
  /// In en, this message translates to:
  /// **'Emergency backup codes if you lose access to your device'**
  String get recoveryCodesDesc;

  /// Disable 2FA button
  ///
  /// In en, this message translates to:
  /// **'Disable Two-Factor Authentication'**
  String get disableTwoFactor;

  /// Change password title
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Change password subtitle
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get changePasswordSubtitle;

  /// Active devices title
  ///
  /// In en, this message translates to:
  /// **'Active Devices & Sessions'**
  String get activeDevices;

  /// Active devices subtitle
  ///
  /// In en, this message translates to:
  /// **'Manage devices currently logged into your account'**
  String get activeDevicesSubtitle;

  /// Revoke all other sessions button
  ///
  /// In en, this message translates to:
  /// **'Log Out All Other Devices'**
  String get revokeAllOtherSessions;

  /// Settings section header for sign in / sign out
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// Tile title shown to signed-out users
  ///
  /// In en, this message translates to:
  /// **'Sign In / Create Account'**
  String get signInOrRegister;

  /// Tile subtitle shown to signed-out users
  ///
  /// In en, this message translates to:
  /// **'Sign in to place orders and sync your profile'**
  String get signInOrRegisterSubtitle;

  /// Tile subtitle for the sign out action
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account on this device'**
  String get signOutSubtitle;

  /// Sign out confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// Sign out confirmation dialog message
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access your orders, payments and messages.'**
  String get signOutConfirmMessage;

  /// Toast shown after signing out
  ///
  /// In en, this message translates to:
  /// **'You have been signed out.'**
  String get signedOutToast;

  /// Toast shown when a guest opens an account-only feature
  ///
  /// In en, this message translates to:
  /// **'Please sign in or create an account to continue.'**
  String get signInRequiredToast;

  /// Button that generates a strong random password
  ///
  /// In en, this message translates to:
  /// **'Suggest a strong password'**
  String get suggestStrongPassword;

  /// Toast after generating a strong password
  ///
  /// In en, this message translates to:
  /// **'Strong password generated. Let your password manager save it.'**
  String get strongPasswordGenerated;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa', 'ps'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'fa':
      {
        switch (locale.countryCode) {
          case 'AF':
            return AppLocalizationsFaAf();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'ps':
      return AppLocalizationsPs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
