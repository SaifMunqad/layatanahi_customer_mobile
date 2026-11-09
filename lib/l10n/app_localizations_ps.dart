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
}
