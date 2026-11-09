// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'لایتناهی';

  @override
  String get navHome => 'صفحه اصلی';

  @override
  String get navDiscover => 'کاوش';

  @override
  String get navNotification => 'اعلان‌ها';

  @override
  String get navAi => 'هوش مصنوعی';

  @override
  String get navMessage => 'پیام‌ها';

  @override
  String get navProfile => 'پروفایل';

  @override
  String get tabProducts => 'محصولات';

  @override
  String get tabCategories => 'دسته‌بندی‌ها';

  @override
  String get tabBusinesses => 'کسب‌وکارها';

  @override
  String get tabBrands => 'برندها';

  @override
  String get settings => 'تنظیمات';

  @override
  String get back => 'بازگشت';

  @override
  String get support => 'پشتیبانی';

  @override
  String get supportAndHelp => 'پشتیبانی و راهنمایی';

  @override
  String get supportDialogMessage =>
      'به راهنمایی در لایتناهی ضرورت دارید؟ با تیم پشتیبانی ۲۴/۷ ما در تماس شوید یا به support@layatanahi.com ایمیل بفرستید';

  @override
  String get appearanceAndTheme => 'ظاهر و تم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeDark => 'تاریک';

  @override
  String get general => 'عمومی';

  @override
  String get language => 'زبان';

  @override
  String get securityAndPrivacy => 'امنیت و حریم خصوصی';

  @override
  String get security => 'امنیت';

  @override
  String get securitySubtitle => 'احراز هویت دو مرحله‌ای، بیومتریک، رمز عبور';

  @override
  String get privacy => 'حریم خصوصی';

  @override
  String get privacySubtitle => 'مجوزهای داده، گزارش فعالیت، آمار';

  @override
  String get ordersAndPurchases => 'سفارش‌ها و خریدها';

  @override
  String get myCart => 'سبد خرید من';

  @override
  String get cartEmpty => 'سبد خرید شما خالی است';

  @override
  String cartItemsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد در انتظار تسویه حساب',
      one: '۱ مورد در انتظار تسویه حساب',
    );
    return '$_temp0';
  }

  @override
  String get selectLanguageDescription =>
      'زبان مورد نظر خود را انتخاب نمایید. تغییرات بلافاصله پس از اعمال اجرا خواهند شد.';

  @override
  String applyAndReopen(String language) {
    return 'اعمال و بازگشایی با $language';
  }

  @override
  String languageChangedTo(String language) {
    return 'زبان به $language تغییر یافت';
  }

  @override
  String get editProfile => 'ویرایش پروفایل';

  @override
  String get guestUser => 'کاربر مهمان';

  @override
  String get myOrders => 'سفارش‌های من';

  @override
  String get myPayments => 'پرداخت‌های من';

  @override
  String get shipmentInfo => 'معلومات ارسال';

  @override
  String get notifications => 'اعلان‌ها';

  @override
  String get guestMode => 'حالت مهمان';

  @override
  String get login => 'ورود';

  @override
  String get signUp => 'ثبت نام';

  @override
  String get signOut => 'خروج';

  @override
  String get search => 'جستجو';

  @override
  String get checkout => 'تسویه حساب';

  @override
  String get close => 'بستن';

  @override
  String get ok => 'تایید';

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'لغو';

  @override
  String get discoverTitle => 'کاوش';

  @override
  String get discoverSubtitle =>
      'محصولات، موضوعات داغ و فروشگاه‌های تاییدشده را کاوش کنید';

  @override
  String get searchDiscoverHint => 'جستجوی محصولات، کسب‌وکارها یا برندها...';

  @override
  String get popularTopics => 'موضوعات پرطرفدار';

  @override
  String get topicTrending => 'پرطرفدار';

  @override
  String get topicTechnology => 'تکنالوژی';

  @override
  String get topicDesign => 'طراحی';

  @override
  String get topicBusiness => 'تجارت';

  @override
  String get topicCommunity => 'جامعه';

  @override
  String get topicLifestyle => 'سبک زندگی';

  @override
  String get topRatedTechDeals => 'تخفیف‌های ویژه تکنالوژی';

  @override
  String get topRatedTechDealsSubtitle =>
      'تخفیف‌های انحصاری بالای وسایل و تجهیزات تاییدشده';

  @override
  String get verifiedLocalBusinesses => 'کسب‌وکارهای محلی تاییدشده';

  @override
  String get verifiedLocalBusinessesSubtitle =>
      'فروشندگان برتر و تهیه‌کنندگان معتبر را در کابل بیابید';

  @override
  String get trendingBrandCollections => 'مجموعه‌های برندهای برتر';

  @override
  String get trendingBrandCollectionsSubtitle =>
      'فروشگاه‌های رسمی و نمایندگی‌های معتبر برندها';

  @override
  String get tagFeatured => 'ویژه';

  @override
  String get tagTopStores => 'فروشگاه‌های برتر';

  @override
  String get tagAuthentic => 'اصلی و معتبر';

  @override
  String get markRead => 'علامت‌گذاری خوانده';

  @override
  String get allNotificationsMarkedRead =>
      'تمام اعلان‌ها به عنوان خوانده شده علامت‌گذاری شدند';

  @override
  String get filterAll => 'همه';

  @override
  String get filterOrders => 'سفارش‌ها';

  @override
  String get filterPromos => 'تخفیف‌ها';

  @override
  String get filterSecurity => 'امنیت';

  @override
  String noNotificationsInFilter(String filter) {
    return 'هیچ اعلانی در بخش $filter وجود ندارد';
  }

  @override
  String get clearAll => 'پاک کردن همه';

  @override
  String get clearedCartSuccess => 'سبد خرید کاملاً خالی شد';

  @override
  String get cartEmptyTitle => 'سبد خرید شما فعلاً خالی است';

  @override
  String get cartEmptySubtitle =>
      'برای اضافه کردن جنس، روی آیکون سبد خرید در هر محصول کلیک کنید.';

  @override
  String subtotal(int count) {
    return 'مجموع فرعی ($count جنس):';
  }

  @override
  String get proceedToCheckout => 'ادامه به تسویه حساب';

  @override
  String itemCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جنس',
      one: '۱ جنس',
    );
    return '$_temp0';
  }

  @override
  String get signInTitle => 'ورود به سیستم';

  @override
  String get createAccountTitle => 'ایجاد حساب کاربری';

  @override
  String get welcomeToLayatanahi => 'به لایتناهی خوش آمدید';

  @override
  String get joinLayatanahi => 'به لایتناهی بپیوندید';

  @override
  String get signInSubtitle =>
      'برای دسترسی به حساب‌تان با ایمیل و رمز عبور وارد شوید';

  @override
  String get registerSubtitle => 'برای ثبت حساب جدید معلومات زیر را تکمیل کنید';

  @override
  String get firstName => 'نام';

  @override
  String get lastName => 'تخلص';

  @override
  String get username => 'نام کاربری';

  @override
  String get email => 'آدرس ایمیل';

  @override
  String get phone => 'شماره تماس';

  @override
  String get password => 'رمز عبور';

  @override
  String get confirmPassword => 'تایید رمز عبور';

  @override
  String get signInWithPasskey => 'ورود با کلید امنیتی (پاس‌کی)';

  @override
  String get passkeyDialogMessage =>
      'در حال تایید هویت بیومتریک (اثر انگشت / تشخیص چهره)...';

  @override
  String get verifyAndContinue => 'تایید و ادامه';

  @override
  String get orContinueWith => 'یا ادامه دهید با';

  @override
  String get reqFirstName => 'لطفاً نام را وارد کنید';

  @override
  String get reqLastName => 'لطفاً تخلص را وارد کنید';

  @override
  String get reqUsername => 'لطفاً نام کاربری را وارد کنید';

  @override
  String get reqEmail => 'لطفاً ایمیل را وارد کنید';

  @override
  String get reqValidEmail => 'لطفاً ایمیل معتبر وارد کنید';

  @override
  String get reqPhone => 'لطفاً شماره تماس را وارد کنید';

  @override
  String get reqPassword => 'لطفاً رمز عبور را وارد کنید';

  @override
  String get reqPasswordLength => 'رمز عبور باید حداقل ۶ کرکتر باشد';

  @override
  String get reqConfirmPassword => 'لطفاً رمز عبور را تایید کنید';

  @override
  String get reqPasswordMatch => 'رمزهای عبور مطابقت ندارند';

  @override
  String get changeAndCropPhoto => 'تغییر و برش عکس';

  @override
  String get profilePhotoOptions => 'گزینه‌های عکس پروفایل';

  @override
  String get choosePhotoAndCrop => 'انتخاب عکس و باز کردن برش';

  @override
  String get choosePhotoAndCropSubtitle =>
      'عکس را جابجا کنید، بزرگ‌نمایی نمایید و به شکل مربع برش دهید';

  @override
  String get usePresetAvatar => 'استفاده از آواتار آماده';

  @override
  String get usePresetAvatarSubtitle => 'یک آواتار گرافیکی زیبا انتخاب کنید';

  @override
  String get removePhoto => 'حذف عکس';

  @override
  String get profileUpdatedSuccess => 'پروفایل با موفقیت ذخیره شد!';

  @override
  String get saveChanges => 'ذخیره تغییرات';

  @override
  String get cropAndRotatePhoto => 'برش و چرخش عکس';

  @override
  String get rotate => 'چرخش';

  @override
  String get reset => 'بازنشانی';

  @override
  String get done => 'تکمیل';

  @override
  String get profileInfoSubtitle => 'نام، نام کاربری، تماس، ایمیل و عکس';

  @override
  String get profileGuestSubtitle =>
      'برای ویرایش پروفایل وارد شوید یا ثبت نام کنید';

  @override
  String get ordersSubtitle => 'پیگیری سفارش‌های فعال، تکمیل‌شده و لغوشده';

  @override
  String get paymentsSubtitle => 'کارت‌های ذخیره‌شده، کیف پول و رسیدها';

  @override
  String get shipmentSubtitle => 'آدرس‌های تحویل‌دهی و تنظیمات ارسال';

  @override
  String get settingsSubtitle => 'تم، زبان، امنیت و حریم خصوصی';

  @override
  String get notificationsSubtitle => 'اعلان‌های فوری، هشدارها و صداها';

  @override
  String get helpSubtitle => 'سوالات متداول، تماس با ما و قوانین';

  @override
  String get switchGuestMode => 'تغییر به حالت مهمان';

  @override
  String get simulateGuest => 'تجربه کاربری به عنوان مهمان';

  @override
  String get signInToSync => 'برای همگام‌سازی پروفایل وارد شوید';

  @override
  String get tapPhotoToSignIn => 'برای ورود یا ثبت نام روی عکس بزنید';

  @override
  String get addToCart => 'افزودن به سبد';

  @override
  String get addedToCart => 'به سبد افزوده شد';

  @override
  String get profileInfo => 'معلومات پروفایل';

  @override
  String get orderHistoryMessage =>
      'تاریخچه سفارش‌ها و جزئیات پیگیری در اینجا نمایش داده خواهند شد.';

  @override
  String get paymentsMessage =>
      'روش‌های پرداخت، رسیدهای تراکنش و کارت‌ها در اینجا مدیریت خواهند شد.';

  @override
  String get shipmentMessage =>
      'آدرس‌های تحویل‌دهی و تنظیمات ارسال محموله در اینجا تنظیم خواهند شد.';

  @override
  String get notificationsMessage =>
      'تنظیمات اعلان‌ها و صداهای هشدار در اینجا سفارشی‌سازی خواهند شد.';

  @override
  String get switchedToGuestToast =>
      'به حالت مهمان تغییر یافت. برای ورود روی آواتار کلیک کنید!';

  @override
  String get viewProduct => 'مشاهده محصول';

  @override
  String get saleTag => 'حراج';

  @override
  String get priceLabel => 'قیمت';

  @override
  String modelLabel(String model) {
    return 'مدل: $model';
  }

  @override
  String get featuredProducts => 'محصولات برگزیده';

  @override
  String get trendingItems => 'اجناس پرطرفدار';

  @override
  String get viewAll => 'مشاهده همه';

  @override
  String get visit => 'مشاهده';

  @override
  String get follow => 'دنبال کردن';

  @override
  String get discoverTabsSubtitle =>
      'برای مشاهده دسته‌بندی‌ها، مشاغل و برندها، تب‌ها را به چپ یا راست بکشید.';
}

/// The translations for Persian, as used in Afghanistan (`fa_AF`).
class AppLocalizationsFaAf extends AppLocalizationsFa {
  AppLocalizationsFaAf() : super('fa_AF');

  @override
  String get appTitle => 'لایتناهی';

  @override
  String get navHome => 'صفحه اصلی';

  @override
  String get navDiscover => 'کاوش';

  @override
  String get navNotification => 'اعلان‌ها';

  @override
  String get navAi => 'هوش مصنوعی';

  @override
  String get navMessage => 'پیام‌ها';

  @override
  String get navProfile => 'پروفایل';

  @override
  String get tabProducts => 'محصولات';

  @override
  String get tabCategories => 'دسته‌بندی‌ها';

  @override
  String get tabBusinesses => 'کسب‌وکارها';

  @override
  String get tabBrands => 'برندها';

  @override
  String get settings => 'تنظیمات';

  @override
  String get back => 'بازگشت';

  @override
  String get support => 'پشتیبانی';

  @override
  String get supportAndHelp => 'پشتیبانی و راهنمایی';

  @override
  String get supportDialogMessage =>
      'به راهنمایی در لایتناهی ضرورت دارید؟ با تیم پشتیبانی ۲۴/۷ ما در تماس شوید یا به support@layatanahi.com ایمیل بفرستید';

  @override
  String get appearanceAndTheme => 'ظاهر و تم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeDark => 'تاریک';

  @override
  String get general => 'عمومی';

  @override
  String get language => 'زبان';

  @override
  String get securityAndPrivacy => 'امنیت و حریم خصوصی';

  @override
  String get security => 'امنیت';

  @override
  String get securitySubtitle => 'احراز هویت دو مرحله‌ای، بیومتریک، رمز عبور';

  @override
  String get privacy => 'حریم خصوصی';

  @override
  String get privacySubtitle => 'مجوزهای داده، گزارش فعالیت، آمار';

  @override
  String get ordersAndPurchases => 'سفارش‌ها و خریدها';

  @override
  String get myCart => 'سبد خرید من';

  @override
  String get cartEmpty => 'سبد خرید شما خالی است';

  @override
  String cartItemsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جنس در انتظار تسویه حساب',
      one: '۱ جنس در انتظار تسویه حساب',
    );
    return '$_temp0';
  }

  @override
  String get selectLanguageDescription =>
      'زبان مورد نظر خود را انتخاب نمایید. تغییرات بلافاصله پس از اعمال اجرا خواهند شد.';

  @override
  String applyAndReopen(String language) {
    return 'اعمال و بازگشایی با $language';
  }

  @override
  String languageChangedTo(String language) {
    return 'زبان به $language تغییر یافت';
  }

  @override
  String get editProfile => 'ویرایش پروفایل';

  @override
  String get guestUser => 'کاربر مهمان';

  @override
  String get myOrders => 'سفارش‌های من';

  @override
  String get myPayments => 'پرداخت‌های من';

  @override
  String get shipmentInfo => 'معلومات ارسال';

  @override
  String get notifications => 'اعلان‌ها';

  @override
  String get guestMode => 'حالت مهمان';

  @override
  String get login => 'ورود';

  @override
  String get signUp => 'ثبت نام';

  @override
  String get signOut => 'خروج';

  @override
  String get search => 'جستجو';

  @override
  String get checkout => 'تسویه حساب';

  @override
  String get close => 'بستن';

  @override
  String get ok => 'تایید';

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'لغو';

  @override
  String get discoverTitle => 'کاوش';

  @override
  String get discoverSubtitle =>
      'محصولات، موضوعات داغ و فروشگاه‌های تاییدشده را کاوش کنید';

  @override
  String get searchDiscoverHint => 'جستجوی محصولات، کسب‌وکارها یا برندها...';

  @override
  String get popularTopics => 'موضوعات پرطرفدار';

  @override
  String get topicTrending => 'پرطرفدار';

  @override
  String get topicTechnology => 'تکنالوژی';

  @override
  String get topicDesign => 'طراحی';

  @override
  String get topicBusiness => 'تجارت';

  @override
  String get topicCommunity => 'جامعه';

  @override
  String get topicLifestyle => 'سبک زندگی';

  @override
  String get topRatedTechDeals => 'تخفیف‌های ویژه تکنالوژی';

  @override
  String get topRatedTechDealsSubtitle =>
      'تخفیف‌های انحصاری بالای وسایل و تجهیزات تاییدشده';

  @override
  String get verifiedLocalBusinesses => 'کسب‌وکارهای محلی تاییدشده';

  @override
  String get verifiedLocalBusinessesSubtitle =>
      'فروشندگان برتر و تهیه‌کنندگان معتبر را در کابل بیابید';

  @override
  String get trendingBrandCollections => 'مجموعه‌های برندهای برتر';

  @override
  String get trendingBrandCollectionsSubtitle =>
      'فروشگاه‌های رسمی و نمایندگی‌های معتبر برندها';

  @override
  String get tagFeatured => 'ویژه';

  @override
  String get tagTopStores => 'فروشگاه‌های برتر';

  @override
  String get tagAuthentic => 'اصلی و معتبر';

  @override
  String get markRead => 'علامت‌گذاری خوانده';

  @override
  String get allNotificationsMarkedRead =>
      'تمام اعلان‌ها به عنوان خوانده شده علامت‌گذاری شدند';

  @override
  String get filterAll => 'همه';

  @override
  String get filterOrders => 'سفارش‌ها';

  @override
  String get filterPromos => 'تخفیف‌ها';

  @override
  String get filterSecurity => 'امنیت';

  @override
  String noNotificationsInFilter(String filter) {
    return 'هیچ اعلانی در بخش $filter وجود ندارد';
  }

  @override
  String get clearAll => 'پاک کردن همه';

  @override
  String get clearedCartSuccess => 'سبد خرید کاملاً خالی شد';

  @override
  String get cartEmptyTitle => 'سبد خرید شما فعلاً خالی است';

  @override
  String get cartEmptySubtitle =>
      'برای اضافه کردن جنس، روی آیکون سبد خرید در هر محصول کلیک کنید.';

  @override
  String subtotal(int count) {
    return 'مجموع فرعی ($count جنس):';
  }

  @override
  String get proceedToCheckout => 'ادامه به تسویه حساب';

  @override
  String itemCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جنس',
      one: '۱ جنس',
    );
    return '$_temp0';
  }

  @override
  String get signInTitle => 'ورود به سیستم';

  @override
  String get createAccountTitle => 'ایجاد حساب کاربری';

  @override
  String get welcomeToLayatanahi => 'به لایتناهی خوش آمدید';

  @override
  String get joinLayatanahi => 'به لایتناهی بپیوندید';

  @override
  String get signInSubtitle =>
      'برای دسترسی به حساب‌تان با ایمیل و رمز عبور وارد شوید';

  @override
  String get registerSubtitle => 'برای ثبت حساب جدید معلومات زیر را تکمیل کنید';

  @override
  String get firstName => 'نام';

  @override
  String get lastName => 'تخلص';

  @override
  String get username => 'نام کاربری';

  @override
  String get email => 'آدرس ایمیل';

  @override
  String get phone => 'شماره تماس';

  @override
  String get password => 'رمز عبور';

  @override
  String get confirmPassword => 'تایید رمز عبور';

  @override
  String get signInWithPasskey => 'ورود با کلید امنیتی (پاس‌کی)';

  @override
  String get passkeyDialogMessage =>
      'در حال تایید هویت بیومتریک (اثر انگشت / تشخیص چهره)...';

  @override
  String get verifyAndContinue => 'تایید و ادامه';

  @override
  String get orContinueWith => 'یا ادامه دهید با';

  @override
  String get reqFirstName => 'لطفاً نام را وارد کنید';

  @override
  String get reqLastName => 'لطفاً تخلص را وارد کنید';

  @override
  String get reqUsername => 'لطفاً نام کاربری را وارد کنید';

  @override
  String get reqEmail => 'لطفاً ایمیل را وارد کنید';

  @override
  String get reqValidEmail => 'لطفاً ایمیل معتبر وارد کنید';

  @override
  String get reqPhone => 'لطفاً شماره تماس را وارد کنید';

  @override
  String get reqPassword => 'لطفاً رمز عبور را وارد کنید';

  @override
  String get reqPasswordLength => 'رمز عبور باید حداقل ۶ کرکتر باشد';

  @override
  String get reqConfirmPassword => 'لطفاً رمز عبور را تایید کنید';

  @override
  String get reqPasswordMatch => 'رمزهای عبور مطابقت ندارند';

  @override
  String get changeAndCropPhoto => 'تغییر و برش عکس';

  @override
  String get profilePhotoOptions => 'گزینه‌های عکس پروفایل';

  @override
  String get choosePhotoAndCrop => 'انتخاب عکس و باز کردن برش';

  @override
  String get choosePhotoAndCropSubtitle =>
      'عکس را جابجا کنید، بزرگ‌نمایی نمایید و به شکل مربع برش دهید';

  @override
  String get usePresetAvatar => 'استفاده از آواتار آماده';

  @override
  String get usePresetAvatarSubtitle => 'یک آواتار گرافیکی زیبا انتخاب کنید';

  @override
  String get removePhoto => 'حذف عکس';

  @override
  String get profileUpdatedSuccess => 'پروفایل با موفقیت ذخیره شد!';

  @override
  String get saveChanges => 'ذخیره تغییرات';

  @override
  String get cropAndRotatePhoto => 'برش و چرخش عکس';

  @override
  String get rotate => 'چرخش';

  @override
  String get reset => 'بازنشانی';

  @override
  String get done => 'تکمیل';

  @override
  String get profileInfoSubtitle => 'نام، نام کاربری، تماس، ایمیل و عکس';

  @override
  String get profileGuestSubtitle =>
      'برای ویرایش پروفایل وارد شوید یا ثبت نام کنید';

  @override
  String get ordersSubtitle => 'پیگیری سفارش‌های فعال، تکمیل‌شده و لغوشده';

  @override
  String get paymentsSubtitle => 'کارت‌های ذخیره‌شده، کیف پول و رسیدها';

  @override
  String get shipmentSubtitle => 'آدرس‌های تحویل‌دهی و تنظیمات ارسال';

  @override
  String get settingsSubtitle => 'تم، زبان، امنیت و حریم خصوصی';

  @override
  String get notificationsSubtitle => 'اعلان‌های فوری، هشدارها و صداها';

  @override
  String get helpSubtitle => 'سوالات متداول، تماس با ما و قوانین';

  @override
  String get switchGuestMode => 'تغییر به حالت مهمان';

  @override
  String get simulateGuest => 'تجربه کاربری به عنوان مهمان';

  @override
  String get signInToSync => 'برای همگام‌سازی پروفایل وارد شوید';

  @override
  String get tapPhotoToSignIn => 'برای ورود یا ثبت نام روی عکس بزنید';

  @override
  String get addToCart => 'افزودن به سبد';

  @override
  String get addedToCart => 'به سبد افزوده شد';

  @override
  String get profileInfo => 'معلومات پروفایل';

  @override
  String get orderHistoryMessage =>
      'تاریخچه سفارش‌ها و جزئیات پیگیری در اینجا نمایش داده خواهند شد.';

  @override
  String get paymentsMessage =>
      'روش‌های پرداخت، رسیدهای تراکنش و کارت‌ها در اینجا مدیریت خواهند شد.';

  @override
  String get shipmentMessage =>
      'آدرس‌های تحویل‌دهی و تنظیمات ارسال محموله در اینجا تنظیم خواهند شد.';

  @override
  String get notificationsMessage =>
      'تنظیمات اعلان‌ها و صداهای هشدار در اینجا سفارشی‌سازی خواهند شد.';

  @override
  String get switchedToGuestToast =>
      'به حالت مهمان تغییر یافت. برای ورود روی آواتار کلیک کنید!';

  @override
  String get viewProduct => 'مشاهده محصول';

  @override
  String get saleTag => 'حراج';

  @override
  String get priceLabel => 'قیمت';

  @override
  String modelLabel(String model) {
    return 'مدل: $model';
  }

  @override
  String get featuredProducts => 'محصولات برگزیده';

  @override
  String get trendingItems => 'اجناس پرطرفدار';

  @override
  String get viewAll => 'مشاهده همه';

  @override
  String get visit => 'مشاهده';

  @override
  String get follow => 'دنبال کردن';

  @override
  String get discoverTabsSubtitle =>
      'برای مشاهده دسته‌بندی‌ها، مشاغل و برندها، تب‌ها را به چپ یا راست بکشید.';
}
