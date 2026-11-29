// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Pushto Pashto (`ps`).
class AppLocalizationsPs extends AppLocalizations {
  AppLocalizationsPs([String locale = 'ps']) : super(locale);

  @override
  String get appTitle => 'لایتناهي';

  @override
  String get navHome => 'کورپاڼه';

  @override
  String get navDiscover => 'پلټنه';

  @override
  String get navNotification => 'خبرتیاوې';

  @override
  String get navAi => 'مصنوعي ذهانت';

  @override
  String get navMessage => 'پیغامونه';

  @override
  String get navProfile => 'پروفایل';

  @override
  String get tabProducts => 'محصولات';

  @override
  String get tabCategories => 'کټګورۍ';

  @override
  String get tabBusinesses => 'سوداګرۍ';

  @override
  String get tabBrands => 'برانډونه';

  @override
  String get settings => 'ترتیبات';

  @override
  String get back => 'شاته';

  @override
  String get support => 'ملاتړ';

  @override
  String get supportAndHelp => 'مرسته او ملاتړ';

  @override
  String get supportDialogMessage =>
      'په لایتناهي کې مرستې ته اړتیا لرئ؟ زموږ د ۲۴/۷ ملاتړ ټیم سره اړیکه ونیسئ یا support@layatanahi.com ته بریښنالیک واستوئ';

  @override
  String get appearanceAndTheme => 'بڼه او بڼه';

  @override
  String get themeLight => 'روښانه';

  @override
  String get themeSystem => 'سیسټم';

  @override
  String get themeDark => 'تیاره';

  @override
  String get general => 'عمومي';

  @override
  String get language => 'ژبه';

  @override
  String get securityAndPrivacy => 'امنیت او محرمیت';

  @override
  String get security => 'امنیت';

  @override
  String get securitySubtitle => 'دوه پړاویزه تاییدي، بیومیټریک، پټنوم';

  @override
  String get privacy => 'محرمیت';

  @override
  String get privacySubtitle => 'د معلوماتو اجازې، د فعالیتونو ثبت، تحلیل';

  @override
  String get ordersAndPurchases => 'فرمایشونه او پېرودنې';

  @override
  String get myCart => 'زما ټوکرۍ';

  @override
  String get cartEmpty => 'ستاسو ټوکرۍ خالي ده';

  @override
  String cartItemsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count توکي د تادیې په انتظار کې دي',
      one: '۱ توکی د تادیې په انتظار کې دی',
    );
    return '$_temp0';
  }

  @override
  String get selectLanguageDescription =>
      'د خپلې خوښې د پروګرام ژبه وټاکئ. بدلونونه به د پلي کولو وروسته سمدستي اغیزمن شي.';

  @override
  String applyAndReopen(String language) {
    return 'پلي کول او بیا خلاصول په $language';
  }

  @override
  String languageChangedTo(String language) {
    return 'ژبه $language ته بدله شوه';
  }

  @override
  String get editProfile => 'پروفایل سمول';

  @override
  String get guestUser => 'میلمه کاروونکی';

  @override
  String get myOrders => 'زما فرمایشونه';

  @override
  String get myPayments => 'زما تادیات';

  @override
  String get shipmentInfo => 'د لېږد رالېږد معلومات';

  @override
  String get notifications => 'خبرتیاوې';

  @override
  String get guestMode => 'د میلمه حالت';

  @override
  String get login => 'ننوتل';

  @override
  String get signUp => 'حساب جوړول';

  @override
  String get signOut => 'وتل';

  @override
  String get search => 'پلټنه';

  @override
  String get checkout => 'تادیه';

  @override
  String get close => 'بندول';

  @override
  String get ok => 'سمه ده';

  @override
  String get save => 'خوندي کول';

  @override
  String get cancel => 'لغوه';

  @override
  String get discoverTitle => 'پلټنه';

  @override
  String get discoverSubtitle => 'ګرم محصولات، موضوعات او باوري پلورنځي وپلټئ';

  @override
  String get searchDiscoverHint => 'د محصولاتو، سوداګریو یا برانډونو پلټنه...';

  @override
  String get popularTopics => 'مشهور موضوعات';

  @override
  String get topicTrending => 'ګرم';

  @override
  String get topicTechnology => 'ټکنالوژي';

  @override
  String get topicDesign => 'ډیزاین';

  @override
  String get topicBusiness => 'سوداګري';

  @override
  String get topicCommunity => 'ټولنه';

  @override
  String get topicLifestyle => 'د ژوند بڼه';

  @override
  String get topRatedTechDeals => 'د ټکنالوژۍ غوره تخفیفونه';

  @override
  String get topRatedTechDealsSubtitle =>
      'په باوري وسایلو او تجهیزاتو ځانګړي تخفیفونه';

  @override
  String get verifiedLocalBusinesses => 'باوري محلي سوداګرۍ';

  @override
  String get verifiedLocalBusinessesSubtitle =>
      'په کابل کې غوره پلورونکي او باوري عرضه کوونکي ومومئ';

  @override
  String get trendingBrandCollections => 'د غوره برانډونو ټولګې';

  @override
  String get trendingBrandCollectionsSubtitle =>
      'رسمي پلورنځي او د باوري برانډونو څانګې';

  @override
  String get tagFeatured => 'ځانګړی';

  @override
  String get tagTopStores => 'غوره پلورنځي';

  @override
  String get tagAuthentic => 'اصلي او باوري';

  @override
  String get markRead => 'لوستل نښه کړئ';

  @override
  String get allNotificationsMarkedRead =>
      'ټولې خبرتیاوې د لوستل شوو په توګه نښه شوې';

  @override
  String get filterAll => 'ټول';

  @override
  String get filterOrders => 'فرمایشونه';

  @override
  String get filterPromos => 'تخفیفونه';

  @override
  String get filterSecurity => 'امنیت';

  @override
  String noNotificationsInFilter(String filter) {
    return 'په $filter کې هیڅ خبرتیا نشته';
  }

  @override
  String get clearAll => 'ټول پاکول';

  @override
  String get clearedCartSuccess => 'ټوکرۍ په بشپړه توګه خالي شوه';

  @override
  String get cartEmptyTitle => 'ستاسو ټوکرۍ دا مهال خالي ده';

  @override
  String get cartEmptySubtitle =>
      'د توکو ور زیاتولو لپاره د هر محصول د ټوکرۍ په آیکون کلیک وکړئ.';

  @override
  String subtotal(int count) {
    return 'فرعي مجموعه ($count توکي):';
  }

  @override
  String get proceedToCheckout => 'تادیې ته دوام ورکول';

  @override
  String itemCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count توکي',
      one: '۱ توکی',
    );
    return '$_temp0';
  }

  @override
  String get signInTitle => 'ننوتل';

  @override
  String get createAccountTitle => 'حساب جوړول';

  @override
  String get welcomeToLayatanahi => 'لایتناهي ته ښه راغلاست';

  @override
  String get joinLayatanahi => 'له لایتناهي سره یوځای شئ';

  @override
  String get signInSubtitle =>
      'خپل حساب ته د لاسرسي لپاره په بریښنالیک او پټنوم ننوځئ';

  @override
  String get registerSubtitle => 'د نوي حساب ثبتولو لپاره لاندې معلومات ډک کړئ';

  @override
  String get firstName => 'نوم';

  @override
  String get lastName => 'تخلص';

  @override
  String get username => 'کارن نوم';

  @override
  String get email => 'بریښنالیک پته';

  @override
  String get phone => 'د اړیکې شمیره';

  @override
  String get password => 'پټنوم';

  @override
  String get confirmPassword => 'د پټنوم تایید';

  @override
  String get signInWithPasskey => 'په پاس‌کي ننوتل';

  @override
  String get passkeyDialogMessage =>
      'د بیومیټریک تصدیق تایید روان دی (د ګوتې نښه / د مخ پیژندنه)...';

  @override
  String get verifyAndContinue => 'تایید او دوام';

  @override
  String get orContinueWith => 'یا دوام ورکړئ له';

  @override
  String get reqFirstName => 'مهرباني وکړئ نوم ولیکئ';

  @override
  String get reqLastName => 'مهرباني وکړئ تخلص ولیکئ';

  @override
  String get reqUsername => 'مهرباني وکړئ کارن نوم ولیکئ';

  @override
  String get reqEmail => 'مهرباني وکړئ بریښنالیک ولیکئ';

  @override
  String get reqValidEmail => 'مهرباني وکړئ سم بریښنالیک ولیکئ';

  @override
  String get reqPhone => 'مهرباني وکړئ د تلیفون شمیره ولیکئ';

  @override
  String get reqPassword => 'مهرباني وکړئ پټنوم ولیکئ';

  @override
  String get reqPasswordLength => 'پټنوم باید لږترلږه ۶ توري وي';

  @override
  String get reqConfirmPassword => 'مهرباني وکړئ پټنوم تایید کړئ';

  @override
  String get reqPasswordMatch => 'پټنومونه سره ورته نه دي';

  @override
  String get changeAndCropPhoto => 'د عکس بدلول او پرې کول';

  @override
  String get profilePhotoOptions => 'د پروفایل عکس غوراوي';

  @override
  String get choosePhotoAndCrop => 'عکس وټاکئ او پرې کړئ';

  @override
  String get choosePhotoAndCropSubtitle =>
      'عکس ته حرکت ورکړئ، زوم یې کړئ او مربع یې پرې کړئ';

  @override
  String get usePresetAvatar => 'له چمتو شوي اواتار څخه کار اخیستل';

  @override
  String get usePresetAvatarSubtitle => 'یو ښکلی ګرافیکي اواتار وټاکئ';

  @override
  String get removePhoto => 'عکس لرې کول';

  @override
  String get profileUpdatedSuccess => 'پروفایل په بریالیتوب سره نوی شو!';

  @override
  String get saveChanges => 'بدلونونه خوندي کړئ';

  @override
  String get cropAndRotatePhoto => 'عکس پرې او تاو کړئ';

  @override
  String get rotate => 'تاوول';

  @override
  String get reset => 'له سره تنظیم';

  @override
  String get done => 'بشپړ';

  @override
  String get profileInfoSubtitle => 'نوم، کارن نوم، تلیفون، بریښنالیک او عکس';

  @override
  String get profileGuestSubtitle => 'د پروفایل سمولو لپاره ننوځئ یا راجستر شئ';

  @override
  String get ordersSubtitle => 'د فعالو، بشپړو او لغوه شویو فرمایشونو څارنه';

  @override
  String get paymentsSubtitle => 'خوندي شوي کارتونه، بټوه او رسیدونه';

  @override
  String get shipmentSubtitle => 'د تحویلۍ پتې او د لېږد تنظیمات';

  @override
  String get settingsSubtitle => 'بڼه، ژبه، امنیت او محرمیت';

  @override
  String get notificationsSubtitle => 'فوري خبرتیاوې، خبرداري او غږونه';

  @override
  String get helpSubtitle => 'پوښتنې او ځوابونه، اړیکه او مقررات';

  @override
  String get switchGuestMode => 'د میلمه حالت ته بدلول';

  @override
  String get simulateGuest => 'د میلمه په توګه کارول';

  @override
  String get signInToSync => 'د پروفایل همغږي کولو لپاره ننوځئ';

  @override
  String get tapPhotoToSignIn => 'د ننوتلو یا راجستر لپاره په عکس ووهئ';

  @override
  String get addToCart => 'ټوکرۍ ته ورزیاتول';

  @override
  String get addedToCart => 'ټوکرۍ ته ورزیات شو';

  @override
  String get profileInfo => 'د پروفایل معلومات';

  @override
  String get orderHistoryMessage =>
      'ستاسو د فرمایشونو تاریخچه او د څارنې جزئیات به دلته ښکاره شي.';

  @override
  String get paymentsMessage =>
      'د تادیې خوندي شوې لارې، د راکړې ورکړې رسیدونه او کارتونه به دلته مدیریت شي.';

  @override
  String get shipmentMessage =>
      'د تحویلۍ پتې او د لېږد تنظیمات به دلته وټاکل شي.';

  @override
  String get notificationsMessage =>
      'د خبرتیاوو تنظیمات او د خبرداري غږونه به دلته عیار شي.';

  @override
  String get switchedToGuestToast =>
      'د میلمه حالت ته بدل شو. د ننوتلو لپاره په اواتار ووهئ!';

  @override
  String get viewProduct => 'محصول کتل';

  @override
  String get saleTag => 'حراج';

  @override
  String get priceLabel => 'بیه';

  @override
  String modelLabel(String model) {
    return 'موډل: $model';
  }

  @override
  String get featuredProducts => 'غوره شوي محصولات';

  @override
  String get trendingItems => 'مشهور توکي';

  @override
  String get viewAll => 'ټول کتل';

  @override
  String get visit => 'کتل';

  @override
  String get follow => 'تعقیبول';

  @override
  String get discoverTabsSubtitle =>
      'د کټګوریو، سوداګریو او برانډونو موندلو لپاره، تبونه ښي یا کیڼ لور ته وڅرخوئ.';

  @override
  String get notificationSettings => 'د خبرتیاوو ترتیبات';

  @override
  String get notificationSettingsSubtitle => 'خبرداري، غږ، لړزه او بینرونه';

  @override
  String get allowNotifications => 'خبرتیاوو ته اجازه ورکول';

  @override
  String get allowNotificationsSubtitle =>
      'د لایتناهي ټولې خبرتیاوې فعالول یا چوپ کول';

  @override
  String get systemCoordination => 'د سیسټم سره همغږي';

  @override
  String get systemNotificationSettings => 'د وسیلې سیسټم ترتیبات';

  @override
  String get systemSettingsDescription =>
      'د خبرتیا چینلونه، د لاک سکرین محرمیت او د سیسټم اجازې په خپلو ترتیباتو کې سمبال کړئ.';

  @override
  String get openDeviceSettings => 'د وسیلې ترتیبات خلاصول';

  @override
  String get systemStatusAllowed => 'د سیسټم اجازې: اجازه شته';

  @override
  String get systemStatusBlocked => 'د سیسټم اجازې: په سیسټم کې محدودې شوې';

  @override
  String get sendTestNotification => 'ازمایښتي خبرداری لیږل';

  @override
  String get testNotificationSent => 'ازمایښتي خبرداری ښودل شو!';

  @override
  String get testNotificationTitle => 'د لایتناهي خبرداري مخکتنه';

  @override
  String get testNotificationBody =>
      'ستاسو د خبرتیا ترتیبات فعال دي: غږ، لړزه او بینر عیار شول.';

  @override
  String get alertDeliveryAndBanners => 'د خبرداري ښودنه او بینرونه';

  @override
  String get inAppBanners => 'په پروګرام کې دننه بینرونه';

  @override
  String get inAppBannersSubtitle =>
      'د خبرداري رسیدو پر مهال د سکرین په سر کې بینر ښودل';

  @override
  String get bannerStyle => 'د بینر ډول';

  @override
  String get bannerStyleFloating => 'خوځنده';

  @override
  String get bannerStyleCompact => 'کوچنی';

  @override
  String get bannerStyleModal => 'منځنی (مودال)';

  @override
  String get lockScreenVisibility => 'په بند سکرین ښودل';

  @override
  String get lockScreenFull => 'بشپړ ښودل';

  @override
  String get lockScreenSensitive => 'حساس پټول';

  @override
  String get lockScreenNone => 'نه ښودل';

  @override
  String get badgesAndDots => 'نښانونه او نا لوستل شوي ټکي';

  @override
  String get badgesAndDotsSubtitle =>
      'د پروګرام په نښه او نښلونکي بار کې د نښان ښودل';

  @override
  String get soundAndAudio => 'غږ او نغمه';

  @override
  String get notificationSound => 'د خبرتیا غږ';

  @override
  String get notificationSoundSubtitle =>
      'د خبرداري د تر لاسه کولو پر مهال د زنګ یا غږ غږول';

  @override
  String get soundTone => 'د غږ ډول';

  @override
  String get soundToneDefault => 'د سیسټم اصلي';

  @override
  String get soundToneCrystal => 'کریستال';

  @override
  String get soundToneBell => 'نرم زنګ';

  @override
  String get soundToneChime => 'خوږه نغمه';

  @override
  String get soundToneSubdued => 'ارام او لنډ';

  @override
  String get vibrationAndHaptics => 'لرزش او لمسي غبرګون';

  @override
  String get vibrateOnAlert => 'د خبرداري پر مهال لړزه';

  @override
  String get vibrateOnAlertSubtitle => 'د خبرداري راتلو سره سم لړزه احساس کړئ';

  @override
  String get vibrationPattern => 'د لړزې بڼه';

  @override
  String get patternStandard => 'معیاري';

  @override
  String get patternShortPulse => 'لنډ ټکان';

  @override
  String get patternDoublePulse => 'دوه ټکانه';

  @override
  String get patternHeartbeat => 'د زړه ضربان';

  @override
  String get notificationCategories => 'د خبرتیاوو کټګورۍ';

  @override
  String get categoryOrders => 'د فرمایشونو او تحویلۍ خبرتیاوې';

  @override
  String get categoryOrdersSubtitle => 'د لېږد بهیر، تحویلي او د قاصد معلومات';

  @override
  String get categoryPromos => 'تخفیفونه او ځانګړي وړاندیزونه';

  @override
  String get categoryPromosSubtitle =>
      'فوري پلور، تخفیفي کوپونونه او موسمي وړاندیزونه';

  @override
  String get categorySecurity => 'امنیتي او د حساب خبرداري';

  @override
  String get categorySecuritySubtitle =>
      'د ننوتلو هڅې، د پټنوم بدلول او پاس‌کلي';

  @override
  String get categoryNews => 'د پلاتفارم خبرتیاوې او خبرونه';

  @override
  String get categoryNewsSubtitle =>
      'نوې اسانتیاوې، د قوانینو بدلون او نوي پلورنځي';

  @override
  String get categoryChat => 'پیغامونه او ملاتړ';

  @override
  String get categoryChatSubtitle =>
      'د پیرودونکو د ملاتړ او د پلورونکو مستقیم ځوابونه';

  @override
  String get quietHours => 'د چوپتیا ساعتونه (مه ځوروئ)';

  @override
  String get quietHoursSubtitle =>
      'د خوب په ټاکلو ساعتونو کې د خبرداري او بینرونو چوپ کول';

  @override
  String quietHoursActiveNotice(String start, String end) {
    return 'د $start او $end ترمنځ خبرتیاوې به په چوپه خوله ورسیږي';
  }

  @override
  String get startTime => 'د پیل وخت';

  @override
  String get endTime => 'د پای وخت';

  @override
  String get resetToDefault => 'اصلي حالت ته اړول';

  @override
  String get resetDefaultsSuccess =>
      'د خبرتیاوو ترتیبات اصلي حالت ته واړول شول';

  @override
  String get view => 'کتل';

  @override
  String get branches => 'څانګې';

  @override
  String get branchLocations => 'څانګې او ادرسونه';

  @override
  String get contactInformation => 'د اړیکې معلومات';

  @override
  String get website => 'ویب‌پاڼه';

  @override
  String get whatsapp => 'واټس‌اپ';

  @override
  String get activeStockProducts => 'په سټاک کې فعال محصولات';

  @override
  String get country => 'هیواد';

  @override
  String originCountry(String country) {
    return 'اصلي هیواد: $country';
  }

  @override
  String officialWebsite(String website) {
    return 'رسمي ویب‌پاڼه: $website';
  }

  @override
  String get visitWebsite => 'د ویب‌پاڼې کتل';

  @override
  String get noProductsForBusiness =>
      'اوس مهال د دې سوداګرۍ لپاره هیڅ محصول نشته';

  @override
  String get noProductsForBrand => 'اوس مهال د دې برانډ لپاره هیڅ محصول نشته';

  @override
  String get branchDetails => 'د څانګې تفصیلات';

  @override
  String get viewBranch => 'څانګه کتل';

  @override
  String get callPhone => 'تلیفون اړیکه';

  @override
  String get chatWhatsApp => 'واټساپ چیټ';

  @override
  String get openInBrowser => 'په براوزر کې خلاصول';

  @override
  String get browserPreview => 'د ویب مخکتنه';

  @override
  String get copyLink => 'لینک کاپي کول';

  @override
  String get linkCopied => 'لینک په حافظه کې کاپي شو';

  @override
  String get phoneCopied => 'د تلیفون شمیره په حافظه کې کاپي شوه';

  @override
  String get whatsAppCopied => 'د واټساپ شمیره په حافظه کې کاپي شوه';

  @override
  String get addressCopied => 'پته په حافظه کې کاپي شوه';

  @override
  String get copyAddress => 'پته کاپي کول';

  @override
  String get workingHours => 'کاري ساعتونه';

  @override
  String get branchProducts => 'په دې څانګه کې شته توکي';

  @override
  String get noProductsForBranch => 'دا مهال په دې څانګه کې کوم توکي نشته';

  @override
  String get openNow => 'اوس خلاص دی';

  @override
  String get closed => 'بند';

  @override
  String get servicesAndAmenities => 'خدمات او اسانتیاوې';

  @override
  String get secureConnection => '۲۵۶-بټ خوندي انکریپټ شوی پیوستون';

  @override
  String get verifiedDomain => 'تایید شوې رسمي ډومین';

  @override
  String get openInSystemBrowser => 'د سیسټم براوزر کې خلاصول';

  @override
  String get twoFactorAuthentication => 'دوه پړاوزه تایید';

  @override
  String get twoFactorSubtitle => 'خپل حساب د اضافي تایید مرحلې سره خوندي کړئ';

  @override
  String get mfaSettings => 'څو پړاوزه تایید (MFA)';

  @override
  String get twoFactorStatusActive => 'دوه پړاوزه تایید فعال دی';

  @override
  String get twoFactorStatusInactive => 'دوه پړاوزه تایید فعال نه دی';

  @override
  String get authenticatorApp => 'د تایید اپلیکیشن (TOTP)';

  @override
  String get authenticatorAppDesc => 'د ګوګل، مایکروسافټ، یا اوتي کارول';

  @override
  String get emailOtp => 'د بریښنالیک تایید کوډونه';

  @override
  String get emailOtpDesc =>
      'د بریښنالیک له لارې د یو ځل کارولو امنیتي کوډ ترلاسه کول';

  @override
  String get recoveryCodes => 'د بیا رغونې کوډونه';

  @override
  String get recoveryCodesDesc =>
      'بیړني کوډونه که تاسو خپل وسیلې ته لاسرسی له لاسه ورکړئ';

  @override
  String get disableTwoFactor => 'دوه پړاوزه تایید غیر فعالول';

  @override
  String get changePassword => 'د پټنوم بدلول';

  @override
  String get changePasswordSubtitle => 'د خپل حساب پټنوم تازه کړئ';

  @override
  String get activeDevices => 'فعال وسایل او ناستې';

  @override
  String get activeDevicesSubtitle =>
      'هغه وسایل مدیریت کړئ چې ستاسو حساب ته ننوتلي';

  @override
  String get revokeAllOtherSessions => 'له نورو ټولو وسایلو وتل';

  @override
  String get accountSection => 'حساب';

  @override
  String get signInOrRegister => 'ننوتل / حساب جوړول';

  @override
  String get signInOrRegisterSubtitle =>
      'د سپارښتنو لپاره ننوځئ او خپل پروفایل همغږی کړئ';

  @override
  String get signOutSubtitle => 'پدې وسیله کې له خپل حساب څخه وتل';

  @override
  String get signOutConfirmTitle => 'له حساب څخه وتل؟';

  @override
  String get signOutConfirmMessage =>
      'خپلو سپارښتنو، تادیاتو او پیغامونو ته د رسیدو لپاره باید بیا ننوځئ.';

  @override
  String get signedOutToast => 'تاسو له حساب څخه ووتلئ.';

  @override
  String get signInRequiredToast =>
      'مهرباني وکړئ د دوام لپاره ننوځئ یا حساب جوړ کړئ.';

  @override
  String get suggestStrongPassword => 'قوي پټنوم وړاندیز کړئ';

  @override
  String get strongPasswordGenerated =>
      'قوي پټنوم جوړ شو. خپل د پټنوم مدیر ته یې د خوندي کولو اجازه ورکړئ.';

  @override
  String get ordersPageSubtitle =>
      'خپل سفارشونه وګورئ، تادیه یا لغوه یې کړئ او د تحویلۍ حالت تعقیب کړئ';

  @override
  String get ordersTabOrders => 'سفارشونه';

  @override
  String get ordersTabDelivery => 'د تحویلۍ څارنه';

  @override
  String get refreshOrders => 'سفارشونه تازه کول';

  @override
  String get refreshPayments => 'تادیات تازه کول';

  @override
  String get statusPending => 'په انتظار کې';

  @override
  String get statusProcessing => 'د پروسس په حال کې';

  @override
  String get statusProcessed => 'پروسس شوی';

  @override
  String get statusShipped => 'لېږل شوی';

  @override
  String get statusInTransit => 'په لاره کې';

  @override
  String get statusOutForDelivery => 'د تحویلۍ په حال کې';

  @override
  String get statusDelivered => 'تحویل شوی';

  @override
  String get statusCompleted => 'بشپړ شوی';

  @override
  String get statusCancelled => 'لغوه شوی';

  @override
  String get paymentStatusPaid => 'تادیه شوی';

  @override
  String get paymentStatusUnpaid => 'نا تادیه شوی';

  @override
  String get paymentStatusPending => 'په انتظار کې';

  @override
  String get paymentStatusPartial => 'جزئي تادیه';

  @override
  String get paymentStatusRefunded => 'بیرته ورکړل شوی';

  @override
  String get paymentStatusFailed => 'ناکام';

  @override
  String get filterPaid => 'تادیه شوي';

  @override
  String get filterPending => 'په انتظار کې';

  @override
  String get filterPartial => 'جزئي';

  @override
  String get filterRefunded => 'بیرته ورکړل شوي';

  @override
  String get filterFailed => 'ناکام';

  @override
  String get orderNumberLabel => 'د سفارش شمیره';

  @override
  String get invoiceNumberLabel => 'د انوایس شمیره';

  @override
  String get trackingNumberLabel => 'د تعقیب شمیره';

  @override
  String get shipmentMethodLabel => 'د لېږد طریقه';

  @override
  String get deliveryStateLabel => 'د تحویلۍ حالت';

  @override
  String get currentPositionLabel => 'اوسنی موقعیت';

  @override
  String get sellerLabel => 'پلورونکی';

  @override
  String get totalLabel => 'ټول:';

  @override
  String get totalAmountLabel => 'ټول مبلغ';

  @override
  String get grandTotalLabel => 'ټول مجموعه';

  @override
  String get amountPaidLabel => 'تادیه شوی مبلغ';

  @override
  String get balanceDueLabel => 'پاتې مبلغ';

  @override
  String orderedItemsCount(int count) {
    return 'د سفارش توکي ($count)';
  }

  @override
  String get deliveryAddressLabel => 'د تحویلۍ پته';

  @override
  String get paymentMethodLabel => 'د تادیې طریقه';

  @override
  String get paymentStatusLabel => 'د تادیې حالت';

  @override
  String get orderStatusLabel => 'د سفارش حالت';

  @override
  String get orderReferenceLabel => 'د سفارش مرجع';

  @override
  String get businessNameLabel => 'د سوداګرۍ نوم';

  @override
  String get branchLabel => 'څانګه';

  @override
  String get purchaseDescriptionLabel => 'د پیرود توضیحات';

  @override
  String get dateTimeLabel => 'نېټه او وخت';

  @override
  String get receiptIdLabel => 'د رسید شمیره';

  @override
  String get paymentsHistoryLabel => 'د تادیاتو تاریخچه';

  @override
  String get details => 'تفصیلات';

  @override
  String get viewDetails => 'تفصیلات وګورئ';

  @override
  String get closeDetails => 'تفصیلات بندول';

  @override
  String get cancelOrder => 'سفارش لغوه کول';

  @override
  String get cancelOrderTitle => 'سفارش لغوه شي؟';

  @override
  String cancelOrderConfirmMessage(String orderNumber) {
    return 'ایا تاسو ډاډه یاست چې غواړئ سفارش $orderNumber لغوه کړئ؟ که سفارش لا په انتظار کې وي، دا عملیه به یې لغوه کړي.';
  }

  @override
  String get confirmCancelOrder => 'هو، لغوه یې کړئ';

  @override
  String get keepOrder => 'سفارش ساتل';

  @override
  String get orderCancelledSuccess => 'سفارش په بریالیتوب سره لغوه شو.';

  @override
  String get orderCancelNotAllowed => 'دا سفارش نور نشي لغوه کیدی.';

  @override
  String get trackOrder => 'سفارش تعقیب کړئ';

  @override
  String get deliveryTracking => 'د تحویلۍ څارنه';

  @override
  String get trackingTimeline => 'د تعقیب مهالویش';

  @override
  String get noTrackingUpdates => 'تر اوسه د تعقیب کوم معلومات نشته.';

  @override
  String get notAssignedYet => 'لا تر اوسه نه دی ټاکل شوی';

  @override
  String get pay => 'تادیه';

  @override
  String get payWithHesabPay => 'د حساب‌پې له لارې تادیه';

  @override
  String get renewAndPay => 'تازه او تادیه';

  @override
  String get renewLink => 'لینک تازه کول';

  @override
  String get checkStatus => 'حالت کتل';

  @override
  String get hesabPaySecureCheckout => 'د حساب‌پې خوندي تادیه';

  @override
  String get paymentSessionStarted => 'د حساب‌پې د تادیې پاڼه پرانیستل کیږي...';

  @override
  String get paymentSessionFailed => 'د حساب‌پې د تادیې جلسه پیل نه شوه.';

  @override
  String get verifyingPayment => 'د حساب‌پې سره د تادیې تایید روان دی...';

  @override
  String get paymentConfirmedPaid =>
      'تادیه تایید شوه! حالت په تادیه شوي بدل شو.';

  @override
  String get paymentStillPending => 'تادیه لا هم په انتظار کې / نا تادیه ده.';

  @override
  String get paymentLinkExpired => 'د تادیې لینک ختم شوی (۳۰ دقیقې محدودیت)';

  @override
  String paymentExpiresIn(String time) {
    return 'پای ته رسیدل په: $time (اعظمي ۳۰ دقیقې)';
  }

  @override
  String get expiredLabel => 'ختم شوی';

  @override
  String get paymentReceipt => 'د تادیې رسید';

  @override
  String get closeReceipt => 'رسید بندول';

  @override
  String get totalPaidLabel => 'ټوله تادیه';

  @override
  String get transactionsLabel => 'راکړې ورکړې';

  @override
  String get paymentsPageSubtitle =>
      'د راکړو ورکړو تاریخچه، د تادیاتو حالت او د بیل رسیدونه';

  @override
  String get loadingOrdersFromServer =>
      'ستاسو سفارشونه له سرور څخه پورته کیږي...';

  @override
  String get loadingPaymentsFromServer =>
      'ستاسو تادیات له سرور څخه پورته کیږي...';

  @override
  String noOrdersFound(String filter) {
    return 'هیڅ $filter سفارش ونه موندل شو';
  }

  @override
  String noPaymentsFound(String filter) {
    return 'هیڅ $filter تادیه ونه موندل شوه';
  }

  @override
  String get pullDownToRefresh =>
      'د تازه کولو لپاره ښکته راکاږئ یا وروسته وګورئ.';

  @override
  String get searchDeliveriesHint =>
      'د سفارش شمیره، تعقیب کوډ، پلورونکی ولټوئ...';

  @override
  String get searchPaymentsHint => 'د انوایس شمیره، سفارش، مرجع ولټوئ...';

  @override
  String get loadMore => 'نور پورته کول';

  @override
  String get loadingMore => 'نور پورته کیږي...';

  @override
  String paginationSummary(int current, int last, int total) {
    return 'پاڼه $current له $last څخه (ټول $total)';
  }

  @override
  String get pagesCustomerChatbotModeAsk => 'پوښتنه';

  @override
  String get pagesCustomerChatbotModeAgent => 'اجنټ';

  @override
  String get pagesCustomerChatbotModeAskDescription =>
      'له اسنادو یا ویب څخه وپوښتئ (یوازې لوستل)';

  @override
  String get pagesCustomerChatbotModeAgentDescription =>
      'د محصول لټون سره بشپړ AI مرستیال';

  @override
  String get pagesCustomerChatbotAskModePlaceholder =>
      'له اسنادو یا ویب څخه وپوښتئ (یوازې لوستل)...';

  @override
  String get pagesCustomerChatbotSourcesLabel => 'سرچینې';

  @override
  String get pagesCustomerChatbotDocsSource => 'اسناد';

  @override
  String get pagesCustomerChatbotWebSource => 'ویب';

  @override
  String get sales15dayView => 'د ۱۵ ورځو پلور';

  @override
  String get actionsBack => 'بېرته';

  @override
  String get actionsCancel => 'لغوه';

  @override
  String get actionsClose => 'بندول';

  @override
  String get actionsConfirmDelete => 'هو، ړنګ کړئ';

  @override
  String get actionsCopy => 'کاپی';

  @override
  String get actionsDelete => 'ړنګول';

  @override
  String get actionsEdit => 'سمول';

  @override
  String get actionsRemove => 'لرې کول';

  @override
  String get actionsResendCode => 'کوډ بیا ولېږئ';

  @override
  String get actionsSave => 'ذخیره';

  @override
  String get actionsSaveChanges => 'بدلونونه ذخیره کړئ';

  @override
  String get actionsSaving => 'ذخیره کیږي...';

  @override
  String get actionsSendCode => 'کوډ ولېږئ';

  @override
  String get actionsVerify => 'تایید';

  @override
  String get actionsWarning => 'خبرتیا';

  @override
  String get amount => 'مقدار';

  @override
  String get commonComingSoonDays => 'ورځې';

  @override
  String get commonComingSoonDescription =>
      'د یوې فوق العاده تجربې لپاره چمتو شئ!';

  @override
  String get commonComingSoonFa => 'ډیر ژر...';

  @override
  String get commonComingSoonHours => 'ساعتونه';

  @override
  String get commonComingSoonMinutes => 'دقیقې';

  @override
  String get commonComingSoonSeconds => 'ثانیې';

  @override
  String get commonComingSoonTitle => 'ډیر ژر';

  @override
  String get commonFormErrorsTitle =>
      'مخکې له خوندي کولو لاندې ستونزې سمې کړئ:';

  @override
  String get commonNa => 'نه شته';

  @override
  String get commonNotification => 'خبرتیا';

  @override
  String get commonUnsavedChangesConfirm => 'بدلونونه پریږدئ';

  @override
  String get commonUnsavedChangesMessage =>
      'تاسو خوندي نه شوي بدلونونه لرئ. له دې پاڼې ووځئ او له لاسه یې ورکړئ؟';

  @override
  String get commonUnsavedChangesTitle => 'خوندي نه شوي بدلونونه پریږدئ؟';

  @override
  String get componentsCartConfirmAddToCartCancelButton => 'لغوه کول';

  @override
  String get componentsCartConfirmAddToCartConfirmButton => 'تایید';

  @override
  String get componentsCartConfirmAddToCartMessage =>
      'ایا تاسو ډاډه یاست چې دا محصول په خپل کارټ کې اضافه کړئ؟';

  @override
  String get componentsCartConfirmAddToCartTitle =>
      'په کارټ کې اضافه کول تایید کړئ';

  @override
  String get componentsFeaturedSliderAriaLabel => 'ځانګړي اعلانات';

  @override
  String componentsFeaturedSliderDotLabel(String index) {
    return 'اعلان $index وښیئ';
  }

  @override
  String get componentsFeaturedSliderViewProduct => 'محصول وګورئ';

  @override
  String get componentsIdentityCardVerifiedBadgeLabel => 'تایید شوی سوداګري';

  @override
  String get componentsIdentityCardVerifiedModalCloseButton => 'بندول';

  @override
  String componentsIdentityCardVerifiedModalMessage(String date) {
    return 'دا سوداګري له $date نېټې راهیسې تایید شوې ده.';
  }

  @override
  String get componentsIdentityCardVerifiedModalTitle => 'تایید شوی سوداګري';

  @override
  String get componentsIdentityCardVerifiedModalUnknownDate => 'نامعلومه نېټه';

  @override
  String get componentsMediaImageChange => 'بدلول';

  @override
  String get componentsMediaImageRemove => 'انځور لرې کول';

  @override
  String get componentsMediaImageRemoveConfirmButton => 'لرې کول';

  @override
  String get componentsMediaImageRemoveConfirmMessage =>
      'دا به اوسنی انځور لرې کړي.';

  @override
  String get componentsMediaImageRemoveConfirmTitle => 'انځور لرې کړئ؟';

  @override
  String get componentsMediaImageSaveFailed =>
      'خوندي کول ناکام شول. مهرباني وکړئ بیا هڅه وکړئ.';

  @override
  String get componentsMediaImageUploadFailed =>
      'پورته کول ناکام شول. مهرباني وکړئ بیا هڅه وکړئ.';

  @override
  String get componentsMediaImageUploading => 'پورته کېږي...';

  @override
  String get componentsNotificationsAdded => 'زیات شوی';

  @override
  String get componentsNotificationsDelete => 'ړنګول';

  @override
  String get componentsNotificationsDeleteAllRead =>
      'ټول لوستل شوي خبرتیاوې حذف کړئ';

  @override
  String get componentsNotificationsDeleted => 'ړنګ شوی';

  @override
  String get componentsNotificationsEmpty => 'هیڅ اعلان نشته.';

  @override
  String get componentsNotificationsLoading => 'باریږي...';

  @override
  String get componentsNotificationsLoadingMore => 'د نورو بارول...';

  @override
  String get componentsNotificationsMarkAllRead => 'ټول لوستل شوي نښه کړئ';

  @override
  String get componentsNotificationsNotifications => 'اطلاعیه‌يي';

  @override
  String get componentsNotificationsReturned => 'بیرته راګرځول شوی';

  @override
  String get componentsNotificationsSectionsOrder => 'سفارش';

  @override
  String componentsNotificationsTypesOrderCreatedBody(
    String fromBranch,
    String amount,
    String currencyCode,
  ) {
    return 'له $fromBranch څخه شاوخوا $amount $currencyCode';
  }

  @override
  String get componentsNotificationsTypesOrderCreatedTitle => 'نوی سفارش';

  @override
  String get componentsNotificationsUpdating => 'تازه کیږي...';

  @override
  String get componentsPhotoBrowseAuthRequired =>
      'احراز هویت اړین دی. مهرباني وکړئ ننوځئ.';

  @override
  String get componentsPhotoBrowseDelete => 'ړنګول';

  @override
  String get componentsPhotoBrowseDragAndDrop => 'راکښل او پریښودل';

  @override
  String get componentsPhotoBrowseFileTypes =>
      'PNG, JPG, GIF تر 200KB پورې / عکس';

  @override
  String get componentsPhotoBrowseOrBrowse => 'یا لټون وکړئ';

  @override
  String get componentsPhotoBrowsePermissionDenied =>
      'تاسو د دې انځور د بدلون اجازه نلرئ.';

  @override
  String get componentsPhotoBrowseSessionExpired =>
      'نشست پای ته رسیدلی. مخ تازه کیږي...';

  @override
  String get componentsPhotoBrowseToUpload => 'د اپلوډ لپاره';

  @override
  String get componentsPhotoBrowseUnsupportedFileType =>
      'د اپلوډ شوي فایل ډول ملاتړ نه کیږي.';

  @override
  String get componentsPhotoBrowseUploadFailed => 'اپلوډ پاتې راغی';

  @override
  String get componentsPhotoBrowseUploading => 'اپلوډ کیږي...';

  @override
  String get componentsShareCopied => 'لینک کاپي شو';

  @override
  String get componentsShareCopyLink => 'دا لینک کاپي کړئ';

  @override
  String get componentsShareLabel => 'شریکول';

  @override
  String get componentsSidebarHide => 'پټول';

  @override
  String get componentsTabsMore => 'نور';

  @override
  String get customerAboutAboutPlatform =>
      'دا یوه پرمختللې بریښنایی سوداګرۍ پلیټفارم دی چې د افغانستان په کچه د سوداګرو او پېرودونکو د اړتیاو پوره کولو لپاره ډیزاین شوی. دا ویب پاڼه پراخه او اسانه امکانات وړاندې کوي ترڅو د پلور او پیرود پروسه ساده او چټکه کړي. سوداګر کولی شي خپل محصولات آنلاین نندارې ته وړاندې کړي، له پېرودونکو سره اړیکه ونیسي او خوندي تبادله ترسره کړي. دا پلیټفارم د افغانستان د بازار د ځانګړو اړتیاو په پام کې نیولو سره جوړ شوی او د هیواد په اقتصادي وده کې مرسته کوي.';

  @override
  String get customerAboutBackToSales => 'پلورونو ته بیرته';

  @override
  String get customerAboutDownloadAppDownloadOn => 'ډاونلوډ کړئ په';

  @override
  String get customerAboutDownloadAppGetOn => 'ترلاسه کړئ په';

  @override
  String get customerAboutDownloadAppUseAnywhere => 'هرچیرې وکاروئ';

  @override
  String get customerAboutDownloadAppUseAnywhereNote =>
      'د لایتناهي اپلیکیشن په خپل موبایل کې په اسانۍ وکاروئ.';

  @override
  String get customerAboutEmailDescription =>
      'د وروستیو خبرونو، تازه معلوماتو او پرمختګونو ترلاسه کولو لپاره ګډون وکړئ.';

  @override
  String get customerAboutEmailTitle => 'ګډون وکړئ';

  @override
  String get customerAboutPrivacyNote =>
      'د خپلو معلوماتو په اړه د نورو جزئیاتو لپاره، مهرباني وکړئ زموږ د محرمیت پالیسي';

  @override
  String get customerAboutRead => 'ولولئ';

  @override
  String get customerAboutSubscribe => 'ګډون';

  @override
  String get customerAboutTableOrderedQuantity => 'تعداد';

  @override
  String get customerAboutTableProductName => 'محصول';

  @override
  String get customerAboutTableSku => 'ماډل';

  @override
  String get customerAboutTableTotalPrice => 'ټول';

  @override
  String get customerAboutTableUnitPrice => 'بیه';

  @override
  String get customerAboutTargetPlatform =>
      'د یو خوندي او موثر سوداګریز چاپیریال په رامینځته کولو سره، موږ غواړو د هیواد په کچه سوداګرو ته نوي فرصتونه برابر کړو او لویو بازارونو ته لاسرسی اسانه کړو. د دې ویب پاڼې سره، په افغانستان کې سوداګري یوې نوې پړاو ته داخلیږي چیرې چې چټکتیا، امنیت او اسانتیا لومړیتوب لري.';

  @override
  String get customerAboutViewBranchLabel => 'څانګه:';

  @override
  String get customerAboutViewCurrencyLabel => 'اسعار:';

  @override
  String get customerAboutViewCustomerContactLabel => 'د پېرودونکي اړیکه:';

  @override
  String get customerAboutViewCustomerInfo => 'د پېرودونکي معلومات';

  @override
  String get customerAboutViewCustomerInvoice => 'د پېرودونکي پلور انوایس';

  @override
  String get customerAboutViewCustomerLabel => 'پېرودونکی:';

  @override
  String get customerAboutViewCustomerSale => 'د پېرودونکي پلور';

  @override
  String get customerAboutViewDateLabel => 'نېټه:';

  @override
  String get customerAboutViewExternalLabel => 'بهرنی';

  @override
  String get customerAboutViewGrandTotalLabel => 'لوی ټول:';

  @override
  String get customerAboutViewInternalInvoice => 'داخلي پلور انوایس';

  @override
  String get customerAboutViewInternalLabel => 'داخلي';

  @override
  String get customerAboutViewInternalSale => 'داخلي پلور';

  @override
  String get customerAboutViewInvoiceNumberLabel => 'د انوایس شمیره #:';

  @override
  String get customerAboutViewInvoiceTypeLabel => 'د انوایس ډول:';

  @override
  String get customerAboutViewIssuingBranchLabel => 'صادرونکې څانګه:';

  @override
  String get customerAboutViewNa => 'نه شته';

  @override
  String get customerAboutViewNotFound => 'پلور ونه موندل شو';

  @override
  String get customerAboutViewNotFoundMessage =>
      'هغه پلور چې تاسو یې لټوئ شتون نلري، ړنګ شوی یا تاسو ورته د لاسرسي اجازه نه لرئ.';

  @override
  String get customerAboutViewPaymentInfo => 'د تادیې معلومات';

  @override
  String get customerAboutViewReceivingBranchInfo =>
      'د ترلاسه کوونکې څانګې معلومات';

  @override
  String get customerAboutViewReceivingBranchLabel => 'ترلاسه کوونکې څانګه:';

  @override
  String get customerAboutViewSaleIdLabel => 'د پلور پېژند (ID):';

  @override
  String get customerAboutViewSaleInfo => 'د پلور معلومات';

  @override
  String get customerAboutViewStatusLabel => 'حالت:';

  @override
  String get customerAboutViewSubTotalLabel => 'فرعي ټول:';

  @override
  String get customerAboutViewTaxLabel => 'مالیه:';

  @override
  String get customerAboutViewTitle => 'پلور وګورئ';

  @override
  String get customerAboutViewTotalAmountLabel => 'ټول مقدار:';

  @override
  String get customerAboutWhatIs => 'څه شی دی؟';

  @override
  String get customerAboutWhyCreated => 'ولې جوړ شو؟';

  @override
  String get customerComingSoon => 'ډیر ژر...';

  @override
  String get customerContactDescription =>
      'زموږ د اړیکې پاڼه د کاروونکو، پلورونکو او ملاتړ ټیم ترمنځ د یو پل په توګه ډیزاین شوې ترڅو اړیکې ساده او مؤثره کړي. تاسو کولی شئ خپلې پوښتنې، وړاندیزونه یا ستونزې له موږ سره شریکې کړئ. زموږ ټیم تل چمتو دی چې ستاسو اړتیاو ته ځواب ووایي او تاسو ته غوره تجربه برابره کړي.';

  @override
  String get customerContactFormDescription =>
      'د ملاتړ ټیم سره د اړیکې لپاره دا فورمه ډکه کړئ';

  @override
  String get customerContactWhy => 'ولې؟';

  @override
  String get customerGoToLoginPage => 'د ننوتلو پاڼې ته لاړ شئ';

  @override
  String get customerProfile => 'ستاسو پروفایل';

  @override
  String get customerSearchPlaceholder => 'لټون';

  @override
  String get customerWelcome => 'ښه راغلاست، پېرودونکي!';

  @override
  String get customerList => 'پېرودونکي';

  @override
  String get customerNavAbout => 'زموږ په اړه';

  @override
  String get customerNavBackToTop => 'بېرته سر ته';

  @override
  String get customerNavContact => 'اړیکه';

  @override
  String get customerNavDiscover => 'موندنه';

  @override
  String get customerNavGoToBusiness => 'سوداګرۍ ته لاړ شئ';

  @override
  String get customerNavGoToCart => 'کارټ ته لاړ شئ';

  @override
  String get customerNavGoToLoginPage => 'د ننوتلو پاڼې ته لاړ شئ';

  @override
  String get customerNavHome => 'کور';

  @override
  String get customerNavLanguage => 'ژبه';

  @override
  String get customerNavLogin => 'ننوتل';

  @override
  String get customerNavMarketplace => 'بازار';

  @override
  String get customerNavProducts => 'محصولات';

  @override
  String get dailyActivity => 'ورځني فعالیتونه';

  @override
  String get dailySales => 'ورځني پلور';

  @override
  String get dailySalesViews => 'د ورځني پلور لیدنې';

  @override
  String get dailyView => 'ورځني لیدنې';

  @override
  String get description =>
      'د ښکلي ډیزاینونو او اسانه کاروونکي تجربې سره د تنظیم وړ محصولاتو نړۍ سپړئ، چې ستاسو د پیرود سفر ته وده ورکولو لپاره جوړ شوي.';

  @override
  String get footerCompanyAbout => 'زموږ په اړه';

  @override
  String get footerCompanyCompany => 'شرکت';

  @override
  String get footerCompanyJobs => 'د دندو فرصتونه';

  @override
  String get footerCompanyJoinB2b => 'د تأمین کونکي په توګه یوځای شئ';

  @override
  String get footerCompanyJoinStore => 'د پلورنځي په توګه یوځای شئ';

  @override
  String get footerCopyright => '© 2026 ';

  @override
  String get footerHelpContact => 'اړیکه';

  @override
  String get footerHelpDari => 'دری';

  @override
  String get footerHelpFaqs => 'پوښتل شوي پوښتنې';

  @override
  String get footerHelpHelp => 'ستونزې حل کول';

  @override
  String get footerHelpLiveChat => 'ژوندۍ چیټ';

  @override
  String get footerLanguagesDari => 'دري';

  @override
  String get footerLanguagesEnglish => 'انګلیسي';

  @override
  String get footerLanguagesLanguages => 'ژبې';

  @override
  String get footerLanguagesPashto => 'پښتو';

  @override
  String get footerLegalAccessibility => 'لاسرسی';

  @override
  String get footerLegalLegal => 'قانوني';

  @override
  String get footerLegalPrivacy => 'د محرمیت پالیسي';

  @override
  String get footerLegalReturns => 'د بیرته ستنولو پالیسي';

  @override
  String get footerLegalTerms => 'د خدماتو شرایط';

  @override
  String get footerServicesCompanyReview => 'د شرکت بیاکتنه';

  @override
  String get footerServicesECommerce => 'بریښنایی سوداګري';

  @override
  String get footerServicesOptimisations => 'د بیرته ستنولو پالیسي';

  @override
  String get footerServicesServices => 'خدمات';

  @override
  String get formCompany => 'شرکت';

  @override
  String get formEmail => 'برېښنالیک';

  @override
  String get formErrPhoneRequired =>
      'مهرباني وکړئ د اړیکې شمیره سمه او بشپړه دننه کړئ!';

  @override
  String get formErrRequired => 'اړین دی!';

  @override
  String get formFirstname => 'نوم';

  @override
  String get formLastname => 'تخلص';

  @override
  String get formMessage => 'پیغام';

  @override
  String get formMessagesErrorsRequiredCompany => 'د شرکت نوم اړین دی.';

  @override
  String get formMessagesErrorsRequiredEmail => 'د برېښنالیک پته اړینه ده.';

  @override
  String get formMessagesErrorsRequiredFirstname => 'لومړی نوم اړین دی.';

  @override
  String get formMessagesErrorsRequiredLastname => 'تخلص اړین دی.';

  @override
  String get formMessagesErrorsRequiredPhone => 'د تلیفون شمېره اړینه ده.';

  @override
  String get formPhone => 'د اړیکې شمېره';

  @override
  String get formPrivacyNote =>
      'د خپلو معلوماتو د محرمیت په اړه د نورو معلوماتو لپاره، مهرباني وکړئ زموږ د محرمیت پالیسي';

  @override
  String get formRead => 'ولولئ';

  @override
  String get formSend => 'لیږل';

  @override
  String get generalFinalTotal => 'وروستۍ مجموعه';

  @override
  String get generalLoadingMore => 'د نورو بارول...';

  @override
  String get generalTotal => 'ټوله مجموعه';

  @override
  String get inventoryList => 'انبار';

  @override
  String get layatanahi => 'لایتناهی';

  @override
  String get monthlyActivity => 'د ۳۰ ورځو فعالیت';

  @override
  String get pagesAuth2faChallengeAppDesc =>
      'مهرباني وکړئ د خپل اپلیکیشن څخه ۶ عددي تایید کوډ دننه کړئ.';

  @override
  String get pagesAuth2faChallengeCodeLabel => 'تایید کوډ';

  @override
  String get pagesAuth2faChallengeEmailDesc =>
      'مهرباني وکړئ هغه ۶ عددي کوډ دننه کړئ چې ستاسو برېښنالیک ته لیږل شوی.';

  @override
  String get pagesAuth2faChallengeRecoveryCodeLabel => 'بیا رغونې کوډ';

  @override
  String get pagesAuth2faChallengeRecoveryDesc =>
      'مهرباني وکړئ خپل یو بیړنی کوډ دننه کړئ.';

  @override
  String get pagesAuth2faChallengeSelectMethod => 'طریقه وټاکئ';

  @override
  String get pagesAuth2faChallengeTitle => 'دوه مرحله ای تایید';

  @override
  String get pagesAuth2faChallengeTrustDevice =>
      'دا وسیله د ۳۰ ورځو لپاره په یاد وساتئ';

  @override
  String get pagesAuth2faChallengeUseAuthCode => 'د تایید کوډ وکاروئ';

  @override
  String get pagesAuth2faChallengeUseRecoveryCode => 'د بیا رغونې کوډ وکاروئ';

  @override
  String get pagesAuthFieldsConfirmPassword => 'پټنوم تایید';

  @override
  String get pagesAuthFieldsEmail => 'برېښنالیک';

  @override
  String get pagesAuthFieldsPassword => 'پټنوم';

  @override
  String get pagesAuthForgotPasswordBackToLogin => 'ننوتلو ته بیرته';

  @override
  String get pagesAuthForgotPasswordEmailHelp =>
      'د خپل حساب برېښنالیک پته دننه کړئ.';

  @override
  String get pagesAuthForgotPasswordInstructions =>
      'پټنوم مو هېر شوی؟ خپل برېښنالیک دننه کړئ، موږ به د بیا تنظیم لینک درولېږو.';

  @override
  String get pagesAuthForgotPasswordSendLink =>
      'د پټنوم د بیا تنظیم لینک ولېږئ';

  @override
  String get pagesAuthForgotPasswordTitle => 'پټنوم هېر شوی؟';

  @override
  String get pagesAuthJoinUsToday => 'نن له موږ سره یوځای شئ';

  @override
  String get pagesAuthLayoutBackToHome => 'کور ته بېرته';

  @override
  String get pagesAuthLoginAccountDeactivated => 'ستاسو حساب تړل شوی دی.';

  @override
  String get pagesAuthLoginEmailHelp =>
      'هغه برېښنالیک پته دننه کړئ چې ستاسو له حساب سره تړلې ده.';

  @override
  String get pagesAuthLoginFacebook => 'فیسبوک';

  @override
  String get pagesAuthLoginGoToLoginPage => 'د ننوتلو پاڼې ته لاړ شئ';

  @override
  String get pagesAuthLoginGoogle => 'ګوګل';

  @override
  String get pagesAuthLoginInvalidCredentials =>
      'ورکړل شوي د ننوتلو معلومات ناسم دي.';

  @override
  String get pagesAuthLoginNotMember => 'لا غړی نه یاست؟';

  @override
  String get pagesAuthLoginPasskey => 'له پاسکې سره دوام ورکړئ';

  @override
  String get pagesAuthLoginPasskeyInvalid =>
      'وړاندې شوې پاسکې ونه پېژندل شوه یا ناسمه ده.';

  @override
  String get pagesAuthLoginPasswordHelp => 'د دوام لپاره خپل پټنوم دننه کړئ.';

  @override
  String get pagesAuthLoginProcessing => 'ننوتل روان دي...';

  @override
  String get pagesAuthLoginSubmit => 'لیږل';

  @override
  String get pagesAuthLoginSuccess => 'بریالیتوب';

  @override
  String get pagesAuthLoginTitle => 'ننوتل';

  @override
  String get pagesAuthLoginWelcomeBack =>
      'بیا ښه راغلاست! د دوام لپاره مهرباني وکړئ ننوځئ.';

  @override
  String get pagesAuthLoginWrongCredentials =>
      'ورکړل شوي د ننوتلو معلومات ناسم دي.';

  @override
  String get pagesAuthLogout => 'وتل';

  @override
  String get pagesAuthOr => 'یا';

  @override
  String get pagesAuthRateLimit =>
      'هڅې ډېرې شوې. مهرباني وکړئ له ۱۰ دقیقو وروسته بیا هڅه وکړئ.';

  @override
  String get pagesAuthRegisterAlreadyRegistered => 'له مخکې حساب لرئ؟';

  @override
  String get pagesAuthRegisterEmailHelp => 'یوه معتبره برېښنالیک پته دننه کړئ.';

  @override
  String get pagesAuthRegisterFirstNameHelp => 'خپل لومړی نوم دننه کړئ.';

  @override
  String get pagesAuthRegisterLastNameHelp => 'خپل تخلص دننه کړئ.';

  @override
  String get pagesAuthRegisterNameHelp =>
      'خپل اصلي نوم وکاروئ لکه څنګه چې په رسمي اسنادو کې دی.';

  @override
  String get pagesAuthRegisterPasswordConfirmationHelp =>
      'د تایید لپاره خپل پټنوم بیا دننه کړئ.';

  @override
  String get pagesAuthRegisterPasswordHelp =>
      'پیاوړی پټنوم وکاروئ چې لږ تر لږه ۸ توري ولري.';

  @override
  String get pagesAuthRegisterProcessing => 'حساب جوړېږي...';

  @override
  String get pagesAuthRegisterSubmit => 'لیږل';

  @override
  String get pagesAuthRegisterTitle => 'راجستر';

  @override
  String get pagesAuthRegisterWelcome => 'د پیل لپاره خپل حساب جوړ کړئ.';

  @override
  String get pagesAuthRememberMe => 'ما په یاد وساتئ';

  @override
  String get pagesAuthResetPasswordEmailHelp =>
      'مهرباني وکړئ د خپل حساب برېښنالیک دننه کړئ.';

  @override
  String get pagesAuthResetPasswordPasswordHelp =>
      'لږ تر لږه ۸ توري، یو لوی حرف او یو عدد وکاروئ.';

  @override
  String get pagesAuthResetPasswordProcessing => 'بیا تنظیمیږي...';

  @override
  String get pagesAuthResetPasswordSubmit => 'لیږل';

  @override
  String get pagesAuthResetPasswordSubtitle =>
      'د خپل حساب لپاره نوی پټنوم وټاکئ.';

  @override
  String get pagesAuthResetPasswordTitle => 'پټنوم بیا تنظیمول';

  @override
  String get pagesAuthSuccess => 'بریالیتوب';

  @override
  String get pagesAuthVerifyEmailInstructions =>
      'مهرباني وکړئ د هغه لینک په کلیک کولو خپل برېښنالیک تایید کړئ چې موږ درلېږلی. که برېښنالیک مو نه وي ترلاسه کړی، موږ به یې بیا درولېږو.';

  @override
  String get pagesAuthVerifyEmailLogoutButton => 'وتل';

  @override
  String get pagesAuthVerifyEmailResendButton => 'د تایید برېښنالیک بیا ولېږئ';

  @override
  String get pagesAuthVerifyEmailTitle => 'برېښنالیک تایید';

  @override
  String get pagesAuthVerifyEmailVerificationLinkSent =>
      'ستاسو برېښنالیک ته د تایید نوی لینک ولېږل شو.';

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
  String get pagesCustomerAbout => 'زموږ په اړه';

  @override
  String get pagesCustomerChatbotAiWorking => 'AI کار کوي';

  @override
  String get pagesCustomerChatbotAskPlaceholder =>
      'د محصولاتو، برانډونو یا خدماتو په اړه پوښتنه وکړئ...';

  @override
  String get pagesCustomerChatbotAssistantName => 'د لایتناهي پیرود معاون';

  @override
  String get pagesCustomerChatbotClearHistoryButton => 'تاریخ پاک کڕئ';

  @override
  String get pagesCustomerChatbotClearHistoryConfirm =>
      'ایا تاسو ډاډه یاست چې غواړئ د چټ ټول تاریخ پاک کړئ؟';

  @override
  String get pagesCustomerChatbotCloseHistory => 'بندول';

  @override
  String get pagesCustomerChatbotGenericError =>
      'کومه ستونزه رامنځته شوه. مهرباني وکړئ وروسته بیا هڅه وکړئ.';

  @override
  String get pagesCustomerChatbotGreeting =>
      'سلام! زه ستاسو د لایتناهي پیرود معاون یم. نن زه څنګه ستاسو سره مرسته کولی شم؟';

  @override
  String get pagesCustomerChatbotGuest => 'میلمه';

  @override
  String get pagesCustomerChatbotHistory => 'تاریخچه';

  @override
  String get pagesCustomerChatbotHistoryEarlier => 'پخوا';

  @override
  String get pagesCustomerChatbotHistoryPinned => 'پین شوي';

  @override
  String get pagesCustomerChatbotHistoryToday => 'نن';

  @override
  String get pagesCustomerChatbotHistoryYesterday => 'پرون';

  @override
  String get pagesCustomerChatbotKeyboardHint =>
      'د لېږلو لپاره Enter · د نوې کرښې لپاره Shift+Enter';

  @override
  String get pagesCustomerChatbotListening => 'اوریدل...';

  @override
  String get pagesCustomerChatbotLiveActive => 'ژونده اواز فعال دی';

  @override
  String get pagesCustomerChatbotLiveConnecting => 'ژونده اواز نښلول کیږي...';

  @override
  String get pagesCustomerChatbotLiveError => 'ژونده اواز شتون نلري.';

  @override
  String get pagesCustomerChatbotLiveLeave => 'له ژوندۍ اوازه وتل';

  @override
  String get pagesCustomerChatbotLiveListening => 'ستاسو اوریدل کیږي...';

  @override
  String get pagesCustomerChatbotLiveMode => 'ژوندۍ اواز';

  @override
  String get pagesCustomerChatbotLiveSpeaking => 'په خبرو کې...';

  @override
  String get pagesCustomerChatbotLiveStarted => 'ژونده اواز پیل شو';

  @override
  String get pagesCustomerChatbotLiveUnsupported =>
      'دا مرورگر د ژوندۍ اواز ملاتړ نه کوي.';

  @override
  String get pagesCustomerChatbotMessageCopied => 'پیغام کاپي شو';

  @override
  String get pagesCustomerChatbotMicError => 'مایکروفون ته لاسرسی نشي کیدی';

  @override
  String get pagesCustomerChatbotMoveToEnd => 'پای ته حرکت ورکړئ';

  @override
  String get pagesCustomerChatbotMoveToStart => 'پیل ته حرکت ورکړئ';

  @override
  String get pagesCustomerChatbotNewChat => 'نوې خبرې';

  @override
  String get pagesCustomerChatbotNoHistory => 'د خبرو اترو تاریخ نشته';

  @override
  String get pagesCustomerChatbotNoSearchResults => 'هیڅ پایله ونه موندل شوه';

  @override
  String get pagesCustomerChatbotOnlineStatus => 'آنلاین او مرستې ته چمتو دی';

  @override
  String get pagesCustomerChatbotPinChat => 'پین کول';

  @override
  String get pagesCustomerChatbotProcessError =>
      'بښنه غواړم، د دې په پروسس کولو کې ستونزه وه.';

  @override
  String get pagesCustomerChatbotQuickBrowseBrands => 'محبوب برانډونه وښایئ';

  @override
  String get pagesCustomerChatbotQuickCheckPrice => 'بیه یې څومره ده؟';

  @override
  String get pagesCustomerChatbotQuickFindBusiness => 'نژدې څانگه کومه ده؟';

  @override
  String get pagesCustomerChatbotQuickSearchProduct => 'یو محصول پیدا کڕئ';

  @override
  String get pagesCustomerChatbotRecentChats => 'وروستۍ خبرې';

  @override
  String get pagesCustomerChatbotRenameChat => 'نوم بدلول';

  @override
  String get pagesCustomerChatbotScrollToBottom => 'ښکته';

  @override
  String get pagesCustomerChatbotSearchHistory => 'پلټنه...';

  @override
  String get pagesCustomerChatbotSearchingProducts => 'د محصولاتو لټون...';

  @override
  String get pagesCustomerChatbotSeeAllOnDiscover => 'ݼولې پایلې وگورئ';

  @override
  String get pagesCustomerChatbotSendMessage => 'لیږل';

  @override
  String get pagesCustomerChatbotStartVoice => 'غږیز کمانډ پیل کړئ';

  @override
  String get pagesCustomerChatbotStopRecording => 'د ثبتولو مخه ونیسئ';

  @override
  String get pagesCustomerChatbotSuggestedFollowups => 'نورې پایلې';

  @override
  String get pagesCustomerChatbotThinking => 'فکر کول...';

  @override
  String get pagesCustomerChatbotUnpinChat => 'پین لرې کول';

  @override
  String get pagesCustomerChatbotUntitledChat => 'بې سرلیکه خبرې';

  @override
  String get pagesCustomerChatbotVoiceMessage => 'د غږ پیغام';

  @override
  String get pagesCustomerChatbotWelcomeSubtitle =>
      'د محصول، برانډ، کټگورۍ یا څانگې په اڕه پوښتنه وکڕئ.';

  @override
  String get pagesCustomerChatbotWelcomeTitle => 'محصول، برانډ و پلورنځي وپلټئ';

  @override
  String get pagesCustomerCompanyJoinAdminDeptNotConfigured =>
      'اداري ډیپارټمنټ تنظیم شوی نه دی.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployee =>
      'تاسو دمخه د کارمند په توګه راجستر شوي یاست او نشئ کولی د سوداګرۍ سره د یوځای کیدو نوې غوښتنه وسپارئ.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployeeStore =>
      'تاسو دمخه په بلې څانګه کې کارمند یاست او نشئ کولی دا غوښتنه وسپارئ.';

  @override
  String get pagesCustomerCompanyJoinBranchNotFound =>
      'د دې غوښتنې لپاره څانګه ونه موندل شوه.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationLangRequired =>
      'د څانګې ژباړې ژبه اړینه ده.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationNotFound =>
      'د څانګې ژباړه ونه موندل شوه.';

  @override
  String get pagesCustomerCompanyJoinBranchUsernameTaken =>
      'د څانګې کارن نوم دمخه اخیستل شوی.';

  @override
  String get pagesCustomerCompanyJoinBusinessNotFound =>
      'د دې غوښتنې لپاره سوداګرۍ ونه موندل شوه.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationLangRequired =>
      'د سوداګرۍ ژباړې ژبه اړینه ده.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationNotFound =>
      'د سوداګرۍ ژباړه ونه موندل شوه.';

  @override
  String get pagesCustomerCompanyJoinCompleted => 'بشپړ شو';

  @override
  String get pagesCustomerCompanyJoinErrorMessage =>
      'ستاسو د غوښتنې سپارلو پرمهال کومه ستونزه رامنځته شوه. مهرباني وکړئ بیا هڅه وکړئ یا له ملاتړ سره اړیکه ونیسئ.';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplier =>
      'د سوداګرۍ او اصلي څانګې معلومات ورته دي';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplierDesc =>
      'دا غوراوی په نښه کړئ که ستاسو د سوداګرۍ او اصلي څانګې توضیحات ورته وي. موږ به په اوتومات ډول ستاسو د سوداګرۍ توضیحاتو په کارولو سره اصلي څانګه رامینته کړو ترڅو تاسو یې ډکولو ته اړتیا ونلرئ.';

  @override
  String get pagesCustomerCompanyJoinNoEmployeeManager =>
      'د لنډمهاله څانګې مدیر په توګه د ټاکلو لپاره هیڅ کارمند شتون نلري.';

  @override
  String get pagesCustomerCompanyJoinPhoneNumber => 'د تلیفون شمیره';

  @override
  String get pagesCustomerCompanyJoinSectionUpdatedSuccess =>
      'برخه په بریالیتوب سره تازه شوه.';

  @override
  String get pagesCustomerCompanyJoinStep => 'پړاو';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetails => 'د څانګې توضیحات';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetailsDesc =>
      'د خپلې اصلي څانګې توضیحات تنظیم کړئ';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslations => 'د څانګې ژباړې';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslationsDesc =>
      'د خپلې اصلي څانګې لپاره ژباړې اضافه کړئ';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetails =>
      'د سوداګرۍ توضیحات';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetailsDesc =>
      'خپل سوداګریز پروفایل او معلومات دننه کړئ';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslations =>
      'د سوداګرۍ ژباړې';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslationsDesc =>
      'د بیلابیلو ژبو لپاره ژباړې اضافه کړئ';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmit => 'کتنه او سپارل';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmitDesc =>
      'شرایط ومنئ او خپل غوښتنلیک وسپارئ';

  @override
  String get pagesCustomerCompanyJoinSuccessMessage =>
      'ستاسو د سوداګرۍ سره د یوځای کیدو غوښتنه سپارل شوې او د ملاتړ ټیم بیاکتنې ته انتظار باسي. مهرباني وکړئ وروسته بیا ننوځئ ترڅو خپل حالت وګورئ.';

  @override
  String get pagesCustomerContact => 'اړیکه';

  @override
  String get pagesCustomerDiscoverBranchListPageTitle => 'څانګې';

  @override
  String get pagesCustomerDiscoverBranchListResourceName => 'څانګې';

  @override
  String get pagesCustomerDiscoverBranchViewBrowseBranches => 'څانګې وګورئ';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsAmount => 'مقدار';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCategory => 'کټګوري';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCustomer => 'پېرودونکی';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsDate => 'نېټه';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsInvoiceNumber =>
      'د انوایس شمیره';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsRef => 'مرجع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsSource => 'سرچینه';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsStatus => 'حالت';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsTotal => 'ټول';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsType => 'ډول';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsAddress => 'ادرس';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsBranchCode => 'د څانګې کوډ';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsCity => 'ښار';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsEmail => 'برېښنالیک';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsPhone => 'تلیفون';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsWebsite => 'ویب پاڼه';

  @override
  String get pagesCustomerDiscoverBranchViewIncomingPayments => 'راغلې تادیې';

  @override
  String get pagesCustomerDiscoverBranchViewNoIncomingTransactions =>
      'هیڅ راتلونکې تبادله ونه موندل شوه';

  @override
  String get pagesCustomerDiscoverBranchViewNoOutgoingTransactions =>
      'هیڅ وتلې تبادله ونه موندل شوه';

  @override
  String get pagesCustomerDiscoverBranchViewNoPurchases =>
      'هیڅ پیرود ونه موندل شو';

  @override
  String get pagesCustomerDiscoverBranchViewNoSales => 'هیڅ پلور ونه موندل شو';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundMessage =>
      'بخښنه غواړو، دا څانګه اوس مهال شتون نلري.';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundTitle =>
      'څانګه ونه موندل شوه';

  @override
  String get pagesCustomerDiscoverBranchViewOutgoingPayments => 'وتلې تادیې';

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
  String get pagesCustomerDiscoverBranchViewTabsIntro => 'پیژندنه';

  @override
  String get pagesCustomerDiscoverBranchViewTabsPurchases => 'پیرود';

  @override
  String get pagesCustomerDiscoverBranchViewTabsSales => 'پلور';

  @override
  String get pagesCustomerDiscoverBranchViewTabsTransactions => 'تبادلې';

  @override
  String get pagesCustomerDiscoverBrandListCountry => 'هیواد';

  @override
  String get pagesCustomerDiscoverBrandListLoadingMore =>
      'د نورو برانډونو بارول...';

  @override
  String get pagesCustomerDiscoverBrandListPageDescription =>
      'Explore brands and discover products from trusted sellers.';

  @override
  String get pagesCustomerDiscoverBrandListPageTitle => 'برانډونه';

  @override
  String get pagesCustomerDiscoverBrandListViewProducts => 'محصولات وګورئ';

  @override
  String get pagesCustomerDiscoverBrandListWebsite => 'ویب پاڼه';

  @override
  String get pagesCustomerDiscoverBusinessListBranches => 'څانګې';

  @override
  String get pagesCustomerDiscoverBusinessListBranchesError =>
      'د څانګو بارول ناکام شول.';

  @override
  String get pagesCustomerDiscoverBusinessListEmployee => 'کارمند';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingBranches =>
      'د څانګو بارول...';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingMore =>
      'د نورو سوداګریو بارول...';

  @override
  String get pagesCustomerDiscoverBusinessListNoBranches =>
      'هیڅ څانګه نه ده ثبت شوې.';

  @override
  String get pagesCustomerDiscoverBusinessListNoBusinesses =>
      'هیڅ سوداګري ونه موندل شوه.';

  @override
  String get pagesCustomerDiscoverBusinessListPageDescription =>
      'Discover businesses, their branches, and products available from local sellers.';

  @override
  String get pagesCustomerDiscoverBusinessListPageTitle => 'سوداګرۍ';

  @override
  String get pagesCustomerDiscoverBusinessListRetry => 'بیا هڅه وکړئ';

  @override
  String get pagesCustomerDiscoverBusinessListVerified => 'تایید شوې شرکت';

  @override
  String get pagesCustomerDiscoverBusinessListViewAllBranches =>
      'ټولې څانګې وګورئ';

  @override
  String get pagesCustomerDiscoverBusinessListYourBusiness => 'ستاسو سوداګري';

  @override
  String get pagesCustomerDiscoverBusinessViewContactCity => 'ښار';

  @override
  String get pagesCustomerDiscoverBusinessViewContactDistrict => 'ولسوالۍ';

  @override
  String get pagesCustomerDiscoverBusinessViewContactEmailAddress =>
      'برېښنالیک ادرس';

  @override
  String get pagesCustomerDiscoverBusinessViewContactHome => 'کور';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLiveContact =>
      'ژوندۍ اړیکه';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLocation => 'موقعیت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhoneNumber =>
      'د تلیفون شمیره';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhysicalAddress =>
      'فزیکی ادرس';

  @override
  String get pagesCustomerDiscoverBusinessViewContactProvince => 'ولایت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactWebsite => 'ویب پاڼه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsAboutUs => 'زموږ په اړه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessFullName =>
      'د سوداګرۍ بشپړ نوم';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessName =>
      'د سوداګرۍ نوم';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsMission => 'موخه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsStartDate => 'د پیل نېټه';

  @override
  String get pagesCustomerDiscoverBusinessViewMissionText =>
      'زموږ موخه د غوره محصولاتو/خدماتو وړاندې کول دي چې زموږ د پېرودونکو ژوند ته ریښتینی ارزښت ورزیاتوي. موږ د صداقت سره وده کوو، نوښت منو او کیفیت او د پېرودونکو رضایت ته ژمن یو.';

  @override
  String get pagesCustomerDiscoverBusinessViewNoProducts =>
      'هیڅ محصول شتون نلري.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsCall => 'زنګ وهل';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsEmail =>
      'برېښنالیک';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts =>
      'ټول محصولات وګورئ';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewBranch =>
      'څانګه وګورئ';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWebsite =>
      'ویب پاڼه';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp =>
      'واټساپ';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsAbout => 'په اړه';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsBranches =>
      'څانګې';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsContact => 'اړیکه';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions =>
      'اړیکه ونیسئ';

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusBranchesCount(
    String count,
  ) {
    return '$count څانګې';
  }

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusMemberSince(
    String date,
  ) {
    return 'له $date راهیسې غړی';
  }

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoBranches =>
      'تر اوسه هېڅ څانګه نه ده ثبت شوې.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoDescription =>
      'دې سوداګرۍ تر اوسه کومه پېژندنه نه ده زیاته کړې.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusUnverified =>
      'نه ده تایید شوې';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusVerified =>
      'تایید شوې سوداګري';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsBranches => 'څانګې';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsContact => 'اړیکه';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsIntro => 'پیژندنه';

  @override
  String get pagesCustomerDiscoverBusinessViewUnnamedBranch => 'بې نومه څانګه';

  @override
  String get pagesCustomerDiscoverCategoryListPageDescription =>
      'Browse product categories and find products from businesses and sellers.';

  @override
  String get pagesCustomerDiscoverCategoryListPageTitle => 'Categories';

  @override
  String get pagesCustomerDiscoverFallbacksBranch => 'څانګه';

  @override
  String get pagesCustomerDiscoverFallbacksNoAddress => 'هیڅ ادرس شتون نلري';

  @override
  String get pagesCustomerDiscoverPageTitle => 'موندنه';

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
      'د نورو محصولاتو بارول...';

  @override
  String get pagesCustomerDiscoverProductListNoFilteredProducts =>
      'ستاسو له فلټرونو سره هېڅ محصول پیدا نه شو. دلته ځینې نور وړاندیز شوي محصولات دي.';

  @override
  String get pagesCustomerDiscoverProductListPageDescription =>
      'Discover products from local businesses and compare options from trusted sellers.';

  @override
  String get pagesCustomerDiscoverProductListPageTitle => 'محصولات';

  @override
  String get pagesCustomerDiscoverProductListSearchPlaceholder =>
      'د نوم، SKU، بارکوډ یا کوډ له مخې محصولات ولټوئ...';

  @override
  String get pagesCustomerDiscoverProductListSimilarItems => 'ورته توکي';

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
    return 'د $product$brand$model جزیات، ځانګړنې، نظرونه او پلورونکي وپلټئ.';
  }

  @override
  String get pagesCustomerDiscoverProductVariantSellers => 'شته پلورونکي';

  @override
  String get pagesCustomerDiscoverProductVariantSku => 'SKU';

  @override
  String get pagesCustomerDiscoverProductVariantUnavailable =>
      'This product is not currently available from any business, branch, or vendor.';

  @override
  String get pagesCustomerDiscoverProductVariantViewProduct => 'محصول وګورئ';

  @override
  String get pagesCustomerDiscoverProductViewGoToProducts =>
      'محصولاتو ته لاړ شئ';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundMessage =>
      'بخښنه غواړو، هغه مخ چې تاسو یې لټوئ اوس مهال شتون نلري یا ړنګ شوی دی.';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundTitle =>
      'محصول ونه موندل شو';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAddReview =>
      'نظر اضافه کړئ';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary =>
      'د مصنوعي ځیرکتیا له خوا جوړ شوی لنډیز';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyMessage =>
      'د یو نظر ثبتولو سره پیل وکړئ.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyTitle =>
      'هیڅ نظر ثبت شوی ندی';

  @override
  String get pagesCustomerDiscoverProductViewReviewsLoadingMore =>
      'د نورو نظرونو بارول...';

  @override
  String get pagesCustomerDiscoverProductViewReviewsMissingVariant =>
      'د محصول د واریانټ پیژند شتون نلري. مهرباني وکړئ مخ بیا بار کړئ.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyLink =>
      'د محرمیت پالیسي';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyNote =>
      'ستاسو محرمیت به له بیاکتنې وروسته بدل شي. زموږ د محرمیت پالیسي ولولئ';

  @override
  String get pagesCustomerDiscoverProductViewReviewsScrollForMore =>
      'د نورو لپاره سکرول کړئ';

  @override
  String get pagesCustomerDiscoverProductViewReviewsSubtitle =>
      'د دې محصول په اړه د نورو معلوماتو لپاره نظرونه ولولئ.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsTitle => 'نظرونه';

  @override
  String get pagesCustomerDiscoverProductViewReviewsViewMore => 'نور وګورئ';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWriteLabel =>
      'خپل نظر ولیکئ';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWritePlaceholder =>
      'خپل نظر دلته ولیکئ...';

  @override
  String get pagesCustomerDiscoverPurchaseCartAfnSummary =>
      'د کارټ لنډیز په افغانیو کې';

  @override
  String get pagesCustomerDiscoverPurchaseCartItems => 'توکي';

  @override
  String get pagesCustomerDiscoverPurchaseCartLineTotal => 'د کرښې ټولټال';

  @override
  String get pagesCustomerDiscoverPurchaseCartOrderThisProduct =>
      'دا محصول سفارش کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCartQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton =>
      'هو، لرې کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage =>
      'دا محصول به ستاسو له کارټ څخه لرې شي.';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle =>
      'دا توکی لرې کړئ؟';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveItem =>
      'له کارټ څخه لرې کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCartReviewCheckout =>
      'د سفارش بیاکتنه';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnavailableItems =>
      'ځینې توکي شتون نلري او بار نه شول: ';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnitPrice => 'د واحد بیه';

  @override
  String get pagesCustomerDiscoverPurchaseCartViewProduct => 'محصول وګورئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote =>
      'ټول غوره شوي محصولات د تبادلې وروسته په افغانیو تادیه کیږي.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutBackToCart => 'کارټ ته بیرته';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutClearAll => 'ټول پاک کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton =>
      'هو، ټول سفارشونه ثبت کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage =>
      'مهرباني وکړئ د ثبت کولو مخکې د انوایس ټول جزئیات وګورئ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle =>
      'تسویه تایید کړئ';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutCreatedManyOrders(String count) {
    return 'دې تسویې $count سفارشونه جوړ کړل (د سوداګرۍ له مخې ډلبندي شوي).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder =>
      'دې تسویې یو سفارش جوړ کړ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCurrency => 'اسعار';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDelivery => 'لیږد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress =>
      'د تحویلي ادرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod =>
      'د تحویلي طریقه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed =>
      'تسویه پاتې راغله. مهرباني وکړئ خپل معلومات وګورئ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency =>
      'غوره شوی اسعار نامعتبر دی.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable =>
      'د سفارشونو لپاره یوازې حساب‌پي شتون لري.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured =>
      'د حساب‌پي د تادیې طریقه نه ده تنظیم شوې.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable =>
      'محصول د پیرودلو لپاره شتون نه لري.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound =>
      'محصول ونه موندل شو.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct =>
      'مهرباني وکړئ لږترلږه یو محصول د تسویې لپاره غوره کړئ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress =>
      'مهرباني وکړئ د تحویلي ادرس غوره کړئ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired =>
      'د تحویلي سفارشونو لپاره د لیږد معلومات اړین دي.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExchangeRate =>
      'د تبادلې نرخ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExcluded => 'مستثنی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutIncluded => 'شامل';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrderLabel(
    String index,
  ) {
    return 'سفارش $index';
  }

  @override
  String pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryOrdersCount(
    String count,
  ) {
    return 'دا تسویه به $count سفارش(ونه) جوړ کړي (د هرې سوداګرۍ لپاره یو سفارش).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint =>
      'محصولات د سوداګرۍ له مخې جلا انوایسونو او سفارشونو ته ډلبندي کیږي.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness =>
      'نامعلومه سوداګري';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutItems => 'توکي';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutLineTotal => 'د کرښې ټولټال';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOrderReference =>
      'د سفارش مرجع';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginal => 'اصلي';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginalTotal =>
      'اصلي ټولټال';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPageTitle =>
      'د کارټ سفارش تسویه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentDetails =>
      'د تادیې جزئیات';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentMethod =>
      'د تادیې طریقه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPlaceOrder =>
      'د غوره شویو محصولاتو لپاره سفارش ثبت کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPreparingPayment =>
      'تادیه چمتو کیږي...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutProcessing => 'پروسس کیږي...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRateUsed => 'کارول شوی نرخ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton =>
      'هو، لرې کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage =>
      'دا محصول به ستاسو له کارټ او تسویې لیست څخه لرې شي.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle =>
      'دا توکی لرې کړئ؟';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveItem =>
      'له کارټ څخه لرې کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAddress =>
      'ادرس غوره کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAll => 'ټول غوره کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency =>
      'غوره شوی اسعار';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedProducts =>
      'غوره شوي محصولات';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew =>
      '+ نوی ادرس اضافه کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1 =>
      'د ادرس لومړۍ کرښه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2 =>
      'د ادرس دویمه کرښه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType =>
      'د ادرس ډول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity => 'ښار';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions =>
      'د تحویلي لارښوونې';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome => 'کور';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber =>
      'د کور شمېره';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark => 'نښه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses =>
      'د تحویلي لپاره هیڅ ادرس ونه موندل شو. د دوام لپاره یو ادرس اضافه کړئ.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice => 'دفتر';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress =>
      'ادرس خوندي کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress =>
      'ادرس خوندي کیږي...';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType =>
      'د ادرس ډول وټاکئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity =>
      'ښار وټاکئ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode =>
      'پوستي کوډ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription =>
      'غوره شوي محصولات به ستاسو خوندي شوي ادرس ته واستول شي.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription =>
      'لومړیتوب تحویلي په ۲ تر ۷ ورځو کې.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel =>
      'ماهر لیږد';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription =>
      'خپل محصولات له پلورنځي څخه واخلئ.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription =>
      'تحویلي په ۵ تر ۱۵ ورځو کې.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel =>
      'معیاري لیږد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutStorePickup =>
      'له پلورنځي څخه اخیستل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSubtotal => 'فرعي ټول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutTotal => 'ټول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnavailableItems =>
      'ځینې توکي شتون نلري او بار نه شول: ';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnitPrice => 'د واحد بیه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutViewProduct => 'محصول وګورئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress =>
      'خپل لومړی ادرس اضافه کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation =>
      '+ موقعیت اضافه کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart =>
      'کڅوړې ته اضافه کړئ';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist =>
      'د خوښې لیست ته اضافه کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart =>
      'دمخه په کڅوړه کې شتون لري';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder =>
      'نوی سفارش جوړ کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase =>
      'پیرودلو ته لاړ شئ';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder =>
      'سفارش ثبت کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist =>
      'د خوښې لیست څخه لرې کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod =>
      'مهرباني وکړئ د تحویلي طریقه غوره کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress =>
      'مهرباني وکړئ د تحویلي ادرس غوره کړئ یا نوی اضافه کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton =>
      'هو، سفارش ثبت کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress =>
      'د تحویلي ادرس';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage =>
      'لاندې د رسید جزئیات وګورئ او که ډاډه یاست نو سفارش ثبت کړئ.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod =>
      'د تادیې طریقه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice =>
      'د محصول بیه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity =>
      'تعداد';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod =>
      'د لیږد طریقه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping =>
      'د لیږد لګښت';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal =>
      'فرعي ټول';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle =>
      'پیرود تایید کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal =>
      'ټول مقدار';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice =>
      'تبدیل شوې بیه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice =>
      'اصلي بیه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress =>
      'ادرس';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint =>
      'اصلي';

  @override
  String
  pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryIncludesShipping(
    String amount,
  ) {
    return 'پکې $amount AFN د لیږد لګښت شامل دی';
  }

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup =>
      'د لیږد لګښت نشته - له پلورنځي اخیستل';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle =>
      'د سفارش لنډیز';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment =>
      'تادیه چمتو کیږي...';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation =>
      'خپل موقعیت اضافه کړئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable =>
      'تر څو د تحویلي موجودې طریقې وښودل شي.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods =>
      'هیڅ د تحویلي طریقه نشته';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew =>
      'یا نوی ادرس اضافه کړئ.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress =>
      'مهرباني وکړئ د تحویلي ادرس وټاکئ';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup =>
      'ستاسو د موقعیت لپاره. مهرباني وکړئ له پلورنځي اخیستل وټاکئ.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory =>
      'له دې کټګورۍ نور';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness =>
      'د دې سوداګرۍ نور محصولات';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants =>
      'د دې سوداګرۍ نور واریانټونه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches =>
      'ټولې څانګې';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle =>
      'پلورونکي';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered =>
      'مخکې سفارش شوی';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable =>
      'شتون نلري';

  @override
  String pagesCustomerDiscoverResultsFor(String search) {
    return 'د \"$search\" لپاره پایلې';
  }

  @override
  String get pagesCustomerDiscoverSearchHint =>
      'د محصولاتو، برانډونو، کټګوریو او څانګو موندلو لپاره لټون وکړئ.';

  @override
  String get pagesCustomerDiscoverSearchPlaceholder => 'مثلا: آیفون...';

  @override
  String get pagesCustomerDiscoverSectionsBranches => 'څانګې';

  @override
  String get pagesCustomerDiscoverSectionsBrands => 'برانډونه';

  @override
  String get pagesCustomerDiscoverSectionsCategories => 'کټګورۍ';

  @override
  String get pagesCustomerDiscoverSectionsProducts => 'محصولات';

  @override
  String get pagesCustomerDiscoverVariantSellers => 'Available sellers';

  @override
  String get pagesCustomerGoToLoginPage => 'د ننوتلو پاڼې ته لاړ شئ';

  @override
  String get pagesCustomerHomeDescription => 'توضیحات';

  @override
  String get pagesCustomerHomeTopBrands => 'غوره برانډونه';

  @override
  String get pagesCustomerHomeTopBusinesses => 'غوره سوداګرۍ';

  @override
  String get pagesCustomerHomeTopProducts => 'غوره محصولات';

  @override
  String get pagesCustomerMarketplace => 'بازار';

  @override
  String get pagesCustomerPaymentModalDone => 'سره شو';

  @override
  String get pagesCustomerPaymentModalLoading =>
      'د تادیې خوندي پاڼه پرانیستل کېږي…';

  @override
  String get pagesCustomerPaymentModalOpenNewTab => 'په نوې ټب کې پرانیزئ';

  @override
  String get pagesCustomerPaymentModalSecureNote =>
      'تادیې د HesabPay لخوا په خوندي ډول پروسس کېږي.';

  @override
  String get pagesCustomerPaymentModalTitle => 'خپله تادیه بشپړه کړئ';

  @override
  String get pagesCustomerProfileUpdated => 'پروفایل په بریالیتوب سره تازه شو.';

  @override
  String pagesCustomerSecurity2faEnabledDesc(String typeValue) {
    return 'ستاسو حساب د $typeValue تایید سره خوندي دی.';
  }

  @override
  String get pagesCustomerSecurity2faIsEnabled => 'دوه مرحلې تایید فعال دی';

  @override
  String get pagesCustomerSecurityAccountAlreadyRegistered =>
      'حساب دمخه راجستر شوی';

  @override
  String pagesCustomerSecurityAccountAlreadyRegisteredTip(String email) {
    return 'د ګوګل حساب $email دمخه له بل حساب سره تړلی دی.';
  }

  @override
  String get pagesCustomerSecurityAccountUnsecuredWarning =>
      'ستاسو حساب اوس مهال لږ خوندي دی. موږ په کلکه وړاندیز کوو چې دوه مرحله ای تایید فعال کړئ.';

  @override
  String get pagesCustomerSecurityAddNewPasskey => 'نوې پاسکې اضافه کړئ';

  @override
  String get pagesCustomerSecurityAddPasskey => 'پاسکې اضافه کړئ';

  @override
  String get pagesCustomerSecurityAddedOn => 'اضافه شوی په';

  @override
  String get pagesCustomerSecurityApp => 'د تایید اپلیکیشن';

  @override
  String get pagesCustomerSecurityAppAuth => 'د تایید اپلیکیشن';

  @override
  String get pagesCustomerSecurityAppAuthDesc =>
      'د کوډونو جوړولو لپاره د ګوګل اتینټیکټر یا اډي په څیر اپلیکیشن وکاروئ.';

  @override
  String get pagesCustomerSecurityAuthCode => 'د تایید کوډ';

  @override
  String get pagesCustomerSecurityChangePassword => 'پټنوم بدلول';

  @override
  String get pagesCustomerSecurityChoose2faMethod =>
      'غوره کړئ چې تاسو څنګه غواړئ خپل تایید کوډونه ترلاسه کړئ:';

  @override
  String get pagesCustomerSecurityCloseSession => 'ناسته تړل';

  @override
  String pagesCustomerSecurityCodeSentToEmail(String email) {
    return 'موږ $email ته کوډ ولېږه.';
  }

  @override
  String pagesCustomerSecurityCodeWillBeSent(String email) {
    return 'یو ۶ عددي تایید کوډ به $email ته ولېږل شي.';
  }

  @override
  String get pagesCustomerSecurityComingSoon => 'ډیر ژر';

  @override
  String get pagesCustomerSecurityConfigured => 'تنظیم شوی';

  @override
  String get pagesCustomerSecurityConfirmAppCode =>
      'د تایید لپاره ستاسو د تاییدونکي اپلیکیشن څخه ۶ عددي کوډ دننه کړئ.';

  @override
  String get pagesCustomerSecurityConfirmCloseSession =>
      'ایا تاسو ډاډه یاست چې غواړئ دا ناسته وتړئ؟';

  @override
  String pagesCustomerSecurityConfirmEmailCode(String email) {
    return 'موږ $email ته یو ۶ عددي کوډ لیږلی دی. مهرباني وکړئ د تایید لپاره یې لاندې دننه کړئ.';
  }

  @override
  String get pagesCustomerSecurityConfirmNewPassword => 'نوی پټنوم تایید کړئ';

  @override
  String get pagesCustomerSecurityConfirmNewPasswordTitle =>
      'خپل نوی پټنوم بیا دننه کړئ';

  @override
  String get pagesCustomerSecurityConnect => 'تړل';

  @override
  String get pagesCustomerSecurityConnected => 'تړل شوی';

  @override
  String get pagesCustomerSecurityConnectedAccounts => 'تړل شوي حسابونه';

  @override
  String pagesCustomerSecurityCurrentMethod(String typeValue) {
    return 'اوس مهال د $typeValue له لارې خوندي شوی';
  }

  @override
  String get pagesCustomerSecurityCurrentPassword => 'اوسنی پټنوم';

  @override
  String get pagesCustomerSecurityCurrentPasswordTitle =>
      'خپل اوسنی پټنوم دننه کړئ';

  @override
  String get pagesCustomerSecurityCurrentSession => 'اوسنۍ ناسته';

  @override
  String get pagesCustomerSecurityDisable2fa => 'دوه مرحلې تایید غیر فعال کړئ';

  @override
  String get pagesCustomerSecurityDisable2faConfirm =>
      'آیا ډاډه یاست چې غواړئ 2FA غیر فعال کړئ؟ دا به ستاسو حساب لږ خوندي کړي.';

  @override
  String get pagesCustomerSecurityEmail => 'بریښنالیک';

  @override
  String get pagesCustomerSecurityEmailAuth => 'د بریښنالیک له لارې تایید';

  @override
  String get pagesCustomerSecurityEmailAuthDesc =>
      'خپل راجستر شوي بریښنالیک ته یو ۶ عددي کوډ ترلاسه کړئ.';

  @override
  String get pagesCustomerSecurityEnable2fa => '۲FA فعال کړئ';

  @override
  String get pagesCustomerSecurityEnable2faAria =>
      'دوه مرحله ای تایید فعال کړئ';

  @override
  String get pagesCustomerSecurityEnter6DigitCode =>
      'مهرباني وکړئ هغه ۶ عددي کوډ دننه کړئ چې ستاسو برېښنالیک ته لیږل شوی.';

  @override
  String get pagesCustomerSecurityFacebook => 'فیسبوک';

  @override
  String get pagesCustomerSecurityFacebookConnectAria => 'له فیسبوک سره وصل شئ';

  @override
  String get pagesCustomerSecurityGeneratingSecret => 'د پټ کوډ جوړول...';

  @override
  String get pagesCustomerSecurityGoogle => 'ګوګل';

  @override
  String get pagesCustomerSecurityGoogleConnectAria => 'له ګوګل سره وصل شئ';

  @override
  String get pagesCustomerSecurityKeyCopied =>
      'د تنظیم کیلي کلیپ‌بورډ ته کاپي شو.';

  @override
  String get pagesCustomerSecurityLastActive => 'وروستی فعالیت';

  @override
  String get pagesCustomerSecurityLastUsed => 'وروستی ځل کارول شوی';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuth =>
      'لایتناهي موبایل اپلیکیشن';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuthDesc =>
      'خپل حساب د خوندي کولو لپاره د لایتناهي موبایل اپلیکیشن وکاروئ.';

  @override
  String get pagesCustomerSecurityLessSecure => 'کم امنیت';

  @override
  String get pagesCustomerSecurityLoginDevices => 'تړل شوي وسایل';

  @override
  String get pagesCustomerSecurityLoginDevicesTip =>
      'په مختلفو وسایلو او براوزرونو کې خپل فعال ناستې اداره کړئ.';

  @override
  String get pagesCustomerSecurityLoginWithAnotherAccount =>
      'له بل حساب سره ننوځئ';

  @override
  String get pagesCustomerSecurityLoginWithThisAccount =>
      'له دې حساب سره ننوځئ';

  @override
  String get pagesCustomerSecurityManage2fa => '۲FA اداره کړئ';

  @override
  String get pagesCustomerSecurityManagePasskeys => 'پاسکې اداره کړئ';

  @override
  String get pagesCustomerSecurityManualEntryOrScan =>
      'پورته QR کوډ سکین کړئ یا کیلي په لاسي ډول خپل اپلیکیشن ته دننه کړئ.';

  @override
  String get pagesCustomerSecurityManualEntryTip =>
      'که تاسو د QR کوډ سکین نشئ کولی، تاسو کولی شئ دا کیلي په لاسي ډول خپل اپلیکیشن ته دننه کړئ.';

  @override
  String get pagesCustomerSecurityMostSecure => 'ډیر امنیت';

  @override
  String get pagesCustomerSecurityNewPassword => 'نوی پټنوم';

  @override
  String get pagesCustomerSecurityNewPasswordTitle =>
      '۸ تر ۲۰ توري، یو لوی حرف او یو عدد';

  @override
  String get pagesCustomerSecurityNoSessionsFound =>
      'هیڅ فعاله ناسته ونه موندل شوه.';

  @override
  String get pagesCustomerSecurityNotConfigured => 'تنظیم شوی نه دی';

  @override
  String get pagesCustomerSecurityNotConfiguredAny =>
      'لا تر اوسه تنظیم شوی نه دی';

  @override
  String get pagesCustomerSecurityOpenPasswordDialog =>
      'د پټنوم د بدلولو ډیالوګ خلاص کړئ';

  @override
  String get pagesCustomerSecurityOtherSession => 'بله ناسته';

  @override
  String get pagesCustomerSecurityPasskeyAuth => 'له پاسکې سره احراز هویت';

  @override
  String get pagesCustomerSecurityPasskeyDeletedNote =>
      'یادونه: ستاسو د وسیلې د ننوتلو پرامپټونو څخه د دې پاسکې په بشپړ ډول پاکولو لپاره، مهرباني وکړئ دا د خپلې وسیلې تنظیماتو (لکه iCloud Keychain، Google Password Manager، یا Windows Hello) څخه لرې کړئ.';

  @override
  String get pagesCustomerSecurityPasskeyDeletedTitle =>
      'پاسکې ستاسو له حساب څخه حذف شوه!';

  @override
  String get pagesCustomerSecurityPasskeyFailed =>
      'د پاسکې په راجستر کولو کې تېروتنه وشوه. مهرباني وکړئ بیا هڅه وکړئ.';

  @override
  String get pagesCustomerSecurityPasskeyInvalidDomain =>
      'پاسکي خوندي وېب‌پاڼې ته اړتیا لري. د محلي پراختیا لپاره دا پاڼه د IP پتې پر ځای د http://localhost له لارې پرانیزئ.';

  @override
  String get pagesCustomerSecurityPasskeyName => 'د پاسکې نوم';

  @override
  String get pagesCustomerSecurityPasskeyNamePlaceholder =>
      'مثلاً: زما تلیفون، ماکبوک';

  @override
  String get pagesCustomerSecurityPasskeySetupDesc =>
      'خپل حساب ته د ننوتلو لپاره له خپلې ګوتې نښې، مخ، یا سکرین لاک څخه کار واخلئ.';

  @override
  String get pagesCustomerSecurityPasskeySetupTitle =>
      'خپل حساب له پاسکې سره خوندي کړئ';

  @override
  String get pagesCustomerSecurityPasskeys => 'پاسکې (Passkeys)';

  @override
  String pagesCustomerSecurityPasskeysCount(String count) {
    return 'تاسو $count پاسکې تنظیم کړې دي.';
  }

  @override
  String get pagesCustomerSecurityPasskeysDescription =>
      'پاسکې تاسو ته اجازه درکوي چې د پټنوم پرته او د خپلې وسیلې د بیومتریک یا سکرین لاک په کارولو سره په خوندي ډول ننوځئ.';

  @override
  String get pagesCustomerSecurityPasskeysTip =>
      'پاسکې د پټنوم لپاره یو خوندي او اسانه بدیل دی.';

  @override
  String get pagesCustomerSecurityPasswordTip =>
      'خپل حساب د خوندي ساتلو لپاره په منظم ډول خپل پټنوم تازه کړئ';

  @override
  String get pagesCustomerSecurityPhone => 'تلیفون';

  @override
  String get pagesCustomerSecurityPhoneAuth => 'د موبایل له لارې تایید';

  @override
  String get pagesCustomerSecurityPhoneAuthDesc =>
      'خپل راجستر شوي تلیفون شمیرې ته د SMS له لارې یو ۶ عددي کوډ ترلاسه کړئ.';

  @override
  String get pagesCustomerSecurityRecommended => 'وړاندیز شوی';

  @override
  String get pagesCustomerSecurityRecoveryCodes => 'Recovery Codes';

  @override
  String get pagesCustomerSecurityRecoveryCodesDesc =>
      'Store these emergency recovery codes in a secure place. They can be used to access your account if you lose your authentication device.';

  @override
  String get pagesCustomerSecurityScanWithApp =>
      'د تاییدونکي اپلیکیشن سره سکین کړئ';

  @override
  String get pagesCustomerSecuritySecuritySettings => 'امنیتی تنظیمات';

  @override
  String get pagesCustomerSecuritySessionRestrictionTip =>
      'د امنیتي دلایلو له امله، تاسو کولی شئ یوازې په دې وسیله کې د ۲ ورځو فعالیت وروسته نورې ناستې وتړئ.';

  @override
  String get pagesCustomerSecuritySetupKey => 'د تنظیم کیلي (لاسي کوډ)';

  @override
  String get pagesCustomerSecurityTwoFactorAuth => 'دوه مرحلې تایید';

  @override
  String get pagesCustomerSecurityTwoFactorTip =>
      'خپل حساب ته د امنیت یو اضافي لایحه اضافه کړئ';

  @override
  String get pagesCustomerSecurityUnknownLocation => 'نامعلوم موقعیت';

  @override
  String get pagesCustomerSecurityUnsecured => 'غیر خوندي';

  @override
  String get pagesCustomerSecurityUpdatePassword => 'پټنوم تازه کړئ';

  @override
  String get pagesCustomerSecurityUpdatePasswordTooltip =>
      'د خپل حساب پټنوم تازه کړئ';

  @override
  String get pagesCustomerSecurityUpdating => 'تازه کیږي...';

  @override
  String get pagesCustomerSecurityVerifyEmail => 'برېښنالیک تایید کړئ';

  @override
  String get pagesCustomerServicesComingSoonMessage =>
      'موږ سخت کار کوو ترڅو تاسو ته یو څه حیرانوونکی راوړو. منتظر اوسئ!';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingAnswer =>
      'هو، لایتناهي ټولې نړۍ ته لیږد لري. د لیږد لګښت او د تحویلي وخت ستاسو د موقعیت پورې اړه لري.';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingQuestion =>
      'آیا لایتناهي نړیوال لیږد لري؟';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyAnswer =>
      'لایتناهي د نه کارول شویو توکو لپاره چې په اصلي بسته بندۍ کې وي، د ۳۰ ورځو بیرته ستنولو پالیسي لري. د بیرته ستنولو پیل کولو لپاره مهرباني وکړئ زموږ د پیرودونکو خدماتو ټیم سره اړیکه ونیسئ.';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyQuestion =>
      'د لایتناهي د بیرته ستنولو پالیسي څه ده؟';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderAnswer =>
      'کله چې ستاسو سفارش واستول شي، تاسو به د تایید بریښنالیک ترلاسه کړئ چې د تعقیب شمیره لري، تاسو کولی شئ د دې شمیرې په کارولو سره د تحویلي حالت وګورئ.';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderQuestion =>
      'زه څنګه خپل د لایتناهي سفارش تعقیب کړم؟';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer =>
      'لایتناهي یو پریمیوم فیشن پلورنځی دی چې لوړ کیفیت لرونکي او ځانګړي کالي او لوازم وړاندې کوي، چې دودیز هنر له معاصر ډیزاین سره یوځای کوي.';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion =>
      'لایتناهي څه شی دی؟';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeAnswer =>
      'ټول د لایتناهي محصولات په اخلاقي ډول چمتو شوي او د ماهره صنعتګرو لخوا د پایښت وړ موادو او میتودونو په کارولو سره په لاس جوړ شوي دي.';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeQuestion =>
      'د لایتناهي محصولات چیرې جوړیږي؟';

  @override
  String get pagesCustomerSupportFaqPageTitle => 'پوښتل شوي پوښتنې';

  @override
  String get pagesCustomerSupportTicketsBack => 'غوښتنو ته بېرته ستنېدل';

  @override
  String get pagesCustomerSupportTicketsCreateTitle =>
      'د ملاتړ غوښتنه جوړه کړئ';

  @override
  String get pagesCustomerSupportTicketsCreated =>
      'ستاسو د ملاتړ غوښتنه جوړه شوه.';

  @override
  String get pagesCustomerSupportTicketsEmpty =>
      'تاسو تر اوسه د ملاتړ غوښتنه نه ده جوړه کړې.';

  @override
  String get pagesCustomerSupportTicketsMessage => 'خپله ستونزه بیان کړئ';

  @override
  String get pagesCustomerSupportTicketsNew => 'نوې غوښتنه';

  @override
  String get pagesCustomerSupportTicketsReference => 'د تعقیب شمېره';

  @override
  String get pagesCustomerSupportTicketsReply => 'ځواب زیات کړئ';

  @override
  String get pagesCustomerSupportTicketsReplySent => 'ستاسو ځواب ولېږل شو.';

  @override
  String get pagesCustomerSupportTicketsSendReply => 'ځواب ولېږئ';

  @override
  String get pagesCustomerSupportTicketsSending => 'لېږل کېږي...';

  @override
  String get pagesCustomerSupportTicketsStatusClosed => 'تړل شوی';

  @override
  String get pagesCustomerSupportTicketsStatusInProgress => 'تر کار لاندې';

  @override
  String get pagesCustomerSupportTicketsStatusOpen => 'پرانیستی';

  @override
  String get pagesCustomerSupportTicketsStatusResolved => 'حل شوی';

  @override
  String get pagesCustomerSupportTicketsStatusWaitingOnCustomer =>
      'ستاسو ځواب ته انتظار';

  @override
  String get pagesCustomerSupportTicketsStatusLabel => 'حالت';

  @override
  String get pagesCustomerSupportTicketsSubject => 'موضوع';

  @override
  String get pagesCustomerSupportTicketsSubmit => 'غوښتنه ولېږئ';

  @override
  String get pagesCustomerSupportTicketsSupportTeam => 'د ملاتړ ټیم';

  @override
  String get pagesCustomerSupportTicketsTitle => 'زما د ملاتړ غوښتنې';

  @override
  String get pagesCustomerSupportTicketsUpdatedAt => 'وروستی تازه شوی';

  @override
  String get productList => 'محصولات';

  @override
  String get recordsDate => 'نېټه';

  @override
  String get recordsNumber => 'د انوایس شمیره';

  @override
  String get recordsSupplier => 'تأمین کونکی';

  @override
  String get recordsTotal => 'ټول';

  @override
  String get searchBusinessBranch => 'څانګې ولټوئ...';

  @override
  String get searchEssential => 'د دفتر اړین توکي ولټوئ...';

  @override
  String get searchInventoryBranch => 'انبارونه ولټوئ...';

  @override
  String get storeCart => 'ستاسو کارټ';

  @override
  String get storeProductCardAddToCart => 'کارټ ته اضافه کړئ';

  @override
  String get storeProductCardBuyNow => 'سفارش';

  @override
  String get storeProductCardLike => 'خوښول';

  @override
  String get storeProductCardProduct => 'محصول';

  @override
  String get storeProductCardRemoveFromCart => 'له کارټ څخه لرې کړئ';

  @override
  String get storeProductCardView => 'جزئیات وګورئ';

  @override
  String get storeProductCardViewBusiness => 'د سوداګرۍ پروفایل وګورئ';

  @override
  String get storeProducts => 'زموږ محصولات';

  @override
  String get tableActions => 'کړنې';

  @override
  String get tableNoData => 'هیڅ معلومات نشته';

  @override
  String get userActivity => 'فعالیتونه';

  @override
  String get userRole => 'رول';

  @override
  String get view_2 => 'لیدل';

  @override
  String get viewAll_2 => 'ټول وګورئ';

  @override
  String get welcome => 'ښه راغلاست';

  @override
  String get organizationName => 'د سازمان نوم';

  @override
  String get chooseFromGallery => 'له ګالرۍ څخه انتخاب';

  @override
  String get chooseFromGallerySubtitle =>
      'یو انځور وټاکئ او په مربع (۱:۱) بڼه یې پرې کړئ';

  @override
  String get squareCropBadge => 'مربع ۱:۱';

  @override
  String get galleryPermissionDenied =>
      'د پروفایل انځور ټاکلو لپاره د ګالرۍ اجازه اړینه ده.';

  @override
  String get galleryPermissionTitle => 'د ګالرۍ اجازه اړینه ده';

  @override
  String get galleryPermissionSettingsBody =>
      'مهرباني وکړئ په ترتیباتو کې د ګالرۍ لاسرسی فعال کړئ ترڅو خپل د پروفایل انځور وټاکئ.';

  @override
  String get openSettings => 'ترتیبات پرانیزئ';

  @override
  String get avatarUpdatedSuccess => 'د پروفایل انځور تازه شو!';

  @override
  String get uploadingPhoto => 'انځور پورته کېږي...';

  @override
  String get accountFieldReadOnlyHint =>
      'بریښنالیک او کارن‌نوم دلته نشي بدلیدای.';
}
