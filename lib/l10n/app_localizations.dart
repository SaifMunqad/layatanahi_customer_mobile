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

  /// Subtitle on My Orders page
  ///
  /// In en, this message translates to:
  /// **'View, pay or cancel orders and track your deliveries'**
  String get ordersPageSubtitle;

  /// Orders tab label
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTabOrders;

  /// Delivery tracking tab label
  ///
  /// In en, this message translates to:
  /// **'Delivery Tracking'**
  String get ordersTabDelivery;

  /// Tooltip for refresh orders button
  ///
  /// In en, this message translates to:
  /// **'Refresh orders'**
  String get refreshOrders;

  /// Tooltip for refresh payments button
  ///
  /// In en, this message translates to:
  /// **'Refresh payments'**
  String get refreshPayments;

  /// Order/delivery status: Pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Order/delivery status: Processing
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusProcessing;

  /// Order status: Processed
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get statusProcessed;

  /// Order/delivery status: Shipped
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get statusShipped;

  /// Order/delivery status: In Transit
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get statusInTransit;

  /// Delivery status: Out for Delivery
  ///
  /// In en, this message translates to:
  /// **'Out for Delivery'**
  String get statusOutForDelivery;

  /// Order/delivery status: Delivered
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// Order status: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Order/delivery status: Cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// Payment badge: Paid
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get paymentStatusPaid;

  /// Payment badge: Unpaid
  ///
  /// In en, this message translates to:
  /// **'UNPAID'**
  String get paymentStatusUnpaid;

  /// Payment badge: Pending
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get paymentStatusPending;

  /// Payment badge: Partially Paid
  ///
  /// In en, this message translates to:
  /// **'PARTIAL'**
  String get paymentStatusPartial;

  /// Payment badge: Refunded
  ///
  /// In en, this message translates to:
  /// **'REFUNDED'**
  String get paymentStatusRefunded;

  /// Payment badge: Failed
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get paymentStatusFailed;

  /// Filter chip: Paid
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get filterPaid;

  /// Filter chip: Pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// Filter chip: Partial
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get filterPartial;

  /// Filter chip: Refunded
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get filterRefunded;

  /// Filter chip: Failed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get filterFailed;

  /// Order number label
  ///
  /// In en, this message translates to:
  /// **'Order #'**
  String get orderNumberLabel;

  /// Invoice number label
  ///
  /// In en, this message translates to:
  /// **'Invoice #'**
  String get invoiceNumberLabel;

  /// Tracking number label
  ///
  /// In en, this message translates to:
  /// **'Tracking #'**
  String get trackingNumberLabel;

  /// Shipment method label
  ///
  /// In en, this message translates to:
  /// **'Shipment Method'**
  String get shipmentMethodLabel;

  /// Delivery state label
  ///
  /// In en, this message translates to:
  /// **'Delivery State'**
  String get deliveryStateLabel;

  /// Current delivery position label
  ///
  /// In en, this message translates to:
  /// **'Current Position'**
  String get currentPositionLabel;

  /// Seller label
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerLabel;

  /// Total inline label
  ///
  /// In en, this message translates to:
  /// **'Total:'**
  String get totalLabel;

  /// Total amount label
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// Grand total label
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get grandTotalLabel;

  /// Amount paid label
  ///
  /// In en, this message translates to:
  /// **'Amount Paid'**
  String get amountPaidLabel;

  /// Balance due label
  ///
  /// In en, this message translates to:
  /// **'Balance Due'**
  String get balanceDueLabel;

  /// Ordered items header with count
  ///
  /// In en, this message translates to:
  /// **'Ordered Items ({count})'**
  String orderedItemsCount(int count);

  /// Delivery address label
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddressLabel;

  /// Payment method label
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// Payment status label
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatusLabel;

  /// Order status label
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatusLabel;

  /// Order reference label
  ///
  /// In en, this message translates to:
  /// **'Order Reference'**
  String get orderReferenceLabel;

  /// Business name label
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessNameLabel;

  /// Branch label
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branchLabel;

  /// Purchase description label
  ///
  /// In en, this message translates to:
  /// **'Purchase Description'**
  String get purchaseDescriptionLabel;

  /// Date and time label
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTimeLabel;

  /// Receipt ID label
  ///
  /// In en, this message translates to:
  /// **'Receipt ID'**
  String get receiptIdLabel;

  /// Payments history header inside receipt
  ///
  /// In en, this message translates to:
  /// **'Payments History'**
  String get paymentsHistoryLabel;

  /// Details action text
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// View details button label
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// Close details button label
  ///
  /// In en, this message translates to:
  /// **'Close Details'**
  String get closeDetails;

  /// Cancel order action label
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder;

  /// Cancel order confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel Order?'**
  String get cancelOrderTitle;

  /// Cancel order confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel order {orderNumber}? If the order is still pending, this action will cancel it.'**
  String cancelOrderConfirmMessage(String orderNumber);

  /// Confirm cancel order button
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel Order'**
  String get confirmCancelOrder;

  /// Keep order button
  ///
  /// In en, this message translates to:
  /// **'Keep Order'**
  String get keepOrder;

  /// Toast when order is cancelled
  ///
  /// In en, this message translates to:
  /// **'Order cancelled successfully.'**
  String get orderCancelledSuccess;

  /// Error when order cannot be cancelled (422)
  ///
  /// In en, this message translates to:
  /// **'This order can no longer be cancelled.'**
  String get orderCancelNotAllowed;

  /// Track order button label
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// Delivery tracking sheet title
  ///
  /// In en, this message translates to:
  /// **'Delivery Tracking'**
  String get deliveryTracking;

  /// Tracking timeline section title
  ///
  /// In en, this message translates to:
  /// **'Tracking Timeline'**
  String get trackingTimeline;

  /// Empty tracking timeline message
  ///
  /// In en, this message translates to:
  /// **'No tracking updates available yet.'**
  String get noTrackingUpdates;

  /// Fallback when tracking number not assigned
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get notAssignedYet;

  /// Pay button label
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// Pay with HesabPay button label
  ///
  /// In en, this message translates to:
  /// **'Pay with HesabPay'**
  String get payWithHesabPay;

  /// Renew and pay button label
  ///
  /// In en, this message translates to:
  /// **'Renew & Pay'**
  String get renewAndPay;

  /// Renew payment link button label
  ///
  /// In en, this message translates to:
  /// **'Renew Link'**
  String get renewLink;

  /// Check payment status button label
  ///
  /// In en, this message translates to:
  /// **'Check Status'**
  String get checkStatus;

  /// HesabPay checkout webview title
  ///
  /// In en, this message translates to:
  /// **'HesabPay Secure Checkout'**
  String get hesabPaySecureCheckout;

  /// Toast when opening HesabPay
  ///
  /// In en, this message translates to:
  /// **'Opening HesabPay checkout session...'**
  String get paymentSessionStarted;

  /// Toast when HesabPay session creation fails
  ///
  /// In en, this message translates to:
  /// **'Could not start HesabPay payment session.'**
  String get paymentSessionFailed;

  /// Toast when verifying payment
  ///
  /// In en, this message translates to:
  /// **'Verifying payment with HesabPay...'**
  String get verifyingPayment;

  /// Toast when payment succeeds
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed! Order marked as Paid.'**
  String get paymentConfirmedPaid;

  /// Toast when payment is still pending
  ///
  /// In en, this message translates to:
  /// **'Payment still pending / unpaid.'**
  String get paymentStillPending;

  /// Banner when HesabPay link expired
  ///
  /// In en, this message translates to:
  /// **'Payment link expired (30 min limit)'**
  String get paymentLinkExpired;

  /// Countdown label for HesabPay link
  ///
  /// In en, this message translates to:
  /// **'Expires in: {time} (30 min max)'**
  String paymentExpiresIn(String time);

  /// Short expired chip label
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredLabel;

  /// Payment receipt sheet title
  ///
  /// In en, this message translates to:
  /// **'Payment Receipt'**
  String get paymentReceipt;

  /// Close receipt button label
  ///
  /// In en, this message translates to:
  /// **'Close Receipt'**
  String get closeReceipt;

  /// Total paid summary label
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaidLabel;

  /// Transactions count summary label
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsLabel;

  /// Subtitle on My Payments page
  ///
  /// In en, this message translates to:
  /// **'Transaction history, payment statuses & billing receipts'**
  String get paymentsPageSubtitle;

  /// Loading state on My Orders page
  ///
  /// In en, this message translates to:
  /// **'Loading your orders from server...'**
  String get loadingOrdersFromServer;

  /// Loading state on My Payments page
  ///
  /// In en, this message translates to:
  /// **'Loading your payments from server...'**
  String get loadingPaymentsFromServer;

  /// Empty state for orders filter
  ///
  /// In en, this message translates to:
  /// **'No {filter} orders found'**
  String noOrdersFound(String filter);

  /// Empty state for payments filter
  ///
  /// In en, this message translates to:
  /// **'No {filter} payments found'**
  String noPaymentsFound(String filter);

  /// Empty state helper subtitle
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh or check back later.'**
  String get pullDownToRefresh;

  /// Search hint on Delivery Tracking tab
  ///
  /// In en, this message translates to:
  /// **'Search order #, tracking #, seller...'**
  String get searchDeliveriesHint;

  /// Search hint on My Payments page
  ///
  /// In en, this message translates to:
  /// **'Search invoice #, order #, reference...'**
  String get searchPaymentsHint;

  /// Pagination load more button
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// Pagination loading more indicator
  ///
  /// In en, this message translates to:
  /// **'Loading more...'**
  String get loadingMore;

  /// Pagination summary label
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {last} ({total} total)'**
  String paginationSummary(int current, int last, int total);

  /// Label for Ask (read-only docs/web) AI mode button
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get pagesCustomerChatbotModeAsk;

  /// Label for default Agent AI mode
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get pagesCustomerChatbotModeAgent;

  /// Description for Ask mode
  ///
  /// In en, this message translates to:
  /// **'Ask from docs or web (read-only)'**
  String get pagesCustomerChatbotModeAskDescription;

  /// Description for Agent mode
  ///
  /// In en, this message translates to:
  /// **'Full AI assistant with product search'**
  String get pagesCustomerChatbotModeAgentDescription;

  /// Composer placeholder shown while in Ask mode
  ///
  /// In en, this message translates to:
  /// **'Ask from docs or web (read-only)...'**
  String get pagesCustomerChatbotAskModePlaceholder;

  /// Heading label above source citation chips
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get pagesCustomerChatbotSourcesLabel;

  /// Badge label for documentation citation sources
  ///
  /// In en, this message translates to:
  /// **'Docs'**
  String get pagesCustomerChatbotDocsSource;

  /// Badge label for web citation sources
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get pagesCustomerChatbotWebSource;

  /// No description provided for @sales15dayView.
  ///
  /// In en, this message translates to:
  /// **'15 Days Sales'**
  String get sales15dayView;

  /// No description provided for @actionsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionsBack;

  /// No description provided for @actionsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionsCancel;

  /// No description provided for @actionsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionsClose;

  /// No description provided for @actionsConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete'**
  String get actionsConfirmDelete;

  /// No description provided for @actionsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionsCopy;

  /// No description provided for @actionsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionsDelete;

  /// No description provided for @actionsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionsEdit;

  /// No description provided for @actionsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionsRemove;

  /// No description provided for @actionsResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get actionsResendCode;

  /// No description provided for @actionsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionsSave;

  /// No description provided for @actionsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get actionsSaveChanges;

  /// No description provided for @actionsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get actionsSaving;

  /// No description provided for @actionsSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get actionsSendCode;

  /// No description provided for @actionsVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get actionsVerify;

  /// No description provided for @actionsWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get actionsWarning;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @commonComingSoonDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get commonComingSoonDays;

  /// No description provided for @commonComingSoonDescription.
  ///
  /// In en, this message translates to:
  /// **'Get ready for an extraordinary experience!'**
  String get commonComingSoonDescription;

  /// No description provided for @commonComingSoonFa.
  ///
  /// In en, this message translates to:
  /// **'Coming soon...'**
  String get commonComingSoonFa;

  /// No description provided for @commonComingSoonHours.
  ///
  /// In en, this message translates to:
  /// **'hrs'**
  String get commonComingSoonHours;

  /// No description provided for @commonComingSoonMinutes.
  ///
  /// In en, this message translates to:
  /// **'mins'**
  String get commonComingSoonMinutes;

  /// No description provided for @commonComingSoonSeconds.
  ///
  /// In en, this message translates to:
  /// **'secs'**
  String get commonComingSoonSeconds;

  /// No description provided for @commonComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get commonComingSoonTitle;

  /// No description provided for @commonFormErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Please fix the following before saving:'**
  String get commonFormErrorsTitle;

  /// No description provided for @commonNa.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get commonNa;

  /// No description provided for @commonNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get commonNotification;

  /// No description provided for @commonUnsavedChangesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get commonUnsavedChangesConfirm;

  /// No description provided for @commonUnsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have edits that were not saved yet. Leave this page and lose them?'**
  String get commonUnsavedChangesMessage;

  /// No description provided for @commonUnsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get commonUnsavedChangesTitle;

  /// No description provided for @componentsCartConfirmAddToCartCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get componentsCartConfirmAddToCartCancelButton;

  /// No description provided for @componentsCartConfirmAddToCartConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get componentsCartConfirmAddToCartConfirmButton;

  /// No description provided for @componentsCartConfirmAddToCartMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to add this item to your cart?'**
  String get componentsCartConfirmAddToCartMessage;

  /// No description provided for @componentsCartConfirmAddToCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Add to Cart'**
  String get componentsCartConfirmAddToCartTitle;

  /// No description provided for @componentsFeaturedSliderAriaLabel.
  ///
  /// In en, this message translates to:
  /// **'Featured promotions'**
  String get componentsFeaturedSliderAriaLabel;

  /// Synced from web (customer): components.featured_slider.dot_label
  ///
  /// In en, this message translates to:
  /// **'Show promotion {index}'**
  String componentsFeaturedSliderDotLabel(String index);

  /// No description provided for @componentsFeaturedSliderViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get componentsFeaturedSliderViewProduct;

  /// No description provided for @componentsIdentityCardVerifiedBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get componentsIdentityCardVerifiedBadgeLabel;

  /// No description provided for @componentsIdentityCardVerifiedModalCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get componentsIdentityCardVerifiedModalCloseButton;

  /// Synced from web (customer): components.identity_card.verified_modal.message
  ///
  /// In en, this message translates to:
  /// **'This business has been verified since {date}.'**
  String componentsIdentityCardVerifiedModalMessage(String date);

  /// No description provided for @componentsIdentityCardVerifiedModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get componentsIdentityCardVerifiedModalTitle;

  /// No description provided for @componentsIdentityCardVerifiedModalUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'an unknown date'**
  String get componentsIdentityCardVerifiedModalUnknownDate;

  /// No description provided for @componentsMediaImageChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get componentsMediaImageChange;

  /// No description provided for @componentsMediaImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get componentsMediaImageRemove;

  /// No description provided for @componentsMediaImageRemoveConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get componentsMediaImageRemoveConfirmButton;

  /// No description provided for @componentsMediaImageRemoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove the current image.'**
  String get componentsMediaImageRemoveConfirmMessage;

  /// No description provided for @componentsMediaImageRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove image?'**
  String get componentsMediaImageRemoveConfirmTitle;

  /// No description provided for @componentsMediaImageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save. Please try again.'**
  String get componentsMediaImageSaveFailed;

  /// No description provided for @componentsMediaImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Please try again.'**
  String get componentsMediaImageUploadFailed;

  /// No description provided for @componentsMediaImageUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get componentsMediaImageUploading;

  /// No description provided for @componentsNotificationsAdded.
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get componentsNotificationsAdded;

  /// No description provided for @componentsNotificationsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get componentsNotificationsDelete;

  /// No description provided for @componentsNotificationsDeleteAllRead.
  ///
  /// In en, this message translates to:
  /// **'Delete all read notifications'**
  String get componentsNotificationsDeleteAllRead;

  /// No description provided for @componentsNotificationsDeleted.
  ///
  /// In en, this message translates to:
  /// **'deleted'**
  String get componentsNotificationsDeleted;

  /// No description provided for @componentsNotificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get componentsNotificationsEmpty;

  /// No description provided for @componentsNotificationsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get componentsNotificationsLoading;

  /// No description provided for @componentsNotificationsLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more...'**
  String get componentsNotificationsLoadingMore;

  /// No description provided for @componentsNotificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get componentsNotificationsMarkAllRead;

  /// No description provided for @componentsNotificationsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get componentsNotificationsNotifications;

  /// No description provided for @componentsNotificationsReturned.
  ///
  /// In en, this message translates to:
  /// **'returned'**
  String get componentsNotificationsReturned;

  /// No description provided for @componentsNotificationsSectionsOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get componentsNotificationsSectionsOrder;

  /// Synced from web (customer): components.notifications.types.order.created.body
  ///
  /// In en, this message translates to:
  /// **'From {fromBranch} around {amount} {currencyCode}'**
  String componentsNotificationsTypesOrderCreatedBody(
    String fromBranch,
    String amount,
    String currencyCode,
  );

  /// No description provided for @componentsNotificationsTypesOrderCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get componentsNotificationsTypesOrderCreatedTitle;

  /// No description provided for @componentsNotificationsUpdating.
  ///
  /// In en, this message translates to:
  /// **'updating...'**
  String get componentsNotificationsUpdating;

  /// No description provided for @componentsPhotoBrowseAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication required. Please log in.'**
  String get componentsPhotoBrowseAuthRequired;

  /// No description provided for @componentsPhotoBrowseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get componentsPhotoBrowseDelete;

  /// No description provided for @componentsPhotoBrowseDragAndDrop.
  ///
  /// In en, this message translates to:
  /// **'Drag and drop'**
  String get componentsPhotoBrowseDragAndDrop;

  /// No description provided for @componentsPhotoBrowseFileTypes.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG, GIF up to 200KB / Photo'**
  String get componentsPhotoBrowseFileTypes;

  /// No description provided for @componentsPhotoBrowseOrBrowse.
  ///
  /// In en, this message translates to:
  /// **'or browse'**
  String get componentsPhotoBrowseOrBrowse;

  /// No description provided for @componentsPhotoBrowsePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to change this image.'**
  String get componentsPhotoBrowsePermissionDenied;

  /// No description provided for @componentsPhotoBrowseSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Refreshing page...'**
  String get componentsPhotoBrowseSessionExpired;

  /// No description provided for @componentsPhotoBrowseToUpload.
  ///
  /// In en, this message translates to:
  /// **'to upload'**
  String get componentsPhotoBrowseToUpload;

  /// No description provided for @componentsPhotoBrowseUnsupportedFileType.
  ///
  /// In en, this message translates to:
  /// **'The uploaded file type is not supported.'**
  String get componentsPhotoBrowseUnsupportedFileType;

  /// No description provided for @componentsPhotoBrowseUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get componentsPhotoBrowseUploadFailed;

  /// No description provided for @componentsPhotoBrowseUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get componentsPhotoBrowseUploading;

  /// No description provided for @componentsShareCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get componentsShareCopied;

  /// No description provided for @componentsShareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy this link'**
  String get componentsShareCopyLink;

  /// No description provided for @componentsShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get componentsShareLabel;

  /// No description provided for @componentsSidebarHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get componentsSidebarHide;

  /// No description provided for @componentsTabsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get componentsTabsMore;

  /// No description provided for @customerAboutAboutPlatform.
  ///
  /// In en, this message translates to:
  /// **'This is an advanced e-commerce platform designed to meet the business needs of merchants and customers across Afghanistan. The website offers extensive, user-friendly features to simplify and expedite the buying and selling process for shops and merchants. Through this platform, merchants can showcase their products online, communicate with customers, and conduct secure transactions. This website represents a significant step in developing e-commerce in Afghanistan and will greatly contribute to the country\'s economic growth. Additionally, the platform is tailored to the specific needs of the Afghan market.'**
  String get customerAboutAboutPlatform;

  /// No description provided for @customerAboutBackToSales.
  ///
  /// In en, this message translates to:
  /// **'Back to Sales'**
  String get customerAboutBackToSales;

  /// No description provided for @customerAboutDownloadAppDownloadOn.
  ///
  /// In en, this message translates to:
  /// **'Download on'**
  String get customerAboutDownloadAppDownloadOn;

  /// No description provided for @customerAboutDownloadAppGetOn.
  ///
  /// In en, this message translates to:
  /// **'Get on'**
  String get customerAboutDownloadAppGetOn;

  /// No description provided for @customerAboutDownloadAppUseAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Use anywhere'**
  String get customerAboutDownloadAppUseAnywhere;

  /// No description provided for @customerAboutDownloadAppUseAnywhereNote.
  ///
  /// In en, this message translates to:
  /// **'Enjoy seamless use of the Layatanahi app on your mobile device.'**
  String get customerAboutDownloadAppUseAnywhereNote;

  /// No description provided for @customerAboutEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to receive the latest news, updates, and developments across various fields.'**
  String get customerAboutEmailDescription;

  /// No description provided for @customerAboutEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get customerAboutEmailTitle;

  /// No description provided for @customerAboutPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'To learn more about your information. Please read our privacy policy '**
  String get customerAboutPrivacyNote;

  /// No description provided for @customerAboutRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get customerAboutRead;

  /// No description provided for @customerAboutSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get customerAboutSubscribe;

  /// No description provided for @customerAboutTableOrderedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get customerAboutTableOrderedQuantity;

  /// No description provided for @customerAboutTableProductName.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get customerAboutTableProductName;

  /// No description provided for @customerAboutTableSku.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get customerAboutTableSku;

  /// No description provided for @customerAboutTableTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get customerAboutTableTotalPrice;

  /// No description provided for @customerAboutTableUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get customerAboutTableUnitPrice;

  /// No description provided for @customerAboutTargetPlatform.
  ///
  /// In en, this message translates to:
  /// **'By creating a secure and efficient business environment, we aim to provide new opportunities for merchants and sellers nationwide and facilitate access to larger markets. With this website, commerce in Afghanistan enters a new phase where speed, security, and ease are prioritized.'**
  String get customerAboutTargetPlatform;

  /// No description provided for @customerAboutViewBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch:'**
  String get customerAboutViewBranchLabel;

  /// No description provided for @customerAboutViewCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get customerAboutViewCurrencyLabel;

  /// No description provided for @customerAboutViewCustomerContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer Contact:'**
  String get customerAboutViewCustomerContactLabel;

  /// No description provided for @customerAboutViewCustomerInfo.
  ///
  /// In en, this message translates to:
  /// **'Customer Info'**
  String get customerAboutViewCustomerInfo;

  /// No description provided for @customerAboutViewCustomerInvoice.
  ///
  /// In en, this message translates to:
  /// **'Customer Sale Invoice'**
  String get customerAboutViewCustomerInvoice;

  /// No description provided for @customerAboutViewCustomerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer:'**
  String get customerAboutViewCustomerLabel;

  /// No description provided for @customerAboutViewCustomerSale.
  ///
  /// In en, this message translates to:
  /// **'Customer Sale'**
  String get customerAboutViewCustomerSale;

  /// No description provided for @customerAboutViewDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date:'**
  String get customerAboutViewDateLabel;

  /// No description provided for @customerAboutViewExternalLabel.
  ///
  /// In en, this message translates to:
  /// **'External'**
  String get customerAboutViewExternalLabel;

  /// No description provided for @customerAboutViewGrandTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Grand Total:'**
  String get customerAboutViewGrandTotalLabel;

  /// No description provided for @customerAboutViewInternalInvoice.
  ///
  /// In en, this message translates to:
  /// **'Internal Sale Invoice'**
  String get customerAboutViewInternalInvoice;

  /// No description provided for @customerAboutViewInternalLabel.
  ///
  /// In en, this message translates to:
  /// **'Internal'**
  String get customerAboutViewInternalLabel;

  /// No description provided for @customerAboutViewInternalSale.
  ///
  /// In en, this message translates to:
  /// **'Internal Sale'**
  String get customerAboutViewInternalSale;

  /// No description provided for @customerAboutViewInvoiceNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice #:'**
  String get customerAboutViewInvoiceNumberLabel;

  /// No description provided for @customerAboutViewInvoiceTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice Type:'**
  String get customerAboutViewInvoiceTypeLabel;

  /// No description provided for @customerAboutViewIssuingBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Issuing Branch:'**
  String get customerAboutViewIssuingBranchLabel;

  /// No description provided for @customerAboutViewNa.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get customerAboutViewNa;

  /// No description provided for @customerAboutViewNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale Not Found'**
  String get customerAboutViewNotFound;

  /// No description provided for @customerAboutViewNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The sale you are looking for does not exist or was deleted or you don\'t have permission to access it.'**
  String get customerAboutViewNotFoundMessage;

  /// No description provided for @customerAboutViewPaymentInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment Info'**
  String get customerAboutViewPaymentInfo;

  /// No description provided for @customerAboutViewReceivingBranchInfo.
  ///
  /// In en, this message translates to:
  /// **'Receiving Branch Info'**
  String get customerAboutViewReceivingBranchInfo;

  /// No description provided for @customerAboutViewReceivingBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiving Branch:'**
  String get customerAboutViewReceivingBranchLabel;

  /// No description provided for @customerAboutViewSaleIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Sale ID:'**
  String get customerAboutViewSaleIdLabel;

  /// No description provided for @customerAboutViewSaleInfo.
  ///
  /// In en, this message translates to:
  /// **'Sale Info'**
  String get customerAboutViewSaleInfo;

  /// No description provided for @customerAboutViewStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get customerAboutViewStatusLabel;

  /// No description provided for @customerAboutViewSubTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub Total:'**
  String get customerAboutViewSubTotalLabel;

  /// No description provided for @customerAboutViewTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax:'**
  String get customerAboutViewTaxLabel;

  /// No description provided for @customerAboutViewTitle.
  ///
  /// In en, this message translates to:
  /// **'View Sale'**
  String get customerAboutViewTitle;

  /// No description provided for @customerAboutViewTotalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount:'**
  String get customerAboutViewTotalAmountLabel;

  /// No description provided for @customerAboutWhatIs.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get customerAboutWhatIs;

  /// No description provided for @customerAboutWhyCreated.
  ///
  /// In en, this message translates to:
  /// **'Why was it created?'**
  String get customerAboutWhyCreated;

  /// No description provided for @customerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon...'**
  String get customerComingSoon;

  /// No description provided for @customerContactDescription.
  ///
  /// In en, this message translates to:
  /// **'Our contact page serves as a bridge between users, sellers, and the support team, designed to make communication simpler and more effective. Through this page, you can share your questions, suggestions, or concerns with us. We are always ready to address your needs and provide you with a better experience. This page reflects our commitment to transparency and improving e-commerce in Afghanistan. For any questions or suggestions, our support team is ready to assist.'**
  String get customerContactDescription;

  /// No description provided for @customerContactFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Fill out this form to contact our support team'**
  String get customerContactFormDescription;

  /// No description provided for @customerContactWhy.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get customerContactWhy;

  /// No description provided for @customerGoToLoginPage.
  ///
  /// In en, this message translates to:
  /// **'Go to login page'**
  String get customerGoToLoginPage;

  /// No description provided for @customerProfile.
  ///
  /// In en, this message translates to:
  /// **'Your Profile'**
  String get customerProfile;

  /// No description provided for @customerSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get customerSearchPlaceholder;

  /// No description provided for @customerWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Customer!'**
  String get customerWelcome;

  /// No description provided for @customerList.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customerList;

  /// No description provided for @customerNavAbout.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get customerNavAbout;

  /// No description provided for @customerNavBackToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get customerNavBackToTop;

  /// No description provided for @customerNavContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get customerNavContact;

  /// No description provided for @customerNavDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get customerNavDiscover;

  /// No description provided for @customerNavGoToBusiness.
  ///
  /// In en, this message translates to:
  /// **'Go to Business'**
  String get customerNavGoToBusiness;

  /// No description provided for @customerNavGoToCart.
  ///
  /// In en, this message translates to:
  /// **'Go to Cart'**
  String get customerNavGoToCart;

  /// No description provided for @customerNavGoToLoginPage.
  ///
  /// In en, this message translates to:
  /// **'Go to login page'**
  String get customerNavGoToLoginPage;

  /// No description provided for @customerNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get customerNavHome;

  /// No description provided for @customerNavLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get customerNavLanguage;

  /// No description provided for @customerNavLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get customerNavLogin;

  /// No description provided for @customerNavMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get customerNavMarketplace;

  /// No description provided for @customerNavProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get customerNavProducts;

  /// No description provided for @dailyActivity.
  ///
  /// In en, this message translates to:
  /// **'Daily User Activity'**
  String get dailyActivity;

  /// No description provided for @dailySales.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales Chart'**
  String get dailySales;

  /// No description provided for @dailySalesViews.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales views'**
  String get dailySalesViews;

  /// No description provided for @dailyView.
  ///
  /// In en, this message translates to:
  /// **'Daily Views'**
  String get dailyView;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Explore a world of customizable products with beautiful designs and user-friendly experiences, crafted to enhance your shopping journey.'**
  String get description;

  /// No description provided for @footerCompanyAbout.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get footerCompanyAbout;

  /// No description provided for @footerCompanyCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get footerCompanyCompany;

  /// No description provided for @footerCompanyJobs.
  ///
  /// In en, this message translates to:
  /// **'Career Opportunities'**
  String get footerCompanyJobs;

  /// No description provided for @footerCompanyJoinB2b.
  ///
  /// In en, this message translates to:
  /// **'Join as a Supplier'**
  String get footerCompanyJoinB2b;

  /// No description provided for @footerCompanyJoinStore.
  ///
  /// In en, this message translates to:
  /// **'Join as a Store'**
  String get footerCompanyJoinStore;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 '**
  String get footerCopyright;

  /// No description provided for @footerHelpContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get footerHelpContact;

  /// No description provided for @footerHelpDari.
  ///
  /// In en, this message translates to:
  /// **'Dari'**
  String get footerHelpDari;

  /// No description provided for @footerHelpFaqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get footerHelpFaqs;

  /// No description provided for @footerHelpHelp.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get footerHelpHelp;

  /// No description provided for @footerHelpLiveChat.
  ///
  /// In en, this message translates to:
  /// **'Live Chat'**
  String get footerHelpLiveChat;

  /// No description provided for @footerLanguagesDari.
  ///
  /// In en, this message translates to:
  /// **'Dari'**
  String get footerLanguagesDari;

  /// No description provided for @footerLanguagesEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get footerLanguagesEnglish;

  /// No description provided for @footerLanguagesLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get footerLanguagesLanguages;

  /// No description provided for @footerLanguagesPashto.
  ///
  /// In en, this message translates to:
  /// **'Pashto'**
  String get footerLanguagesPashto;

  /// No description provided for @footerLegalAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get footerLegalAccessibility;

  /// No description provided for @footerLegalLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get footerLegalLegal;

  /// No description provided for @footerLegalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get footerLegalPrivacy;

  /// No description provided for @footerLegalReturns.
  ///
  /// In en, this message translates to:
  /// **'Return Policy'**
  String get footerLegalReturns;

  /// No description provided for @footerLegalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get footerLegalTerms;

  /// No description provided for @footerServicesCompanyReview.
  ///
  /// In en, this message translates to:
  /// **'Company Review'**
  String get footerServicesCompanyReview;

  /// No description provided for @footerServicesECommerce.
  ///
  /// In en, this message translates to:
  /// **'E-commerce'**
  String get footerServicesECommerce;

  /// No description provided for @footerServicesOptimisations.
  ///
  /// In en, this message translates to:
  /// **'Return Policy'**
  String get footerServicesOptimisations;

  /// No description provided for @footerServicesServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get footerServicesServices;

  /// No description provided for @formCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get formCompany;

  /// No description provided for @formEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get formEmail;

  /// No description provided for @formErrPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a complete and valid phone number!'**
  String get formErrPhoneRequired;

  /// No description provided for @formErrRequired.
  ///
  /// In en, this message translates to:
  /// **'Required!'**
  String get formErrRequired;

  /// No description provided for @formFirstname.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get formFirstname;

  /// No description provided for @formLastname.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get formLastname;

  /// No description provided for @formMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get formMessage;

  /// No description provided for @formMessagesErrorsRequiredCompany.
  ///
  /// In en, this message translates to:
  /// **'Company name is required.'**
  String get formMessagesErrorsRequiredCompany;

  /// No description provided for @formMessagesErrorsRequiredEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address is required.'**
  String get formMessagesErrorsRequiredEmail;

  /// No description provided for @formMessagesErrorsRequiredFirstname.
  ///
  /// In en, this message translates to:
  /// **'First name is required.'**
  String get formMessagesErrorsRequiredFirstname;

  /// No description provided for @formMessagesErrorsRequiredLastname.
  ///
  /// In en, this message translates to:
  /// **'Last name is required.'**
  String get formMessagesErrorsRequiredLastname;

  /// No description provided for @formMessagesErrorsRequiredPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get formMessagesErrorsRequiredPhone;

  /// No description provided for @formPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get formPhone;

  /// No description provided for @formPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'To learn more about your information, please read our privacy policy '**
  String get formPrivacyNote;

  /// No description provided for @formRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get formRead;

  /// No description provided for @formSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get formSend;

  /// No description provided for @generalFinalTotal.
  ///
  /// In en, this message translates to:
  /// **'Final Total'**
  String get generalFinalTotal;

  /// No description provided for @generalLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more...'**
  String get generalLoadingMore;

  /// No description provided for @generalTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get generalTotal;

  /// No description provided for @inventoryList.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryList;

  /// No description provided for @layatanahi.
  ///
  /// In en, this message translates to:
  /// **'Layatanahi'**
  String get layatanahi;

  /// No description provided for @monthlyActivity.
  ///
  /// In en, this message translates to:
  /// **'30 Days User Activity'**
  String get monthlyActivity;

  /// No description provided for @pagesAuth2faChallengeAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code from your authenticator app.'**
  String get pagesAuth2faChallengeAppDesc;

  /// No description provided for @pagesAuth2faChallengeCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get pagesAuth2faChallengeCodeLabel;

  /// No description provided for @pagesAuth2faChallengeEmailDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code sent to your email address.'**
  String get pagesAuth2faChallengeEmailDesc;

  /// No description provided for @pagesAuth2faChallengeRecoveryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery Code'**
  String get pagesAuth2faChallengeRecoveryCodeLabel;

  /// No description provided for @pagesAuth2faChallengeRecoveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter one of your emergency recovery codes.'**
  String get pagesAuth2faChallengeRecoveryDesc;

  /// No description provided for @pagesAuth2faChallengeSelectMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Method'**
  String get pagesAuth2faChallengeSelectMethod;

  /// No description provided for @pagesAuth2faChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Verification'**
  String get pagesAuth2faChallengeTitle;

  /// No description provided for @pagesAuth2faChallengeTrustDevice.
  ///
  /// In en, this message translates to:
  /// **'Trust this device for 30 days'**
  String get pagesAuth2faChallengeTrustDevice;

  /// No description provided for @pagesAuth2faChallengeUseAuthCode.
  ///
  /// In en, this message translates to:
  /// **'Use an authentication code'**
  String get pagesAuth2faChallengeUseAuthCode;

  /// No description provided for @pagesAuth2faChallengeUseRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get pagesAuth2faChallengeUseRecoveryCode;

  /// No description provided for @pagesAuthFieldsConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get pagesAuthFieldsConfirmPassword;

  /// No description provided for @pagesAuthFieldsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pagesAuthFieldsEmail;

  /// No description provided for @pagesAuthFieldsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pagesAuthFieldsPassword;

  /// No description provided for @pagesAuthForgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get pagesAuthForgotPasswordBackToLogin;

  /// No description provided for @pagesAuthForgotPasswordEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address for your account.'**
  String get pagesAuthForgotPasswordEmailHelp;

  /// No description provided for @pagesAuthForgotPasswordInstructions.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Enter your email address and we will send you a reset link.'**
  String get pagesAuthForgotPasswordInstructions;

  /// No description provided for @pagesAuthForgotPasswordSendLink.
  ///
  /// In en, this message translates to:
  /// **'Email Password Reset Link'**
  String get pagesAuthForgotPasswordSendLink;

  /// No description provided for @pagesAuthForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get pagesAuthForgotPasswordTitle;

  /// No description provided for @pagesAuthJoinUsToday.
  ///
  /// In en, this message translates to:
  /// **'Join us today'**
  String get pagesAuthJoinUsToday;

  /// No description provided for @pagesAuthLayoutBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get pagesAuthLayoutBackToHome;

  /// No description provided for @pagesAuthLoginAccountDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deactivated. Please contact support for assistance.'**
  String get pagesAuthLoginAccountDeactivated;

  /// No description provided for @pagesAuthLoginEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address associated with your account.'**
  String get pagesAuthLoginEmailHelp;

  /// No description provided for @pagesAuthLoginFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get pagesAuthLoginFacebook;

  /// No description provided for @pagesAuthLoginGoToLoginPage.
  ///
  /// In en, this message translates to:
  /// **'Go to login page'**
  String get pagesAuthLoginGoToLoginPage;

  /// No description provided for @pagesAuthLoginGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get pagesAuthLoginGoogle;

  /// No description provided for @pagesAuthLoginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials!'**
  String get pagesAuthLoginInvalidCredentials;

  /// No description provided for @pagesAuthLoginNotMember.
  ///
  /// In en, this message translates to:
  /// **'Not a member yet?'**
  String get pagesAuthLoginNotMember;

  /// No description provided for @pagesAuthLoginPasskey.
  ///
  /// In en, this message translates to:
  /// **'Continue with Passkey'**
  String get pagesAuthLoginPasskey;

  /// No description provided for @pagesAuthLoginPasskeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The provided passkey is not recognized or is invalid.'**
  String get pagesAuthLoginPasskeyInvalid;

  /// No description provided for @pagesAuthLoginPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue.'**
  String get pagesAuthLoginPasswordHelp;

  /// No description provided for @pagesAuthLoginProcessing.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get pagesAuthLoginProcessing;

  /// No description provided for @pagesAuthLoginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get pagesAuthLoginSubmit;

  /// No description provided for @pagesAuthLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'You are employee'**
  String get pagesAuthLoginSuccess;

  /// No description provided for @pagesAuthLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get pagesAuthLoginTitle;

  /// No description provided for @pagesAuthLoginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! Please sign in to continue.'**
  String get pagesAuthLoginWelcomeBack;

  /// No description provided for @pagesAuthLoginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'The provided credentials are incorrect.'**
  String get pagesAuthLoginWrongCredentials;

  /// No description provided for @pagesAuthLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get pagesAuthLogout;

  /// No description provided for @pagesAuthOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get pagesAuthOr;

  /// No description provided for @pagesAuthRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again in 10 minutes.'**
  String get pagesAuthRateLimit;

  /// No description provided for @pagesAuthRegisterAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get pagesAuthRegisterAlreadyRegistered;

  /// No description provided for @pagesAuthRegisterEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get pagesAuthRegisterEmailHelp;

  /// No description provided for @pagesAuthRegisterFirstNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name.'**
  String get pagesAuthRegisterFirstNameHelp;

  /// No description provided for @pagesAuthRegisterLastNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name.'**
  String get pagesAuthRegisterLastNameHelp;

  /// No description provided for @pagesAuthRegisterNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Use your real name as it appears on official documents.'**
  String get pagesAuthRegisterNameHelp;

  /// No description provided for @pagesAuthRegisterPasswordConfirmationHelp.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password to confirm it.'**
  String get pagesAuthRegisterPasswordConfirmationHelp;

  /// No description provided for @pagesAuthRegisterPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a strong password with at least 8 characters.'**
  String get pagesAuthRegisterPasswordHelp;

  /// No description provided for @pagesAuthRegisterProcessing.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get pagesAuthRegisterProcessing;

  /// No description provided for @pagesAuthRegisterSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get pagesAuthRegisterSubmit;

  /// No description provided for @pagesAuthRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get pagesAuthRegisterTitle;

  /// No description provided for @pagesAuthRegisterWelcome.
  ///
  /// In en, this message translates to:
  /// **'Create your account to get started.'**
  String get pagesAuthRegisterWelcome;

  /// No description provided for @pagesAuthRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get pagesAuthRememberMe;

  /// No description provided for @pagesAuthResetPasswordEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Please enter your account email.'**
  String get pagesAuthResetPasswordEmailHelp;

  /// No description provided for @pagesAuthResetPasswordPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with one uppercase letter and one number.'**
  String get pagesAuthResetPasswordPasswordHelp;

  /// No description provided for @pagesAuthResetPasswordProcessing.
  ///
  /// In en, this message translates to:
  /// **'Resetting...'**
  String get pagesAuthResetPasswordProcessing;

  /// No description provided for @pagesAuthResetPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get pagesAuthResetPasswordSubmit;

  /// No description provided for @pagesAuthResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for your account.'**
  String get pagesAuthResetPasswordSubtitle;

  /// No description provided for @pagesAuthResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get pagesAuthResetPasswordTitle;

  /// No description provided for @pagesAuthSuccess.
  ///
  /// In en, this message translates to:
  /// **'You are employee'**
  String get pagesAuthSuccess;

  /// No description provided for @pagesAuthVerifyEmailInstructions.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address by clicking on the link we just emailed to you. If you didn\'t receive the email, we will gladly send you another.'**
  String get pagesAuthVerifyEmailInstructions;

  /// No description provided for @pagesAuthVerifyEmailLogoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get pagesAuthVerifyEmailLogoutButton;

  /// No description provided for @pagesAuthVerifyEmailResendButton.
  ///
  /// In en, this message translates to:
  /// **'Resend Verification Email'**
  String get pagesAuthVerifyEmailResendButton;

  /// No description provided for @pagesAuthVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get pagesAuthVerifyEmailTitle;

  /// No description provided for @pagesAuthVerifyEmailVerificationLinkSent.
  ///
  /// In en, this message translates to:
  /// **'A new verification link has been sent to the email address you provided during registration.'**
  String get pagesAuthVerifyEmailVerificationLinkSent;

  /// No description provided for @pagesCustomer2faChallengeAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code from your authenticator app.'**
  String get pagesCustomer2faChallengeAppDesc;

  /// No description provided for @pagesCustomer2faChallengeCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get pagesCustomer2faChallengeCodeLabel;

  /// No description provided for @pagesCustomer2faChallengeEmailDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code sent to your email address.'**
  String get pagesCustomer2faChallengeEmailDesc;

  /// No description provided for @pagesCustomer2faChallengeRecoveryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery Code'**
  String get pagesCustomer2faChallengeRecoveryCodeLabel;

  /// No description provided for @pagesCustomer2faChallengeRecoveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter one of your emergency recovery codes.'**
  String get pagesCustomer2faChallengeRecoveryDesc;

  /// No description provided for @pagesCustomer2faChallengeSelectMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Method'**
  String get pagesCustomer2faChallengeSelectMethod;

  /// No description provided for @pagesCustomer2faChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Verification'**
  String get pagesCustomer2faChallengeTitle;

  /// No description provided for @pagesCustomer2faChallengeTrustDevice.
  ///
  /// In en, this message translates to:
  /// **'Trust this device for 30 days'**
  String get pagesCustomer2faChallengeTrustDevice;

  /// No description provided for @pagesCustomer2faChallengeUseAuthCode.
  ///
  /// In en, this message translates to:
  /// **'Use an authentication code'**
  String get pagesCustomer2faChallengeUseAuthCode;

  /// No description provided for @pagesCustomer2faChallengeUseRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get pagesCustomer2faChallengeUseRecoveryCode;

  /// No description provided for @pagesCustomerAbout.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get pagesCustomerAbout;

  /// No description provided for @pagesCustomerChatbotAiWorking.
  ///
  /// In en, this message translates to:
  /// **'AI is working'**
  String get pagesCustomerChatbotAiWorking;

  /// No description provided for @pagesCustomerChatbotAskPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about products, brands or services...'**
  String get pagesCustomerChatbotAskPlaceholder;

  /// No description provided for @pagesCustomerChatbotAssistantName.
  ///
  /// In en, this message translates to:
  /// **'Layatanahi Shopping Assistant'**
  String get pagesCustomerChatbotAssistantName;

  /// No description provided for @pagesCustomerChatbotClearHistoryButton.
  ///
  /// In en, this message translates to:
  /// **'Clear chat history'**
  String get pagesCustomerChatbotClearHistoryButton;

  /// No description provided for @pagesCustomerChatbotClearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all chat history?'**
  String get pagesCustomerChatbotClearHistoryConfirm;

  /// No description provided for @pagesCustomerChatbotCloseHistory.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pagesCustomerChatbotCloseHistory;

  /// No description provided for @pagesCustomerChatbotGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get pagesCustomerChatbotGenericError;

  /// No description provided for @pagesCustomerChatbotGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am your Layatanahi Shopping Assistant. How can I help you today?'**
  String get pagesCustomerChatbotGreeting;

  /// No description provided for @pagesCustomerChatbotGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get pagesCustomerChatbotGuest;

  /// No description provided for @pagesCustomerChatbotHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get pagesCustomerChatbotHistory;

  /// No description provided for @pagesCustomerChatbotHistoryEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get pagesCustomerChatbotHistoryEarlier;

  /// No description provided for @pagesCustomerChatbotHistoryPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pagesCustomerChatbotHistoryPinned;

  /// No description provided for @pagesCustomerChatbotHistoryToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pagesCustomerChatbotHistoryToday;

  /// No description provided for @pagesCustomerChatbotHistoryYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get pagesCustomerChatbotHistoryYesterday;

  /// No description provided for @pagesCustomerChatbotKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Enter to send · Shift+Enter for a new line'**
  String get pagesCustomerChatbotKeyboardHint;

  /// No description provided for @pagesCustomerChatbotListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get pagesCustomerChatbotListening;

  /// No description provided for @pagesCustomerChatbotLiveActive.
  ///
  /// In en, this message translates to:
  /// **'Live voice on'**
  String get pagesCustomerChatbotLiveActive;

  /// No description provided for @pagesCustomerChatbotLiveConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting live voice...'**
  String get pagesCustomerChatbotLiveConnecting;

  /// No description provided for @pagesCustomerChatbotLiveError.
  ///
  /// In en, this message translates to:
  /// **'Live voice is unavailable.'**
  String get pagesCustomerChatbotLiveError;

  /// No description provided for @pagesCustomerChatbotLiveLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave live voice'**
  String get pagesCustomerChatbotLiveLeave;

  /// No description provided for @pagesCustomerChatbotLiveListening.
  ///
  /// In en, this message translates to:
  /// **'Listening to you...'**
  String get pagesCustomerChatbotLiveListening;

  /// No description provided for @pagesCustomerChatbotLiveMode.
  ///
  /// In en, this message translates to:
  /// **'Live voice'**
  String get pagesCustomerChatbotLiveMode;

  /// No description provided for @pagesCustomerChatbotLiveSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking...'**
  String get pagesCustomerChatbotLiveSpeaking;

  /// No description provided for @pagesCustomerChatbotLiveStarted.
  ///
  /// In en, this message translates to:
  /// **'Live voice started'**
  String get pagesCustomerChatbotLiveStarted;

  /// No description provided for @pagesCustomerChatbotLiveUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser does not support live voice.'**
  String get pagesCustomerChatbotLiveUnsupported;

  /// No description provided for @pagesCustomerChatbotMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard'**
  String get pagesCustomerChatbotMessageCopied;

  /// No description provided for @pagesCustomerChatbotMicError.
  ///
  /// In en, this message translates to:
  /// **'Could not access microphone'**
  String get pagesCustomerChatbotMicError;

  /// No description provided for @pagesCustomerChatbotMoveToEnd.
  ///
  /// In en, this message translates to:
  /// **'Move to end'**
  String get pagesCustomerChatbotMoveToEnd;

  /// No description provided for @pagesCustomerChatbotMoveToStart.
  ///
  /// In en, this message translates to:
  /// **'Move to start'**
  String get pagesCustomerChatbotMoveToStart;

  /// No description provided for @pagesCustomerChatbotNewChat.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get pagesCustomerChatbotNewChat;

  /// No description provided for @pagesCustomerChatbotNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No conversation history'**
  String get pagesCustomerChatbotNoHistory;

  /// No description provided for @pagesCustomerChatbotNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching chats'**
  String get pagesCustomerChatbotNoSearchResults;

  /// No description provided for @pagesCustomerChatbotOnlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online & Ready to help'**
  String get pagesCustomerChatbotOnlineStatus;

  /// No description provided for @pagesCustomerChatbotPinChat.
  ///
  /// In en, this message translates to:
  /// **'Pin chat'**
  String get pagesCustomerChatbotPinChat;

  /// No description provided for @pagesCustomerChatbotProcessError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, I had trouble processing that.'**
  String get pagesCustomerChatbotProcessError;

  /// No description provided for @pagesCustomerChatbotQuickBrowseBrands.
  ///
  /// In en, this message translates to:
  /// **'Show me popular brands'**
  String get pagesCustomerChatbotQuickBrowseBrands;

  /// No description provided for @pagesCustomerChatbotQuickCheckPrice.
  ///
  /// In en, this message translates to:
  /// **'How much does the latest phone cost?'**
  String get pagesCustomerChatbotQuickCheckPrice;

  /// No description provided for @pagesCustomerChatbotQuickFindBusiness.
  ///
  /// In en, this message translates to:
  /// **'Where is the nearest branch?'**
  String get pagesCustomerChatbotQuickFindBusiness;

  /// No description provided for @pagesCustomerChatbotQuickSearchProduct.
  ///
  /// In en, this message translates to:
  /// **'Find a product'**
  String get pagesCustomerChatbotQuickSearchProduct;

  /// No description provided for @pagesCustomerChatbotRecentChats.
  ///
  /// In en, this message translates to:
  /// **'Recent Chats'**
  String get pagesCustomerChatbotRecentChats;

  /// No description provided for @pagesCustomerChatbotRenameChat.
  ///
  /// In en, this message translates to:
  /// **'Rename chat'**
  String get pagesCustomerChatbotRenameChat;

  /// No description provided for @pagesCustomerChatbotScrollToBottom.
  ///
  /// In en, this message translates to:
  /// **'Scroll to latest'**
  String get pagesCustomerChatbotScrollToBottom;

  /// No description provided for @pagesCustomerChatbotSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get pagesCustomerChatbotSearchHistory;

  /// No description provided for @pagesCustomerChatbotSearchingProducts.
  ///
  /// In en, this message translates to:
  /// **'Searching products...'**
  String get pagesCustomerChatbotSearchingProducts;

  /// No description provided for @pagesCustomerChatbotSeeAllOnDiscover.
  ///
  /// In en, this message translates to:
  /// **'See all results'**
  String get pagesCustomerChatbotSeeAllOnDiscover;

  /// No description provided for @pagesCustomerChatbotSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get pagesCustomerChatbotSendMessage;

  /// No description provided for @pagesCustomerChatbotStartVoice.
  ///
  /// In en, this message translates to:
  /// **'Start voice command'**
  String get pagesCustomerChatbotStartVoice;

  /// No description provided for @pagesCustomerChatbotStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get pagesCustomerChatbotStopRecording;

  /// No description provided for @pagesCustomerChatbotSuggestedFollowups.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get pagesCustomerChatbotSuggestedFollowups;

  /// No description provided for @pagesCustomerChatbotThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get pagesCustomerChatbotThinking;

  /// No description provided for @pagesCustomerChatbotUnpinChat.
  ///
  /// In en, this message translates to:
  /// **'Unpin chat'**
  String get pagesCustomerChatbotUnpinChat;

  /// No description provided for @pagesCustomerChatbotUntitledChat.
  ///
  /// In en, this message translates to:
  /// **'Untitled Chat'**
  String get pagesCustomerChatbotUntitledChat;

  /// No description provided for @pagesCustomerChatbotVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get pagesCustomerChatbotVoiceMessage;

  /// No description provided for @pagesCustomerChatbotWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask me about a product, a brand, a category or a branch of any store on Layatanahi.'**
  String get pagesCustomerChatbotWelcomeSubtitle;

  /// No description provided for @pagesCustomerChatbotWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find products, brands and stores'**
  String get pagesCustomerChatbotWelcomeTitle;

  /// No description provided for @pagesCustomerCompanyJoinAdminDeptNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Administration department is not configured.'**
  String get pagesCustomerCompanyJoinAdminDeptNotConfigured;

  /// No description provided for @pagesCustomerCompanyJoinAlreadyEmployee.
  ///
  /// In en, this message translates to:
  /// **'You are already registered as an employee and cannot create a new business join request.'**
  String get pagesCustomerCompanyJoinAlreadyEmployee;

  /// No description provided for @pagesCustomerCompanyJoinAlreadyEmployeeStore.
  ///
  /// In en, this message translates to:
  /// **'You are already an employee in another business branch and cannot submit this request.'**
  String get pagesCustomerCompanyJoinAlreadyEmployeeStore;

  /// No description provided for @pagesCustomerCompanyJoinBranchNotFound.
  ///
  /// In en, this message translates to:
  /// **'Branch not found for this request.'**
  String get pagesCustomerCompanyJoinBranchNotFound;

  /// No description provided for @pagesCustomerCompanyJoinBranchTranslationLangRequired.
  ///
  /// In en, this message translates to:
  /// **'Branch translation language is required.'**
  String get pagesCustomerCompanyJoinBranchTranslationLangRequired;

  /// No description provided for @pagesCustomerCompanyJoinBranchTranslationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Branch translation not found.'**
  String get pagesCustomerCompanyJoinBranchTranslationNotFound;

  /// No description provided for @pagesCustomerCompanyJoinBranchUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'The branch username is already taken.'**
  String get pagesCustomerCompanyJoinBranchUsernameTaken;

  /// No description provided for @pagesCustomerCompanyJoinBusinessNotFound.
  ///
  /// In en, this message translates to:
  /// **'Business not found for this request.'**
  String get pagesCustomerCompanyJoinBusinessNotFound;

  /// No description provided for @pagesCustomerCompanyJoinBusinessTranslationLangRequired.
  ///
  /// In en, this message translates to:
  /// **'Business translation language is required.'**
  String get pagesCustomerCompanyJoinBusinessTranslationLangRequired;

  /// No description provided for @pagesCustomerCompanyJoinBusinessTranslationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Business translation not found.'**
  String get pagesCustomerCompanyJoinBusinessTranslationNotFound;

  /// No description provided for @pagesCustomerCompanyJoinCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pagesCustomerCompanyJoinCompleted;

  /// No description provided for @pagesCustomerCompanyJoinErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while submitting your request. Please try again or contact support.'**
  String get pagesCustomerCompanyJoinErrorMessage;

  /// No description provided for @pagesCustomerCompanyJoinJoinAsSupplier.
  ///
  /// In en, this message translates to:
  /// **'Business and main branches are the same'**
  String get pagesCustomerCompanyJoinJoinAsSupplier;

  /// No description provided for @pagesCustomerCompanyJoinJoinAsSupplierDesc.
  ///
  /// In en, this message translates to:
  /// **'Check this if your business and main branch details are the same. We will automatically create the main branch using your business details so you don\'t have to fill them.'**
  String get pagesCustomerCompanyJoinJoinAsSupplierDesc;

  /// No description provided for @pagesCustomerCompanyJoinNoEmployeeManager.
  ///
  /// In en, this message translates to:
  /// **'No employee exists to assign as a temporary branch manager.'**
  String get pagesCustomerCompanyJoinNoEmployeeManager;

  /// No description provided for @pagesCustomerCompanyJoinPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get pagesCustomerCompanyJoinPhoneNumber;

  /// No description provided for @pagesCustomerCompanyJoinSectionUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Section updated successfully.'**
  String get pagesCustomerCompanyJoinSectionUpdatedSuccess;

  /// No description provided for @pagesCustomerCompanyJoinStep.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get pagesCustomerCompanyJoinStep;

  /// No description provided for @pagesCustomerCompanyJoinStepsBranchDetails.
  ///
  /// In en, this message translates to:
  /// **'Branch Details'**
  String get pagesCustomerCompanyJoinStepsBranchDetails;

  /// No description provided for @pagesCustomerCompanyJoinStepsBranchDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure your main branch details'**
  String get pagesCustomerCompanyJoinStepsBranchDetailsDesc;

  /// No description provided for @pagesCustomerCompanyJoinStepsBranchTranslations.
  ///
  /// In en, this message translates to:
  /// **'Branch Translations'**
  String get pagesCustomerCompanyJoinStepsBranchTranslations;

  /// No description provided for @pagesCustomerCompanyJoinStepsBranchTranslationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add translations for your main branch'**
  String get pagesCustomerCompanyJoinStepsBranchTranslationsDesc;

  /// No description provided for @pagesCustomerCompanyJoinStepsBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Business Details'**
  String get pagesCustomerCompanyJoinStepsBusinessDetails;

  /// No description provided for @pagesCustomerCompanyJoinStepsBusinessDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your business profile and information'**
  String get pagesCustomerCompanyJoinStepsBusinessDetailsDesc;

  /// No description provided for @pagesCustomerCompanyJoinStepsBusinessTranslations.
  ///
  /// In en, this message translates to:
  /// **'Business Translations'**
  String get pagesCustomerCompanyJoinStepsBusinessTranslations;

  /// No description provided for @pagesCustomerCompanyJoinStepsBusinessTranslationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add translations for different languages'**
  String get pagesCustomerCompanyJoinStepsBusinessTranslationsDesc;

  /// No description provided for @pagesCustomerCompanyJoinStepsReviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Review & Submit'**
  String get pagesCustomerCompanyJoinStepsReviewSubmit;

  /// No description provided for @pagesCustomerCompanyJoinStepsReviewSubmitDesc.
  ///
  /// In en, this message translates to:
  /// **'Accept terms and submit your application'**
  String get pagesCustomerCompanyJoinStepsReviewSubmitDesc;

  /// No description provided for @pagesCustomerCompanyJoinSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your business join request has been submitted and is waiting for support review. Please log in again later to check its status.'**
  String get pagesCustomerCompanyJoinSuccessMessage;

  /// No description provided for @pagesCustomerContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get pagesCustomerContact;

  /// No description provided for @pagesCustomerDiscoverBranchListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverBranchListPageTitle;

  /// No description provided for @pagesCustomerDiscoverBranchListResourceName.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverBranchListResourceName;

  /// No description provided for @pagesCustomerDiscoverBranchViewBrowseBranches.
  ///
  /// In en, this message translates to:
  /// **'Browse Branches'**
  String get pagesCustomerDiscoverBranchViewBrowseBranches;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get pagesCustomerDiscoverBranchViewColumnsAmount;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get pagesCustomerDiscoverBranchViewColumnsCategory;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get pagesCustomerDiscoverBranchViewColumnsCustomer;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pagesCustomerDiscoverBranchViewColumnsDate;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice Number'**
  String get pagesCustomerDiscoverBranchViewColumnsInvoiceNumber;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsRef.
  ///
  /// In en, this message translates to:
  /// **'Ref'**
  String get pagesCustomerDiscoverBranchViewColumnsRef;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get pagesCustomerDiscoverBranchViewColumnsSource;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pagesCustomerDiscoverBranchViewColumnsStatus;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pagesCustomerDiscoverBranchViewColumnsTotal;

  /// No description provided for @pagesCustomerDiscoverBranchViewColumnsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get pagesCustomerDiscoverBranchViewColumnsType;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get pagesCustomerDiscoverBranchViewFieldsAddress;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsBranchCode.
  ///
  /// In en, this message translates to:
  /// **'Branch Code'**
  String get pagesCustomerDiscoverBranchViewFieldsBranchCode;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get pagesCustomerDiscoverBranchViewFieldsCity;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pagesCustomerDiscoverBranchViewFieldsEmail;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pagesCustomerDiscoverBranchViewFieldsPhone;

  /// No description provided for @pagesCustomerDiscoverBranchViewFieldsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get pagesCustomerDiscoverBranchViewFieldsWebsite;

  /// No description provided for @pagesCustomerDiscoverBranchViewIncomingPayments.
  ///
  /// In en, this message translates to:
  /// **'Incoming Payments'**
  String get pagesCustomerDiscoverBranchViewIncomingPayments;

  /// No description provided for @pagesCustomerDiscoverBranchViewNoIncomingTransactions.
  ///
  /// In en, this message translates to:
  /// **'No incoming transactions found'**
  String get pagesCustomerDiscoverBranchViewNoIncomingTransactions;

  /// No description provided for @pagesCustomerDiscoverBranchViewNoOutgoingTransactions.
  ///
  /// In en, this message translates to:
  /// **'No outgoing transactions found'**
  String get pagesCustomerDiscoverBranchViewNoOutgoingTransactions;

  /// No description provided for @pagesCustomerDiscoverBranchViewNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases found'**
  String get pagesCustomerDiscoverBranchViewNoPurchases;

  /// No description provided for @pagesCustomerDiscoverBranchViewNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales found'**
  String get pagesCustomerDiscoverBranchViewNoSales;

  /// No description provided for @pagesCustomerDiscoverBranchViewNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this branch is not available right now.'**
  String get pagesCustomerDiscoverBranchViewNotFoundMessage;

  /// No description provided for @pagesCustomerDiscoverBranchViewNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Branch not found'**
  String get pagesCustomerDiscoverBranchViewNotFoundTitle;

  /// No description provided for @pagesCustomerDiscoverBranchViewOutgoingPayments.
  ///
  /// In en, this message translates to:
  /// **'Outgoing Payments'**
  String get pagesCustomerDiscoverBranchViewOutgoingPayments;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileActionsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get pagesCustomerDiscoverBranchViewProfileActionsCall;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileActionsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pagesCustomerDiscoverBranchViewProfileActionsEmail;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileActionsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get pagesCustomerDiscoverBranchViewProfileActionsWebsite;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileActionsWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get pagesCustomerDiscoverBranchViewProfileActionsWhatsapp;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileParentBusinessProvidedBy.
  ///
  /// In en, this message translates to:
  /// **'Provided by'**
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessProvidedBy;

  /// No description provided for @pagesCustomerDiscoverBranchViewProfileParentBusinessViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View business profile'**
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessViewProfile;

  /// No description provided for @pagesCustomerDiscoverBranchViewTabsIntro.
  ///
  /// In en, this message translates to:
  /// **'Intro'**
  String get pagesCustomerDiscoverBranchViewTabsIntro;

  /// No description provided for @pagesCustomerDiscoverBranchViewTabsPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get pagesCustomerDiscoverBranchViewTabsPurchases;

  /// No description provided for @pagesCustomerDiscoverBranchViewTabsSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get pagesCustomerDiscoverBranchViewTabsSales;

  /// No description provided for @pagesCustomerDiscoverBranchViewTabsTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get pagesCustomerDiscoverBranchViewTabsTransactions;

  /// No description provided for @pagesCustomerDiscoverBrandListCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get pagesCustomerDiscoverBrandListCountry;

  /// No description provided for @pagesCustomerDiscoverBrandListLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more brands...'**
  String get pagesCustomerDiscoverBrandListLoadingMore;

  /// No description provided for @pagesCustomerDiscoverBrandListPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore brands and discover products from trusted sellers.'**
  String get pagesCustomerDiscoverBrandListPageDescription;

  /// No description provided for @pagesCustomerDiscoverBrandListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get pagesCustomerDiscoverBrandListPageTitle;

  /// No description provided for @pagesCustomerDiscoverBrandListViewProducts.
  ///
  /// In en, this message translates to:
  /// **'View Products'**
  String get pagesCustomerDiscoverBrandListViewProducts;

  /// No description provided for @pagesCustomerDiscoverBrandListWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get pagesCustomerDiscoverBrandListWebsite;

  /// No description provided for @pagesCustomerDiscoverBusinessListBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverBusinessListBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessListBranchesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load branches.'**
  String get pagesCustomerDiscoverBusinessListBranchesError;

  /// No description provided for @pagesCustomerDiscoverBusinessListEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get pagesCustomerDiscoverBusinessListEmployee;

  /// No description provided for @pagesCustomerDiscoverBusinessListLoadingBranches.
  ///
  /// In en, this message translates to:
  /// **'Loading branches...'**
  String get pagesCustomerDiscoverBusinessListLoadingBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessListLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more businesses...'**
  String get pagesCustomerDiscoverBusinessListLoadingMore;

  /// No description provided for @pagesCustomerDiscoverBusinessListNoBranches.
  ///
  /// In en, this message translates to:
  /// **'No branches listed.'**
  String get pagesCustomerDiscoverBusinessListNoBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessListNoBusinesses.
  ///
  /// In en, this message translates to:
  /// **'No businesses found.'**
  String get pagesCustomerDiscoverBusinessListNoBusinesses;

  /// No description provided for @pagesCustomerDiscoverBusinessListPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover businesses, their branches, and products available from local sellers.'**
  String get pagesCustomerDiscoverBusinessListPageDescription;

  /// No description provided for @pagesCustomerDiscoverBusinessListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get pagesCustomerDiscoverBusinessListPageTitle;

  /// No description provided for @pagesCustomerDiscoverBusinessListRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pagesCustomerDiscoverBusinessListRetry;

  /// No description provided for @pagesCustomerDiscoverBusinessListVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get pagesCustomerDiscoverBusinessListVerified;

  /// No description provided for @pagesCustomerDiscoverBusinessListViewAllBranches.
  ///
  /// In en, this message translates to:
  /// **'View all branches'**
  String get pagesCustomerDiscoverBusinessListViewAllBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessListYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Your business'**
  String get pagesCustomerDiscoverBusinessListYourBusiness;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get pagesCustomerDiscoverBusinessViewContactCity;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get pagesCustomerDiscoverBusinessViewContactDistrict;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get pagesCustomerDiscoverBusinessViewContactEmailAddress;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pagesCustomerDiscoverBusinessViewContactHome;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactLiveContact.
  ///
  /// In en, this message translates to:
  /// **'Live Contact'**
  String get pagesCustomerDiscoverBusinessViewContactLiveContact;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get pagesCustomerDiscoverBusinessViewContactLocation;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get pagesCustomerDiscoverBusinessViewContactPhoneNumber;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactPhysicalAddress.
  ///
  /// In en, this message translates to:
  /// **'Physical Address'**
  String get pagesCustomerDiscoverBusinessViewContactPhysicalAddress;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactProvince.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get pagesCustomerDiscoverBusinessViewContactProvince;

  /// No description provided for @pagesCustomerDiscoverBusinessViewContactWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get pagesCustomerDiscoverBusinessViewContactWebsite;

  /// No description provided for @pagesCustomerDiscoverBusinessViewFieldsAboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get pagesCustomerDiscoverBusinessViewFieldsAboutUs;

  /// No description provided for @pagesCustomerDiscoverBusinessViewFieldsBusinessFullName.
  ///
  /// In en, this message translates to:
  /// **'Business Full Name'**
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessFullName;

  /// No description provided for @pagesCustomerDiscoverBusinessViewFieldsBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessName;

  /// No description provided for @pagesCustomerDiscoverBusinessViewFieldsMission.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get pagesCustomerDiscoverBusinessViewFieldsMission;

  /// No description provided for @pagesCustomerDiscoverBusinessViewFieldsStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get pagesCustomerDiscoverBusinessViewFieldsStartDate;

  /// No description provided for @pagesCustomerDiscoverBusinessViewMissionText.
  ///
  /// In en, this message translates to:
  /// **'Our mission is to deliver exceptional [products/services] that add real value to our customers\' lives. We aim to grow with integrity, embrace innovation, and maintain a strong commitment to quality and customer satisfaction. By putting our customers first, we strive to build trust, create impact, and contribute positively to the community.'**
  String get pagesCustomerDiscoverBusinessViewMissionText;

  /// No description provided for @pagesCustomerDiscoverBusinessViewNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products available.'**
  String get pagesCustomerDiscoverBusinessViewNoProducts;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsCall;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsEmail;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts.
  ///
  /// In en, this message translates to:
  /// **'View all products'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsViewBranch.
  ///
  /// In en, this message translates to:
  /// **'View branch'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewBranch;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsWebsite;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileHeadingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsAbout;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileHeadingsBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileHeadingsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsContact;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions;

  /// Synced from web (customer): pages.customer.discover.business.view.profile.status.branches_count
  ///
  /// In en, this message translates to:
  /// **'{count} branches'**
  String pagesCustomerDiscoverBusinessViewProfileStatusBranchesCount(
    String count,
  );

  /// Synced from web (customer): pages.customer.discover.business.view.profile.status.member_since
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String pagesCustomerDiscoverBusinessViewProfileStatusMemberSince(String date);

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileStatusNoBranches.
  ///
  /// In en, this message translates to:
  /// **'No branches listed yet.'**
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileStatusNoDescription.
  ///
  /// In en, this message translates to:
  /// **'This business has not added a description yet.'**
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoDescription;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileStatusUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get pagesCustomerDiscoverBusinessViewProfileStatusUnverified;

  /// No description provided for @pagesCustomerDiscoverBusinessViewProfileStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get pagesCustomerDiscoverBusinessViewProfileStatusVerified;

  /// No description provided for @pagesCustomerDiscoverBusinessViewTabsBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverBusinessViewTabsBranches;

  /// No description provided for @pagesCustomerDiscoverBusinessViewTabsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get pagesCustomerDiscoverBusinessViewTabsContact;

  /// No description provided for @pagesCustomerDiscoverBusinessViewTabsIntro.
  ///
  /// In en, this message translates to:
  /// **'Intro'**
  String get pagesCustomerDiscoverBusinessViewTabsIntro;

  /// No description provided for @pagesCustomerDiscoverBusinessViewUnnamedBranch.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Branch'**
  String get pagesCustomerDiscoverBusinessViewUnnamedBranch;

  /// No description provided for @pagesCustomerDiscoverCategoryListPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Browse product categories and find products from businesses and sellers.'**
  String get pagesCustomerDiscoverCategoryListPageDescription;

  /// No description provided for @pagesCustomerDiscoverCategoryListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get pagesCustomerDiscoverCategoryListPageTitle;

  /// No description provided for @pagesCustomerDiscoverFallbacksBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get pagesCustomerDiscoverFallbacksBranch;

  /// No description provided for @pagesCustomerDiscoverFallbacksNoAddress.
  ///
  /// In en, this message translates to:
  /// **'No address available'**
  String get pagesCustomerDiscoverFallbacksNoAddress;

  /// No description provided for @pagesCustomerDiscoverPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get pagesCustomerDiscoverPageTitle;

  /// Synced from web (customer): pages.customer.discover.product.brand.products_count
  ///
  /// In en, this message translates to:
  /// **'{count} products from this brand'**
  String pagesCustomerDiscoverProductBrandProductsCount(String count);

  /// No description provided for @pagesCustomerDiscoverProductBrandRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove brand filter'**
  String get pagesCustomerDiscoverProductBrandRemove;

  /// No description provided for @pagesCustomerDiscoverProductBrandViewWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit website'**
  String get pagesCustomerDiscoverProductBrandViewWebsite;

  /// No description provided for @pagesCustomerDiscoverProductFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get pagesCustomerDiscoverProductFiltersApply;

  /// No description provided for @pagesCustomerDiscoverProductFiltersApplying.
  ///
  /// In en, this message translates to:
  /// **'Applying...'**
  String get pagesCustomerDiscoverProductFiltersApplying;

  /// No description provided for @pagesCustomerDiscoverProductFiltersClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get pagesCustomerDiscoverProductFiltersClear;

  /// No description provided for @pagesCustomerDiscoverProductFiltersInStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get pagesCustomerDiscoverProductFiltersInStockOnly;

  /// No description provided for @pagesCustomerDiscoverProductFiltersNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get pagesCustomerDiscoverProductFiltersNewest;

  /// No description provided for @pagesCustomerDiscoverProductFiltersPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pagesCustomerDiscoverProductFiltersPrice;

  /// No description provided for @pagesCustomerDiscoverProductFiltersPriceHighLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get pagesCustomerDiscoverProductFiltersPriceHighLow;

  /// No description provided for @pagesCustomerDiscoverProductFiltersPriceLowHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get pagesCustomerDiscoverProductFiltersPriceLowHigh;

  /// No description provided for @pagesCustomerDiscoverProductFiltersRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get pagesCustomerDiscoverProductFiltersRelevance;

  /// Synced from web (customer): pages.customer.discover.product.filters.results_count
  ///
  /// In en, this message translates to:
  /// **'{count} products found'**
  String pagesCustomerDiscoverProductFiltersResultsCount(String count);

  /// No description provided for @pagesCustomerDiscoverProductFiltersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pagesCustomerDiscoverProductFiltersSearch;

  /// No description provided for @pagesCustomerDiscoverProductFiltersSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get pagesCustomerDiscoverProductFiltersSort;

  /// No description provided for @pagesCustomerDiscoverProductFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get pagesCustomerDiscoverProductFiltersTitle;

  /// No description provided for @pagesCustomerDiscoverProductListLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more products...'**
  String get pagesCustomerDiscoverProductListLoadingMore;

  /// No description provided for @pagesCustomerDiscoverProductListNoFilteredProducts.
  ///
  /// In en, this message translates to:
  /// **'No products matched your filters. Here are some other products you may like.'**
  String get pagesCustomerDiscoverProductListNoFilteredProducts;

  /// No description provided for @pagesCustomerDiscoverProductListPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover products from local businesses and compare options from trusted sellers.'**
  String get pagesCustomerDiscoverProductListPageDescription;

  /// No description provided for @pagesCustomerDiscoverProductListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get pagesCustomerDiscoverProductListPageTitle;

  /// No description provided for @pagesCustomerDiscoverProductListSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search products by name, sku, barcode, code...'**
  String get pagesCustomerDiscoverProductListSearchPlaceholder;

  /// No description provided for @pagesCustomerDiscoverProductListSimilarItems.
  ///
  /// In en, this message translates to:
  /// **'Similar items'**
  String get pagesCustomerDiscoverProductListSimilarItems;

  /// No description provided for @pagesCustomerDiscoverProductVariantBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get pagesCustomerDiscoverProductVariantBrand;

  /// No description provided for @pagesCustomerDiscoverProductVariantDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get pagesCustomerDiscoverProductVariantDescription;

  /// No description provided for @pagesCustomerDiscoverProductVariantModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get pagesCustomerDiscoverProductVariantModel;

  /// No description provided for @pagesCustomerDiscoverProductVariantOtherVariants.
  ///
  /// In en, this message translates to:
  /// **'Other variants of this product'**
  String get pagesCustomerDiscoverProductVariantOtherVariants;

  /// Synced from web (customer): pages.customer.discover.product.variant.page_description
  ///
  /// In en, this message translates to:
  /// **'Explore details, attributes, reviews, and sellers for {product}{brand}{model}.'**
  String pagesCustomerDiscoverProductVariantPageDescription(
    String product,
    String brand,
    String model,
  );

  /// No description provided for @pagesCustomerDiscoverProductVariantSellers.
  ///
  /// In en, this message translates to:
  /// **'Available Sellers'**
  String get pagesCustomerDiscoverProductVariantSellers;

  /// No description provided for @pagesCustomerDiscoverProductVariantSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get pagesCustomerDiscoverProductVariantSku;

  /// No description provided for @pagesCustomerDiscoverProductVariantUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This product is not currently available from any business, branch, or vendor.'**
  String get pagesCustomerDiscoverProductVariantUnavailable;

  /// No description provided for @pagesCustomerDiscoverProductVariantViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get pagesCustomerDiscoverProductVariantViewProduct;

  /// No description provided for @pagesCustomerDiscoverProductViewGoToProducts.
  ///
  /// In en, this message translates to:
  /// **'Go to Products'**
  String get pagesCustomerDiscoverProductViewGoToProducts;

  /// No description provided for @pagesCustomerDiscoverProductViewNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Sorry, the page you are looking for is not available right now. or might be deleted.'**
  String get pagesCustomerDiscoverProductViewNotFoundMessage;

  /// No description provided for @pagesCustomerDiscoverProductViewNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get pagesCustomerDiscoverProductViewNotFoundTitle;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsAddReview.
  ///
  /// In en, this message translates to:
  /// **'Add Review'**
  String get pagesCustomerDiscoverProductViewReviewsAddReview;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary.
  ///
  /// In en, this message translates to:
  /// **'AI-generated summary'**
  String get pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Get started by creating a new review.'**
  String get pagesCustomerDiscoverProductViewReviewsEmptyMessage;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Reviews'**
  String get pagesCustomerDiscoverProductViewReviewsEmptyTitle;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more reviews...'**
  String get pagesCustomerDiscoverProductViewReviewsLoadingMore;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsMissingVariant.
  ///
  /// In en, this message translates to:
  /// **'Product variant id is missing. Please reload the page and try again.'**
  String get pagesCustomerDiscoverProductViewReviewsMissingVariant;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get pagesCustomerDiscoverProductViewReviewsPrivacyLink;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your privacy will be changed after review. Read our'**
  String get pagesCustomerDiscoverProductViewReviewsPrivacyNote;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsScrollForMore.
  ///
  /// In en, this message translates to:
  /// **'Scroll for more'**
  String get pagesCustomerDiscoverProductViewReviewsScrollForMore;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read reviews to learn more about this product.'**
  String get pagesCustomerDiscoverProductViewReviewsSubtitle;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get pagesCustomerDiscoverProductViewReviewsTitle;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get pagesCustomerDiscoverProductViewReviewsViewMore;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsWriteLabel.
  ///
  /// In en, this message translates to:
  /// **'Write your review'**
  String get pagesCustomerDiscoverProductViewReviewsWriteLabel;

  /// No description provided for @pagesCustomerDiscoverProductViewReviewsWritePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your review here...'**
  String get pagesCustomerDiscoverProductViewReviewsWritePlaceholder;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartAfnSummary.
  ///
  /// In en, this message translates to:
  /// **'AFN cart summary'**
  String get pagesCustomerDiscoverPurchaseCartAfnSummary;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartItems.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get pagesCustomerDiscoverPurchaseCartItems;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line total'**
  String get pagesCustomerDiscoverPurchaseCartLineTotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartOrderThisProduct.
  ///
  /// In en, this message translates to:
  /// **'Order this product'**
  String get pagesCustomerDiscoverPurchaseCartOrderThisProduct;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get pagesCustomerDiscoverPurchaseCartQuantity;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, remove'**
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This product will be removed from your cart.'**
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this item?'**
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get pagesCustomerDiscoverPurchaseCartRemoveItem;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartReviewCheckout.
  ///
  /// In en, this message translates to:
  /// **'Review checkout'**
  String get pagesCustomerDiscoverPurchaseCartReviewCheckout;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartUnavailableItems.
  ///
  /// In en, this message translates to:
  /// **'Some items are unavailable and were not loaded:'**
  String get pagesCustomerDiscoverPurchaseCartUnavailableItems;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get pagesCustomerDiscoverPurchaseCartUnitPrice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCartViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get pagesCustomerDiscoverPurchaseCartViewProduct;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'All selected products are paid in AFN after conversion.'**
  String get pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutBackToCart.
  ///
  /// In en, this message translates to:
  /// **'Back to cart'**
  String get pagesCustomerDiscoverPurchaseCheckoutBackToCart;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get pagesCustomerDiscoverPurchaseCheckoutClearAll;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, place all orders'**
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage.
  ///
  /// In en, this message translates to:
  /// **'Review all invoice details below before placing your orders.'**
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Checkout'**
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle;

  /// Synced from web (customer): pages.customer.discover.purchase.checkout.created_many_orders
  ///
  /// In en, this message translates to:
  /// **'This checkout created {count} orders (grouped by business).'**
  String pagesCustomerDiscoverPurchaseCheckoutCreatedManyOrders(String count);

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder.
  ///
  /// In en, this message translates to:
  /// **'This checkout created one order.'**
  String get pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get pagesCustomerDiscoverPurchaseCheckoutCurrency;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get pagesCustomerDiscoverPurchaseCheckoutDelivery;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Checkout failed. Please review your data.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency.
  ///
  /// In en, this message translates to:
  /// **'Selected currency is invalid.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable.
  ///
  /// In en, this message translates to:
  /// **'Only HesabPay is available for orders.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'HesabPay payment method is not configured.'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Product is not available for purchase.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one product for checkout.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery address.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired.
  ///
  /// In en, this message translates to:
  /// **'Shipment info is required for delivery orders.'**
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get pagesCustomerDiscoverPurchaseCheckoutExchangeRate;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get pagesCustomerDiscoverPurchaseCheckoutExcluded;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get pagesCustomerDiscoverPurchaseCheckoutIncluded;

  /// Synced from web (customer): pages.customer.discover.purchase.checkout.invoice_summary.order_label
  ///
  /// In en, this message translates to:
  /// **'Order {index}'**
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrderLabel(
    String index,
  );

  /// Synced from web (customer): pages.customer.discover.purchase.checkout.invoice_summary.orders_count
  ///
  /// In en, this message translates to:
  /// **'This checkout will create {count} order(s) (one order per business).'**
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrdersCount(
    String count,
  );

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint.
  ///
  /// In en, this message translates to:
  /// **'Products are grouped by business into separate invoices and orders before payment.'**
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness.
  ///
  /// In en, this message translates to:
  /// **'Unknown business'**
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutItems.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get pagesCustomerDiscoverPurchaseCheckoutItems;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line total'**
  String get pagesCustomerDiscoverPurchaseCheckoutLineTotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutOrderReference.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get pagesCustomerDiscoverPurchaseCheckoutOrderReference;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get pagesCustomerDiscoverPurchaseCheckoutOriginal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutOriginalTotal.
  ///
  /// In en, this message translates to:
  /// **'Original total'**
  String get pagesCustomerDiscoverPurchaseCheckoutOriginalTotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart Order Checkout'**
  String get pagesCustomerDiscoverPurchaseCheckoutPageTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentDetails;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentMethod;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order for selected products'**
  String get pagesCustomerDiscoverPurchaseCheckoutPlaceOrder;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutPreparingPayment.
  ///
  /// In en, this message translates to:
  /// **'Preparing payment...'**
  String get pagesCustomerDiscoverPurchaseCheckoutPreparingPayment;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get pagesCustomerDiscoverPurchaseCheckoutProcessing;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get pagesCustomerDiscoverPurchaseCheckoutQuantity;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutRateUsed.
  ///
  /// In en, this message translates to:
  /// **'Rate used'**
  String get pagesCustomerDiscoverPurchaseCheckoutRateUsed;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, remove'**
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This product will be removed from your cart and checkout list.'**
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this item?'**
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveItem;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutSelectAddress.
  ///
  /// In en, this message translates to:
  /// **'Select address'**
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAll;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency.
  ///
  /// In en, this message translates to:
  /// **'Selected currency'**
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutSelectedProducts.
  ///
  /// In en, this message translates to:
  /// **'Selected products'**
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedProducts;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew.
  ///
  /// In en, this message translates to:
  /// **'+ Add New Address'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address Line 1'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address Line 2'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType.
  ///
  /// In en, this message translates to:
  /// **'Address Type'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions.
  ///
  /// In en, this message translates to:
  /// **'Delivery Instructions'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber.
  ///
  /// In en, this message translates to:
  /// **'House Number'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses.
  ///
  /// In en, this message translates to:
  /// **'No delivery addresses found. Add one to continue delivery checkout.'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress.
  ///
  /// In en, this message translates to:
  /// **'Saving Address...'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType.
  ///
  /// In en, this message translates to:
  /// **'Select Address Type'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode.
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription.
  ///
  /// In en, this message translates to:
  /// **'Deliver selected products to your saved address.'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription.
  ///
  /// In en, this message translates to:
  /// **'Priority delivery in 2-7 days.'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel.
  ///
  /// In en, this message translates to:
  /// **'Expert Delivery'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick up your products from the store.'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription.
  ///
  /// In en, this message translates to:
  /// **'Delivery in 5-15 days.'**
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel.
  ///
  /// In en, this message translates to:
  /// **'Standard Delivery'**
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutStorePickup.
  ///
  /// In en, this message translates to:
  /// **'Store Pickup'**
  String get pagesCustomerDiscoverPurchaseCheckoutStorePickup;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get pagesCustomerDiscoverPurchaseCheckoutSubtotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pagesCustomerDiscoverPurchaseCheckoutTotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutUnavailableItems.
  ///
  /// In en, this message translates to:
  /// **'Some items are unavailable and were not loaded:'**
  String get pagesCustomerDiscoverPurchaseCheckoutUnavailableItems;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get pagesCustomerDiscoverPurchaseCheckoutUnitPrice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCheckoutViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get pagesCustomerDiscoverPurchaseCheckoutViewProduct;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Address'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation.
  ///
  /// In en, this message translates to:
  /// **'+ Add Location'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to wishlist'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart.
  ///
  /// In en, this message translates to:
  /// **'Already in cart'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder.
  ///
  /// In en, this message translates to:
  /// **'Create New Order'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase.
  ///
  /// In en, this message translates to:
  /// **'Going to purchase'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from wishlist'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery method'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery address or add a new one'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, place order'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage.
  ///
  /// In en, this message translates to:
  /// **'Review the invoice details below and confirm if you want to place this order.'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Product price'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery method'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Purchase'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice.
  ///
  /// In en, this message translates to:
  /// **'Exchanged Price'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original Price'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint;

  /// Synced from web (customer): pages.customer.discover.purchase.customer_purchase.order_summary.includes_shipping
  ///
  /// In en, this message translates to:
  /// **'Includes {amount} AFN shipping'**
  String
  pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryIncludesShipping(
    String amount,
  );

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup.
  ///
  /// In en, this message translates to:
  /// **'No shipping cost - Store pickup'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment.
  ///
  /// In en, this message translates to:
  /// **'Preparing payment...'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation.
  ///
  /// In en, this message translates to:
  /// **'Add your location'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable.
  ///
  /// In en, this message translates to:
  /// **'to see available delivery methods.'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods.
  ///
  /// In en, this message translates to:
  /// **'No delivery methods available'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew.
  ///
  /// In en, this message translates to:
  /// **'or add a new one.'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery address'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup.
  ///
  /// In en, this message translates to:
  /// **'for your location. Please try store pickup.'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory.
  ///
  /// In en, this message translates to:
  /// **'More from this category'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness.
  ///
  /// In en, this message translates to:
  /// **'Other products from this business'**
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants.
  ///
  /// In en, this message translates to:
  /// **'Other variants from this business'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches.
  ///
  /// In en, this message translates to:
  /// **'all branches'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered.
  ///
  /// In en, this message translates to:
  /// **'Already ordered'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered;

  /// No description provided for @pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable;

  /// Synced from web (customer): pages.customer.discover.results_for
  ///
  /// In en, this message translates to:
  /// **'Results for \" {search}\"'**
  String pagesCustomerDiscoverResultsFor(String search);

  /// No description provided for @pagesCustomerDiscoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type in search to find products, brands, categories, and branches.'**
  String get pagesCustomerDiscoverSearchHint;

  /// No description provided for @pagesCustomerDiscoverSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. apple...'**
  String get pagesCustomerDiscoverSearchPlaceholder;

  /// No description provided for @pagesCustomerDiscoverSectionsBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get pagesCustomerDiscoverSectionsBranches;

  /// No description provided for @pagesCustomerDiscoverSectionsBrands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get pagesCustomerDiscoverSectionsBrands;

  /// No description provided for @pagesCustomerDiscoverSectionsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get pagesCustomerDiscoverSectionsCategories;

  /// No description provided for @pagesCustomerDiscoverSectionsProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get pagesCustomerDiscoverSectionsProducts;

  /// No description provided for @pagesCustomerDiscoverVariantSellers.
  ///
  /// In en, this message translates to:
  /// **'Available sellers'**
  String get pagesCustomerDiscoverVariantSellers;

  /// No description provided for @pagesCustomerGoToLoginPage.
  ///
  /// In en, this message translates to:
  /// **'Go to login page'**
  String get pagesCustomerGoToLoginPage;

  /// No description provided for @pagesCustomerHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Browse top products and categories.'**
  String get pagesCustomerHomeDescription;

  /// No description provided for @pagesCustomerHomeTopBrands.
  ///
  /// In en, this message translates to:
  /// **'Top Brands'**
  String get pagesCustomerHomeTopBrands;

  /// No description provided for @pagesCustomerHomeTopBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Top Businesses'**
  String get pagesCustomerHomeTopBusinesses;

  /// No description provided for @pagesCustomerHomeTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Products'**
  String get pagesCustomerHomeTopProducts;

  /// No description provided for @pagesCustomerMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get pagesCustomerMarketplace;

  /// No description provided for @pagesCustomerPaymentModalDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pagesCustomerPaymentModalDone;

  /// No description provided for @pagesCustomerPaymentModalLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the secure payment page…'**
  String get pagesCustomerPaymentModalLoading;

  /// No description provided for @pagesCustomerPaymentModalOpenNewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in a new tab'**
  String get pagesCustomerPaymentModalOpenNewTab;

  /// No description provided for @pagesCustomerPaymentModalSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Payments are processed securely by HesabPay.'**
  String get pagesCustomerPaymentModalSecureNote;

  /// No description provided for @pagesCustomerPaymentModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your payment'**
  String get pagesCustomerPaymentModalTitle;

  /// No description provided for @pagesCustomerProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get pagesCustomerProfileUpdated;

  /// Synced from web (customer): pages.customer.security.2fa_enabled_desc
  ///
  /// In en, this message translates to:
  /// **'Your account is secured with {typeValue} authentication.'**
  String pagesCustomerSecurity2faEnabledDesc(String typeValue);

  /// No description provided for @pagesCustomerSecurity2faIsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication is Enabled'**
  String get pagesCustomerSecurity2faIsEnabled;

  /// No description provided for @pagesCustomerSecurityAccountAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Account already registered'**
  String get pagesCustomerSecurityAccountAlreadyRegistered;

  /// Synced from web (customer): pages.customer.security.account_already_registered_tip
  ///
  /// In en, this message translates to:
  /// **'The Google account {email} is already linked to another account.'**
  String pagesCustomerSecurityAccountAlreadyRegisteredTip(String email);

  /// No description provided for @pagesCustomerSecurityAccountUnsecuredWarning.
  ///
  /// In en, this message translates to:
  /// **'Your account is currently less secure. We highly recommend enabling two-factor authentication.'**
  String get pagesCustomerSecurityAccountUnsecuredWarning;

  /// No description provided for @pagesCustomerSecurityAddNewPasskey.
  ///
  /// In en, this message translates to:
  /// **'Add New Passkey'**
  String get pagesCustomerSecurityAddNewPasskey;

  /// No description provided for @pagesCustomerSecurityAddPasskey.
  ///
  /// In en, this message translates to:
  /// **'Add Passkey'**
  String get pagesCustomerSecurityAddPasskey;

  /// No description provided for @pagesCustomerSecurityAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added on'**
  String get pagesCustomerSecurityAddedOn;

  /// No description provided for @pagesCustomerSecurityApp.
  ///
  /// In en, this message translates to:
  /// **'Authenticator App'**
  String get pagesCustomerSecurityApp;

  /// No description provided for @pagesCustomerSecurityAppAuth.
  ///
  /// In en, this message translates to:
  /// **'Authenticator App'**
  String get pagesCustomerSecurityAppAuth;

  /// No description provided for @pagesCustomerSecurityAppAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Use an app like Google Authenticator or Authy to generate codes.'**
  String get pagesCustomerSecurityAppAuthDesc;

  /// No description provided for @pagesCustomerSecurityAuthCode.
  ///
  /// In en, this message translates to:
  /// **'Authentication Code'**
  String get pagesCustomerSecurityAuthCode;

  /// No description provided for @pagesCustomerSecurityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get pagesCustomerSecurityChangePassword;

  /// No description provided for @pagesCustomerSecurityChoose2faMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to receive your authentication codes:'**
  String get pagesCustomerSecurityChoose2faMethod;

  /// No description provided for @pagesCustomerSecurityCloseSession.
  ///
  /// In en, this message translates to:
  /// **'Close Session'**
  String get pagesCustomerSecurityCloseSession;

  /// Synced from web (customer): pages.customer.security.code_sent_to_email
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a code to {email}.'**
  String pagesCustomerSecurityCodeSentToEmail(String email);

  /// Synced from web (customer): pages.customer.security.code_will_be_sent
  ///
  /// In en, this message translates to:
  /// **'A 6-digit verification code will be sent to {email}.'**
  String pagesCustomerSecurityCodeWillBeSent(String email);

  /// No description provided for @pagesCustomerSecurityComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get pagesCustomerSecurityComingSoon;

  /// No description provided for @pagesCustomerSecurityConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get pagesCustomerSecurityConfigured;

  /// No description provided for @pagesCustomerSecurityConfirmAppCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app to confirm.'**
  String get pagesCustomerSecurityConfirmAppCode;

  /// No description provided for @pagesCustomerSecurityConfirmCloseSession.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close this session?'**
  String get pagesCustomerSecurityConfirmCloseSession;

  /// Synced from web (customer): pages.customer.security.confirm_email_code
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit code to {email}. Please enter it below to confirm.'**
  String pagesCustomerSecurityConfirmEmailCode(String email);

  /// No description provided for @pagesCustomerSecurityConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get pagesCustomerSecurityConfirmNewPassword;

  /// No description provided for @pagesCustomerSecurityConfirmNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your new password'**
  String get pagesCustomerSecurityConfirmNewPasswordTitle;

  /// No description provided for @pagesCustomerSecurityConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get pagesCustomerSecurityConnect;

  /// No description provided for @pagesCustomerSecurityConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get pagesCustomerSecurityConnected;

  /// No description provided for @pagesCustomerSecurityConnectedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Connected Accounts'**
  String get pagesCustomerSecurityConnectedAccounts;

  /// Synced from web (customer): pages.customer.security.current_method
  ///
  /// In en, this message translates to:
  /// **'Currently secured via: {typeValue}'**
  String pagesCustomerSecurityCurrentMethod(String typeValue);

  /// No description provided for @pagesCustomerSecurityCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get pagesCustomerSecurityCurrentPassword;

  /// No description provided for @pagesCustomerSecurityCurrentPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get pagesCustomerSecurityCurrentPasswordTitle;

  /// No description provided for @pagesCustomerSecurityCurrentSession.
  ///
  /// In en, this message translates to:
  /// **'Current Session'**
  String get pagesCustomerSecurityCurrentSession;

  /// No description provided for @pagesCustomerSecurityDisable2fa.
  ///
  /// In en, this message translates to:
  /// **'Disable Two-Factor Authentication'**
  String get pagesCustomerSecurityDisable2fa;

  /// No description provided for @pagesCustomerSecurityDisable2faConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disable 2FA? This will make your account less secure.'**
  String get pagesCustomerSecurityDisable2faConfirm;

  /// No description provided for @pagesCustomerSecurityEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pagesCustomerSecurityEmail;

  /// No description provided for @pagesCustomerSecurityEmailAuth.
  ///
  /// In en, this message translates to:
  /// **'Email Authentication'**
  String get pagesCustomerSecurityEmailAuth;

  /// No description provided for @pagesCustomerSecurityEmailAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive a 6-digit code via your registered email address.'**
  String get pagesCustomerSecurityEmailAuthDesc;

  /// No description provided for @pagesCustomerSecurityEnable2fa.
  ///
  /// In en, this message translates to:
  /// **'Enable 2FA'**
  String get pagesCustomerSecurityEnable2fa;

  /// No description provided for @pagesCustomerSecurityEnable2faAria.
  ///
  /// In en, this message translates to:
  /// **'Enable two-factor authentication'**
  String get pagesCustomerSecurityEnable2faAria;

  /// No description provided for @pagesCustomerSecurityEnter6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit code sent to your email.'**
  String get pagesCustomerSecurityEnter6DigitCode;

  /// No description provided for @pagesCustomerSecurityFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get pagesCustomerSecurityFacebook;

  /// No description provided for @pagesCustomerSecurityFacebookConnectAria.
  ///
  /// In en, this message translates to:
  /// **'Connect with Facebook'**
  String get pagesCustomerSecurityFacebookConnectAria;

  /// No description provided for @pagesCustomerSecurityGeneratingSecret.
  ///
  /// In en, this message translates to:
  /// **'Generating Secret...'**
  String get pagesCustomerSecurityGeneratingSecret;

  /// No description provided for @pagesCustomerSecurityGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get pagesCustomerSecurityGoogle;

  /// No description provided for @pagesCustomerSecurityGoogleConnectAria.
  ///
  /// In en, this message translates to:
  /// **'Connect with Google'**
  String get pagesCustomerSecurityGoogleConnectAria;

  /// No description provided for @pagesCustomerSecurityKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Setup key copied to clipboard.'**
  String get pagesCustomerSecurityKeyCopied;

  /// No description provided for @pagesCustomerSecurityLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get pagesCustomerSecurityLastActive;

  /// No description provided for @pagesCustomerSecurityLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get pagesCustomerSecurityLastUsed;

  /// No description provided for @pagesCustomerSecurityLayatanahiAppAuth.
  ///
  /// In en, this message translates to:
  /// **'Layatanahi Mobile App'**
  String get pagesCustomerSecurityLayatanahiAppAuth;

  /// No description provided for @pagesCustomerSecurityLayatanahiAppAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Use the Layatanahi app on your mobile device to secure your account.'**
  String get pagesCustomerSecurityLayatanahiAppAuthDesc;

  /// No description provided for @pagesCustomerSecurityLessSecure.
  ///
  /// In en, this message translates to:
  /// **'Less Secure'**
  String get pagesCustomerSecurityLessSecure;

  /// No description provided for @pagesCustomerSecurityLoginDevices.
  ///
  /// In en, this message translates to:
  /// **'Login Devices'**
  String get pagesCustomerSecurityLoginDevices;

  /// No description provided for @pagesCustomerSecurityLoginDevicesTip.
  ///
  /// In en, this message translates to:
  /// **'Manage your active sessions on different devices and browsers.'**
  String get pagesCustomerSecurityLoginDevicesTip;

  /// No description provided for @pagesCustomerSecurityLoginWithAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Login with another account'**
  String get pagesCustomerSecurityLoginWithAnotherAccount;

  /// No description provided for @pagesCustomerSecurityLoginWithThisAccount.
  ///
  /// In en, this message translates to:
  /// **'Login with this account'**
  String get pagesCustomerSecurityLoginWithThisAccount;

  /// No description provided for @pagesCustomerSecurityManage2fa.
  ///
  /// In en, this message translates to:
  /// **'Manage 2FA'**
  String get pagesCustomerSecurityManage2fa;

  /// No description provided for @pagesCustomerSecurityManagePasskeys.
  ///
  /// In en, this message translates to:
  /// **'Manage Passkeys'**
  String get pagesCustomerSecurityManagePasskeys;

  /// No description provided for @pagesCustomerSecurityManualEntryOrScan.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code above or manually enter the key into your authenticator app.'**
  String get pagesCustomerSecurityManualEntryOrScan;

  /// No description provided for @pagesCustomerSecurityManualEntryTip.
  ///
  /// In en, this message translates to:
  /// **'If you cannot scan the QR code, you can manually enter this key into your app.'**
  String get pagesCustomerSecurityManualEntryTip;

  /// No description provided for @pagesCustomerSecurityMostSecure.
  ///
  /// In en, this message translates to:
  /// **'Most Secure'**
  String get pagesCustomerSecurityMostSecure;

  /// No description provided for @pagesCustomerSecurityNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get pagesCustomerSecurityNewPassword;

  /// No description provided for @pagesCustomerSecurityNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'8-20 characters, one uppercase letter, one number'**
  String get pagesCustomerSecurityNewPasswordTitle;

  /// No description provided for @pagesCustomerSecurityNoSessionsFound.
  ///
  /// In en, this message translates to:
  /// **'No active sessions found.'**
  String get pagesCustomerSecurityNoSessionsFound;

  /// No description provided for @pagesCustomerSecurityNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not Configured'**
  String get pagesCustomerSecurityNotConfigured;

  /// No description provided for @pagesCustomerSecurityNotConfiguredAny.
  ///
  /// In en, this message translates to:
  /// **'Not configured yet'**
  String get pagesCustomerSecurityNotConfiguredAny;

  /// No description provided for @pagesCustomerSecurityOpenPasswordDialog.
  ///
  /// In en, this message translates to:
  /// **'Open password change dialog'**
  String get pagesCustomerSecurityOpenPasswordDialog;

  /// No description provided for @pagesCustomerSecurityOtherSession.
  ///
  /// In en, this message translates to:
  /// **'Other Session'**
  String get pagesCustomerSecurityOtherSession;

  /// No description provided for @pagesCustomerSecurityPasskeyAuth.
  ///
  /// In en, this message translates to:
  /// **'Passkey Authentication'**
  String get pagesCustomerSecurityPasskeyAuth;

  /// No description provided for @pagesCustomerSecurityPasskeyDeletedNote.
  ///
  /// In en, this message translates to:
  /// **'Note: To completely clear this passkey from your device\'s login prompts, please remove it from your device settings (e.g., iCloud Keychain, Google Password Manager, or Windows Hello).'**
  String get pagesCustomerSecurityPasskeyDeletedNote;

  /// No description provided for @pagesCustomerSecurityPasskeyDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Passkey deleted from your account!'**
  String get pagesCustomerSecurityPasskeyDeletedTitle;

  /// No description provided for @pagesCustomerSecurityPasskeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to register passkey. Please try again.'**
  String get pagesCustomerSecurityPasskeyFailed;

  /// No description provided for @pagesCustomerSecurityPasskeyInvalidDomain.
  ///
  /// In en, this message translates to:
  /// **'Passkeys require a secure website. For local development, open this page using http://localhost instead of an IP address.'**
  String get pagesCustomerSecurityPasskeyInvalidDomain;

  /// No description provided for @pagesCustomerSecurityPasskeyName.
  ///
  /// In en, this message translates to:
  /// **'Passkey Name'**
  String get pagesCustomerSecurityPasskeyName;

  /// No description provided for @pagesCustomerSecurityPasskeyNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Phone, Macbook'**
  String get pagesCustomerSecurityPasskeyNamePlaceholder;

  /// No description provided for @pagesCustomerSecurityPasskeySetupDesc.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face, or screen lock to sign in to your account.'**
  String get pagesCustomerSecurityPasskeySetupDesc;

  /// No description provided for @pagesCustomerSecurityPasskeySetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure your account with a Passkey'**
  String get pagesCustomerSecurityPasskeySetupTitle;

  /// No description provided for @pagesCustomerSecurityPasskeys.
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get pagesCustomerSecurityPasskeys;

  /// Synced from web (customer): pages.customer.security.passkeys_count
  ///
  /// In en, this message translates to:
  /// **'You have {count} passkey(s) configured.'**
  String pagesCustomerSecurityPasskeysCount(String count);

  /// No description provided for @pagesCustomerSecurityPasskeysDescription.
  ///
  /// In en, this message translates to:
  /// **'Passkeys allow you to sign in securely without needing a password, using your device\'s biometrics or screen lock.'**
  String get pagesCustomerSecurityPasskeysDescription;

  /// No description provided for @pagesCustomerSecurityPasskeysTip.
  ///
  /// In en, this message translates to:
  /// **'Passkeys are a safer and easier alternative to passwords.'**
  String get pagesCustomerSecurityPasskeysTip;

  /// No description provided for @pagesCustomerSecurityPasswordTip.
  ///
  /// In en, this message translates to:
  /// **'Update your password regularly to keep your account secure'**
  String get pagesCustomerSecurityPasswordTip;

  /// No description provided for @pagesCustomerSecurityPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pagesCustomerSecurityPhone;

  /// No description provided for @pagesCustomerSecurityPhoneAuth.
  ///
  /// In en, this message translates to:
  /// **'Phone SMS Authentication'**
  String get pagesCustomerSecurityPhoneAuth;

  /// No description provided for @pagesCustomerSecurityPhoneAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive a 6-digit code via SMS to your registered phone number.'**
  String get pagesCustomerSecurityPhoneAuthDesc;

  /// No description provided for @pagesCustomerSecurityRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get pagesCustomerSecurityRecommended;

  /// No description provided for @pagesCustomerSecurityRecoveryCodes.
  ///
  /// In en, this message translates to:
  /// **'Recovery Codes'**
  String get pagesCustomerSecurityRecoveryCodes;

  /// No description provided for @pagesCustomerSecurityRecoveryCodesDesc.
  ///
  /// In en, this message translates to:
  /// **'Store these emergency recovery codes in a secure place. They can be used to access your account if you lose your authentication device.'**
  String get pagesCustomerSecurityRecoveryCodesDesc;

  /// No description provided for @pagesCustomerSecurityScanWithApp.
  ///
  /// In en, this message translates to:
  /// **'Scan with your Authenticator App'**
  String get pagesCustomerSecurityScanWithApp;

  /// No description provided for @pagesCustomerSecuritySecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Security Settings'**
  String get pagesCustomerSecuritySecuritySettings;

  /// No description provided for @pagesCustomerSecuritySessionRestrictionTip.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, you can only close other sessions after 2 days of activity on this device.'**
  String get pagesCustomerSecuritySessionRestrictionTip;

  /// No description provided for @pagesCustomerSecuritySetupKey.
  ///
  /// In en, this message translates to:
  /// **'Setup Key (Manual Code)'**
  String get pagesCustomerSecuritySetupKey;

  /// No description provided for @pagesCustomerSecurityTwoFactorAuth.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get pagesCustomerSecurityTwoFactorAuth;

  /// No description provided for @pagesCustomerSecurityTwoFactorTip.
  ///
  /// In en, this message translates to:
  /// **'Add an extra layer of security to your account'**
  String get pagesCustomerSecurityTwoFactorTip;

  /// No description provided for @pagesCustomerSecurityUnknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get pagesCustomerSecurityUnknownLocation;

  /// No description provided for @pagesCustomerSecurityUnsecured.
  ///
  /// In en, this message translates to:
  /// **'Unsecured'**
  String get pagesCustomerSecurityUnsecured;

  /// No description provided for @pagesCustomerSecurityUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get pagesCustomerSecurityUpdatePassword;

  /// No description provided for @pagesCustomerSecurityUpdatePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get pagesCustomerSecurityUpdatePasswordTooltip;

  /// No description provided for @pagesCustomerSecurityUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get pagesCustomerSecurityUpdating;

  /// No description provided for @pagesCustomerSecurityVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get pagesCustomerSecurityVerifyEmail;

  /// No description provided for @pagesCustomerServicesComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'re working hard to bring you something amazing. Stay tuned!'**
  String get pagesCustomerServicesComingSoonMessage;

  /// No description provided for @pagesCustomerSupportFaqItemsInternationalShippingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Yes, Layatanahi ships worldwide. Shipping costs and delivery times vary depending on your location.'**
  String get pagesCustomerSupportFaqItemsInternationalShippingAnswer;

  /// No description provided for @pagesCustomerSupportFaqItemsInternationalShippingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Does Layatanahi offer international shipping?'**
  String get pagesCustomerSupportFaqItemsInternationalShippingQuestion;

  /// No description provided for @pagesCustomerSupportFaqItemsReturnPolicyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Layatanahi offers a 30-day return policy for unused items in their original packaging. Please contact our customer service team to initiate a return.'**
  String get pagesCustomerSupportFaqItemsReturnPolicyAnswer;

  /// No description provided for @pagesCustomerSupportFaqItemsReturnPolicyQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is Layatanahi\'s return policy?'**
  String get pagesCustomerSupportFaqItemsReturnPolicyQuestion;

  /// No description provided for @pagesCustomerSupportFaqItemsTrackOrderAnswer.
  ///
  /// In en, this message translates to:
  /// **'Once your Layatanahi order ships, you\'ll receive a confirmation email with a tracking number that you can use to monitor your delivery status.'**
  String get pagesCustomerSupportFaqItemsTrackOrderAnswer;

  /// No description provided for @pagesCustomerSupportFaqItemsTrackOrderQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can I track my Layatanahi order?'**
  String get pagesCustomerSupportFaqItemsTrackOrderQuestion;

  /// No description provided for @pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer.
  ///
  /// In en, this message translates to:
  /// **'Layatanahi is a premium fashion store offering unique, high-quality clothing and accessories that blend traditional craftsmanship with contemporary design.'**
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer;

  /// No description provided for @pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is Layatanahi?'**
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion;

  /// No description provided for @pagesCustomerSupportFaqItemsWhereProductsMadeAnswer.
  ///
  /// In en, this message translates to:
  /// **'All Layatanahi products are ethically sourced and handmade by skilled artisans using sustainable materials and practices.'**
  String get pagesCustomerSupportFaqItemsWhereProductsMadeAnswer;

  /// No description provided for @pagesCustomerSupportFaqItemsWhereProductsMadeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where are Layatanahi products made?'**
  String get pagesCustomerSupportFaqItemsWhereProductsMadeQuestion;

  /// No description provided for @pagesCustomerSupportFaqPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get pagesCustomerSupportFaqPageTitle;

  /// No description provided for @pagesCustomerSupportTicketsBack.
  ///
  /// In en, this message translates to:
  /// **'Back to tickets'**
  String get pagesCustomerSupportTicketsBack;

  /// No description provided for @pagesCustomerSupportTicketsCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a support ticket'**
  String get pagesCustomerSupportTicketsCreateTitle;

  /// No description provided for @pagesCustomerSupportTicketsCreated.
  ///
  /// In en, this message translates to:
  /// **'Your support ticket was created.'**
  String get pagesCustomerSupportTicketsCreated;

  /// No description provided for @pagesCustomerSupportTicketsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not created any support tickets yet.'**
  String get pagesCustomerSupportTicketsEmpty;

  /// No description provided for @pagesCustomerSupportTicketsMessage.
  ///
  /// In en, this message translates to:
  /// **'Describe your issue'**
  String get pagesCustomerSupportTicketsMessage;

  /// No description provided for @pagesCustomerSupportTicketsNew.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get pagesCustomerSupportTicketsNew;

  /// No description provided for @pagesCustomerSupportTicketsReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get pagesCustomerSupportTicketsReference;

  /// No description provided for @pagesCustomerSupportTicketsReply.
  ///
  /// In en, this message translates to:
  /// **'Add a reply'**
  String get pagesCustomerSupportTicketsReply;

  /// No description provided for @pagesCustomerSupportTicketsReplySent.
  ///
  /// In en, this message translates to:
  /// **'Your reply was sent.'**
  String get pagesCustomerSupportTicketsReplySent;

  /// No description provided for @pagesCustomerSupportTicketsSendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get pagesCustomerSupportTicketsSendReply;

  /// No description provided for @pagesCustomerSupportTicketsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get pagesCustomerSupportTicketsSending;

  /// No description provided for @pagesCustomerSupportTicketsStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get pagesCustomerSupportTicketsStatusClosed;

  /// No description provided for @pagesCustomerSupportTicketsStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get pagesCustomerSupportTicketsStatusInProgress;

  /// No description provided for @pagesCustomerSupportTicketsStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pagesCustomerSupportTicketsStatusOpen;

  /// No description provided for @pagesCustomerSupportTicketsStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get pagesCustomerSupportTicketsStatusResolved;

  /// No description provided for @pagesCustomerSupportTicketsStatusWaitingOnCustomer.
  ///
  /// In en, this message translates to:
  /// **'Waiting on you'**
  String get pagesCustomerSupportTicketsStatusWaitingOnCustomer;

  /// No description provided for @pagesCustomerSupportTicketsStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pagesCustomerSupportTicketsStatusLabel;

  /// No description provided for @pagesCustomerSupportTicketsSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get pagesCustomerSupportTicketsSubject;

  /// No description provided for @pagesCustomerSupportTicketsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit ticket'**
  String get pagesCustomerSupportTicketsSubmit;

  /// No description provided for @pagesCustomerSupportTicketsSupportTeam.
  ///
  /// In en, this message translates to:
  /// **'Support team'**
  String get pagesCustomerSupportTicketsSupportTeam;

  /// No description provided for @pagesCustomerSupportTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My support tickets'**
  String get pagesCustomerSupportTicketsTitle;

  /// No description provided for @pagesCustomerSupportTicketsUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get pagesCustomerSupportTicketsUpdatedAt;

  /// No description provided for @productList.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productList;

  /// No description provided for @recordsDate.
  ///
  /// In en, this message translates to:
  /// **'date'**
  String get recordsDate;

  /// No description provided for @recordsNumber.
  ///
  /// In en, this message translates to:
  /// **'invoice number'**
  String get recordsNumber;

  /// No description provided for @recordsSupplier.
  ///
  /// In en, this message translates to:
  /// **'supplier'**
  String get recordsSupplier;

  /// No description provided for @recordsTotal.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get recordsTotal;

  /// No description provided for @searchBusinessBranch.
  ///
  /// In en, this message translates to:
  /// **'search business branches...'**
  String get searchBusinessBranch;

  /// No description provided for @searchEssential.
  ///
  /// In en, this message translates to:
  /// **'search store essentials...'**
  String get searchEssential;

  /// No description provided for @searchInventoryBranch.
  ///
  /// In en, this message translates to:
  /// **'search inventory branches...'**
  String get searchInventoryBranch;

  /// No description provided for @storeCart.
  ///
  /// In en, this message translates to:
  /// **'Your Cart'**
  String get storeCart;

  /// No description provided for @storeProductCardAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get storeProductCardAddToCart;

  /// No description provided for @storeProductCardBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Order Now'**
  String get storeProductCardBuyNow;

  /// No description provided for @storeProductCardLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get storeProductCardLike;

  /// No description provided for @storeProductCardProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get storeProductCardProduct;

  /// No description provided for @storeProductCardRemoveFromCart.
  ///
  /// In en, this message translates to:
  /// **'Remove from Cart'**
  String get storeProductCardRemoveFromCart;

  /// No description provided for @storeProductCardView.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get storeProductCardView;

  /// No description provided for @storeProductCardViewBusiness.
  ///
  /// In en, this message translates to:
  /// **'View business profile'**
  String get storeProductCardViewBusiness;

  /// No description provided for @storeProducts.
  ///
  /// In en, this message translates to:
  /// **'Our Products'**
  String get storeProducts;

  /// No description provided for @tableActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get tableActions;

  /// No description provided for @tableNoData.
  ///
  /// In en, this message translates to:
  /// **'No Data Found'**
  String get tableNoData;

  /// No description provided for @userActivity.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get userActivity;

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get userRole;

  /// No description provided for @view_2.
  ///
  /// In en, this message translates to:
  /// **'view'**
  String get view_2;

  /// No description provided for @viewAll_2.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll_2;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @organizationName.
  ///
  /// In en, this message translates to:
  /// **'Organization Name'**
  String get organizationName;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseFromGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a photo and crop it into a square (1:1)'**
  String get chooseFromGallerySubtitle;

  /// No description provided for @squareCropBadge.
  ///
  /// In en, this message translates to:
  /// **'1:1 Square'**
  String get squareCropBadge;

  /// No description provided for @galleryPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Gallery permission is required to choose a profile photo.'**
  String get galleryPermissionDenied;

  /// No description provided for @galleryPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery Permission Required'**
  String get galleryPermissionTitle;

  /// No description provided for @galleryPermissionSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Please enable photo library access in Settings so you can pick a profile photo from your gallery.'**
  String get galleryPermissionSettingsBody;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @avatarUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated!'**
  String get avatarUpdatedSuccess;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo...'**
  String get uploadingPhoto;

  /// No description provided for @accountFieldReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Email and username cannot be changed here.'**
  String get accountFieldReadOnlyHint;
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
