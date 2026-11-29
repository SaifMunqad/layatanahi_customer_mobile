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

  @override
  String get notificationSettings => 'تنظیمات اعلان‌ها';

  @override
  String get notificationSettingsSubtitle => 'هشدارها، صدا، لرزش و بنرها';

  @override
  String get allowNotifications => 'اجازه دادن به اعلان‌ها';

  @override
  String get allowNotificationsSubtitle =>
      'فعال‌سازی یا بی‌صدا کردن تمام اعلان‌های لایتناهی';

  @override
  String get systemCoordination => 'هماهنگی با سیستم';

  @override
  String get systemNotificationSettings => 'تنظیمات سیستم دستگاه';

  @override
  String get systemSettingsDescription =>
      'کانال‌های اعلان، حریم خصوصی صفحه قفل و مجوزهای سیستم‌عامل را در تنظیمات دستگاه مدیریت نمایید.';

  @override
  String get openDeviceSettings => 'باز کردن تنظیمات دستگاه';

  @override
  String get systemStatusAllowed => 'مجوز سیستم: مجاز';

  @override
  String get systemStatusBlocked => 'مجوز سیستم: محدود شده در سیستم‌عامل';

  @override
  String get sendTestNotification => 'ارسال هشدار آزمایشی';

  @override
  String get testNotificationSent => 'پیش‌نمایش هشدار آزمایشی فعال شد!';

  @override
  String get testNotificationTitle => 'پیش‌نمایش هشدار لایتناهی';

  @override
  String get testNotificationBody =>
      'تنظیمات اعلان شما فعال است: صدا، لرزش و بنر تنظیم شدند.';

  @override
  String get alertDeliveryAndBanners => 'نحوه نمایش هشدار و بنرها';

  @override
  String get inAppBanners => 'بنرهای شناور درون‌برنامه‌ای';

  @override
  String get inAppBannersSubtitle =>
      'نمایش بنر در بالای صفحه هنگام رسیدن هشدار';

  @override
  String get bannerStyle => 'سبک بنر';

  @override
  String get bannerStyleFloating => 'شناور';

  @override
  String get bannerStyleCompact => 'فشرده';

  @override
  String get bannerStyleModal => 'مرکزی (مودال)';

  @override
  String get lockScreenVisibility => 'نمایش در صفحه قفل';

  @override
  String get lockScreenFull => 'نمایش کامل';

  @override
  String get lockScreenSensitive => 'پنهان کردن حساس';

  @override
  String get lockScreenNone => 'عدم نمایش';

  @override
  String get badgesAndDots => 'نشان‌ها و نقاط خوانده‌نشده';

  @override
  String get badgesAndDotsSubtitle =>
      'نمایش نشان شمارنده بر روی آیکون برنامه و نوار پیمایش';

  @override
  String get soundAndAudio => 'صدا و آوا';

  @override
  String get notificationSound => 'صدای اعلان';

  @override
  String get notificationSoundSubtitle =>
      'پخش زنگ یا تن صدا هنگام دریافت هشدارها';

  @override
  String get soundTone => 'آهنگ زنگ';

  @override
  String get soundToneDefault => 'پیش‌فرض سیستم';

  @override
  String get soundToneCrystal => 'کریستال';

  @override
  String get soundToneBell => 'زنگ ملایم';

  @override
  String get soundToneChime => 'آوای زنگ';

  @override
  String get soundToneSubdued => 'آرام و کوتاه';

  @override
  String get vibrationAndHaptics => 'لرزش و بازخورد لمسی';

  @override
  String get vibrateOnAlert => 'لرزش هنگام هشدار';

  @override
  String get vibrateOnAlertSubtitle => 'احساس لرزش هنگام رسیدن هشدارها';

  @override
  String get vibrationPattern => 'الگوی لرزش';

  @override
  String get patternStandard => 'استاندارد';

  @override
  String get patternShortPulse => 'پالس کوتاه';

  @override
  String get patternDoublePulse => 'دو پالس';

  @override
  String get patternHeartbeat => 'ضربان قلب';

  @override
  String get notificationCategories => 'دسته‌بندی‌های اعلان';

  @override
  String get categoryOrders => 'به‌روزرسانی سفارش‌ها و تحویل';

  @override
  String get categoryOrdersSubtitle => 'پیشرفت ارسال، پیگیری تحویل و پیک';

  @override
  String get categoryPromos => 'تخفیف‌ها و پیشنهادات ویژه';

  @override
  String get categoryPromosSubtitle =>
      'فروش‌های ویژه، کوپن‌های تخفیف و پیشنهادهای فصلی';

  @override
  String get categorySecurity => 'هشدارهای امنیتی و حساب کاربری';

  @override
  String get categorySecuritySubtitle =>
      'تلاش‌های ورود، تغییر رمز عبور و به‌روزرسانی کلید عبور';

  @override
  String get categoryNews => 'اعلانات و اخبار پلتفرم';

  @override
  String get categoryNewsSubtitle =>
      'قابلیت‌های جدید، تغییرات قوانین و فروشگاه‌های جدید';

  @override
  String get categoryChat => 'پیام‌ها و پشتیبانی';

  @override
  String get categoryChatSubtitle =>
      'پاسخ‌های پشتیبانی مشتریان و پیام‌های مستقیم فروشندگان';

  @override
  String get quietHours => 'ساعات سکوت (مزاحم نشوید)';

  @override
  String get quietHoursSubtitle =>
      'بی‌صدا کردن هشدارها و بنرها در ساعات تعیین‌شده خواب';

  @override
  String quietHoursActiveNotice(String start, String end) {
    return 'هشدارها در فاصله بین $start و $end به صورت بی‌صدا تحویل داده می‌شوند';
  }

  @override
  String get startTime => 'زمان شروع';

  @override
  String get endTime => 'زمان پایان';

  @override
  String get resetToDefault => 'بازنشانی به حالت پیش‌فرض';

  @override
  String get resetDefaultsSuccess =>
      'تنظیمات اعلان‌ها به حالت پیش‌فرض بازگردانده شد';

  @override
  String get view => 'مشاهده';

  @override
  String get branches => 'شعبه‌ها';

  @override
  String get branchLocations => 'شعبه‌ها و آدرس‌ها';

  @override
  String get contactInformation => 'اطلاعات تماس و ارتباطات';

  @override
  String get website => 'وب‌سایت';

  @override
  String get whatsapp => 'واتس‌اپ';

  @override
  String get activeStockProducts => 'محصولات موجود در انبار';

  @override
  String get country => 'کشور';

  @override
  String originCountry(String country) {
    return 'کشور مبدا: $country';
  }

  @override
  String officialWebsite(String website) {
    return 'وب‌سایت رسمی: $website';
  }

  @override
  String get visitWebsite => 'مشاهده وب‌سایت';

  @override
  String get noProductsForBusiness =>
      'در حال حاضر محصولی برای این کسب‌وکار ثبت نشده است';

  @override
  String get noProductsForBrand =>
      'در حال حاضر محصولی برای این برند موجود نیست';

  @override
  String get branchDetails => 'مشخصات نمایندگی';

  @override
  String get viewBranch => 'مشاهده نمایندگی';

  @override
  String get callPhone => 'تماس تلفنی';

  @override
  String get chatWhatsApp => 'چت در واتس‌اپ';

  @override
  String get openInBrowser => 'باز کردن در مرورگر';

  @override
  String get browserPreview => 'پیش‌نمایش وب';

  @override
  String get copyLink => 'کاپی پیوند';

  @override
  String get linkCopied => 'پیوند در حافظه کاپی شد';

  @override
  String get phoneCopied => 'شماره تماس در حافظه کاپی شد';

  @override
  String get whatsAppCopied => 'شماره واتس‌اپ در حافظه کاپی شد';

  @override
  String get addressCopied => 'آدرس در حافظه کاپی شد';

  @override
  String get copyAddress => 'کاپی آدرس';

  @override
  String get workingHours => 'ساعات کاری';

  @override
  String get branchProducts => 'محصولات موجود در این نمایندگی';

  @override
  String get noProductsForBranch =>
      'در حال حاضر محصولی در این نمایندگی موجود نیست';

  @override
  String get openNow => 'اکنون باز است';

  @override
  String get closed => 'بسته';

  @override
  String get servicesAndAmenities => 'خدمات و امکانات';

  @override
  String get secureConnection => 'اتصال امن رمزگذاری شده ۲۵۶ بیتی';

  @override
  String get verifiedDomain => 'دامنه تایید شده رسمی';

  @override
  String get openInSystemBrowser => 'باز کردن در مرورگر سیستم';

  @override
  String get twoFactorAuthentication => 'تایید هویت دو مرحله‌ای';

  @override
  String get twoFactorSubtitle => 'محافظت از حساب با مرحله تایید اضافی';

  @override
  String get mfaSettings => 'تایید هویت چند مرحله‌ای (MFA)';

  @override
  String get twoFactorStatusActive => 'تایید هویت دو مرحله‌ای فعال است';

  @override
  String get twoFactorStatusInactive => 'تایید هویت دو مرحله‌ای فعال نیست';

  @override
  String get authenticatorApp => 'برنامه احراز هویت (TOTP)';

  @override
  String get authenticatorAppDesc =>
      'استفاده از گوگل، مایکروسافت، ۱پسورد یا اوتی';

  @override
  String get emailOtp => 'کدهای تایید ایمیل';

  @override
  String get emailOtpDesc => 'دریافت کدهای امنیتی یک‌بار مصرف از طریق ایمیل';

  @override
  String get recoveryCodes => 'کدهای بازیابی اضطراری';

  @override
  String get recoveryCodesDesc => 'کدهای پشتیبان در صورت عدم دسترسی به دستگاه';

  @override
  String get disableTwoFactor => 'غیرفعال‌سازی تایید هویت دو مرحله‌ای';

  @override
  String get changePassword => 'تغییر رمز عبور';

  @override
  String get changePasswordSubtitle =>
      'رمز عبور حساب کاربری خود را به‌روزرسانی کنید';

  @override
  String get activeDevices => 'دستگاه‌ها و نشست‌های فعال';

  @override
  String get activeDevicesSubtitle =>
      'مدیریت دستگاه‌هایی که به حساب شما وارد شده‌اند';

  @override
  String get revokeAllOtherSessions => 'خروج از تمام دستگاه‌های دیگر';

  @override
  String get accountSection => 'حساب کاربری';

  @override
  String get signInOrRegister => 'ورود / ایجاد حساب';

  @override
  String get signInOrRegisterSubtitle =>
      'برای ثبت سفارش و همگام‌سازی پروفایل وارد شوید';

  @override
  String get signOutSubtitle => 'خروج از حساب کاربری در این دستگاه';

  @override
  String get signOutConfirmTitle => 'خروج از حساب؟';

  @override
  String get signOutConfirmMessage =>
      'برای دسترسی به سفارش‌ها، پرداخت‌ها و پیام‌ها باید دوباره وارد شوید.';

  @override
  String get signedOutToast => 'از حساب خود خارج شدید.';

  @override
  String get signInRequiredToast =>
      'لطفاً برای ادامه وارد شوید یا حساب بسازید.';

  @override
  String get suggestStrongPassword => 'پیشنهاد رمز عبور قوی';

  @override
  String get strongPasswordGenerated =>
      'رمز عبور قوی ساخته شد. اجازه دهید مدیر رمز عبور آن را ذخیره کند.';

  @override
  String get ordersPageSubtitle =>
      'سفارش‌های خود را مشاهده، پرداخت یا لغو کنید و وضعیت تحویل را پیگیری نمایید';

  @override
  String get ordersTabOrders => 'سفارش‌ها';

  @override
  String get ordersTabDelivery => 'پیگیری تحویل';

  @override
  String get refreshOrders => 'به‌روزرسانی سفارش‌ها';

  @override
  String get refreshPayments => 'به‌روزرسانی پرداخت‌ها';

  @override
  String get statusPending => 'در انتظار';

  @override
  String get statusProcessing => 'در حال پردازش';

  @override
  String get statusProcessed => 'پردازش‌شده';

  @override
  String get statusShipped => 'ارسال‌شده';

  @override
  String get statusInTransit => 'در حال ارسال';

  @override
  String get statusOutForDelivery => 'در حال تحویل';

  @override
  String get statusDelivered => 'تحویل داده‌شده';

  @override
  String get statusCompleted => 'تکمیل‌شده';

  @override
  String get statusCancelled => 'لغوشده';

  @override
  String get paymentStatusPaid => 'پرداخت‌شده';

  @override
  String get paymentStatusUnpaid => 'پرداخت‌نشده';

  @override
  String get paymentStatusPending => 'در انتظار';

  @override
  String get paymentStatusPartial => 'پرداخت جزئی';

  @override
  String get paymentStatusRefunded => 'بازپرداخت‌شده';

  @override
  String get paymentStatusFailed => 'ناموفق';

  @override
  String get filterPaid => 'پرداخت‌شده';

  @override
  String get filterPending => 'در انتظار';

  @override
  String get filterPartial => 'جزئی';

  @override
  String get filterRefunded => 'بازپرداخت‌شده';

  @override
  String get filterFailed => 'ناموفق';

  @override
  String get orderNumberLabel => 'شماره سفارش';

  @override
  String get invoiceNumberLabel => 'شماره فاکتور';

  @override
  String get trackingNumberLabel => 'کد رهگیری';

  @override
  String get shipmentMethodLabel => 'روش ارسال';

  @override
  String get deliveryStateLabel => 'وضعیت تحویل';

  @override
  String get currentPositionLabel => 'موقعیت فعلی';

  @override
  String get sellerLabel => 'فروشنده';

  @override
  String get totalLabel => 'مجموع:';

  @override
  String get totalAmountLabel => 'مبلغ کل';

  @override
  String get grandTotalLabel => 'جمع کل';

  @override
  String get amountPaidLabel => 'مبلغ پرداخت‌شده';

  @override
  String get balanceDueLabel => 'مبلغ باقیمانده';

  @override
  String orderedItemsCount(int count) {
    return 'اقلام سفارش ($count)';
  }

  @override
  String get deliveryAddressLabel => 'آدرس تحویل';

  @override
  String get paymentMethodLabel => 'روش پرداخت';

  @override
  String get paymentStatusLabel => 'وضعیت پرداخت';

  @override
  String get orderStatusLabel => 'وضعیت سفارش';

  @override
  String get orderReferenceLabel => 'مرجع سفارش';

  @override
  String get businessNameLabel => 'نام فروشگاه';

  @override
  String get branchLabel => 'شعبه';

  @override
  String get purchaseDescriptionLabel => 'شرح خرید';

  @override
  String get dateTimeLabel => 'تاریخ و زمان';

  @override
  String get receiptIdLabel => 'شماره رسید';

  @override
  String get paymentsHistoryLabel => 'تاریخچه پرداخت‌ها';

  @override
  String get details => 'جزئیات';

  @override
  String get viewDetails => 'مشاهده جزئیات';

  @override
  String get closeDetails => 'بستن جزئیات';

  @override
  String get cancelOrder => 'لغو سفارش';

  @override
  String get cancelOrderTitle => 'لغو سفارش؟';

  @override
  String cancelOrderConfirmMessage(String orderNumber) {
    return 'آیا مطمئن هستید که می‌خواهید سفارش $orderNumber را لغو کنید؟ در صورتی که سفارش هنوز در حالت انتظار باشد، این عملیات آن را لغو می‌کند.';
  }

  @override
  String get confirmCancelOrder => 'بله، لغو شود';

  @override
  String get keepOrder => 'نگه‌داشتن سفارش';

  @override
  String get orderCancelledSuccess => 'سفارش با موفقیت لغو شد.';

  @override
  String get orderCancelNotAllowed => 'امکان لغو این سفارش دیگر وجود ندارد.';

  @override
  String get trackOrder => 'پیگیری سفارش';

  @override
  String get deliveryTracking => 'پیگیری تحویل';

  @override
  String get trackingTimeline => 'زمان‌بندی پیگیری';

  @override
  String get noTrackingUpdates => 'هنوز اطلاعات پیگیری ثبت نشده است.';

  @override
  String get notAssignedYet => 'هنوز اختصاص نیافته';

  @override
  String get pay => 'پرداخت';

  @override
  String get payWithHesabPay => 'پرداخت با حساب‌پی';

  @override
  String get renewAndPay => 'تمدید و پرداخت';

  @override
  String get renewLink => 'تمدید لینک';

  @override
  String get checkStatus => 'بررسی وضعیت';

  @override
  String get hesabPaySecureCheckout => 'درگاه امن حساب‌پی';

  @override
  String get paymentSessionStarted => 'در حال باز کردن صفحه پرداخت حساب‌پی...';

  @override
  String get paymentSessionFailed => 'ایجاد نشست پرداخت حساب‌پی ناموفق بود.';

  @override
  String get verifyingPayment => 'در حال تایید پرداخت با حساب‌پی...';

  @override
  String get paymentConfirmedPaid =>
      'پرداخت تایید شد! وضعیت به پرداخت‌شده تغییر یافت.';

  @override
  String get paymentStillPending => 'پرداخت هنوز در انتظار / تکمیل‌نشده است.';

  @override
  String get paymentLinkExpired =>
      'لینک پرداخت منقضی شده است (محدودیت ۳۰ دقیقه)';

  @override
  String paymentExpiresIn(String time) {
    return 'انقضا در: $time (حداکثر ۳۰ دقیقه)';
  }

  @override
  String get expiredLabel => 'منقضی‌شده';

  @override
  String get paymentReceipt => 'رسید پرداخت';

  @override
  String get closeReceipt => 'بستن رسید';

  @override
  String get totalPaidLabel => 'مجموع پرداخت‌شده';

  @override
  String get transactionsLabel => 'تراکنش‌ها';

  @override
  String get paymentsPageSubtitle =>
      'تاریخچه تراکنش‌ها، وضعیت پرداخت‌ها و رسیدهای فاکتور';

  @override
  String get loadingOrdersFromServer => 'در حال بارگذاری سفارش‌های شما...';

  @override
  String get loadingPaymentsFromServer => 'در حال بارگذاری پرداخت‌های شما...';

  @override
  String noOrdersFound(String filter) {
    return 'هیچ سفارش $filter یافت نشد';
  }

  @override
  String noPaymentsFound(String filter) {
    return 'هیچ پرداخت $filter یافت نشد';
  }

  @override
  String get pullDownToRefresh =>
      'برای تازه‌سازی به پایین بکشید یا بعداً بررسی کنید.';

  @override
  String get searchDeliveriesHint =>
      'جستجوی شماره سفارش، کد رهگیری، فروشنده...';

  @override
  String get searchPaymentsHint => 'جستجوی شماره فاکتور، سفارش، مرجع...';

  @override
  String get loadMore => 'بارگذاری بیشتر';

  @override
  String get loadingMore => 'در حال بارگذاری بیشتر...';

  @override
  String paginationSummary(int current, int last, int total) {
    return 'صفحه $current از $last (مجموع $total)';
  }

  @override
  String get pagesCustomerChatbotModeAsk => 'پرسش';

  @override
  String get pagesCustomerChatbotModeAgent => 'دستیار';

  @override
  String get pagesCustomerChatbotModeAskDescription =>
      'پرسش از اسناد یا وب (فقط خواندنی)';

  @override
  String get pagesCustomerChatbotModeAgentDescription =>
      'دستیار کامل هوش مصنوعی با جستجوی محصول';

  @override
  String get pagesCustomerChatbotAskModePlaceholder =>
      'از اسناد یا وب بپرسید (فقط خواندنی)...';

  @override
  String get pagesCustomerChatbotSourcesLabel => 'منابع';

  @override
  String get pagesCustomerChatbotDocsSource => 'اسناد';

  @override
  String get pagesCustomerChatbotWebSource => 'وب';

  @override
  String get sales15dayView => 'فروشات 15 روزه';

  @override
  String get actionsBack => 'بازگشت';

  @override
  String get actionsCancel => 'لغو';

  @override
  String get actionsClose => 'بستن';

  @override
  String get actionsConfirmDelete => 'بله، حذف کن';

  @override
  String get actionsCopy => 'کپی';

  @override
  String get actionsDelete => 'حذف';

  @override
  String get actionsEdit => 'ویرایش';

  @override
  String get actionsRemove => 'حذف';

  @override
  String get actionsResendCode => 'ارسال دوباره کد';

  @override
  String get actionsSave => 'ذخیره';

  @override
  String get actionsSaveChanges => 'ذخیره تغییرات';

  @override
  String get actionsSaving => 'در حال ذخیره...';

  @override
  String get actionsSendCode => 'ارسال کد';

  @override
  String get actionsVerify => 'تایید';

  @override
  String get actionsWarning => 'هشدار';

  @override
  String get amount => 'مقدار';

  @override
  String get commonComingSoonDays => 'روز';

  @override
  String get commonComingSoonDescription =>
      'برای یک تجربه فوق‌العاده آماده شوید!';

  @override
  String get commonComingSoonFa => 'به زودی...';

  @override
  String get commonComingSoonHours => 'ساعت';

  @override
  String get commonComingSoonMinutes => 'دقیقه';

  @override
  String get commonComingSoonSeconds => 'ثانیه';

  @override
  String get commonComingSoonTitle => 'به زودی';

  @override
  String get commonFormErrorsTitle =>
      'لطفاً پیش از ذخیره این موارد را برطرف کنید:';

  @override
  String get commonNa => 'ناموجود';

  @override
  String get commonNotification => 'اطلاع';

  @override
  String get commonUnsavedChangesConfirm => 'دور ریختن تغییرات';

  @override
  String get commonUnsavedChangesMessage =>
      'شما تغییرات ذخیره نشده دارید. از این صفحه خارج شوید و آنها را از دست بدهید؟';

  @override
  String get commonUnsavedChangesTitle => 'تغییرات ذخیره نشده دور ریخته شود؟';

  @override
  String get componentsCartConfirmAddToCartCancelButton => 'لغو';

  @override
  String get componentsCartConfirmAddToCartConfirmButton => 'تایید';

  @override
  String get componentsCartConfirmAddToCartMessage =>
      'آیا مطمئن هستید که می خواهید این محصول را به سبد خرید خود اضافه کنید؟';

  @override
  String get componentsCartConfirmAddToCartTitle => 'تایید افزودن به سبد خرید';

  @override
  String get componentsFeaturedSliderAriaLabel => 'تبلیغات ویژه';

  @override
  String componentsFeaturedSliderDotLabel(String index) {
    return 'نمایش تبلیغ $index';
  }

  @override
  String get componentsFeaturedSliderViewProduct => 'مشاهده محصول';

  @override
  String get componentsIdentityCardVerifiedBadgeLabel => 'تجارت تایید شده';

  @override
  String get componentsIdentityCardVerifiedModalCloseButton => 'بستن';

  @override
  String componentsIdentityCardVerifiedModalMessage(String date) {
    return 'این تجارت از تاریخ $date تایید شده است.';
  }

  @override
  String get componentsIdentityCardVerifiedModalTitle => 'تجارت تایید شده';

  @override
  String get componentsIdentityCardVerifiedModalUnknownDate => 'تاریخ نامشخص';

  @override
  String get componentsMediaImageChange => 'تغییر';

  @override
  String get componentsMediaImageRemove => 'حذف تصویر';

  @override
  String get componentsMediaImageRemoveConfirmButton => 'حذف';

  @override
  String get componentsMediaImageRemoveConfirmMessage =>
      'با این کار تصویر فعلی حذف می‌شود.';

  @override
  String get componentsMediaImageRemoveConfirmTitle => 'حذف تصویر؟';

  @override
  String get componentsMediaImageSaveFailed =>
      'ذخیره ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get componentsMediaImageUploadFailed =>
      'آپلود ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get componentsMediaImageUploading => 'در حال آپلود...';

  @override
  String get componentsNotificationsAdded => 'اضافه شد';

  @override
  String get componentsNotificationsDelete => 'حذف';

  @override
  String get componentsNotificationsDeleteAllRead =>
      'حذف همه اعلان‌های خوانده‌شده';

  @override
  String get componentsNotificationsDeleted => 'حذف شد';

  @override
  String get componentsNotificationsEmpty => 'پیام ندارید';

  @override
  String get componentsNotificationsLoading => 'در حال بارگذاری...';

  @override
  String get componentsNotificationsLoadingMore =>
      'در حال بارگذاری موارد بیشتر...';

  @override
  String get componentsNotificationsMarkAllRead => 'همه را خوانده علامت بزن';

  @override
  String get componentsNotificationsNotifications => 'اطلاعیه‌ها';

  @override
  String get componentsNotificationsReturned => 'مسترد شد';

  @override
  String get componentsNotificationsSectionsOrder => 'سفارش';

  @override
  String componentsNotificationsTypesOrderCreatedBody(
    String fromBranch,
    String amount,
    String currencyCode,
  ) {
    return 'از $fromBranch حدود $amount $currencyCode';
  }

  @override
  String get componentsNotificationsTypesOrderCreatedTitle => 'سفارش جدید';

  @override
  String get componentsNotificationsUpdating => 'در حال بروزرسانی...';

  @override
  String get componentsPhotoBrowseAuthRequired =>
      'لازمه لاگین است. لطفاً وارد شوید.';

  @override
  String get componentsPhotoBrowseDelete => 'حذف';

  @override
  String get componentsPhotoBrowseDragAndDrop => 'بکشید و رها کنید';

  @override
  String get componentsPhotoBrowseFileTypes => 'PNG, JPG, GIF تا 200KB / عکس';

  @override
  String get componentsPhotoBrowseOrBrowse => 'یا مرور کنید';

  @override
  String get componentsPhotoBrowsePermissionDenied =>
      'شما اجازه تغییر این تصویر را ندارید.';

  @override
  String get componentsPhotoBrowseSessionExpired =>
      'نشست منقضی شده است. صفحه تازه می‌شود...';

  @override
  String get componentsPhotoBrowseToUpload => 'برای آپلود';

  @override
  String get componentsPhotoBrowseUnsupportedFileType =>
      'نوع فایل آپلود شده پشتیبانی نمی شود.';

  @override
  String get componentsPhotoBrowseUploadFailed => 'آپلود ناکام ماند';

  @override
  String get componentsPhotoBrowseUploading => 'در حال آپلود...';

  @override
  String get componentsShareCopied => 'پیوند کپی شد';

  @override
  String get componentsShareCopyLink => 'این پیوند را کپی کنید';

  @override
  String get componentsShareLabel => 'اشتراک‌گذاری';

  @override
  String get componentsSidebarHide => 'پنهان';

  @override
  String get componentsTabsMore => 'بیشتر';

  @override
  String get customerAboutAboutPlatform =>
      'اینجا پلتفرم تجارت الکترونیک پیشرفته است که به منظور رفع نیازهای تجاری تاجران و مشتریان در سراسر افغانستان طراحی شده است. این وبسایت با ارائه امکانات گسترده و کاربرپسند، فرآیند خرید و فروش کالاها را برای فروشگاه ها و تاجران آسان تر و سریع تر می کند. با استفاده از این پلتفرم، تاجران می توانند محصولات خود را به صورت آنلاین به نمایش بگذارند، با مشتریان در ارتباط باشند و تراکنش های امن و مطمئن انجام دهند. این وبسایت گامی مهم در جهت توسعه تجارت الکترونیک در افغانستان است و به رشد اقتصادی کشور کمک شایانی خواهد کرد. همچنین، این پلتفرم با توجه به نیازهای خاص بازار افغانستان طراحی شده.';

  @override
  String get customerAboutBackToSales => 'Back to Sales';

  @override
  String get customerAboutDownloadAppDownloadOn => 'دانلود کنید از';

  @override
  String get customerAboutDownloadAppGetOn => 'بدست بیاورید از';

  @override
  String get customerAboutDownloadAppUseAnywhere => 'همه جا استفاده کنید';

  @override
  String get customerAboutDownloadAppUseAnywhereNote =>
      'با سهولت کامل از اپلیکیشن لایتناهی در موبایل استفاده کنید.';

  @override
  String get customerAboutEmailDescription =>
      'برای دسترسی به آخرین اخبار، به روزترین اطلاعات، و جدیدترین تحولات در حوزه های مختلف، می توانید اشتراک کنید.';

  @override
  String get customerAboutEmailTitle => 'اشتراک کنید';

  @override
  String get customerAboutPrivacyNote =>
      'برای دانستن بیشتر در مورد معلومات شما. لطفا سیاست حفظ حریم را ';

  @override
  String get customerAboutRead => 'مطالعه کنید';

  @override
  String get customerAboutSubscribe => 'اشتراک';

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
      'با ایجاد یک محیط تجاری امن و کارآمد، فرصت های جدیدی برای تاجران و فروشندگان سراسر کشور فراهم شود و دسترسی به بازارهای بزرگ تر را تسهیل بخشیم. با این وبسایت، تجارت در افغانستان وارد مرحله جدیدی می شود که در آن سرعت، امنیت و سهولت در اولویت قرار دارد.';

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
  String get customerAboutWhatIs => 'چیست؟';

  @override
  String get customerAboutWhyCreated => 'چرا ساخته شد؟';

  @override
  String get customerComingSoon => 'به زودی...';

  @override
  String get customerContactDescription =>
      'صفحه تماس ما به عنوان پلی میان کاربران، فروشندگان و تیم پشتیبانی طراحی شده تا ارتباطات را ساده تر و مؤثرتر کند. از طریق این صفحه می توانید سوالات، پیشنهادات یا مشکلات خود را با ما در میان بگذارید. ما همواره آماده ایم تا به نیازهای شما پاسخ دهیم و تجربه ی بهتری برای شما فراهم کنیم. این صفحه بخشی از تعهد ما به شفافیت و بهبود تجارت الکترونیک در افغانستان است. برای هر سوال یا پیشنهاد، تیم پشتیبانی ما آماده ی همکاری است.';

  @override
  String get customerContactFormDescription =>
      'برای تماس با تیم پشتیبانی این فورم را پر کنید';

  @override
  String get customerContactWhy => 'چرا؟';

  @override
  String get customerGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get customerProfile => 'پروفایل شما';

  @override
  String get customerSearchPlaceholder => 'جستوجو کنید';

  @override
  String get customerWelcome => 'خوش آمدید، مشتری!';

  @override
  String get customerList => 'مشتریان';

  @override
  String get customerNavAbout => 'درباره ما';

  @override
  String get customerNavBackToTop => 'بازگشت به بالا';

  @override
  String get customerNavContact => 'ارتباط با ما';

  @override
  String get customerNavDiscover => 'جستوجو کنید';

  @override
  String get customerNavGoToBusiness => 'رفتن به تجارت';

  @override
  String get customerNavGoToCart => 'رفتن به سبد خرید';

  @override
  String get customerNavGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get customerNavHome => 'خانه';

  @override
  String get customerNavLanguage => 'زبان';

  @override
  String get customerNavLogin => 'ورود';

  @override
  String get customerNavMarketplace => 'بازار';

  @override
  String get customerNavProducts => 'محصولات';

  @override
  String get dailyActivity => 'فعالیت های روزانه';

  @override
  String get dailySales => 'فروشات روزانه';

  @override
  String get dailySalesViews => 'Daily Sales views';

  @override
  String get dailyView => 'مشاهده های روزانه';

  @override
  String get description =>
      'یک دنیای محصولات قابل تنظیم را با طراحی های زیبا و تجربه کاربری آسان استفاده کنید، که برای بهبود خرید شما طراحی شده است.';

  @override
  String get footerCompanyAbout => 'درباره ما';

  @override
  String get footerCompanyCompany => 'شرکت';

  @override
  String get footerCompanyJobs => 'فرصت‌های شغلی';

  @override
  String get footerCompanyJoinB2b => 'به عنوان تامین‌کننده بپیوندید';

  @override
  String get footerCompanyJoinStore => 'به عنوان فروشگاه بپیوندید';

  @override
  String get footerCopyright => '© 2026 ';

  @override
  String get footerHelpContact => 'تماس با ما';

  @override
  String get footerHelpDari => 'دری';

  @override
  String get footerHelpFaqs => 'سوالات متداول';

  @override
  String get footerHelpHelp => 'حل مشکلات';

  @override
  String get footerHelpLiveChat => 'چت زنده';

  @override
  String get footerLanguagesDari => 'دری';

  @override
  String get footerLanguagesEnglish => 'انگلیسی';

  @override
  String get footerLanguagesLanguages => 'زبان‌ها';

  @override
  String get footerLanguagesPashto => 'پشتو';

  @override
  String get footerLegalAccessibility => 'دسترسی‌پذیری';

  @override
  String get footerLegalLegal => 'قانونی';

  @override
  String get footerLegalPrivacy => 'سیاست حفظ حریم خصوصی';

  @override
  String get footerLegalReturns => 'سیاست بازگشت کالا';

  @override
  String get footerLegalTerms => 'شرایط استفاده از خدمات';

  @override
  String get footerServicesCompanyReview => 'بررسی شرکت';

  @override
  String get footerServicesECommerce => 'تجارت الکترونیکی';

  @override
  String get footerServicesOptimisations => 'سیاست بازگشت';

  @override
  String get footerServicesServices => 'خدمات';

  @override
  String get formCompany => 'شرکت';

  @override
  String get formEmail => 'ایمیل';

  @override
  String get formErrPhoneRequired =>
      'لطفا شماره تماس را درست و کامل وارید کنید!';

  @override
  String get formErrRequired => 'لازمی است!';

  @override
  String get formFirstname => 'اسم';

  @override
  String get formLastname => 'تخلص';

  @override
  String get formMessage => 'پیام';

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
  String get formPhone => 'شماره تماس';

  @override
  String get formPrivacyNote =>
      'برای دانستن بیشتر در مورد حریم معلومات تان، لطفاً سیاست حفظ حریم ما را ';

  @override
  String get formRead => 'مطالعه کنید';

  @override
  String get formSend => 'ارسال';

  @override
  String get generalFinalTotal => 'مجموع نهایی';

  @override
  String get generalLoadingMore => 'در حال بارگذاری موارد بیشتر...';

  @override
  String get generalTotal => 'مجموع';

  @override
  String get inventoryList => 'گدام';

  @override
  String get layatanahi => 'لایتناهی';

  @override
  String get monthlyActivity => 'فعالیت 30 روزه مشتری ها';

  @override
  String get pagesAuth2faChallengeAppDesc =>
      'لطفاً کد تایید ۶ رقمی را از اپلیکیشن احراز هویت خود وارد کنید.';

  @override
  String get pagesAuth2faChallengeCodeLabel => 'کد تایید';

  @override
  String get pagesAuth2faChallengeEmailDesc =>
      'لطفاً کد تایید ۶ رقمی فرستاده شده به ایمیل خود را وارد کنید.';

  @override
  String get pagesAuth2faChallengeRecoveryCodeLabel => 'کد بازیابی';

  @override
  String get pagesAuth2faChallengeRecoveryDesc =>
      'لطفاً یکی از کدهای بازیابی اضطراری خود را وارد کنید.';

  @override
  String get pagesAuth2faChallengeSelectMethod => 'انتخاب روش';

  @override
  String get pagesAuth2faChallengeTitle => 'تأیید هویت دو مرحله‌ای';

  @override
  String get pagesAuth2faChallengeTrustDevice =>
      'این دستگاه را برای ۳۰ روز به خاطر بسپار';

  @override
  String get pagesAuth2faChallengeUseAuthCode => 'استفاده از کد تایید';

  @override
  String get pagesAuth2faChallengeUseRecoveryCode => 'استفاده از کد بازیابی';

  @override
  String get pagesAuthFieldsConfirmPassword => 'تایید رمز عبور';

  @override
  String get pagesAuthFieldsEmail => 'ایمیل';

  @override
  String get pagesAuthFieldsPassword => 'رمز عبور';

  @override
  String get pagesAuthForgotPasswordBackToLogin => 'بازگشت به ورود';

  @override
  String get pagesAuthForgotPasswordEmailHelp => 'ایمیل حساب خود را وارد کنید.';

  @override
  String get pagesAuthForgotPasswordInstructions =>
      'رمز خود را فراموش کرده‌اید؟ ایمیل خود را وارد کنید تا لینک بازنشانی برایتان ارسال شود.';

  @override
  String get pagesAuthForgotPasswordSendLink => 'ارسال لینک بازنشانی رمز';

  @override
  String get pagesAuthForgotPasswordTitle => 'رمز فراموش شده؟';

  @override
  String get pagesAuthJoinUsToday => 'امروز به ما بپیوندید';

  @override
  String get pagesAuthLayoutBackToHome => 'برگشت به خانه';

  @override
  String get pagesAuthLoginAccountDeactivated =>
      'حساب شما غیرفعال شده است. با پشتیبانی تماس بگیرید.';

  @override
  String get pagesAuthLoginEmailHelp => 'ایمیل مرتبط با حساب خود را وارد کنید.';

  @override
  String get pagesAuthLoginFacebook => 'فیسبوک';

  @override
  String get pagesAuthLoginGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get pagesAuthLoginGoogle => 'گوگل';

  @override
  String get pagesAuthLoginInvalidCredentials => 'اطلاعات وارد شده نادرست است!';

  @override
  String get pagesAuthLoginNotMember => 'هنوز عضو نیستید؟';

  @override
  String get pagesAuthLoginPasskey => 'ادامه با کلید عبور';

  @override
  String get pagesAuthLoginPasskeyInvalid =>
      'کلید عبور ارائه شده شناسایی نشد یا نامعتبر است.';

  @override
  String get pagesAuthLoginPasswordHelp =>
      'رمز عبور خود را برای ادامه وارد کنید.';

  @override
  String get pagesAuthLoginProcessing => 'در حال ورود...';

  @override
  String get pagesAuthLoginSubmit => 'ورود';

  @override
  String get pagesAuthLoginSuccess => 'شما کارمند هستید';

  @override
  String get pagesAuthLoginTitle => 'ورود';

  @override
  String get pagesAuthLoginWelcomeBack => 'خوش آمدید! برای ادامه وارد شوید.';

  @override
  String get pagesAuthLoginWrongCredentials => 'اطلاعات وارد شده نادرست است.';

  @override
  String get pagesAuthLogout => 'خروج';

  @override
  String get pagesAuthOr => 'یا';

  @override
  String get pagesAuthRateLimit =>
      'تلاش‌ها بیش از حد مجاز شده است. لطفاً پس از ۱۰ دقیقه دوباره تلاش کنید.';

  @override
  String get pagesAuthRegisterAlreadyRegistered => 'حساب دارید؟';

  @override
  String get pagesAuthRegisterEmailHelp => 'یک ایمیل معتبر وارد کنید.';

  @override
  String get pagesAuthRegisterFirstNameHelp => 'نام خود را وارد کنید.';

  @override
  String get pagesAuthRegisterLastNameHelp => 'تخلص خود را وارد کنید.';

  @override
  String get pagesAuthRegisterNameHelp =>
      'نام واقعی خود را همان‌طور که در اسناد رسمی است وارد کنید.';

  @override
  String get pagesAuthRegisterPasswordConfirmationHelp =>
      'رمز عبور را دوباره وارد کنید تا تایید شود.';

  @override
  String get pagesAuthRegisterPasswordHelp =>
      'از یک رمز عبور قوی با حداقل ۸ کاراکتر استفاده کنید.';

  @override
  String get pagesAuthRegisterProcessing => 'در حال ایجاد حساب...';

  @override
  String get pagesAuthRegisterSubmit => 'ایجاد حساب';

  @override
  String get pagesAuthRegisterTitle => 'ایجاد حساب';

  @override
  String get pagesAuthRegisterWelcome => 'برای شروع، حساب خود را بسازید.';

  @override
  String get pagesAuthRememberMe => 'مرا به خاطر بسپار';

  @override
  String get pagesAuthResetPasswordEmailHelp =>
      'لطفا ایمیل حساب خود را وارد کنید.';

  @override
  String get pagesAuthResetPasswordPasswordHelp =>
      'حداقل ۸ کاراکتر با یک حرف بزرگ و یک عدد استفاده کنید.';

  @override
  String get pagesAuthResetPasswordProcessing => 'در حال بازنشانی...';

  @override
  String get pagesAuthResetPasswordSubmit => 'بازنشانی رمز عبور';

  @override
  String get pagesAuthResetPasswordSubtitle =>
      'یک رمز عبور جدید برای حساب خود تعیین کنید.';

  @override
  String get pagesAuthResetPasswordTitle => 'بازنشانی رمز عبور';

  @override
  String get pagesAuthSuccess => 'شما کارمند هستید';

  @override
  String get pagesAuthVerifyEmailInstructions =>
      'لطفاً ایمیل خود را با کلیک روی لینکی که همین حالا برای شما فرستادیم تایید کنید. اگر ایمیل را دریافت نکرده‌اید، با خوشحالی یکی دیگر می‌فرستیم.';

  @override
  String get pagesAuthVerifyEmailLogoutButton => 'خروج';

  @override
  String get pagesAuthVerifyEmailResendButton => 'ارسال دوباره ایمیل تایید';

  @override
  String get pagesAuthVerifyEmailTitle => 'تایید ایمیل';

  @override
  String get pagesAuthVerifyEmailVerificationLinkSent =>
      'یک لینک تایید جدید به آدرس ایمیل شما ارسال شد.';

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
  String get pagesCustomerAbout => 'درباره ما';

  @override
  String get pagesCustomerChatbotAiWorking => 'هوش مصنوعی در حال کار است';

  @override
  String get pagesCustomerChatbotAskPlaceholder =>
      'درباره محصولات، برندها یا خدمات بپرسید...';

  @override
  String get pagesCustomerChatbotAssistantName => 'دستیار خرید لایتناهی';

  @override
  String get pagesCustomerChatbotClearHistoryButton => 'پاک کردن تاریخچه گفتگو';

  @override
  String get pagesCustomerChatbotClearHistoryConfirm =>
      'آیا مطمئن هستید که می‌خواهید تمام تاریخچه چت را پاک کنید؟';

  @override
  String get pagesCustomerChatbotCloseHistory => 'بستن';

  @override
  String get pagesCustomerChatbotGenericError =>
      'مشکلی پیش آمد. لطفاً بعداً دوباره امتحان کنید.';

  @override
  String get pagesCustomerChatbotGreeting =>
      'سلام! من دستیار خرید لایتناهی هستم. امروز چگونه می‌توانم به شما کمک کنم؟';

  @override
  String get pagesCustomerChatbotGuest => 'مهمان';

  @override
  String get pagesCustomerChatbotHistory => 'تاریخچه';

  @override
  String get pagesCustomerChatbotHistoryEarlier => 'پیشتر';

  @override
  String get pagesCustomerChatbotHistoryPinned => 'سنجاق‌شده';

  @override
  String get pagesCustomerChatbotHistoryToday => 'امروز';

  @override
  String get pagesCustomerChatbotHistoryYesterday => 'دیروز';

  @override
  String get pagesCustomerChatbotKeyboardHint =>
      'Enter برای ارسال · Shift+Enter برای خط جدید';

  @override
  String get pagesCustomerChatbotListening => 'در حال شنیدن...';

  @override
  String get pagesCustomerChatbotLiveActive => 'صدای زنده فعال است';

  @override
  String get pagesCustomerChatbotLiveConnecting =>
      'در حال وصل شدن صدای زنده...';

  @override
  String get pagesCustomerChatbotLiveError => 'صدای زنده در دسترس نیست.';

  @override
  String get pagesCustomerChatbotLiveLeave => 'خروج از صدای زنده';

  @override
  String get pagesCustomerChatbotLiveListening => 'در حال گوش دادن به شما...';

  @override
  String get pagesCustomerChatbotLiveMode => 'صدای زنده';

  @override
  String get pagesCustomerChatbotLiveSpeaking => 'در حال صحبت کردن...';

  @override
  String get pagesCustomerChatbotLiveStarted => 'صدای زنده شروع شد';

  @override
  String get pagesCustomerChatbotLiveUnsupported =>
      'این مرورگر از صدای زنده پشتیبانی نمی‌کند.';

  @override
  String get pagesCustomerChatbotMessageCopied => 'پیام در حافظه کپی شد';

  @override
  String get pagesCustomerChatbotMicError =>
      'دسترسی به میکروفون امکان‌پذیر نیست';

  @override
  String get pagesCustomerChatbotMoveToEnd => 'انتقال به انتها';

  @override
  String get pagesCustomerChatbotMoveToStart => 'انتقال به ابتدا';

  @override
  String get pagesCustomerChatbotNewChat => 'چت جدید';

  @override
  String get pagesCustomerChatbotNoHistory => 'هیچ تاریخچه گفتگویی وجود ندارد';

  @override
  String get pagesCustomerChatbotNoSearchResults => 'گفتگویی یافت نشد';

  @override
  String get pagesCustomerChatbotOnlineStatus => 'آنلاین و آماده کمک';

  @override
  String get pagesCustomerChatbotPinChat => 'سنجاق کردن';

  @override
  String get pagesCustomerChatbotProcessError =>
      'متأسفم، در پردازش آن مشکلی پیش آمد.';

  @override
  String get pagesCustomerChatbotQuickBrowseBrands =>
      'برندهای محبوب را نمایش دهید';

  @override
  String get pagesCustomerChatbotQuickCheckPrice =>
      'آخرین موبایل چقدر قیمت دارد؟';

  @override
  String get pagesCustomerChatbotQuickFindBusiness => 'نزدیک‌ترین شعبه کجاست؟';

  @override
  String get pagesCustomerChatbotQuickSearchProduct => 'یک محصول پیدا کنید';

  @override
  String get pagesCustomerChatbotRecentChats => 'چت‌های اخیر';

  @override
  String get pagesCustomerChatbotRenameChat => 'تغییر نام';

  @override
  String get pagesCustomerChatbotScrollToBottom => 'رفتن به پایین';

  @override
  String get pagesCustomerChatbotSearchHistory => 'جستجو...';

  @override
  String get pagesCustomerChatbotSearchingProducts =>
      'در حال جستجوی محصولات...';

  @override
  String get pagesCustomerChatbotSeeAllOnDiscover => 'مشاهده همه نتایج';

  @override
  String get pagesCustomerChatbotSendMessage => 'ارسال';

  @override
  String get pagesCustomerChatbotStartVoice => 'شروع فرمان صوتی';

  @override
  String get pagesCustomerChatbotStopRecording => 'توقف ضبط';

  @override
  String get pagesCustomerChatbotSuggestedFollowups => 'پیشنهادها';

  @override
  String get pagesCustomerChatbotThinking => 'در حال فکر کردن...';

  @override
  String get pagesCustomerChatbotUnpinChat => 'برداشتن سنجاق';

  @override
  String get pagesCustomerChatbotUntitledChat => 'چت بدون عنوان';

  @override
  String get pagesCustomerChatbotVoiceMessage => 'پیام صوتی';

  @override
  String get pagesCustomerChatbotWelcomeSubtitle =>
      'درباره یک محصول، برند، کتگوری یا شعبه هر کسب‌وکار در Layatanahi بپرسید.';

  @override
  String get pagesCustomerChatbotWelcomeTitle =>
      'محصولات، برندها و فروشگاه‌ها را پیدا کنید';

  @override
  String get pagesCustomerCompanyJoinAdminDeptNotConfigured =>
      'دیپارتمنت مدیریت تنظیم نشده است.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployee =>
      'شما قبلاً به عنوان کارمند ثبت‌نام شده‌اید و نمی‌توانید درخواست جدیدی برای پیوستن به فروشگاه ارسال کنید.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployeeStore =>
      'شما قبلاً در یک شعبه دیگر کارمند هستید و نمی‌توانید این درخواست را ثبت کنید.';

  @override
  String get pagesCustomerCompanyJoinBranchNotFound =>
      'شعبه برای این درخواست یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationLangRequired =>
      'زبان ترجمه شعبه الزامی است.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationNotFound =>
      'ترجمه شعبه یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBranchUsernameTaken =>
      'نام کاربری شعبه قبلاً گرفته شده است.';

  @override
  String get pagesCustomerCompanyJoinBusinessNotFound =>
      'فروشگاه برای این درخواست یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationLangRequired =>
      'زبان ترجمه فروشگاه الزامی است.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationNotFound =>
      'ترجمه فروشگاه یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinCompleted => 'تکمیل شد';

  @override
  String get pagesCustomerCompanyJoinErrorMessage =>
      'هنگام ثبت درخواست شما مشکلی پیش آمد. لطفاً دوباره تلاش کنید یا با پشتیبانی تماس بگیرید.';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplier =>
      'معلومات کسب و کار و شعبه اصلی یکسان هستند';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplierDesc =>
      'اگر معلومات کسب و کار و شعبه اصلی شما یکسان است، این گزینه را علامت بزنید. ما به طور خودکار شعبه اصلی را با استفاده از جزئیات کسب و کار شما ایجاد می‌کنیم تا نیازی به پر کردن آن‌ها نباشد.';

  @override
  String get pagesCustomerCompanyJoinNoEmployeeManager =>
      'هیچ کارمندی برای تعیین به عنوان مدیر موقت شعبه وجود ندارد.';

  @override
  String get pagesCustomerCompanyJoinPhoneNumber => 'شماره تماس';

  @override
  String get pagesCustomerCompanyJoinSectionUpdatedSuccess =>
      'بخش با موفقیت بروزرسانی شد.';

  @override
  String get pagesCustomerCompanyJoinStep => 'مرحله';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetails => 'جزئیات شعبه';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetailsDesc =>
      'مشخصات شعبه اصلی خود را تنظیم کنید';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslations => 'ترجمه شعبه';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslationsDesc =>
      'افزودن ترجمه برای شعبه اصلی';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetails => 'جزئیات کسب و کار';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetailsDesc =>
      'مشخصات و معلومات کسب و کار خود را وارد کنید';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslations =>
      'ترجمه کسب و کار';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslationsDesc =>
      'افزودن ترجمه برای زبان‌های مختلف';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmit => 'بررسی و ارسال';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmitDesc =>
      'شرایط را بپذیرید و درخواست خود را ارسال کنید';

  @override
  String get pagesCustomerCompanyJoinSuccessMessage =>
      'درخواست پیوستن فروشگاه شما ثبت شد و منتظر بررسی پشتیبانی است. لطفاً بعداً برای بررسی وضعیت دوباره وارد شوید.';

  @override
  String get pagesCustomerContact => 'ارتباط با ما';

  @override
  String get pagesCustomerDiscoverBranchListPageTitle => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchListResourceName => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewBrowseBranches => 'مشاهده شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsAmount => 'مقدار';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCategory => 'دسته';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCustomer => 'مشتری';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsDate => 'تاریخ';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsInvoiceNumber =>
      'نمبر انوایس';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsRef => 'مرجع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsSource => 'منبع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsStatus => 'وضعیت';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsTotal => 'مجموع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsType => 'نوع';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsAddress => 'آدرس';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsBranchCode => 'کد شعبه';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsCity => 'شهر';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsPhone => 'تلیفون';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBranchViewIncomingPayments =>
      'پرداخت‌های ورودی';

  @override
  String get pagesCustomerDiscoverBranchViewNoIncomingTransactions =>
      'هیچ تراکنش ورودی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoOutgoingTransactions =>
      'هیچ تراکنش خروجی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoPurchases => 'هیچ خریدی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoSales => 'هیچ فروشی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundMessage =>
      'ببخشید، این شعبه فعلاً در دسترس نیست.';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundTitle => 'شعبه پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewOutgoingPayments =>
      'پرداخت‌های خروجی';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsCall => 'تماس';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWhatsapp => 'واتساپ';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessProvidedBy =>
      'ارائه شده توسط';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessViewProfile =>
      'مشاهده پروفایل فروشگاه';

  @override
  String get pagesCustomerDiscoverBranchViewTabsIntro => 'معرفی';

  @override
  String get pagesCustomerDiscoverBranchViewTabsPurchases => 'خریدها';

  @override
  String get pagesCustomerDiscoverBranchViewTabsSales => 'فروش‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewTabsTransactions => 'تراکنش‌ها';

  @override
  String get pagesCustomerDiscoverBrandListCountry => 'کشور';

  @override
  String get pagesCustomerDiscoverBrandListLoadingMore =>
      'در حال بارگذاری برندهای بیشتر...';

  @override
  String get pagesCustomerDiscoverBrandListPageDescription =>
      'Explore brands and discover products from trusted sellers.';

  @override
  String get pagesCustomerDiscoverBrandListPageTitle => 'برندها';

  @override
  String get pagesCustomerDiscoverBrandListViewProducts => 'دیدن محصولات';

  @override
  String get pagesCustomerDiscoverBrandListWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessListBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessListBranchesError =>
      'بارگذاری شعبه‌ها ناموفق بود.';

  @override
  String get pagesCustomerDiscoverBusinessListEmployee => 'کارمند';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingBranches =>
      'در حال بارگذاری شعبه‌ها...';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingMore =>
      'در حال بارگذاری کسب‌وکارهای بیشتر...';

  @override
  String get pagesCustomerDiscoverBusinessListNoBranches =>
      'شعبه‌ای ثبت نشده است.';

  @override
  String get pagesCustomerDiscoverBusinessListNoBusinesses =>
      'هیچ کسب‌وکاری یافت نشد.';

  @override
  String get pagesCustomerDiscoverBusinessListPageDescription =>
      'Discover businesses, their branches, and products available from local sellers.';

  @override
  String get pagesCustomerDiscoverBusinessListPageTitle => 'کسب‌وکارها';

  @override
  String get pagesCustomerDiscoverBusinessListRetry => 'تلاش دوباره';

  @override
  String get pagesCustomerDiscoverBusinessListVerified => 'شرکت تاییدشده';

  @override
  String get pagesCustomerDiscoverBusinessListViewAllBranches =>
      'مشاهده همه شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessListYourBusiness => 'فروشگاه شما';

  @override
  String get pagesCustomerDiscoverBusinessViewContactCity => 'شهر';

  @override
  String get pagesCustomerDiscoverBusinessViewContactDistrict => 'ناحیه';

  @override
  String get pagesCustomerDiscoverBusinessViewContactEmailAddress =>
      'آدرس ایمیل';

  @override
  String get pagesCustomerDiscoverBusinessViewContactHome => 'خانه';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLiveContact => 'تماس زنده';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLocation => 'موقعیت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhoneNumber =>
      'نمبر تلیفون';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhysicalAddress =>
      'آدرس فزیکی';

  @override
  String get pagesCustomerDiscoverBusinessViewContactProvince => 'ولایت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsAboutUs => 'درباره ما';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessFullName =>
      'نام کامل فروشگاه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessName =>
      'نام فروشگاه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsMission => 'ماموریت';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsStartDate => 'تاریخ شروع';

  @override
  String get pagesCustomerDiscoverBusinessViewMissionText =>
      'ماموریت ما ارائه محصولات/خدمات عالی است که برای زندگی مشتریان ارزش واقعی ایجاد کند. ما با صداقت رشد می‌کنیم، نوآوری را می‌پذیریم و به کیفیت و رضایت مشتری متعهد می‌مانیم.';

  @override
  String get pagesCustomerDiscoverBusinessViewNoProducts =>
      'هیچ محصولی موجود نیست.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsCall => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts =>
      'مشاهده همه محصولات';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewBranch =>
      'مشاهده شعبه';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWebsite =>
      'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp =>
      'واتساپ';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsAbout => 'درباره';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsBranches =>
      'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsContact => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions =>
      'ارتباط با ما';

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusBranchesCount(
    String count,
  ) {
    return '$count شعبه';
  }

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusMemberSince(
    String date,
  ) {
    return 'عضو از $date';
  }

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoBranches =>
      'هنوز شعبه‌ای ثبت نشده است.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoDescription =>
      'این کسب‌وکار هنوز توضیحاتی اضافه نکرده است.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusUnverified =>
      'تایید نشده';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusVerified =>
      'کسب‌وکار تاییدشده';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsContact => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsIntro => 'معرفی';

  @override
  String get pagesCustomerDiscoverBusinessViewUnnamedBranch => 'شعبه بدون نام';

  @override
  String get pagesCustomerDiscoverCategoryListPageDescription =>
      'Browse product categories and find products from businesses and sellers.';

  @override
  String get pagesCustomerDiscoverCategoryListPageTitle => 'Categories';

  @override
  String get pagesCustomerDiscoverFallbacksBranch => 'شعبه';

  @override
  String get pagesCustomerDiscoverFallbacksNoAddress => 'آدرسی موجود نیست';

  @override
  String get pagesCustomerDiscoverPageTitle => 'کشف';

  @override
  String pagesCustomerDiscoverProductBrandProductsCount(String count) {
    return '$count محصول از این برند';
  }

  @override
  String get pagesCustomerDiscoverProductBrandRemove => 'حذف فیلتر برند';

  @override
  String get pagesCustomerDiscoverProductBrandViewWebsite => 'مشاهده وب‌سایت';

  @override
  String get pagesCustomerDiscoverProductFiltersApply => 'اعمال فیلترها';

  @override
  String get pagesCustomerDiscoverProductFiltersApplying => 'در حال اعمال...';

  @override
  String get pagesCustomerDiscoverProductFiltersClear => 'پاک‌کردن فیلترها';

  @override
  String get pagesCustomerDiscoverProductFiltersInStockOnly =>
      'فقط موجود در انبار';

  @override
  String get pagesCustomerDiscoverProductFiltersNewest => 'جدیدترین';

  @override
  String get pagesCustomerDiscoverProductFiltersPrice => 'قیمت';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceHighLow =>
      'قیمت: از زیاد به کم';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceLowHigh =>
      'قیمت: از کم به زیاد';

  @override
  String get pagesCustomerDiscoverProductFiltersRelevance => 'مرتبط‌ترین';

  @override
  String pagesCustomerDiscoverProductFiltersResultsCount(String count) {
    return '$count محصول یافت شد';
  }

  @override
  String get pagesCustomerDiscoverProductFiltersSearch => 'جستجو';

  @override
  String get pagesCustomerDiscoverProductFiltersSort => 'مرتب‌سازی';

  @override
  String get pagesCustomerDiscoverProductFiltersTitle => 'فیلترها';

  @override
  String get pagesCustomerDiscoverProductListLoadingMore =>
      'در حال بارگذاری محصولات بیشتر...';

  @override
  String get pagesCustomerDiscoverProductListNoFilteredProducts =>
      'هیچ محصولی با فیلترهای شما پیدا نشد. در اینجا چند محصول دیگر را پیشنهاد می‌کنیم.';

  @override
  String get pagesCustomerDiscoverProductListPageDescription =>
      'Discover products from local businesses and compare options from trusted sellers.';

  @override
  String get pagesCustomerDiscoverProductListPageTitle => 'محصولات';

  @override
  String get pagesCustomerDiscoverProductListSearchPlaceholder =>
      'جستجوی محصول با نام، SKU، بارکد یا کد...';

  @override
  String get pagesCustomerDiscoverProductListSimilarItems => 'محصولات مشابه';

  @override
  String get pagesCustomerDiscoverProductVariantBrand => 'برند';

  @override
  String get pagesCustomerDiscoverProductVariantDescription => 'توضیحات';

  @override
  String get pagesCustomerDiscoverProductVariantModel => 'مدل';

  @override
  String get pagesCustomerDiscoverProductVariantOtherVariants =>
      'سایر مدل‌های این محصول';

  @override
  String pagesCustomerDiscoverProductVariantPageDescription(
    String product,
    String brand,
    String model,
  ) {
    return 'جزئیات، ویژگی‌ها، نظرات و فروشندگان $product$brand$model را بررسی کنید.';
  }

  @override
  String get pagesCustomerDiscoverProductVariantSellers => 'فروشندگان موجود';

  @override
  String get pagesCustomerDiscoverProductVariantSku => 'SKU';

  @override
  String get pagesCustomerDiscoverProductVariantUnavailable =>
      'این محصول در حال حاضر از هیچ فروشگاه، شعبه یا فروشنده‌ای موجود نیست.';

  @override
  String get pagesCustomerDiscoverProductVariantViewProduct => 'نمایش محصول';

  @override
  String get pagesCustomerDiscoverProductViewGoToProducts => 'رفتن به محصولات';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundMessage =>
      'ببخشید، صفحه‌ای که دنبالش هستید فعلاً موجود نیست یا حذف شده است.';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundTitle => 'محصول پیدا نشد';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAddReview => 'افزودن نظر';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary =>
      'خلاصه تولیدشده توسط هوش مصنوعی';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyMessage =>
      'با ثبت یک نظر شروع کنید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyTitle =>
      'نظری ثبت نشده';

  @override
  String get pagesCustomerDiscoverProductViewReviewsLoadingMore =>
      'در حال بارگذاری نظرات بیشتر...';

  @override
  String get pagesCustomerDiscoverProductViewReviewsMissingVariant =>
      'شناسه واریانت محصول موجود نیست. لطفاً صفحه را دوباره بارگذاری کنید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyLink =>
      'سیاست حفظ حریم خصوصی';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyNote =>
      'حریم خصوصی شما پس از بررسی تغییر خواهد کرد. سیاست حفظ حریم خصوصی ما را بخوانید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsScrollForMore =>
      'برای موارد بیشتر اسکرول کنید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsSubtitle =>
      'برای آگاهی بیشتر درباره این محصول، نظرات را بخوانید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsTitle => 'نظرات';

  @override
  String get pagesCustomerDiscoverProductViewReviewsViewMore => 'بیشتر ببینید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWriteLabel =>
      'نظر خود را بنویسید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWritePlaceholder =>
      'نظر خود را اینجا بنویسید...';

  @override
  String get pagesCustomerDiscoverPurchaseCartAfnSummary =>
      'خلاصه سبد به افغانی';

  @override
  String get pagesCustomerDiscoverPurchaseCartItems => 'آیتم';

  @override
  String get pagesCustomerDiscoverPurchaseCartLineTotal => 'مجموع ردیف';

  @override
  String get pagesCustomerDiscoverPurchaseCartOrderThisProduct =>
      'سفارش این محصول';

  @override
  String get pagesCustomerDiscoverPurchaseCartQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton =>
      'بلی، حذف شود';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage =>
      'این محصول از سبد خرید شما حذف خواهد شد.';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle =>
      'این آیتم حذف شود؟';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveItem => 'حذف از سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCartReviewCheckout =>
      'بررسی نهایی سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnavailableItems =>
      'برخی آیتم‌ها موجود نیستند و بارگذاری نشدند:';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnitPrice => 'قیمت واحد';

  @override
  String get pagesCustomerDiscoverPurchaseCartViewProduct => 'نمایش محصول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote =>
      'همه محصولات انتخاب‌شده پس از تبدیل با افغانی پرداخت می‌شوند.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutBackToCart => 'بازگشت به سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutClearAll => 'پاک‌کردن همه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton =>
      'بلی، همه سفارش‌ها ثبت شود';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage =>
      'لطفا پیش از ثبت، تمام جزئیات فاکتور را بررسی کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle =>
      'تایید پرداخت';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutCreatedManyOrders(String count) {
    return 'این تسویه $count سفارش ایجاد کرد (گروه‌بندی‌شده بر اساس فروشگاه).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder =>
      'این تسویه یک سفارش ایجاد کرد.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCurrency => 'واحد پول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDelivery => 'ارسال';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress =>
      'آدرس تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod => 'روش تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed =>
      'تسویه ناموفق بود. لطفاً داده‌های خود را بررسی کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency =>
      'واحد پول انتخاب‌شده نامعتبر است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable =>
      'برای سفارش‌ها فقط حساب‌پی در دسترس است.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured =>
      'روش پرداخت حساب‌پی تنظیم نشده است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable =>
      'محصول برای خرید در دسترس نیست.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound =>
      'محصول یافت نشد.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct =>
      'لطفاً حداقل یک محصول را برای تسویه انتخاب کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired =>
      'اطلاعات ارسال برای سفارش‌های تحویلی الزامی است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExchangeRate => 'نرخ تبدیل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExcluded => 'حذف‌شده';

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
    return 'این پرداخت $count سفارش ایجاد می‌کند (یک سفارش برای هر فروشگاه).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint =>
      'محصولات بر اساس فروشگاه در فاکتور و سفارش جداگانه گروه‌بندی می‌شوند.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness =>
      'فروشگاه نامشخص';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutItems => 'آیتم';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutLineTotal => 'مجموع ردیف';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOrderReference =>
      'مرجع سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginal => 'اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginalTotal => 'مجموع اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPageTitle =>
      'تسویه سفارش سبد خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentDetails =>
      'جزئیات پرداخت';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentMethod => 'روش پرداخت';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPlaceOrder =>
      'ثبت سفارش برای محصولات انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPreparingPayment =>
      'در حال آماده‌سازی پرداخت...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutProcessing =>
      'در حال پردازش...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRateUsed => 'نرخ استفاده‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton =>
      'بلی، حذف شود';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage =>
      'این محصول از سبد خرید و لیست تسویه شما حذف خواهد شد.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle =>
      'این آیتم حذف شود؟';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveItem => 'حذف از سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAddress =>
      'انتخاب آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAll => 'انتخاب همه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency =>
      'واحد پول انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedProducts =>
      'محصولات انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew =>
      '+ افزودن آدرس جدید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1 =>
      'آدرس خط ۱';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2 =>
      'آدرس خط ۲';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType =>
      'نوع آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity => 'شهر';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions =>
      'دستورالعمل تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome => 'خانه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber =>
      'شماره خانه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark =>
      'نشانی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses =>
      'هیچ آدرس تحویلی یافت نشد. برای ادامه، یک آدرس اضافه کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice => 'دفتر';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress =>
      'ذخیره آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress =>
      'در حال ذخیره آدرس...';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType =>
      'نوع آدرس را انتخاب کنید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity =>
      'شهر را انتخاب کنید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode =>
      'کد پستی';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription =>
      'محصولات انتخاب‌شده به آدرس ذخیره‌شده شما ارسال می‌شود.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription =>
      'تحویل اولویت‌دار در ۲ تا ۷ روز.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel =>
      'ارسال ویژه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription =>
      'محصولات خود را از فروشگاه تحویل بگیرید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription =>
      'تحویل در ۵ تا ۱۵ روز.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel =>
      'ارسال عادی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutStorePickup =>
      'تحویل از فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSubtotal => 'جمع فرعی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutTotal => 'مجموع';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnavailableItems =>
      'برخی اقلام موجود نیستند و بارگذاری نشدند:';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnitPrice => 'قیمت واحد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutViewProduct => 'نمایش محصول';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress =>
      'افزودن اولین آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation =>
      '+ افزودن موقعیت';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart =>
      'افزودن به سبد خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist =>
      'افزودن به لیست علاقه‌مندی‌ها';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart =>
      'قبلاً در سبد خرید موجود است';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder =>
      'ایجاد سفارش جدید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase =>
      'رفتن به خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder =>
      'ثبت سفارش';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist =>
      'حذف از لیست علاقه‌مندی‌ها';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod =>
      'لطفاً یک روش تحویل انتخاب کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید یا آدرس جدید اضافه کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton =>
      'بلی، ثبت سفارش';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress =>
      'آدرس تحویل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage =>
      'جزئیات صورتحساب زیر را بررسی کنید و اگر مطمئن هستید سفارش را ثبت کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod =>
      'روش پرداخت';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice =>
      'قیمت محصول';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity =>
      'تعداد';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod =>
      'روش تحویل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping =>
      'هزینه ارسال';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal =>
      'جمع فرعی';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle =>
      'تأیید خرید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal =>
      'مجموع کل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice =>
      'قیمت تبدیل‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice =>
      'قیمت اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress =>
      'آدرس';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint =>
      'اصلی';

  @override
  String
  pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryIncludesShipping(
    String amount,
  ) {
    return 'شامل $amount افغانی هزینه ارسال';
  }

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup =>
      'هزینه ارسال ندارد - تحویل از فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle =>
      'خلاصه سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment =>
      'در حال آماده‌سازی پرداخت...';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation =>
      'موقعیت خود را اضافه کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable =>
      'تا روش‌های تحویل موجود نمایش داده شود.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods =>
      'هیچ روش تحویلی موجود نیست';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew =>
      'یا یک آدرس جدید اضافه کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup =>
      'برای موقعیت شما. لطفاً تحویل از فروشگاه را انتخاب کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory =>
      'محصولات بیشتر از این دسته';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness =>
      'سایر محصولات این فروشگاه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants =>
      'سایر واریانت‌های این فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches =>
      'تمام شعبه‌ها';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle =>
      'فروشنده';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered =>
      'قبلاً سفارش شده';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable =>
      'در دسترس نیست';

  @override
  String pagesCustomerDiscoverResultsFor(String search) {
    return 'نتایج برای \" $search\"';
  }

  @override
  String get pagesCustomerDiscoverSearchHint =>
      'برای یافتن محصولات، برندها، کتگوری‌ها و شعبه‌ها جستجو کنید.';

  @override
  String get pagesCustomerDiscoverSearchPlaceholder => 'مثلا: آیفون...';

  @override
  String get pagesCustomerDiscoverSectionsBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverSectionsBrands => 'برندها';

  @override
  String get pagesCustomerDiscoverSectionsCategories => 'دسته‌بندی‌ها';

  @override
  String get pagesCustomerDiscoverSectionsProducts => 'محصولات';

  @override
  String get pagesCustomerDiscoverVariantSellers => 'Available sellers';

  @override
  String get pagesCustomerGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get pagesCustomerHomeDescription =>
      'برترین محصولات و دسته‌بندی‌ها را مرور کنید.';

  @override
  String get pagesCustomerHomeTopBrands => 'برندهای برتر';

  @override
  String get pagesCustomerHomeTopBusinesses => 'کسب‌وکارهای برتر';

  @override
  String get pagesCustomerHomeTopProducts => 'محصولات برتر';

  @override
  String get pagesCustomerMarketplace => 'بازار';

  @override
  String get pagesCustomerPaymentModalDone => 'انجام شد';

  @override
  String get pagesCustomerPaymentModalLoading => 'بارگذاری صفحه امن تادیه…';

  @override
  String get pagesCustomerPaymentModalOpenNewTab => 'باز کردن در تب جدید';

  @override
  String get pagesCustomerPaymentModalSecureNote =>
      'تادیات توسط حساب‌پې به صورت امن پروسس می‌شود.';

  @override
  String get pagesCustomerPaymentModalTitle => 'تادیه خود را تکمیل کنید';

  @override
  String get pagesCustomerProfileUpdated => 'پروفایل با موفقیت بروزرسانی شد.';

  @override
  String pagesCustomerSecurity2faEnabledDesc(String typeValue) {
    return 'حساب شما با تأیید هویت $typeValue محافظت می‌شود.';
  }

  @override
  String get pagesCustomerSecurity2faIsEnabled =>
      'تأیید هویت دو مرحله‌ای فعال است';

  @override
  String get pagesCustomerSecurityAccountAlreadyRegistered =>
      'حساب قبلاً ثبت شده است';

  @override
  String pagesCustomerSecurityAccountAlreadyRegisteredTip(String email) {
    return 'حساب گوگل $email قبلاً به حساب دیگری متصل شده است.';
  }

  @override
  String get pagesCustomerSecurityAccountUnsecuredWarning =>
      'حساب شما در حال حاضر امنیت کمتری دارد. ما به شدت توصیه می‌کنیم تأیید هویت دو مرحله‌ای را فعال کنید.';

  @override
  String get pagesCustomerSecurityAddNewPasskey => 'افزودن کلید عبور جدید';

  @override
  String get pagesCustomerSecurityAddPasskey => 'افزودن کلید عبور';

  @override
  String get pagesCustomerSecurityAddedOn => 'اضافه شده در';

  @override
  String get pagesCustomerSecurityApp => 'اپلیکیشن احراز هویت';

  @override
  String get pagesCustomerSecurityAppAuth => 'اپلیکیشن احراز هویت';

  @override
  String get pagesCustomerSecurityAppAuthDesc =>
      'از اپلیکیشنی مانند Google Authenticator یا Authy برای تولید کد استفاده کنید.';

  @override
  String get pagesCustomerSecurityAuthCode => 'کد تأیید';

  @override
  String get pagesCustomerSecurityChangePassword => 'تغییر رمز عبور';

  @override
  String get pagesCustomerSecurityChoose2faMethod =>
      'انتخاب کنید چگونه می‌خواهید کدهای تأیید را دریافت کنید:';

  @override
  String get pagesCustomerSecurityCloseSession => 'بستن نشست';

  @override
  String pagesCustomerSecurityCodeSentToEmail(String email) {
    return 'ما یک کد به ایمیل $email ارسال کردیم.';
  }

  @override
  String pagesCustomerSecurityCodeWillBeSent(String email) {
    return 'یک کد تأیید ۶ رقمی به ایمیل $email ارسال خواهد شد.';
  }

  @override
  String get pagesCustomerSecurityComingSoon => 'به زودی';

  @override
  String get pagesCustomerSecurityConfigured => 'تنظیم شده';

  @override
  String get pagesCustomerSecurityConfirmAppCode =>
      'کد ۶ رقمی را از اپلیکیشن تأییدکننده خود وارد کنید.';

  @override
  String get pagesCustomerSecurityConfirmCloseSession =>
      'آیا مطمئن هستید که می‌خواهید این نشست را ببندید؟';

  @override
  String pagesCustomerSecurityConfirmEmailCode(String email) {
    return 'ما یک کد ۶ رقمی به ایمیل $email ارسال کردیم. لطفاً آن را در زیر وارد کنید.';
  }

  @override
  String get pagesCustomerSecurityConfirmNewPassword => 'تأیید رمز عبور جدید';

  @override
  String get pagesCustomerSecurityConfirmNewPasswordTitle =>
      'رمز عبور جدید خود را دوباره وارد کنید';

  @override
  String get pagesCustomerSecurityConnect => 'اتصال';

  @override
  String get pagesCustomerSecurityConnected => 'متصل شد';

  @override
  String get pagesCustomerSecurityConnectedAccounts => 'حساب‌های متصل';

  @override
  String pagesCustomerSecurityCurrentMethod(String typeValue) {
    return 'در حال حاضر با استفاده از $typeValue محافظت می‌شود';
  }

  @override
  String get pagesCustomerSecurityCurrentPassword => 'رمز عبور فعلی';

  @override
  String get pagesCustomerSecurityCurrentPasswordTitle =>
      'رمز عبور فعلی خود را وارد کنید';

  @override
  String get pagesCustomerSecurityCurrentSession => 'نشست فعلی';

  @override
  String get pagesCustomerSecurityDisable2fa =>
      'غیرفعال‌سازی تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityDisable2faConfirm =>
      'آیا مطمئن هستید که می‌خواهید ۲FA را غیرفعال کنید؟ این کار امنیت حساب شما را کاهش می‌دهد.';

  @override
  String get pagesCustomerSecurityEmail => 'ایمیل';

  @override
  String get pagesCustomerSecurityEmailAuth => 'تأیید از طریق ایمیل';

  @override
  String get pagesCustomerSecurityEmailAuthDesc =>
      'یک کد ۶ رقمی را از طریق آدرس ایمیل ثبت‌شده خود دریافت کنید.';

  @override
  String get pagesCustomerSecurityEnable2fa => 'فعال‌سازی ۲FA';

  @override
  String get pagesCustomerSecurityEnable2faAria =>
      'فعال‌سازی تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityEnter6DigitCode =>
      'لطفاً کد ۶ رقمی ارسال شده به ایمیل خود را وارد کنید.';

  @override
  String get pagesCustomerSecurityFacebook => 'فیسبوک';

  @override
  String get pagesCustomerSecurityFacebookConnectAria => 'اتصال با فیسبوک';

  @override
  String get pagesCustomerSecurityGeneratingSecret =>
      'در حال تولید کد امنیتی...';

  @override
  String get pagesCustomerSecurityGoogle => 'گوگل';

  @override
  String get pagesCustomerSecurityGoogleConnectAria => 'اتصال با گوگل';

  @override
  String get pagesCustomerSecurityKeyCopied =>
      'کلید تنظیم در کلیپ‌بورد کپی شد.';

  @override
  String get pagesCustomerSecurityLastActive => 'آخرین فعالیت';

  @override
  String get pagesCustomerSecurityLastUsed => 'آخرین استفاده';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuth =>
      'اپلیکیشن موبایل لایتناهی';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuthDesc =>
      'از اپلیکیشن موبایل لایتناهی برای تایید ورود و امنیت بیشتر استفاده کنید.';

  @override
  String get pagesCustomerSecurityLessSecure => 'امنیت کمتر';

  @override
  String get pagesCustomerSecurityLoginDevices => 'دستگاه‌های متصل';

  @override
  String get pagesCustomerSecurityLoginDevicesTip =>
      'نشست‌های فعال خود را در دستگاه‌ها و مرورگرهای مختلف مدیریت کنید.';

  @override
  String get pagesCustomerSecurityLoginWithAnotherAccount =>
      'ورود با حساب دیگر';

  @override
  String get pagesCustomerSecurityLoginWithThisAccount => 'ورود با این حساب';

  @override
  String get pagesCustomerSecurityManage2fa => 'مدیریت ۲FA';

  @override
  String get pagesCustomerSecurityManagePasskeys => 'مدیریت کلیدهای عبور';

  @override
  String get pagesCustomerSecurityManualEntryOrScan =>
      'کد QR بالا را اسکن کنید یا کلید را به صورت دستی در اپلیکیشن احراز هویت خود وارد کنید.';

  @override
  String get pagesCustomerSecurityManualEntryTip =>
      'اگر نمی‌توانید کد QR را اسکن کنید، می‌توانید این کلید را به صورت دستی در اپلیکیشن خود وارد کنید.';

  @override
  String get pagesCustomerSecurityMostSecure => 'امنیت بیشتر';

  @override
  String get pagesCustomerSecurityNewPassword => 'رمز عبور جدید';

  @override
  String get pagesCustomerSecurityNewPasswordTitle =>
      '۸ تا ۲۰ کاراکتر، یک حرف بزرگ و یک عدد';

  @override
  String get pagesCustomerSecurityNoSessionsFound => 'هیچ نشست فعالی یافت نشد.';

  @override
  String get pagesCustomerSecurityNotConfigured => 'تنظیم نشده';

  @override
  String get pagesCustomerSecurityNotConfiguredAny => 'هنوز تنظیم نشده است';

  @override
  String get pagesCustomerSecurityOpenPasswordDialog =>
      'باز کردن گفتگوی تغییر رمز عبور';

  @override
  String get pagesCustomerSecurityOtherSession => 'نشست دیگر';

  @override
  String get pagesCustomerSecurityPasskeyAuth => 'احراز هویت با کلید عبور';

  @override
  String get pagesCustomerSecurityPasskeyDeletedNote =>
      'توجه: برای پاک کردن کامل این کلید عبور از اعلان‌های ورود دستگاه خود، لطفاً آن را از تنظیمات دستگاه خود (مانند iCloud Keychain، Google Password Manager یا Windows Hello) حذف کنید.';

  @override
  String get pagesCustomerSecurityPasskeyDeletedTitle =>
      'کلید عبور از حساب شما حذف شد!';

  @override
  String get pagesCustomerSecurityPasskeyFailed =>
      'ثبت کلید عبور ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get pagesCustomerSecurityPasskeyInvalidDomain =>
      'کلیدهای عبور به یک وب‌سایت امن نیاز دارند. برای توسعه محلی، این صفحه را با http://localhost به‌جای آدرس IP باز کنید.';

  @override
  String get pagesCustomerSecurityPasskeyName => 'نام کلید عبور';

  @override
  String get pagesCustomerSecurityPasskeyNamePlaceholder =>
      'مثلاً: گوشی من، مک‌بوک';

  @override
  String get pagesCustomerSecurityPasskeySetupDesc =>
      'از اثر انگشت، تشخیص چهره یا قفل صفحه برای ورود به حساب خود استفاده کنید.';

  @override
  String get pagesCustomerSecurityPasskeySetupTitle =>
      'حساب خود را با یک کلید عبور ایمن کنید';

  @override
  String get pagesCustomerSecurityPasskeys => 'کلیدهای عبور (Passkeys)';

  @override
  String pagesCustomerSecurityPasskeysCount(String count) {
    return 'شما $count کلید عبور تنظیم کرده‌اید.';
  }

  @override
  String get pagesCustomerSecurityPasskeysDescription =>
      'کلیدهای عبور به شما امکان می‌دهند بدون نیاز به رمز عبور و با استفاده از بیومتریک دستگاه یا قفل صفحه، به طور ایمن وارد شوید.';

  @override
  String get pagesCustomerSecurityPasskeysTip =>
      'کلیدهای عبور جایگزینی ایمن‌تر و آسان‌تر برای رمز عبور هستند.';

  @override
  String get pagesCustomerSecurityPasswordTip =>
      'رمز عبور خود را به طور منظم به‌روزرسانی کنید تا حساب شما امن بماند';

  @override
  String get pagesCustomerSecurityPhone => 'تلفن';

  @override
  String get pagesCustomerSecurityPhoneAuth => 'تأیید از طریق پیامک';

  @override
  String get pagesCustomerSecurityPhoneAuthDesc =>
      'یک کد ۶ رقمی را از طریق پیامک به شماره تلفن ثبت‌شده خود دریافت کنید.';

  @override
  String get pagesCustomerSecurityRecommended => 'توصیه شده';

  @override
  String get pagesCustomerSecurityRecoveryCodes => 'کدهای بازیابی';

  @override
  String get pagesCustomerSecurityRecoveryCodesDesc =>
      'این کدهای بازیابی اضطراری را در مکانی امن نگه دارید. اگر به دستگاه احراز هویت خود دسترسی نداشته باشید، می‌توانید از آن‌ها برای ورود استفاده کنید.';

  @override
  String get pagesCustomerSecurityScanWithApp =>
      'با اپلیکیشن تاییدکننده اسکن کنید';

  @override
  String get pagesCustomerSecuritySecuritySettings => 'تنظیمات امنیتی';

  @override
  String get pagesCustomerSecuritySessionRestrictionTip =>
      'به دلایل امنیتی، شما فقط پس از ۲ روز فعالیت در این دستگاه می‌توانید نشست‌های دیگر را ببندید.';

  @override
  String get pagesCustomerSecuritySetupKey => 'کلید تنظیم (کد دستی)';

  @override
  String get pagesCustomerSecurityTwoFactorAuth => 'تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityTwoFactorTip =>
      'یک لایه امنیتی اضافی به حساب خود اضافه کنید';

  @override
  String get pagesCustomerSecurityUnknownLocation => 'موقعیت نامشخص';

  @override
  String get pagesCustomerSecurityUnsecured => 'ناامن';

  @override
  String get pagesCustomerSecurityUpdatePassword => 'به‌روزرسانی رمز عبور';

  @override
  String get pagesCustomerSecurityUpdatePasswordTooltip =>
      'به‌روزرسانی رمز عبور حساب';

  @override
  String get pagesCustomerSecurityUpdating => 'در حال به‌روزرسانی...';

  @override
  String get pagesCustomerSecurityVerifyEmail => 'تأیید ایمیل';

  @override
  String get pagesCustomerServicesComingSoonMessage =>
      'ما سخت کار می‌کنیم تا چیزی شگفت‌انگیز برای شما آماده کنیم. منتظر بمانید!';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingAnswer =>
      'بله، لایتناهی به سراسر جهان ارسال دارد. هزینه و زمان تحویل بسته به موقعیت شما متفاوت است.';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingQuestion =>
      'آیا لایتناهی ارسال بین‌المللی دارد؟';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyAnswer =>
      'لایتناهی برای اجناس استفاده‌نشده در بسته‌بندی اصلی، پالیسی بازگشت 30 روزه دارد. برای آغاز بازگشت، با تیم خدمات مشتری تماس بگیرید.';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyQuestion =>
      'پالیسی بازگشت لایتناهی چیست؟';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderAnswer =>
      'پس از ارسال سفارش، ایمیل تایید همراه با شماره رهگیری دریافت می‌کنید که می‌توانید با آن وضعیت تحویل را دنبال کنید.';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderQuestion =>
      'چطور می‌توانم سفارش لایتناهی خود را پیگیری کنم؟';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer =>
      'لایتناهی یک فروشگاه فیشن ممتاز است که لباس‌ها و لوازم باکیفیت و ویژه ارائه می‌کند و هنر سنتی را با طراحی معاصر ترکیب می‌نماید.';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion =>
      'لایتناهی چیست؟';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeAnswer =>
      'تمام محصولات لایتناهی به‌صورت اخلاقی تهیه شده و توسط صنعت‌کاران ماهر با مواد و روش‌های پایدار به‌صورت دستی ساخته می‌شوند.';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeQuestion =>
      'محصولات لایتناهی کجا ساخته می‌شوند؟';

  @override
  String get pagesCustomerSupportFaqPageTitle => 'پرسش‌های متداول';

  @override
  String get pagesCustomerSupportTicketsBack => 'بازگشت به درخواست‌ها';

  @override
  String get pagesCustomerSupportTicketsCreateTitle => 'ایجاد درخواست پشتیبانی';

  @override
  String get pagesCustomerSupportTicketsCreated =>
      'درخواست پشتیبانی شما ایجاد شد.';

  @override
  String get pagesCustomerSupportTicketsEmpty =>
      'هنوز درخواست پشتیبانی ایجاد نکرده‌اید.';

  @override
  String get pagesCustomerSupportTicketsMessage => 'مشکل خود را شرح دهید';

  @override
  String get pagesCustomerSupportTicketsNew => 'درخواست جدید';

  @override
  String get pagesCustomerSupportTicketsReference => 'شماره پیگیری';

  @override
  String get pagesCustomerSupportTicketsReply => 'افزودن پاسخ';

  @override
  String get pagesCustomerSupportTicketsReplySent => 'پاسخ شما ارسال شد.';

  @override
  String get pagesCustomerSupportTicketsSendReply => 'ارسال پاسخ';

  @override
  String get pagesCustomerSupportTicketsSending => 'در حال ارسال...';

  @override
  String get pagesCustomerSupportTicketsStatusClosed => 'بسته‌شده';

  @override
  String get pagesCustomerSupportTicketsStatusInProgress => 'در حال بررسی';

  @override
  String get pagesCustomerSupportTicketsStatusOpen => 'باز';

  @override
  String get pagesCustomerSupportTicketsStatusResolved => 'حل‌شده';

  @override
  String get pagesCustomerSupportTicketsStatusWaitingOnCustomer =>
      'منتظر پاسخ شما';

  @override
  String get pagesCustomerSupportTicketsStatusLabel => 'وضعیت';

  @override
  String get pagesCustomerSupportTicketsSubject => 'موضوع';

  @override
  String get pagesCustomerSupportTicketsSubmit => 'ارسال درخواست';

  @override
  String get pagesCustomerSupportTicketsSupportTeam => 'تیم پشتیبانی';

  @override
  String get pagesCustomerSupportTicketsTitle => 'درخواست‌های پشتیبانی من';

  @override
  String get pagesCustomerSupportTicketsUpdatedAt => 'آخرین به‌روزرسانی';

  @override
  String get productList => 'محصولات';

  @override
  String get recordsDate => 'date';

  @override
  String get recordsNumber => 'نمبر انوایس';

  @override
  String get recordsSupplier => 'supplier';

  @override
  String get recordsTotal => 'total';

  @override
  String get searchBusinessBranch => 'نمایندگی ها را جستجو کنید...';

  @override
  String get searchEssential => 'لوازم دفتر را جستجو کنید...';

  @override
  String get searchInventoryBranch => 'گدام ها را جستجو کنید...';

  @override
  String get storeCart => 'سبد خرید شما';

  @override
  String get storeProductCardAddToCart => 'افزودن به سبد خرید';

  @override
  String get storeProductCardBuyNow => 'سفارش';

  @override
  String get storeProductCardLike => 'لایک';

  @override
  String get storeProductCardProduct => 'محصول';

  @override
  String get storeProductCardRemoveFromCart => 'حذف از سبد خرید';

  @override
  String get storeProductCardView => 'نمایش جزئیات';

  @override
  String get storeProductCardViewBusiness => 'مشاهده پروفایل کسب‌وکار';

  @override
  String get storeProducts => 'محصولات ما';

  @override
  String get tableActions => 'عملیات';

  @override
  String get tableNoData => 'هیچ داده‌ای برای نمایش وجود ندارد';

  @override
  String get userActivity => 'فعالیت ها';

  @override
  String get userRole => 'صلاحیت';

  @override
  String get view_2 => 'نمایش';

  @override
  String get viewAll_2 => 'دیدن همه';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get organizationName => 'نام سازمان';

  @override
  String get chooseFromGallery => 'انتخاب از گالری';

  @override
  String get chooseFromGallerySubtitle =>
      'یک تصویر انتخاب کنید و به صورت مربع (۱:۱) برش دهید';

  @override
  String get squareCropBadge => 'مربع ۱:۱';

  @override
  String get galleryPermissionDenied =>
      'برای انتخاب عکس پروفایل، اجازه دسترسی به گالری لازم است.';

  @override
  String get galleryPermissionTitle => 'اجازه دسترسی به گالری لازم است';

  @override
  String get galleryPermissionSettingsBody =>
      'لطفاً دسترسی به گالری را در تنظیمات فعال کنید تا بتوانید عکس پروفایل خود را انتخاب کنید.';

  @override
  String get openSettings => 'باز کردن تنظیمات';

  @override
  String get avatarUpdatedSuccess => 'عکس پروفایل به‌روزرسانی شد!';

  @override
  String get uploadingPhoto => 'در حال آپلود عکس...';

  @override
  String get accountFieldReadOnlyHint =>
      'ایمیل و نام کاربری در این بخش قابل تغییر نیستند.';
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

  @override
  String get notificationSettings => 'تنظیمات اعلان‌ها';

  @override
  String get notificationSettingsSubtitle => 'هشدارها، صدا، لرزش و بنرها';

  @override
  String get allowNotifications => 'اجازه دادن به اعلان‌ها';

  @override
  String get allowNotificationsSubtitle =>
      'فعال‌سازی یا بی‌صدا کردن تمام اعلان‌های لایتناهی';

  @override
  String get systemCoordination => 'هماهنگی با سیستم';

  @override
  String get systemNotificationSettings => 'تنظیمات سیستم دستگاه';

  @override
  String get systemSettingsDescription =>
      'کانال‌های اعلان، حریم خصوصی صفحه قفل و مجوزهای سیستم‌عامل را در تنظیمات دستگاه مدیریت نمایید.';

  @override
  String get openDeviceSettings => 'باز کردن تنظیمات دستگاه';

  @override
  String get systemStatusAllowed => 'مجوز سیستم: مجاز';

  @override
  String get systemStatusBlocked => 'مجوز سیستم: محدود شده در سیستم‌عامل';

  @override
  String get sendTestNotification => 'ارسال هشدار آزمایشی';

  @override
  String get testNotificationSent => 'پیش‌نمایش هشدار آزمایشی فعال شد!';

  @override
  String get testNotificationTitle => 'پیش‌نمایش هشدار لایتناهی';

  @override
  String get testNotificationBody =>
      'تنظیمات اعلان شما فعال است: صدا، لرزش و بنر تنظیم شدند.';

  @override
  String get alertDeliveryAndBanners => 'نحوه نمایش هشدار و بنرها';

  @override
  String get inAppBanners => 'بنرهای شناور درون‌برنامه‌ای';

  @override
  String get inAppBannersSubtitle =>
      'نمایش بنر در بالای صفحه هنگام رسیدن هشدار';

  @override
  String get bannerStyle => 'سبک بنر';

  @override
  String get bannerStyleFloating => 'شناور';

  @override
  String get bannerStyleCompact => 'فشرده';

  @override
  String get bannerStyleModal => 'مرکزی (مودال)';

  @override
  String get lockScreenVisibility => 'نمایش در صفحه قفل';

  @override
  String get lockScreenFull => 'نمایش کامل';

  @override
  String get lockScreenSensitive => 'پنهان کردن حساس';

  @override
  String get lockScreenNone => 'عدم نمایش';

  @override
  String get badgesAndDots => 'نشان‌ها و نقاط خوانده‌نشده';

  @override
  String get badgesAndDotsSubtitle =>
      'نمایش نشان شمارنده بر روی آیکون برنامه و نوار پیمایش';

  @override
  String get soundAndAudio => 'صدا و آوا';

  @override
  String get notificationSound => 'صدای اعلان';

  @override
  String get notificationSoundSubtitle =>
      'پخش زنگ یا تن صدا هنگام دریافت هشدارها';

  @override
  String get soundTone => 'آهنگ زنگ';

  @override
  String get soundToneDefault => 'پیش‌فرض سیستم';

  @override
  String get soundToneCrystal => 'کریستال';

  @override
  String get soundToneBell => 'زنگ ملایم';

  @override
  String get soundToneChime => 'آوای زنگ';

  @override
  String get soundToneSubdued => 'آرام و کوتاه';

  @override
  String get vibrationAndHaptics => 'لرزش و بازخورد لمسی';

  @override
  String get vibrateOnAlert => 'لرزش هنگام هشدار';

  @override
  String get vibrateOnAlertSubtitle => 'احساس لرزش هنگام رسیدن هشدارها';

  @override
  String get vibrationPattern => 'الگوی لرزش';

  @override
  String get patternStandard => 'استاندارد';

  @override
  String get patternShortPulse => 'پالس کوتاه';

  @override
  String get patternDoublePulse => 'دو پالس';

  @override
  String get patternHeartbeat => 'ضربان قلب';

  @override
  String get notificationCategories => 'دسته‌بندی‌های اعلان';

  @override
  String get categoryOrders => 'به‌روزرسانی سفارش‌ها و تحویل';

  @override
  String get categoryOrdersSubtitle => 'پیشرفت ارسال، پیگیری تحویل و پیک';

  @override
  String get categoryPromos => 'تخفیف‌ها و پیشنهادات ویژه';

  @override
  String get categoryPromosSubtitle =>
      'فروش‌های ویژه، کوپن‌های تخفیف و پیشنهادهای فصلی';

  @override
  String get categorySecurity => 'هشدارهای امنیتی و حساب کاربری';

  @override
  String get categorySecuritySubtitle =>
      'تلاش‌های ورود، تغییر رمز عبور و به‌روزرسانی کلید عبور';

  @override
  String get categoryNews => 'اعلانات و اخبار پلتفرم';

  @override
  String get categoryNewsSubtitle =>
      'قابلیت‌های جدید، تغییرات قوانین و فروشگاه‌های جدید';

  @override
  String get categoryChat => 'پیام‌ها و پشتیبانی';

  @override
  String get categoryChatSubtitle =>
      'پاسخ‌های پشتیبانی مشتریان و پیام‌های مستقیم فروشندگان';

  @override
  String get quietHours => 'ساعات سکوت (مزاحم نشوید)';

  @override
  String get quietHoursSubtitle =>
      'بی‌صدا کردن هشدارها و بنرها در ساعات تعیین‌شده خواب';

  @override
  String quietHoursActiveNotice(String start, String end) {
    return 'هشدارها در فاصله بین $start و $end به صورت بی‌صدا تحویل داده می‌شوند';
  }

  @override
  String get startTime => 'زمان شروع';

  @override
  String get endTime => 'زمان پایان';

  @override
  String get resetToDefault => 'بازنشانی به حالت پیش‌فرض';

  @override
  String get resetDefaultsSuccess =>
      'تنظیمات اعلان‌ها به حالت پیش‌فرض بازگردانده شد';

  @override
  String get view => 'مشاهده';

  @override
  String get branches => 'شعبه‌ها';

  @override
  String get branchLocations => 'شعبه‌ها و آدرس‌ها';

  @override
  String get contactInformation => 'اطلاعات تماس و ارتباطات';

  @override
  String get website => 'وب‌سایت';

  @override
  String get whatsapp => 'واتس‌اپ';

  @override
  String get activeStockProducts => 'محصولات موجود در انبار';

  @override
  String get country => 'کشور';

  @override
  String originCountry(String country) {
    return 'کشور مبدا: $country';
  }

  @override
  String officialWebsite(String website) {
    return 'وب‌سایت رسمی: $website';
  }

  @override
  String get visitWebsite => 'مشاهده وب‌سایت';

  @override
  String get noProductsForBusiness =>
      'در حال حاضر محصولی برای این کسب‌وکار ثبت نشده است';

  @override
  String get noProductsForBrand =>
      'در حال حاضر محصولی برای این برند موجود نیست';

  @override
  String get branchDetails => 'مشخصات نمایندگی';

  @override
  String get viewBranch => 'مشاهده نمایندگی';

  @override
  String get callPhone => 'تماس تلفنی';

  @override
  String get chatWhatsApp => 'چت در واتس‌اپ';

  @override
  String get openInBrowser => 'باز کردن در مرورگر';

  @override
  String get browserPreview => 'پیش‌نمایش وب';

  @override
  String get copyLink => 'کاپی پیوند';

  @override
  String get linkCopied => 'پیوند در حافظه کاپی شد';

  @override
  String get phoneCopied => 'شماره تماس در حافظه کاپی شد';

  @override
  String get whatsAppCopied => 'شماره واتس‌اپ در حافظه کاپی شد';

  @override
  String get addressCopied => 'آدرس در حافظه کاپی شد';

  @override
  String get copyAddress => 'کاپی آدرس';

  @override
  String get workingHours => 'ساعات کاری';

  @override
  String get branchProducts => 'محصولات موجود در این نمایندگی';

  @override
  String get noProductsForBranch =>
      'در حال حاضر محصولی در این نمایندگی موجود نیست';

  @override
  String get openNow => 'اکنون باز است';

  @override
  String get closed => 'بسته';

  @override
  String get servicesAndAmenities => 'خدمات و امکانات';

  @override
  String get secureConnection => 'اتصال امن رمزگذاری شده ۲۵۶ بیتی';

  @override
  String get verifiedDomain => 'دامنه تایید شده رسمی';

  @override
  String get openInSystemBrowser => 'باز کردن در مرورگر سیستم';

  @override
  String get twoFactorAuthentication => 'تایید هویت دو مرحله‌ای';

  @override
  String get twoFactorSubtitle => 'محافظت از حساب با مرحله تایید اضافی';

  @override
  String get mfaSettings => 'تایید هویت چند مرحله‌ای (MFA)';

  @override
  String get twoFactorStatusActive => 'تایید هویت دو مرحله‌ای فعال است';

  @override
  String get twoFactorStatusInactive => 'تایید هویت دو مرحله‌ای فعال نیست';

  @override
  String get authenticatorApp => 'برنامه احراز هویت (TOTP)';

  @override
  String get authenticatorAppDesc =>
      'استفاده از گوگل، مایکروسافت، ۱پسورد یا اوتی';

  @override
  String get emailOtp => 'کدهای تایید ایمیل';

  @override
  String get emailOtpDesc => 'دریافت کدهای امنیتی یک‌بار مصرف از طریق ایمیل';

  @override
  String get recoveryCodes => 'کدهای بازیابی اضطراری';

  @override
  String get recoveryCodesDesc => 'کدهای پشتیبان در صورت عدم دسترسی به دستگاه';

  @override
  String get disableTwoFactor => 'غیرفعال‌سازی تایید هویت دو مرحله‌ای';

  @override
  String get changePassword => 'تغییر رمز عبور';

  @override
  String get changePasswordSubtitle =>
      'رمز عبور حساب کاربری خود را به‌روزرسانی کنید';

  @override
  String get activeDevices => 'دستگاه‌ها و نشست‌های فعال';

  @override
  String get activeDevicesSubtitle =>
      'مدیریت دستگاه‌هایی که به حساب شما وارد شده‌اند';

  @override
  String get revokeAllOtherSessions => 'خروج از تمام دستگاه‌های دیگر';

  @override
  String get accountSection => 'حساب کاربری';

  @override
  String get signInOrRegister => 'ورود / ایجاد حساب';

  @override
  String get signInOrRegisterSubtitle =>
      'برای ثبت سفارش و همگام‌سازی پروفایل وارد شوید';

  @override
  String get signOutSubtitle => 'خروج از حساب کاربری در این دستگاه';

  @override
  String get signOutConfirmTitle => 'خروج از حساب؟';

  @override
  String get signOutConfirmMessage =>
      'برای دسترسی به سفارش‌ها، پرداخت‌ها و پیام‌ها باید دوباره وارد شوید.';

  @override
  String get signedOutToast => 'از حساب خود خارج شدید.';

  @override
  String get signInRequiredToast =>
      'لطفاً برای ادامه وارد شوید یا حساب بسازید.';

  @override
  String get suggestStrongPassword => 'پیشنهاد رمز عبور قوی';

  @override
  String get strongPasswordGenerated =>
      'رمز عبور قوی ساخته شد. اجازه دهید مدیر رمز عبور آن را ذخیره کند.';

  @override
  String get ordersPageSubtitle =>
      'سفارش‌های خود را مشاهده، پرداخت یا لغو کنید و وضعیت تحویل را پیگیری نمایید';

  @override
  String get ordersTabOrders => 'سفارش‌ها';

  @override
  String get ordersTabDelivery => 'پیگیری تحویل';

  @override
  String get refreshOrders => 'به‌روزرسانی سفارش‌ها';

  @override
  String get refreshPayments => 'به‌روزرسانی پرداخت‌ها';

  @override
  String get statusPending => 'در انتظار';

  @override
  String get statusProcessing => 'در حال پردازش';

  @override
  String get statusProcessed => 'پردازش‌شده';

  @override
  String get statusShipped => 'ارسال‌شده';

  @override
  String get statusInTransit => 'در حال ارسال';

  @override
  String get statusOutForDelivery => 'در حال تحویل';

  @override
  String get statusDelivered => 'تحویل داده‌شده';

  @override
  String get statusCompleted => 'تکمیل‌شده';

  @override
  String get statusCancelled => 'لغوشده';

  @override
  String get paymentStatusPaid => 'پرداخت‌شده';

  @override
  String get paymentStatusUnpaid => 'پرداخت‌نشده';

  @override
  String get paymentStatusPending => 'در انتظار';

  @override
  String get paymentStatusPartial => 'پرداخت جزئی';

  @override
  String get paymentStatusRefunded => 'بازپرداخت‌شده';

  @override
  String get paymentStatusFailed => 'ناموفق';

  @override
  String get filterPaid => 'پرداخت‌شده';

  @override
  String get filterPending => 'در انتظار';

  @override
  String get filterPartial => 'جزئی';

  @override
  String get filterRefunded => 'بازپرداخت‌شده';

  @override
  String get filterFailed => 'ناموفق';

  @override
  String get orderNumberLabel => 'شماره سفارش';

  @override
  String get invoiceNumberLabel => 'شماره فاکتور';

  @override
  String get trackingNumberLabel => 'کد رهگیری';

  @override
  String get shipmentMethodLabel => 'روش ارسال';

  @override
  String get deliveryStateLabel => 'وضعیت تحویل';

  @override
  String get currentPositionLabel => 'موقعیت فعلی';

  @override
  String get sellerLabel => 'فروشنده';

  @override
  String get totalLabel => 'مجموع:';

  @override
  String get totalAmountLabel => 'مبلغ کل';

  @override
  String get grandTotalLabel => 'جمع کل';

  @override
  String get amountPaidLabel => 'مبلغ پرداخت‌شده';

  @override
  String get balanceDueLabel => 'مبلغ باقیمانده';

  @override
  String orderedItemsCount(int count) {
    return 'اقلام سفارش ($count)';
  }

  @override
  String get deliveryAddressLabel => 'آدرس تحویل';

  @override
  String get paymentMethodLabel => 'روش پرداخت';

  @override
  String get paymentStatusLabel => 'وضعیت پرداخت';

  @override
  String get orderStatusLabel => 'وضعیت سفارش';

  @override
  String get orderReferenceLabel => 'مرجع سفارش';

  @override
  String get businessNameLabel => 'نام فروشگاه';

  @override
  String get branchLabel => 'شعبه';

  @override
  String get purchaseDescriptionLabel => 'شرح خرید';

  @override
  String get dateTimeLabel => 'تاریخ و زمان';

  @override
  String get receiptIdLabel => 'شماره رسید';

  @override
  String get paymentsHistoryLabel => 'تاریخچه پرداخت‌ها';

  @override
  String get details => 'جزئیات';

  @override
  String get viewDetails => 'مشاهده جزئیات';

  @override
  String get closeDetails => 'بستن جزئیات';

  @override
  String get cancelOrder => 'لغو سفارش';

  @override
  String get cancelOrderTitle => 'لغو سفارش؟';

  @override
  String cancelOrderConfirmMessage(String orderNumber) {
    return 'آیا مطمئن هستید که می‌خواهید سفارش $orderNumber را لغو کنید؟ در صورتی که سفارش هنوز در حالت انتظار باشد، این عملیات آن را لغو می‌کند.';
  }

  @override
  String get confirmCancelOrder => 'بله، لغو شود';

  @override
  String get keepOrder => 'نگه‌داشتن سفارش';

  @override
  String get orderCancelledSuccess => 'سفارش با موفقیت لغو شد.';

  @override
  String get orderCancelNotAllowed => 'امکان لغو این سفارش دیگر وجود ندارد.';

  @override
  String get trackOrder => 'پیگیری سفارش';

  @override
  String get deliveryTracking => 'پیگیری تحویل';

  @override
  String get trackingTimeline => 'زمان‌بندی پیگیری';

  @override
  String get noTrackingUpdates => 'هنوز اطلاعات پیگیری ثبت نشده است.';

  @override
  String get notAssignedYet => 'هنوز اختصاص نیافته';

  @override
  String get pay => 'پرداخت';

  @override
  String get payWithHesabPay => 'پرداخت با حساب‌پی';

  @override
  String get renewAndPay => 'تمدید و پرداخت';

  @override
  String get renewLink => 'تمدید لینک';

  @override
  String get checkStatus => 'بررسی وضعیت';

  @override
  String get hesabPaySecureCheckout => 'درگاه امن حساب‌پی';

  @override
  String get paymentSessionStarted => 'در حال باز کردن صفحه پرداخت حساب‌پی...';

  @override
  String get paymentSessionFailed => 'ایجاد نشست پرداخت حساب‌پی ناموفق بود.';

  @override
  String get verifyingPayment => 'در حال تایید پرداخت با حساب‌پی...';

  @override
  String get paymentConfirmedPaid =>
      'پرداخت تایید شد! وضعیت به پرداخت‌شده تغییر یافت.';

  @override
  String get paymentStillPending => 'پرداخت هنوز در انتظار / تکمیل‌نشده است.';

  @override
  String get paymentLinkExpired =>
      'لینک پرداخت منقضی شده است (محدودیت ۳۰ دقیقه)';

  @override
  String paymentExpiresIn(String time) {
    return 'انقضا در: $time (حداکثر ۳۰ دقیقه)';
  }

  @override
  String get expiredLabel => 'منقضی‌شده';

  @override
  String get paymentReceipt => 'رسید پرداخت';

  @override
  String get closeReceipt => 'بستن رسید';

  @override
  String get totalPaidLabel => 'مجموع پرداخت‌شده';

  @override
  String get transactionsLabel => 'تراکنش‌ها';

  @override
  String get paymentsPageSubtitle =>
      'تاریخچه تراکنش‌ها، وضعیت پرداخت‌ها و رسیدهای فاکتور';

  @override
  String get loadingOrdersFromServer => 'در حال بارگذاری سفارش‌های شما...';

  @override
  String get loadingPaymentsFromServer => 'در حال بارگذاری پرداخت‌های شما...';

  @override
  String noOrdersFound(String filter) {
    return 'هیچ سفارش $filter یافت نشد';
  }

  @override
  String noPaymentsFound(String filter) {
    return 'هیچ پرداخت $filter یافت نشد';
  }

  @override
  String get pullDownToRefresh =>
      'برای تازه‌سازی به پایین بکشید یا بعداً بررسی کنید.';

  @override
  String get searchDeliveriesHint =>
      'جستجوی شماره سفارش، کد رهگیری، فروشنده...';

  @override
  String get searchPaymentsHint => 'جستجوی شماره فاکتور، سفارش، مرجع...';

  @override
  String get loadMore => 'بارگذاری بیشتر';

  @override
  String get loadingMore => 'در حال بارگذاری بیشتر...';

  @override
  String paginationSummary(int current, int last, int total) {
    return 'صفحه $current از $last (مجموع $total)';
  }

  @override
  String get pagesCustomerChatbotModeAsk => 'پرسش';

  @override
  String get pagesCustomerChatbotModeAgent => 'دستیار';

  @override
  String get pagesCustomerChatbotModeAskDescription =>
      'پرسش از اسناد یا وب (فقط خواندنی)';

  @override
  String get pagesCustomerChatbotModeAgentDescription =>
      'دستیار کامل هوش مصنوعی با جستجوی محصول';

  @override
  String get pagesCustomerChatbotAskModePlaceholder =>
      'از اسناد یا وب بپرسید (فقط خواندنی)...';

  @override
  String get pagesCustomerChatbotSourcesLabel => 'منابع';

  @override
  String get pagesCustomerChatbotDocsSource => 'اسناد';

  @override
  String get pagesCustomerChatbotWebSource => 'وب';

  @override
  String get sales15dayView => 'فروشات 15 روزه';

  @override
  String get actionsBack => 'بازگشت';

  @override
  String get actionsCancel => 'لغو';

  @override
  String get actionsClose => 'بستن';

  @override
  String get actionsConfirmDelete => 'بله، حذف کن';

  @override
  String get actionsCopy => 'کپی';

  @override
  String get actionsDelete => 'حذف';

  @override
  String get actionsEdit => 'ویرایش';

  @override
  String get actionsRemove => 'حذف';

  @override
  String get actionsResendCode => 'ارسال دوباره کد';

  @override
  String get actionsSave => 'ذخیره';

  @override
  String get actionsSaveChanges => 'ذخیره تغییرات';

  @override
  String get actionsSaving => 'در حال ذخیره...';

  @override
  String get actionsSendCode => 'ارسال کد';

  @override
  String get actionsVerify => 'تایید';

  @override
  String get actionsWarning => 'هشدار';

  @override
  String get amount => 'مقدار';

  @override
  String get commonComingSoonDays => 'روز';

  @override
  String get commonComingSoonDescription =>
      'برای یک تجربه فوق‌العاده آماده شوید!';

  @override
  String get commonComingSoonFa => 'به زودی...';

  @override
  String get commonComingSoonHours => 'ساعت';

  @override
  String get commonComingSoonMinutes => 'دقیقه';

  @override
  String get commonComingSoonSeconds => 'ثانیه';

  @override
  String get commonComingSoonTitle => 'به زودی';

  @override
  String get commonFormErrorsTitle =>
      'لطفاً پیش از ذخیره این موارد را برطرف کنید:';

  @override
  String get commonNa => 'ناموجود';

  @override
  String get commonNotification => 'اطلاع';

  @override
  String get commonUnsavedChangesConfirm => 'دور ریختن تغییرات';

  @override
  String get commonUnsavedChangesMessage =>
      'شما تغییرات ذخیره نشده دارید. از این صفحه خارج شوید و آنها را از دست بدهید؟';

  @override
  String get commonUnsavedChangesTitle => 'تغییرات ذخیره نشده دور ریخته شود؟';

  @override
  String get componentsCartConfirmAddToCartCancelButton => 'لغو';

  @override
  String get componentsCartConfirmAddToCartConfirmButton => 'تایید';

  @override
  String get componentsCartConfirmAddToCartMessage =>
      'آیا مطمئن هستید که می خواهید این محصول را به سبد خرید خود اضافه کنید؟';

  @override
  String get componentsCartConfirmAddToCartTitle => 'تایید افزودن به سبد خرید';

  @override
  String get componentsFeaturedSliderAriaLabel => 'تبلیغات ویژه';

  @override
  String componentsFeaturedSliderDotLabel(String index) {
    return 'نمایش تبلیغ $index';
  }

  @override
  String get componentsFeaturedSliderViewProduct => 'مشاهده محصول';

  @override
  String get componentsIdentityCardVerifiedBadgeLabel => 'تجارت تایید شده';

  @override
  String get componentsIdentityCardVerifiedModalCloseButton => 'بستن';

  @override
  String componentsIdentityCardVerifiedModalMessage(String date) {
    return 'این تجارت از تاریخ $date تایید شده است.';
  }

  @override
  String get componentsIdentityCardVerifiedModalTitle => 'تجارت تایید شده';

  @override
  String get componentsIdentityCardVerifiedModalUnknownDate => 'تاریخ نامشخص';

  @override
  String get componentsMediaImageChange => 'تغییر';

  @override
  String get componentsMediaImageRemove => 'حذف تصویر';

  @override
  String get componentsMediaImageRemoveConfirmButton => 'حذف';

  @override
  String get componentsMediaImageRemoveConfirmMessage =>
      'با این کار تصویر فعلی حذف می‌شود.';

  @override
  String get componentsMediaImageRemoveConfirmTitle => 'حذف تصویر؟';

  @override
  String get componentsMediaImageSaveFailed =>
      'ذخیره ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get componentsMediaImageUploadFailed =>
      'آپلود ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get componentsMediaImageUploading => 'در حال آپلود...';

  @override
  String get componentsNotificationsAdded => 'اضافه شد';

  @override
  String get componentsNotificationsDelete => 'حذف';

  @override
  String get componentsNotificationsDeleteAllRead =>
      'حذف همه اعلان‌های خوانده‌شده';

  @override
  String get componentsNotificationsDeleted => 'حذف شد';

  @override
  String get componentsNotificationsEmpty => 'پیام ندارید';

  @override
  String get componentsNotificationsLoading => 'در حال بارگذاری...';

  @override
  String get componentsNotificationsLoadingMore =>
      'در حال بارگذاری موارد بیشتر...';

  @override
  String get componentsNotificationsMarkAllRead => 'همه را خوانده علامت بزن';

  @override
  String get componentsNotificationsNotifications => 'اطلاعیه‌ها';

  @override
  String get componentsNotificationsReturned => 'مسترد شد';

  @override
  String get componentsNotificationsSectionsOrder => 'سفارش';

  @override
  String componentsNotificationsTypesOrderCreatedBody(
    String fromBranch,
    String amount,
    String currencyCode,
  ) {
    return 'از $fromBranch حدود $amount $currencyCode';
  }

  @override
  String get componentsNotificationsTypesOrderCreatedTitle => 'سفارش جدید';

  @override
  String get componentsNotificationsUpdating => 'در حال بروزرسانی...';

  @override
  String get componentsPhotoBrowseAuthRequired =>
      'لازمه لاگین است. لطفاً وارد شوید.';

  @override
  String get componentsPhotoBrowseDelete => 'حذف';

  @override
  String get componentsPhotoBrowseDragAndDrop => 'بکشید و رها کنید';

  @override
  String get componentsPhotoBrowseFileTypes => 'PNG, JPG, GIF تا 200KB / عکس';

  @override
  String get componentsPhotoBrowseOrBrowse => 'یا مرور کنید';

  @override
  String get componentsPhotoBrowsePermissionDenied =>
      'شما اجازه تغییر این تصویر را ندارید.';

  @override
  String get componentsPhotoBrowseSessionExpired =>
      'نشست منقضی شده است. صفحه تازه می‌شود...';

  @override
  String get componentsPhotoBrowseToUpload => 'برای آپلود';

  @override
  String get componentsPhotoBrowseUnsupportedFileType =>
      'نوع فایل آپلود شده پشتیبانی نمی شود.';

  @override
  String get componentsPhotoBrowseUploadFailed => 'آپلود ناکام ماند';

  @override
  String get componentsPhotoBrowseUploading => 'در حال آپلود...';

  @override
  String get componentsShareCopied => 'پیوند کپی شد';

  @override
  String get componentsShareCopyLink => 'این پیوند را کپی کنید';

  @override
  String get componentsShareLabel => 'اشتراک‌گذاری';

  @override
  String get componentsSidebarHide => 'پنهان';

  @override
  String get componentsTabsMore => 'بیشتر';

  @override
  String get customerAboutAboutPlatform =>
      'اینجا پلتفرم تجارت الکترونیک پیشرفته است که به منظور رفع نیازهای تجاری تاجران و مشتریان در سراسر افغانستان طراحی شده است. این وبسایت با ارائه امکانات گسترده و کاربرپسند، فرآیند خرید و فروش کالاها را برای فروشگاه ها و تاجران آسان تر و سریع تر می کند. با استفاده از این پلتفرم، تاجران می توانند محصولات خود را به صورت آنلاین به نمایش بگذارند، با مشتریان در ارتباط باشند و تراکنش های امن و مطمئن انجام دهند. این وبسایت گامی مهم در جهت توسعه تجارت الکترونیک در افغانستان است و به رشد اقتصادی کشور کمک شایانی خواهد کرد. همچنین، این پلتفرم با توجه به نیازهای خاص بازار افغانستان طراحی شده.';

  @override
  String get customerAboutBackToSales => 'Back to Sales';

  @override
  String get customerAboutDownloadAppDownloadOn => 'دانلود کنید از';

  @override
  String get customerAboutDownloadAppGetOn => 'بدست بیاورید از';

  @override
  String get customerAboutDownloadAppUseAnywhere => 'همه جا استفاده کنید';

  @override
  String get customerAboutDownloadAppUseAnywhereNote =>
      'با سهولت کامل از اپلیکیشن لایتناهی در موبایل استفاده کنید.';

  @override
  String get customerAboutEmailDescription =>
      'برای دسترسی به آخرین اخبار، به روزترین اطلاعات، و جدیدترین تحولات در حوزه های مختلف، می توانید اشتراک کنید.';

  @override
  String get customerAboutEmailTitle => 'اشتراک کنید';

  @override
  String get customerAboutPrivacyNote =>
      'برای دانستن بیشتر در مورد معلومات شما. لطفا سیاست حفظ حریم را ';

  @override
  String get customerAboutRead => 'مطالعه کنید';

  @override
  String get customerAboutSubscribe => 'اشتراک';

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
      'با ایجاد یک محیط تجاری امن و کارآمد، فرصت های جدیدی برای تاجران و فروشندگان سراسر کشور فراهم شود و دسترسی به بازارهای بزرگ تر را تسهیل بخشیم. با این وبسایت، تجارت در افغانستان وارد مرحله جدیدی می شود که در آن سرعت، امنیت و سهولت در اولویت قرار دارد.';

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
  String get customerAboutWhatIs => 'چیست؟';

  @override
  String get customerAboutWhyCreated => 'چرا ساخته شد؟';

  @override
  String get customerComingSoon => 'به زودی...';

  @override
  String get customerContactDescription =>
      'صفحه تماس ما به عنوان پلی میان کاربران، فروشندگان و تیم پشتیبانی طراحی شده تا ارتباطات را ساده تر و مؤثرتر کند. از طریق این صفحه می توانید سوالات، پیشنهادات یا مشکلات خود را با ما در میان بگذارید. ما همواره آماده ایم تا به نیازهای شما پاسخ دهیم و تجربه ی بهتری برای شما فراهم کنیم. این صفحه بخشی از تعهد ما به شفافیت و بهبود تجارت الکترونیک در افغانستان است. برای هر سوال یا پیشنهاد، تیم پشتیبانی ما آماده ی همکاری است.';

  @override
  String get customerContactFormDescription =>
      'برای تماس با تیم پشتیبانی این فورم را پر کنید';

  @override
  String get customerContactWhy => 'چرا؟';

  @override
  String get customerGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get customerProfile => 'پروفایل شما';

  @override
  String get customerSearchPlaceholder => 'جستوجو کنید';

  @override
  String get customerWelcome => 'خوش آمدید، مشتری!';

  @override
  String get customerList => 'مشتریان';

  @override
  String get customerNavAbout => 'درباره ما';

  @override
  String get customerNavBackToTop => 'بازگشت به بالا';

  @override
  String get customerNavContact => 'ارتباط با ما';

  @override
  String get customerNavDiscover => 'جستوجو کنید';

  @override
  String get customerNavGoToBusiness => 'رفتن به تجارت';

  @override
  String get customerNavGoToCart => 'رفتن به سبد خرید';

  @override
  String get customerNavGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get customerNavHome => 'خانه';

  @override
  String get customerNavLanguage => 'زبان';

  @override
  String get customerNavLogin => 'ورود';

  @override
  String get customerNavMarketplace => 'بازار';

  @override
  String get customerNavProducts => 'محصولات';

  @override
  String get dailyActivity => 'فعالیت های روزانه';

  @override
  String get dailySales => 'فروشات روزانه';

  @override
  String get dailySalesViews => 'Daily Sales views';

  @override
  String get dailyView => 'مشاهده های روزانه';

  @override
  String get description =>
      'یک دنیای محصولات قابل تنظیم را با طراحی های زیبا و تجربه کاربری آسان استفاده کنید، که برای بهبود خرید شما طراحی شده است.';

  @override
  String get footerCompanyAbout => 'درباره ما';

  @override
  String get footerCompanyCompany => 'شرکت';

  @override
  String get footerCompanyJobs => 'فرصت‌های شغلی';

  @override
  String get footerCompanyJoinB2b => 'به عنوان تامین‌کننده بپیوندید';

  @override
  String get footerCompanyJoinStore => 'به عنوان فروشگاه بپیوندید';

  @override
  String get footerCopyright => '© 2026 ';

  @override
  String get footerHelpContact => 'تماس با ما';

  @override
  String get footerHelpDari => 'دری';

  @override
  String get footerHelpFaqs => 'سوالات متداول';

  @override
  String get footerHelpHelp => 'حل مشکلات';

  @override
  String get footerHelpLiveChat => 'چت زنده';

  @override
  String get footerLanguagesDari => 'دری';

  @override
  String get footerLanguagesEnglish => 'انگلیسی';

  @override
  String get footerLanguagesLanguages => 'زبان‌ها';

  @override
  String get footerLanguagesPashto => 'پشتو';

  @override
  String get footerLegalAccessibility => 'دسترسی‌پذیری';

  @override
  String get footerLegalLegal => 'قانونی';

  @override
  String get footerLegalPrivacy => 'سیاست حفظ حریم خصوصی';

  @override
  String get footerLegalReturns => 'سیاست بازگشت کالا';

  @override
  String get footerLegalTerms => 'شرایط استفاده از خدمات';

  @override
  String get footerServicesCompanyReview => 'بررسی شرکت';

  @override
  String get footerServicesECommerce => 'تجارت الکترونیکی';

  @override
  String get footerServicesOptimisations => 'سیاست بازگشت';

  @override
  String get footerServicesServices => 'خدمات';

  @override
  String get formCompany => 'شرکت';

  @override
  String get formEmail => 'ایمیل';

  @override
  String get formErrPhoneRequired =>
      'لطفا شماره تماس را درست و کامل وارید کنید!';

  @override
  String get formErrRequired => 'لازمی است!';

  @override
  String get formFirstname => 'اسم';

  @override
  String get formLastname => 'تخلص';

  @override
  String get formMessage => 'پیام';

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
  String get formPhone => 'شماره تماس';

  @override
  String get formPrivacyNote =>
      'برای دانستن بیشتر در مورد حریم معلومات تان، لطفاً سیاست حفظ حریم ما را ';

  @override
  String get formRead => 'مطالعه کنید';

  @override
  String get formSend => 'ارسال';

  @override
  String get generalFinalTotal => 'مجموع نهایی';

  @override
  String get generalLoadingMore => 'در حال بارگذاری موارد بیشتر...';

  @override
  String get generalTotal => 'مجموع';

  @override
  String get inventoryList => 'گدام';

  @override
  String get layatanahi => 'لایتناهی';

  @override
  String get monthlyActivity => 'فعالیت 30 روزه مشتری ها';

  @override
  String get pagesAuth2faChallengeAppDesc =>
      'لطفاً کد تایید ۶ رقمی را از اپلیکیشن احراز هویت خود وارد کنید.';

  @override
  String get pagesAuth2faChallengeCodeLabel => 'کد تایید';

  @override
  String get pagesAuth2faChallengeEmailDesc =>
      'لطفاً کد تایید ۶ رقمی فرستاده شده به ایمیل خود را وارد کنید.';

  @override
  String get pagesAuth2faChallengeRecoveryCodeLabel => 'کد بازیابی';

  @override
  String get pagesAuth2faChallengeRecoveryDesc =>
      'لطفاً یکی از کدهای بازیابی اضطراری خود را وارد کنید.';

  @override
  String get pagesAuth2faChallengeSelectMethod => 'انتخاب روش';

  @override
  String get pagesAuth2faChallengeTitle => 'تأیید هویت دو مرحله‌ای';

  @override
  String get pagesAuth2faChallengeTrustDevice =>
      'این دستگاه را برای ۳۰ روز به خاطر بسپار';

  @override
  String get pagesAuth2faChallengeUseAuthCode => 'استفاده از کد تایید';

  @override
  String get pagesAuth2faChallengeUseRecoveryCode => 'استفاده از کد بازیابی';

  @override
  String get pagesAuthFieldsConfirmPassword => 'تایید رمز عبور';

  @override
  String get pagesAuthFieldsEmail => 'ایمیل';

  @override
  String get pagesAuthFieldsPassword => 'رمز عبور';

  @override
  String get pagesAuthForgotPasswordBackToLogin => 'بازگشت به ورود';

  @override
  String get pagesAuthForgotPasswordEmailHelp => 'ایمیل حساب خود را وارد کنید.';

  @override
  String get pagesAuthForgotPasswordInstructions =>
      'رمز خود را فراموش کرده‌اید؟ ایمیل خود را وارد کنید تا لینک بازنشانی برایتان ارسال شود.';

  @override
  String get pagesAuthForgotPasswordSendLink => 'ارسال لینک بازنشانی رمز';

  @override
  String get pagesAuthForgotPasswordTitle => 'رمز فراموش شده؟';

  @override
  String get pagesAuthJoinUsToday => 'امروز به ما بپیوندید';

  @override
  String get pagesAuthLayoutBackToHome => 'برگشت به خانه';

  @override
  String get pagesAuthLoginAccountDeactivated =>
      'حساب شما غیرفعال شده است. با پشتیبانی تماس بگیرید.';

  @override
  String get pagesAuthLoginEmailHelp => 'ایمیل مرتبط با حساب خود را وارد کنید.';

  @override
  String get pagesAuthLoginFacebook => 'فیسبوک';

  @override
  String get pagesAuthLoginGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get pagesAuthLoginGoogle => 'گوگل';

  @override
  String get pagesAuthLoginInvalidCredentials => 'اطلاعات وارد شده نادرست است!';

  @override
  String get pagesAuthLoginNotMember => 'هنوز عضو نیستید؟';

  @override
  String get pagesAuthLoginPasskey => 'ادامه با کلید عبور';

  @override
  String get pagesAuthLoginPasskeyInvalid =>
      'کلید عبور ارائه شده شناسایی نشد یا نامعتبر است.';

  @override
  String get pagesAuthLoginPasswordHelp =>
      'رمز عبور خود را برای ادامه وارد کنید.';

  @override
  String get pagesAuthLoginProcessing => 'در حال ورود...';

  @override
  String get pagesAuthLoginSubmit => 'ورود';

  @override
  String get pagesAuthLoginSuccess => 'شما کارمند هستید';

  @override
  String get pagesAuthLoginTitle => 'ورود';

  @override
  String get pagesAuthLoginWelcomeBack => 'خوش آمدید! برای ادامه وارد شوید.';

  @override
  String get pagesAuthLoginWrongCredentials => 'اطلاعات وارد شده نادرست است.';

  @override
  String get pagesAuthLogout => 'خروج';

  @override
  String get pagesAuthOr => 'یا';

  @override
  String get pagesAuthRateLimit =>
      'تلاش‌ها بیش از حد مجاز شده است. لطفاً پس از ۱۰ دقیقه دوباره تلاش کنید.';

  @override
  String get pagesAuthRegisterAlreadyRegistered => 'حساب دارید؟';

  @override
  String get pagesAuthRegisterEmailHelp => 'یک ایمیل معتبر وارد کنید.';

  @override
  String get pagesAuthRegisterFirstNameHelp => 'نام خود را وارد کنید.';

  @override
  String get pagesAuthRegisterLastNameHelp => 'تخلص خود را وارد کنید.';

  @override
  String get pagesAuthRegisterNameHelp =>
      'نام واقعی خود را همان‌طور که در اسناد رسمی است وارد کنید.';

  @override
  String get pagesAuthRegisterPasswordConfirmationHelp =>
      'رمز عبور را دوباره وارد کنید تا تایید شود.';

  @override
  String get pagesAuthRegisterPasswordHelp =>
      'از یک رمز عبور قوی با حداقل ۸ کاراکتر استفاده کنید.';

  @override
  String get pagesAuthRegisterProcessing => 'در حال ایجاد حساب...';

  @override
  String get pagesAuthRegisterSubmit => 'ایجاد حساب';

  @override
  String get pagesAuthRegisterTitle => 'ایجاد حساب';

  @override
  String get pagesAuthRegisterWelcome => 'برای شروع، حساب خود را بسازید.';

  @override
  String get pagesAuthRememberMe => 'مرا به خاطر بسپار';

  @override
  String get pagesAuthResetPasswordEmailHelp =>
      'لطفا ایمیل حساب خود را وارد کنید.';

  @override
  String get pagesAuthResetPasswordPasswordHelp =>
      'حداقل ۸ کاراکتر با یک حرف بزرگ و یک عدد استفاده کنید.';

  @override
  String get pagesAuthResetPasswordProcessing => 'در حال بازنشانی...';

  @override
  String get pagesAuthResetPasswordSubmit => 'بازنشانی رمز عبور';

  @override
  String get pagesAuthResetPasswordSubtitle =>
      'یک رمز عبور جدید برای حساب خود تعیین کنید.';

  @override
  String get pagesAuthResetPasswordTitle => 'بازنشانی رمز عبور';

  @override
  String get pagesAuthSuccess => 'شما کارمند هستید';

  @override
  String get pagesAuthVerifyEmailInstructions =>
      'لطفاً ایمیل خود را با کلیک روی لینکی که همین حالا برای شما فرستادیم تایید کنید. اگر ایمیل را دریافت نکرده‌اید، با خوشحالی یکی دیگر می‌فرستیم.';

  @override
  String get pagesAuthVerifyEmailLogoutButton => 'خروج';

  @override
  String get pagesAuthVerifyEmailResendButton => 'ارسال دوباره ایمیل تایید';

  @override
  String get pagesAuthVerifyEmailTitle => 'تایید ایمیل';

  @override
  String get pagesAuthVerifyEmailVerificationLinkSent =>
      'یک لینک تایید جدید به آدرس ایمیل شما ارسال شد.';

  @override
  String get pagesCustomerAbout => 'درباره ما';

  @override
  String get pagesCustomerChatbotAiWorking => 'هوش مصنوعی در حال کار است';

  @override
  String get pagesCustomerChatbotAskPlaceholder =>
      'درباره محصولات، برندها یا خدمات بپرسید...';

  @override
  String get pagesCustomerChatbotAssistantName => 'دستیار خرید لایتناهی';

  @override
  String get pagesCustomerChatbotClearHistoryButton => 'پاک کردن تاریخچه گفتگو';

  @override
  String get pagesCustomerChatbotClearHistoryConfirm =>
      'آیا مطمئن هستید که می‌خواهید تمام تاریخچه چت را پاک کنید؟';

  @override
  String get pagesCustomerChatbotCloseHistory => 'بستن';

  @override
  String get pagesCustomerChatbotGenericError =>
      'مشکلی پیش آمد. لطفاً بعداً دوباره امتحان کنید.';

  @override
  String get pagesCustomerChatbotGreeting =>
      'سلام! من دستیار خرید لایتناهی هستم. امروز چگونه می‌توانم به شما کمک کنم؟';

  @override
  String get pagesCustomerChatbotGuest => 'مهمان';

  @override
  String get pagesCustomerChatbotHistory => 'تاریخچه';

  @override
  String get pagesCustomerChatbotHistoryEarlier => 'پیشتر';

  @override
  String get pagesCustomerChatbotHistoryPinned => 'سنجاق‌شده';

  @override
  String get pagesCustomerChatbotHistoryToday => 'امروز';

  @override
  String get pagesCustomerChatbotHistoryYesterday => 'دیروز';

  @override
  String get pagesCustomerChatbotKeyboardHint =>
      'Enter برای ارسال · Shift+Enter برای خط جدید';

  @override
  String get pagesCustomerChatbotListening => 'در حال شنیدن...';

  @override
  String get pagesCustomerChatbotLiveActive => 'صدای زنده فعال است';

  @override
  String get pagesCustomerChatbotLiveConnecting =>
      'در حال وصل شدن صدای زنده...';

  @override
  String get pagesCustomerChatbotLiveError => 'صدای زنده در دسترس نیست.';

  @override
  String get pagesCustomerChatbotLiveLeave => 'خروج از صدای زنده';

  @override
  String get pagesCustomerChatbotLiveListening => 'در حال گوش دادن به شما...';

  @override
  String get pagesCustomerChatbotLiveMode => 'صدای زنده';

  @override
  String get pagesCustomerChatbotLiveSpeaking => 'در حال صحبت کردن...';

  @override
  String get pagesCustomerChatbotLiveStarted => 'صدای زنده شروع شد';

  @override
  String get pagesCustomerChatbotLiveUnsupported =>
      'این مرورگر از صدای زنده پشتیبانی نمی‌کند.';

  @override
  String get pagesCustomerChatbotMessageCopied => 'پیام در حافظه کپی شد';

  @override
  String get pagesCustomerChatbotMicError =>
      'دسترسی به میکروفون امکان‌پذیر نیست';

  @override
  String get pagesCustomerChatbotMoveToEnd => 'انتقال به انتها';

  @override
  String get pagesCustomerChatbotMoveToStart => 'انتقال به ابتدا';

  @override
  String get pagesCustomerChatbotNewChat => 'چت جدید';

  @override
  String get pagesCustomerChatbotNoHistory => 'هیچ تاریخچه گفتگویی وجود ندارد';

  @override
  String get pagesCustomerChatbotNoSearchResults => 'گفتگویی یافت نشد';

  @override
  String get pagesCustomerChatbotOnlineStatus => 'آنلاین و آماده کمک';

  @override
  String get pagesCustomerChatbotPinChat => 'سنجاق کردن';

  @override
  String get pagesCustomerChatbotProcessError =>
      'متأسفم، در پردازش آن مشکلی پیش آمد.';

  @override
  String get pagesCustomerChatbotQuickBrowseBrands =>
      'برندهای محبوب را نمایش دهید';

  @override
  String get pagesCustomerChatbotQuickCheckPrice =>
      'آخرین موبایل چقدر قیمت دارد؟';

  @override
  String get pagesCustomerChatbotQuickFindBusiness => 'نزدیک‌ترین شعبه کجاست؟';

  @override
  String get pagesCustomerChatbotQuickSearchProduct => 'یک محصول پیدا کنید';

  @override
  String get pagesCustomerChatbotRecentChats => 'چت‌های اخیر';

  @override
  String get pagesCustomerChatbotRenameChat => 'تغییر نام';

  @override
  String get pagesCustomerChatbotScrollToBottom => 'رفتن به پایین';

  @override
  String get pagesCustomerChatbotSearchHistory => 'جستجو...';

  @override
  String get pagesCustomerChatbotSearchingProducts =>
      'در حال جستجوی محصولات...';

  @override
  String get pagesCustomerChatbotSeeAllOnDiscover => 'مشاهده همه نتایج';

  @override
  String get pagesCustomerChatbotSendMessage => 'ارسال';

  @override
  String get pagesCustomerChatbotStartVoice => 'شروع فرمان صوتی';

  @override
  String get pagesCustomerChatbotStopRecording => 'توقف ضبط';

  @override
  String get pagesCustomerChatbotSuggestedFollowups => 'پیشنهادها';

  @override
  String get pagesCustomerChatbotThinking => 'در حال فکر کردن...';

  @override
  String get pagesCustomerChatbotUnpinChat => 'برداشتن سنجاق';

  @override
  String get pagesCustomerChatbotUntitledChat => 'چت بدون عنوان';

  @override
  String get pagesCustomerChatbotVoiceMessage => 'پیام صوتی';

  @override
  String get pagesCustomerChatbotWelcomeSubtitle =>
      'درباره یک محصول، برند، کتگوری یا شعبه هر کسب‌وکار در Layatanahi بپرسید.';

  @override
  String get pagesCustomerChatbotWelcomeTitle =>
      'محصولات، برندها و فروشگاه‌ها را پیدا کنید';

  @override
  String get pagesCustomerCompanyJoinAdminDeptNotConfigured =>
      'دیپارتمنت مدیریت تنظیم نشده است.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployee =>
      'شما قبلاً به عنوان کارمند ثبت‌نام شده‌اید و نمی‌توانید درخواست جدیدی برای پیوستن به فروشگاه ارسال کنید.';

  @override
  String get pagesCustomerCompanyJoinAlreadyEmployeeStore =>
      'شما قبلاً در یک شعبه دیگر کارمند هستید و نمی‌توانید این درخواست را ثبت کنید.';

  @override
  String get pagesCustomerCompanyJoinBranchNotFound =>
      'شعبه برای این درخواست یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationLangRequired =>
      'زبان ترجمه شعبه الزامی است.';

  @override
  String get pagesCustomerCompanyJoinBranchTranslationNotFound =>
      'ترجمه شعبه یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBranchUsernameTaken =>
      'نام کاربری شعبه قبلاً گرفته شده است.';

  @override
  String get pagesCustomerCompanyJoinBusinessNotFound =>
      'فروشگاه برای این درخواست یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationLangRequired =>
      'زبان ترجمه فروشگاه الزامی است.';

  @override
  String get pagesCustomerCompanyJoinBusinessTranslationNotFound =>
      'ترجمه فروشگاه یافت نشد.';

  @override
  String get pagesCustomerCompanyJoinCompleted => 'تکمیل شد';

  @override
  String get pagesCustomerCompanyJoinErrorMessage =>
      'هنگام ثبت درخواست شما مشکلی پیش آمد. لطفاً دوباره تلاش کنید یا با پشتیبانی تماس بگیرید.';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplier =>
      'معلومات کسب و کار و شعبه اصلی یکسان هستند';

  @override
  String get pagesCustomerCompanyJoinJoinAsSupplierDesc =>
      'اگر معلومات کسب و کار و شعبه اصلی شما یکسان است، این گزینه را علامت بزنید. ما به طور خودکار شعبه اصلی را با استفاده از جزئیات کسب و کار شما ایجاد می‌کنیم تا نیازی به پر کردن آن‌ها نباشد.';

  @override
  String get pagesCustomerCompanyJoinNoEmployeeManager =>
      'هیچ کارمندی برای تعیین به عنوان مدیر موقت شعبه وجود ندارد.';

  @override
  String get pagesCustomerCompanyJoinPhoneNumber => 'شماره تماس';

  @override
  String get pagesCustomerCompanyJoinSectionUpdatedSuccess =>
      'بخش با موفقیت بروزرسانی شد.';

  @override
  String get pagesCustomerCompanyJoinStep => 'مرحله';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetails => 'جزئیات شعبه';

  @override
  String get pagesCustomerCompanyJoinStepsBranchDetailsDesc =>
      'مشخصات شعبه اصلی خود را تنظیم کنید';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslations => 'ترجمه شعبه';

  @override
  String get pagesCustomerCompanyJoinStepsBranchTranslationsDesc =>
      'افزودن ترجمه برای شعبه اصلی';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetails => 'جزئیات کسب و کار';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessDetailsDesc =>
      'مشخصات و معلومات کسب و کار خود را وارد کنید';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslations =>
      'ترجمه کسب و کار';

  @override
  String get pagesCustomerCompanyJoinStepsBusinessTranslationsDesc =>
      'افزودن ترجمه برای زبان‌های مختلف';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmit => 'بررسی و ارسال';

  @override
  String get pagesCustomerCompanyJoinStepsReviewSubmitDesc =>
      'شرایط را بپذیرید و درخواست خود را ارسال کنید';

  @override
  String get pagesCustomerCompanyJoinSuccessMessage =>
      'درخواست پیوستن فروشگاه شما ثبت شد و منتظر بررسی پشتیبانی است. لطفاً بعداً برای بررسی وضعیت دوباره وارد شوید.';

  @override
  String get pagesCustomerContact => 'ارتباط با ما';

  @override
  String get pagesCustomerDiscoverBranchListPageTitle => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchListResourceName => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewBrowseBranches => 'مشاهده شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsAmount => 'مقدار';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCategory => 'دسته';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsCustomer => 'مشتری';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsDate => 'تاریخ';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsInvoiceNumber =>
      'نمبر انوایس';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsRef => 'مرجع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsSource => 'منبع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsStatus => 'وضعیت';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsTotal => 'مجموع';

  @override
  String get pagesCustomerDiscoverBranchViewColumnsType => 'نوع';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsAddress => 'آدرس';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsBranchCode => 'کد شعبه';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsCity => 'شهر';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsPhone => 'تلیفون';

  @override
  String get pagesCustomerDiscoverBranchViewFieldsWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBranchViewIncomingPayments =>
      'پرداخت‌های ورودی';

  @override
  String get pagesCustomerDiscoverBranchViewNoIncomingTransactions =>
      'هیچ تراکنش ورودی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoOutgoingTransactions =>
      'هیچ تراکنش خروجی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoPurchases => 'هیچ خریدی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNoSales => 'هیچ فروشی پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundMessage =>
      'ببخشید، این شعبه فعلاً در دسترس نیست.';

  @override
  String get pagesCustomerDiscoverBranchViewNotFoundTitle => 'شعبه پیدا نشد';

  @override
  String get pagesCustomerDiscoverBranchViewOutgoingPayments =>
      'پرداخت‌های خروجی';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsCall => 'تماس';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBranchViewProfileActionsWhatsapp => 'واتساپ';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessProvidedBy =>
      'ارائه شده توسط';

  @override
  String get pagesCustomerDiscoverBranchViewProfileParentBusinessViewProfile =>
      'مشاهده پروفایل فروشگاه';

  @override
  String get pagesCustomerDiscoverBranchViewTabsIntro => 'معرفی';

  @override
  String get pagesCustomerDiscoverBranchViewTabsPurchases => 'خریدها';

  @override
  String get pagesCustomerDiscoverBranchViewTabsSales => 'فروش‌ها';

  @override
  String get pagesCustomerDiscoverBranchViewTabsTransactions => 'تراکنش‌ها';

  @override
  String get pagesCustomerDiscoverBrandListCountry => 'کشور';

  @override
  String get pagesCustomerDiscoverBrandListLoadingMore =>
      'در حال بارگذاری برندهای بیشتر...';

  @override
  String get pagesCustomerDiscoverBrandListPageTitle => 'برندها';

  @override
  String get pagesCustomerDiscoverBrandListViewProducts => 'دیدن محصولات';

  @override
  String get pagesCustomerDiscoverBrandListWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessListBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessListBranchesError =>
      'بارگذاری شعبه‌ها ناموفق بود.';

  @override
  String get pagesCustomerDiscoverBusinessListEmployee => 'کارمند';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingBranches =>
      'در حال بارگذاری شعبه‌ها...';

  @override
  String get pagesCustomerDiscoverBusinessListLoadingMore =>
      'در حال بارگذاری کسب‌وکارهای بیشتر...';

  @override
  String get pagesCustomerDiscoverBusinessListNoBranches =>
      'شعبه‌ای ثبت نشده است.';

  @override
  String get pagesCustomerDiscoverBusinessListNoBusinesses =>
      'هیچ کسب‌وکاری یافت نشد.';

  @override
  String get pagesCustomerDiscoverBusinessListPageTitle => 'کسب‌وکارها';

  @override
  String get pagesCustomerDiscoverBusinessListRetry => 'تلاش دوباره';

  @override
  String get pagesCustomerDiscoverBusinessListVerified => 'شرکت تاییدشده';

  @override
  String get pagesCustomerDiscoverBusinessListViewAllBranches =>
      'مشاهده همه شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessListYourBusiness => 'فروشگاه شما';

  @override
  String get pagesCustomerDiscoverBusinessViewContactCity => 'شهر';

  @override
  String get pagesCustomerDiscoverBusinessViewContactDistrict => 'ناحیه';

  @override
  String get pagesCustomerDiscoverBusinessViewContactEmailAddress =>
      'آدرس ایمیل';

  @override
  String get pagesCustomerDiscoverBusinessViewContactHome => 'خانه';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLiveContact => 'تماس زنده';

  @override
  String get pagesCustomerDiscoverBusinessViewContactLocation => 'موقعیت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhoneNumber =>
      'نمبر تلیفون';

  @override
  String get pagesCustomerDiscoverBusinessViewContactPhysicalAddress =>
      'آدرس فزیکی';

  @override
  String get pagesCustomerDiscoverBusinessViewContactProvince => 'ولایت';

  @override
  String get pagesCustomerDiscoverBusinessViewContactWebsite => 'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsAboutUs => 'درباره ما';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessFullName =>
      'نام کامل فروشگاه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsBusinessName =>
      'نام فروشگاه';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsMission => 'ماموریت';

  @override
  String get pagesCustomerDiscoverBusinessViewFieldsStartDate => 'تاریخ شروع';

  @override
  String get pagesCustomerDiscoverBusinessViewMissionText =>
      'ماموریت ما ارائه محصولات/خدمات عالی است که برای زندگی مشتریان ارزش واقعی ایجاد کند. ما با صداقت رشد می‌کنیم، نوآوری را می‌پذیریم و به کیفیت و رضایت مشتری متعهد می‌مانیم.';

  @override
  String get pagesCustomerDiscoverBusinessViewNoProducts =>
      'هیچ محصولی موجود نیست.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsCall => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsEmail => 'ایمیل';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewAllProducts =>
      'مشاهده همه محصولات';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsViewBranch =>
      'مشاهده شعبه';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWebsite =>
      'وب‌سایت';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileActionsWhatsapp =>
      'واتساپ';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsAbout => 'درباره';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsBranches =>
      'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsContact => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileHeadingsQuickActions =>
      'ارتباط با ما';

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusBranchesCount(
    String count,
  ) {
    return '$count شعبه';
  }

  @override
  String pagesCustomerDiscoverBusinessViewProfileStatusMemberSince(
    String date,
  ) {
    return 'عضو از $date';
  }

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoBranches =>
      'هنوز شعبه‌ای ثبت نشده است.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusNoDescription =>
      'این کسب‌وکار هنوز توضیحاتی اضافه نکرده است.';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusUnverified =>
      'تایید نشده';

  @override
  String get pagesCustomerDiscoverBusinessViewProfileStatusVerified =>
      'کسب‌وکار تاییدشده';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsContact => 'تماس';

  @override
  String get pagesCustomerDiscoverBusinessViewTabsIntro => 'معرفی';

  @override
  String get pagesCustomerDiscoverBusinessViewUnnamedBranch => 'شعبه بدون نام';

  @override
  String get pagesCustomerDiscoverFallbacksBranch => 'شعبه';

  @override
  String get pagesCustomerDiscoverFallbacksNoAddress => 'آدرسی موجود نیست';

  @override
  String get pagesCustomerDiscoverPageTitle => 'کشف';

  @override
  String pagesCustomerDiscoverProductBrandProductsCount(String count) {
    return '$count محصول از این برند';
  }

  @override
  String get pagesCustomerDiscoverProductBrandRemove => 'حذف فیلتر برند';

  @override
  String get pagesCustomerDiscoverProductBrandViewWebsite => 'مشاهده وب‌سایت';

  @override
  String get pagesCustomerDiscoverProductFiltersApply => 'اعمال فیلترها';

  @override
  String get pagesCustomerDiscoverProductFiltersApplying => 'در حال اعمال...';

  @override
  String get pagesCustomerDiscoverProductFiltersClear => 'پاک‌کردن فیلترها';

  @override
  String get pagesCustomerDiscoverProductFiltersInStockOnly =>
      'فقط موجود در انبار';

  @override
  String get pagesCustomerDiscoverProductFiltersNewest => 'جدیدترین';

  @override
  String get pagesCustomerDiscoverProductFiltersPrice => 'قیمت';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceHighLow =>
      'قیمت: از زیاد به کم';

  @override
  String get pagesCustomerDiscoverProductFiltersPriceLowHigh =>
      'قیمت: از کم به زیاد';

  @override
  String get pagesCustomerDiscoverProductFiltersRelevance => 'مرتبط‌ترین';

  @override
  String pagesCustomerDiscoverProductFiltersResultsCount(String count) {
    return '$count محصول یافت شد';
  }

  @override
  String get pagesCustomerDiscoverProductFiltersSearch => 'جستجو';

  @override
  String get pagesCustomerDiscoverProductFiltersSort => 'مرتب‌سازی';

  @override
  String get pagesCustomerDiscoverProductFiltersTitle => 'فیلترها';

  @override
  String get pagesCustomerDiscoverProductListLoadingMore =>
      'در حال بارگذاری محصولات بیشتر...';

  @override
  String get pagesCustomerDiscoverProductListNoFilteredProducts =>
      'هیچ محصولی با فیلترهای شما پیدا نشد. در اینجا چند محصول دیگر را پیشنهاد می‌کنیم.';

  @override
  String get pagesCustomerDiscoverProductListPageTitle => 'محصولات';

  @override
  String get pagesCustomerDiscoverProductListSearchPlaceholder =>
      'جستجوی محصول با نام، SKU، بارکد یا کد...';

  @override
  String get pagesCustomerDiscoverProductListSimilarItems => 'محصولات مشابه';

  @override
  String get pagesCustomerDiscoverProductVariantBrand => 'برند';

  @override
  String get pagesCustomerDiscoverProductVariantDescription => 'توضیحات';

  @override
  String get pagesCustomerDiscoverProductVariantModel => 'مدل';

  @override
  String get pagesCustomerDiscoverProductVariantOtherVariants =>
      'سایر مدل‌های این محصول';

  @override
  String pagesCustomerDiscoverProductVariantPageDescription(
    String product,
    String brand,
    String model,
  ) {
    return 'جزئیات، ویژگی‌ها، نظرات و فروشندگان $product$brand$model را بررسی کنید.';
  }

  @override
  String get pagesCustomerDiscoverProductVariantSellers => 'فروشندگان موجود';

  @override
  String get pagesCustomerDiscoverProductVariantSku => 'SKU';

  @override
  String get pagesCustomerDiscoverProductVariantUnavailable =>
      'این محصول در حال حاضر از هیچ فروشگاه، شعبه یا فروشنده‌ای موجود نیست.';

  @override
  String get pagesCustomerDiscoverProductVariantViewProduct => 'نمایش محصول';

  @override
  String get pagesCustomerDiscoverProductViewGoToProducts => 'رفتن به محصولات';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundMessage =>
      'ببخشید، صفحه‌ای که دنبالش هستید فعلاً موجود نیست یا حذف شده است.';

  @override
  String get pagesCustomerDiscoverProductViewNotFoundTitle => 'محصول پیدا نشد';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAddReview => 'افزودن نظر';

  @override
  String get pagesCustomerDiscoverProductViewReviewsAiGeneratedSummary =>
      'خلاصه تولیدشده توسط هوش مصنوعی';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyMessage =>
      'با ثبت یک نظر شروع کنید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsEmptyTitle =>
      'نظری ثبت نشده';

  @override
  String get pagesCustomerDiscoverProductViewReviewsLoadingMore =>
      'در حال بارگذاری نظرات بیشتر...';

  @override
  String get pagesCustomerDiscoverProductViewReviewsMissingVariant =>
      'شناسه واریانت محصول موجود نیست. لطفاً صفحه را دوباره بارگذاری کنید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyLink =>
      'سیاست حفظ حریم خصوصی';

  @override
  String get pagesCustomerDiscoverProductViewReviewsPrivacyNote =>
      'حریم خصوصی شما پس از بررسی تغییر خواهد کرد. سیاست حفظ حریم خصوصی ما را بخوانید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsScrollForMore =>
      'برای موارد بیشتر اسکرول کنید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsSubtitle =>
      'برای آگاهی بیشتر درباره این محصول، نظرات را بخوانید.';

  @override
  String get pagesCustomerDiscoverProductViewReviewsTitle => 'نظرات';

  @override
  String get pagesCustomerDiscoverProductViewReviewsViewMore => 'بیشتر ببینید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWriteLabel =>
      'نظر خود را بنویسید';

  @override
  String get pagesCustomerDiscoverProductViewReviewsWritePlaceholder =>
      'نظر خود را اینجا بنویسید...';

  @override
  String get pagesCustomerDiscoverPurchaseCartAfnSummary =>
      'خلاصه سبد به افغانی';

  @override
  String get pagesCustomerDiscoverPurchaseCartItems => 'آیتم';

  @override
  String get pagesCustomerDiscoverPurchaseCartLineTotal => 'مجموع ردیف';

  @override
  String get pagesCustomerDiscoverPurchaseCartOrderThisProduct =>
      'سفارش این محصول';

  @override
  String get pagesCustomerDiscoverPurchaseCartQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmConfirmButton =>
      'بلی، حذف شود';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmMessage =>
      'این محصول از سبد خرید شما حذف خواهد شد.';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveConfirmTitle =>
      'این آیتم حذف شود؟';

  @override
  String get pagesCustomerDiscoverPurchaseCartRemoveItem => 'حذف از سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCartReviewCheckout =>
      'بررسی نهایی سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnavailableItems =>
      'برخی آیتم‌ها موجود نیستند و بارگذاری نشدند:';

  @override
  String get pagesCustomerDiscoverPurchaseCartUnitPrice => 'قیمت واحد';

  @override
  String get pagesCustomerDiscoverPurchaseCartViewProduct => 'نمایش محصول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutAfnOnlyNote =>
      'همه محصولات انتخاب‌شده پس از تبدیل با افغانی پرداخت می‌شوند.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutBackToCart => 'بازگشت به سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutClearAll => 'پاک‌کردن همه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalConfirmButton =>
      'بلی، همه سفارش‌ها ثبت شود';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalMessage =>
      'لطفا پیش از ثبت، تمام جزئیات فاکتور را بررسی کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutConfirmModalTitle =>
      'تایید پرداخت';

  @override
  String pagesCustomerDiscoverPurchaseCheckoutCreatedManyOrders(String count) {
    return 'این تسویه $count سفارش ایجاد کرد (گروه‌بندی‌شده بر اساس فروشگاه).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCreatedOneOrder =>
      'این تسویه یک سفارش ایجاد کرد.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutCurrency => 'واحد پول';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDelivery => 'ارسال';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryAddress =>
      'آدرس تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutDeliveryMethod => 'روش تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsCheckoutFailed =>
      'تسویه ناموفق بود. لطفاً داده‌های خود را بررسی کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsInvalidCurrency =>
      'واحد پول انتخاب‌شده نامعتبر است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsOnlyHesabpayAvailable =>
      'برای سفارش‌ها فقط حساب‌پی در دسترس است.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsPaymentMethodNotConfigured =>
      'روش پرداخت حساب‌پی تنظیم نشده است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotAvailable =>
      'محصول برای خرید در دسترس نیست.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsProductNotFound =>
      'محصول یافت نشد.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectAtLeastOneProduct =>
      'لطفاً حداقل یک محصول را برای تسویه انتخاب کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsSelectDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutErrorsShipmentInfoRequired =>
      'اطلاعات ارسال برای سفارش‌های تحویلی الزامی است.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExchangeRate => 'نرخ تبدیل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutExcluded => 'حذف‌شده';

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
    return 'این پرداخت $count سفارش ایجاد می‌کند (یک سفارش برای هر فروشگاه).';
  }

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummarySplitHint =>
      'محصولات بر اساس فروشگاه در فاکتور و سفارش جداگانه گروه‌بندی می‌شوند.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutInvoiceSummaryUnknownBusiness =>
      'فروشگاه نامشخص';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutItems => 'آیتم';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutLineTotal => 'مجموع ردیف';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOrderReference =>
      'مرجع سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginal => 'اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutOriginalTotal => 'مجموع اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPageTitle =>
      'تسویه سفارش سبد خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentDetails =>
      'جزئیات پرداخت';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPaymentMethod => 'روش پرداخت';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPlaceOrder =>
      'ثبت سفارش برای محصولات انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutPreparingPayment =>
      'در حال آماده‌سازی پرداخت...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutProcessing =>
      'در حال پردازش...';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutQuantity => 'تعداد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRateUsed => 'نرخ استفاده‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmConfirmButton =>
      'بلی، حذف شود';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmMessage =>
      'این محصول از سبد خرید و لیست تسویه شما حذف خواهد شد.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveConfirmTitle =>
      'این آیتم حذف شود؟';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutRemoveItem => 'حذف از سبد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAddress =>
      'انتخاب آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectAll => 'انتخاب همه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedCurrency =>
      'واحد پول انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSelectedProducts =>
      'محصولات انتخاب‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddNew =>
      '+ افزودن آدرس جدید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine1 =>
      'آدرس خط ۱';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressLine2 =>
      'آدرس خط ۲';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoAddressType =>
      'نوع آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoCity => 'شهر';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoDeliveryInstructions =>
      'دستورالعمل تحویل';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHome => 'خانه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoHouseNumber =>
      'شماره خانه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoLandmark =>
      'نشانی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoNoAddresses =>
      'هیچ آدرس تحویلی یافت نشد. برای ادامه، یک آدرس اضافه کنید.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoOffice => 'دفتر';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSaveAddress =>
      'ذخیره آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSavingAddress =>
      'در حال ذخیره آدرس...';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectAddressType =>
      'نوع آدرس را انتخاب کنید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoSelectCity =>
      'شهر را انتخاب کنید';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentInfoZipCode =>
      'کد پستی';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsDeliveryDescription =>
      'محصولات انتخاب‌شده به آدرس ذخیره‌شده شما ارسال می‌شود.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertDescription =>
      'تحویل اولویت‌دار در ۲ تا ۷ روز.';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsExpertLabel =>
      'ارسال ویژه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsPickupDescription =>
      'محصولات خود را از فروشگاه تحویل بگیرید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardDescription =>
      'تحویل در ۵ تا ۱۵ روز.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCheckoutShipmentMethodsStandardLabel =>
      'ارسال عادی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutStorePickup =>
      'تحویل از فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutSubtotal => 'جمع فرعی';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutTotal => 'مجموع';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnavailableItems =>
      'برخی اقلام موجود نیستند و بارگذاری نشدند:';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutUnitPrice => 'قیمت واحد';

  @override
  String get pagesCustomerDiscoverPurchaseCheckoutViewProduct => 'نمایش محصول';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddFirstAddress =>
      'افزودن اولین آدرس';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddLocation =>
      '+ افزودن موقعیت';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddToCart =>
      'افزودن به سبد خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAddWishlist =>
      'افزودن به لیست علاقه‌مندی‌ها';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsAlreadyInCart =>
      'قبلاً در سبد خرید موجود است';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsCreateNewOrder =>
      'ایجاد سفارش جدید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsDirectPurchase =>
      'رفتن به خرید';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsPlaceOrder =>
      'ثبت سفارش';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseActionsRemoveWishlist =>
      'حذف از لیست علاقه‌مندی‌ها';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectDeliveryMethod =>
      'لطفاً یک روش تحویل انتخاب کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseAlertsSelectOrAddDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید یا آدرس جدید اضافه کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseConfirmButton =>
      'بلی، ثبت سفارش';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseDeliveryAddress =>
      'آدرس تحویل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseMessage =>
      'جزئیات صورتحساب زیر را بررسی کنید و اگر مطمئن هستید سفارش را ثبت کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchasePaymentMethod =>
      'روش پرداخت';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseProductPrice =>
      'قیمت محصول';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseQuantity =>
      'تعداد';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipmentMethod =>
      'روش تحویل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseShipping =>
      'هزینه ارسال';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseSubtotal =>
      'جمع فرعی';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTitle =>
      'تأیید خرید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseConfirmPurchaseTotal =>
      'مجموع کل';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsExchangedPrice =>
      'قیمت تبدیل‌شده';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseFieldsOriginalPrice =>
      'قیمت اصلی';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsAddress =>
      'آدرس';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseLabelsOriginalPriceHint =>
      'اصلی';

  @override
  String
  pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryIncludesShipping(
    String amount,
  ) {
    return 'شامل $amount افغانی هزینه ارسال';
  }

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryNoShippingPickup =>
      'هزینه ارسال ندارد - تحویل از فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseOrderSummaryTitle =>
      'خلاصه سفارش';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePreparingPayment =>
      'در حال آماده‌سازی پرداخت...';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsAddLocation =>
      'موقعیت خود را اضافه کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsDeliveryMethodsAvailable =>
      'تا روش‌های تحویل موجود نمایش داده شود.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsNoDeliveryMethods =>
      'هیچ روش تحویلی موجود نیست';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsOrAddNew =>
      'یا یک آدرس جدید اضافه کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsSelectDeliveryAddress =>
      'لطفاً یک آدرس تحویل انتخاب کنید';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchasePromptsTryStorePickup =>
      'برای موقعیت شما. لطفاً تحویل از فروشگاه را انتخاب کنید.';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsMoreFromCategory =>
      'محصولات بیشتر از این دسته';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherProductsSameBusiness =>
      'سایر محصولات این فروشگاه';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseSectionsOtherVariants =>
      'سایر واریانت‌های این فروشگاه';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerAllBranches =>
      'تمام شعبه‌ها';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseSellerTitle =>
      'فروشنده';

  @override
  String
  get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusAlreadyOrdered =>
      'قبلاً سفارش شده';

  @override
  String get pagesCustomerDiscoverPurchaseCustomerPurchaseStatusNotAvailable =>
      'در دسترس نیست';

  @override
  String pagesCustomerDiscoverResultsFor(String search) {
    return 'نتایج برای \" $search\"';
  }

  @override
  String get pagesCustomerDiscoverSearchHint =>
      'برای یافتن محصولات، برندها، کتگوری‌ها و شعبه‌ها جستجو کنید.';

  @override
  String get pagesCustomerDiscoverSearchPlaceholder => 'مثلا: آیفون...';

  @override
  String get pagesCustomerDiscoverSectionsBranches => 'شعبه‌ها';

  @override
  String get pagesCustomerDiscoverSectionsBrands => 'برندها';

  @override
  String get pagesCustomerDiscoverSectionsCategories => 'دسته‌بندی‌ها';

  @override
  String get pagesCustomerDiscoverSectionsProducts => 'محصولات';

  @override
  String get pagesCustomerGoToLoginPage => 'رفتن به صفحه ورود';

  @override
  String get pagesCustomerHomeDescription =>
      'برترین محصولات و دسته‌بندی‌ها را مرور کنید.';

  @override
  String get pagesCustomerHomeTopBrands => 'برندهای برتر';

  @override
  String get pagesCustomerHomeTopBusinesses => 'کسب‌وکارهای برتر';

  @override
  String get pagesCustomerHomeTopProducts => 'محصولات برتر';

  @override
  String get pagesCustomerMarketplace => 'بازار';

  @override
  String get pagesCustomerPaymentModalDone => 'انجام شد';

  @override
  String get pagesCustomerPaymentModalLoading => 'بارگذاری صفحه امن تادیه…';

  @override
  String get pagesCustomerPaymentModalOpenNewTab => 'باز کردن در تب جدید';

  @override
  String get pagesCustomerPaymentModalSecureNote =>
      'تادیات توسط حساب‌پې به صورت امن پروسس می‌شود.';

  @override
  String get pagesCustomerPaymentModalTitle => 'تادیه خود را تکمیل کنید';

  @override
  String get pagesCustomerProfileUpdated => 'پروفایل با موفقیت بروزرسانی شد.';

  @override
  String pagesCustomerSecurity2faEnabledDesc(String typeValue) {
    return 'حساب شما با تأیید هویت $typeValue محافظت می‌شود.';
  }

  @override
  String get pagesCustomerSecurity2faIsEnabled =>
      'تأیید هویت دو مرحله‌ای فعال است';

  @override
  String get pagesCustomerSecurityAccountAlreadyRegistered =>
      'حساب قبلاً ثبت شده است';

  @override
  String pagesCustomerSecurityAccountAlreadyRegisteredTip(String email) {
    return 'حساب گوگل $email قبلاً به حساب دیگری متصل شده است.';
  }

  @override
  String get pagesCustomerSecurityAccountUnsecuredWarning =>
      'حساب شما در حال حاضر امنیت کمتری دارد. ما به شدت توصیه می‌کنیم تأیید هویت دو مرحله‌ای را فعال کنید.';

  @override
  String get pagesCustomerSecurityAddNewPasskey => 'افزودن کلید عبور جدید';

  @override
  String get pagesCustomerSecurityAddPasskey => 'افزودن کلید عبور';

  @override
  String get pagesCustomerSecurityAddedOn => 'اضافه شده در';

  @override
  String get pagesCustomerSecurityApp => 'اپلیکیشن احراز هویت';

  @override
  String get pagesCustomerSecurityAppAuth => 'اپلیکیشن احراز هویت';

  @override
  String get pagesCustomerSecurityAppAuthDesc =>
      'از اپلیکیشنی مانند Google Authenticator یا Authy برای تولید کد استفاده کنید.';

  @override
  String get pagesCustomerSecurityAuthCode => 'کد تأیید';

  @override
  String get pagesCustomerSecurityChangePassword => 'تغییر رمز عبور';

  @override
  String get pagesCustomerSecurityChoose2faMethod =>
      'انتخاب کنید چگونه می‌خواهید کدهای تأیید را دریافت کنید:';

  @override
  String get pagesCustomerSecurityCloseSession => 'بستن نشست';

  @override
  String pagesCustomerSecurityCodeSentToEmail(String email) {
    return 'ما یک کد به ایمیل $email ارسال کردیم.';
  }

  @override
  String pagesCustomerSecurityCodeWillBeSent(String email) {
    return 'یک کد تأیید ۶ رقمی به ایمیل $email ارسال خواهد شد.';
  }

  @override
  String get pagesCustomerSecurityComingSoon => 'به زودی';

  @override
  String get pagesCustomerSecurityConfigured => 'تنظیم شده';

  @override
  String get pagesCustomerSecurityConfirmAppCode =>
      'کد ۶ رقمی را از اپلیکیشن تأییدکننده خود وارد کنید.';

  @override
  String get pagesCustomerSecurityConfirmCloseSession =>
      'آیا مطمئن هستید که می‌خواهید این نشست را ببندید؟';

  @override
  String pagesCustomerSecurityConfirmEmailCode(String email) {
    return 'ما یک کد ۶ رقمی به ایمیل $email ارسال کردیم. لطفاً آن را در زیر وارد کنید.';
  }

  @override
  String get pagesCustomerSecurityConfirmNewPassword => 'تأیید رمز عبور جدید';

  @override
  String get pagesCustomerSecurityConfirmNewPasswordTitle =>
      'رمز عبور جدید خود را دوباره وارد کنید';

  @override
  String get pagesCustomerSecurityConnect => 'اتصال';

  @override
  String get pagesCustomerSecurityConnected => 'متصل شد';

  @override
  String get pagesCustomerSecurityConnectedAccounts => 'حساب‌های متصل';

  @override
  String pagesCustomerSecurityCurrentMethod(String typeValue) {
    return 'در حال حاضر با استفاده از $typeValue محافظت می‌شود';
  }

  @override
  String get pagesCustomerSecurityCurrentPassword => 'رمز عبور فعلی';

  @override
  String get pagesCustomerSecurityCurrentPasswordTitle =>
      'رمز عبور فعلی خود را وارد کنید';

  @override
  String get pagesCustomerSecurityCurrentSession => 'نشست فعلی';

  @override
  String get pagesCustomerSecurityDisable2fa =>
      'غیرفعال‌سازی تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityDisable2faConfirm =>
      'آیا مطمئن هستید که می‌خواهید ۲FA را غیرفعال کنید؟ این کار امنیت حساب شما را کاهش می‌دهد.';

  @override
  String get pagesCustomerSecurityEmail => 'ایمیل';

  @override
  String get pagesCustomerSecurityEmailAuth => 'تأیید از طریق ایمیل';

  @override
  String get pagesCustomerSecurityEmailAuthDesc =>
      'یک کد ۶ رقمی را از طریق آدرس ایمیل ثبت‌شده خود دریافت کنید.';

  @override
  String get pagesCustomerSecurityEnable2fa => 'فعال‌سازی ۲FA';

  @override
  String get pagesCustomerSecurityEnable2faAria =>
      'فعال‌سازی تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityEnter6DigitCode =>
      'لطفاً کد ۶ رقمی ارسال شده به ایمیل خود را وارد کنید.';

  @override
  String get pagesCustomerSecurityFacebook => 'فیسبوک';

  @override
  String get pagesCustomerSecurityFacebookConnectAria => 'اتصال با فیسبوک';

  @override
  String get pagesCustomerSecurityGeneratingSecret =>
      'در حال تولید کد امنیتی...';

  @override
  String get pagesCustomerSecurityGoogle => 'گوگل';

  @override
  String get pagesCustomerSecurityGoogleConnectAria => 'اتصال با گوگل';

  @override
  String get pagesCustomerSecurityKeyCopied =>
      'کلید تنظیم در کلیپ‌بورد کپی شد.';

  @override
  String get pagesCustomerSecurityLastActive => 'آخرین فعالیت';

  @override
  String get pagesCustomerSecurityLastUsed => 'آخرین استفاده';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuth =>
      'اپلیکیشن موبایل لایتناهی';

  @override
  String get pagesCustomerSecurityLayatanahiAppAuthDesc =>
      'از اپلیکیشن موبایل لایتناهی برای تایید ورود و امنیت بیشتر استفاده کنید.';

  @override
  String get pagesCustomerSecurityLessSecure => 'امنیت کمتر';

  @override
  String get pagesCustomerSecurityLoginDevices => 'دستگاه‌های متصل';

  @override
  String get pagesCustomerSecurityLoginDevicesTip =>
      'نشست‌های فعال خود را در دستگاه‌ها و مرورگرهای مختلف مدیریت کنید.';

  @override
  String get pagesCustomerSecurityLoginWithAnotherAccount =>
      'ورود با حساب دیگر';

  @override
  String get pagesCustomerSecurityLoginWithThisAccount => 'ورود با این حساب';

  @override
  String get pagesCustomerSecurityManage2fa => 'مدیریت ۲FA';

  @override
  String get pagesCustomerSecurityManagePasskeys => 'مدیریت کلیدهای عبور';

  @override
  String get pagesCustomerSecurityManualEntryOrScan =>
      'کد QR بالا را اسکن کنید یا کلید را به صورت دستی در اپلیکیشن احراز هویت خود وارد کنید.';

  @override
  String get pagesCustomerSecurityManualEntryTip =>
      'اگر نمی‌توانید کد QR را اسکن کنید، می‌توانید این کلید را به صورت دستی در اپلیکیشن خود وارد کنید.';

  @override
  String get pagesCustomerSecurityMostSecure => 'امنیت بیشتر';

  @override
  String get pagesCustomerSecurityNewPassword => 'رمز عبور جدید';

  @override
  String get pagesCustomerSecurityNewPasswordTitle =>
      '۸ تا ۲۰ کاراکتر، یک حرف بزرگ و یک عدد';

  @override
  String get pagesCustomerSecurityNoSessionsFound => 'هیچ نشست فعالی یافت نشد.';

  @override
  String get pagesCustomerSecurityNotConfigured => 'تنظیم نشده';

  @override
  String get pagesCustomerSecurityNotConfiguredAny => 'هنوز تنظیم نشده است';

  @override
  String get pagesCustomerSecurityOpenPasswordDialog =>
      'باز کردن گفتگوی تغییر رمز عبور';

  @override
  String get pagesCustomerSecurityOtherSession => 'نشست دیگر';

  @override
  String get pagesCustomerSecurityPasskeyAuth => 'احراز هویت با کلید عبور';

  @override
  String get pagesCustomerSecurityPasskeyDeletedNote =>
      'توجه: برای پاک کردن کامل این کلید عبور از اعلان‌های ورود دستگاه خود، لطفاً آن را از تنظیمات دستگاه خود (مانند iCloud Keychain، Google Password Manager یا Windows Hello) حذف کنید.';

  @override
  String get pagesCustomerSecurityPasskeyDeletedTitle =>
      'کلید عبور از حساب شما حذف شد!';

  @override
  String get pagesCustomerSecurityPasskeyFailed =>
      'ثبت کلید عبور ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get pagesCustomerSecurityPasskeyInvalidDomain =>
      'کلیدهای عبور به یک وب‌سایت امن نیاز دارند. برای توسعه محلی، این صفحه را با http://localhost به‌جای آدرس IP باز کنید.';

  @override
  String get pagesCustomerSecurityPasskeyName => 'نام کلید عبور';

  @override
  String get pagesCustomerSecurityPasskeyNamePlaceholder =>
      'مثلاً: گوشی من، مک‌بوک';

  @override
  String get pagesCustomerSecurityPasskeySetupDesc =>
      'از اثر انگشت، تشخیص چهره یا قفل صفحه برای ورود به حساب خود استفاده کنید.';

  @override
  String get pagesCustomerSecurityPasskeySetupTitle =>
      'حساب خود را با یک کلید عبور ایمن کنید';

  @override
  String get pagesCustomerSecurityPasskeys => 'کلیدهای عبور (Passkeys)';

  @override
  String pagesCustomerSecurityPasskeysCount(String count) {
    return 'شما $count کلید عبور تنظیم کرده‌اید.';
  }

  @override
  String get pagesCustomerSecurityPasskeysDescription =>
      'کلیدهای عبور به شما امکان می‌دهند بدون نیاز به رمز عبور و با استفاده از بیومتریک دستگاه یا قفل صفحه، به طور ایمن وارد شوید.';

  @override
  String get pagesCustomerSecurityPasskeysTip =>
      'کلیدهای عبور جایگزینی ایمن‌تر و آسان‌تر برای رمز عبور هستند.';

  @override
  String get pagesCustomerSecurityPasswordTip =>
      'رمز عبور خود را به طور منظم به‌روزرسانی کنید تا حساب شما امن بماند';

  @override
  String get pagesCustomerSecurityPhone => 'تلفن';

  @override
  String get pagesCustomerSecurityPhoneAuth => 'تأیید از طریق پیامک';

  @override
  String get pagesCustomerSecurityPhoneAuthDesc =>
      'یک کد ۶ رقمی را از طریق پیامک به شماره تلفن ثبت‌شده خود دریافت کنید.';

  @override
  String get pagesCustomerSecurityRecommended => 'توصیه شده';

  @override
  String get pagesCustomerSecurityRecoveryCodes => 'کدهای بازیابی';

  @override
  String get pagesCustomerSecurityRecoveryCodesDesc =>
      'این کدهای بازیابی اضطراری را در مکانی امن نگه دارید. اگر به دستگاه احراز هویت خود دسترسی نداشته باشید، می‌توانید از آن‌ها برای ورود استفاده کنید.';

  @override
  String get pagesCustomerSecurityScanWithApp =>
      'با اپلیکیشن تاییدکننده اسکن کنید';

  @override
  String get pagesCustomerSecuritySecuritySettings => 'تنظیمات امنیتی';

  @override
  String get pagesCustomerSecuritySessionRestrictionTip =>
      'به دلایل امنیتی، شما فقط پس از ۲ روز فعالیت در این دستگاه می‌توانید نشست‌های دیگر را ببندید.';

  @override
  String get pagesCustomerSecuritySetupKey => 'کلید تنظیم (کد دستی)';

  @override
  String get pagesCustomerSecurityTwoFactorAuth => 'تأیید هویت دو مرحله‌ای';

  @override
  String get pagesCustomerSecurityTwoFactorTip =>
      'یک لایه امنیتی اضافی به حساب خود اضافه کنید';

  @override
  String get pagesCustomerSecurityUnknownLocation => 'موقعیت نامشخص';

  @override
  String get pagesCustomerSecurityUnsecured => 'ناامن';

  @override
  String get pagesCustomerSecurityUpdatePassword => 'به‌روزرسانی رمز عبور';

  @override
  String get pagesCustomerSecurityUpdatePasswordTooltip =>
      'به‌روزرسانی رمز عبور حساب';

  @override
  String get pagesCustomerSecurityUpdating => 'در حال به‌روزرسانی...';

  @override
  String get pagesCustomerSecurityVerifyEmail => 'تأیید ایمیل';

  @override
  String get pagesCustomerServicesComingSoonMessage =>
      'ما سخت کار می‌کنیم تا چیزی شگفت‌انگیز برای شما آماده کنیم. منتظر بمانید!';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingAnswer =>
      'بله، لایتناهی به سراسر جهان ارسال دارد. هزینه و زمان تحویل بسته به موقعیت شما متفاوت است.';

  @override
  String get pagesCustomerSupportFaqItemsInternationalShippingQuestion =>
      'آیا لایتناهی ارسال بین‌المللی دارد؟';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyAnswer =>
      'لایتناهی برای اجناس استفاده‌نشده در بسته‌بندی اصلی، پالیسی بازگشت 30 روزه دارد. برای آغاز بازگشت، با تیم خدمات مشتری تماس بگیرید.';

  @override
  String get pagesCustomerSupportFaqItemsReturnPolicyQuestion =>
      'پالیسی بازگشت لایتناهی چیست؟';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderAnswer =>
      'پس از ارسال سفارش، ایمیل تایید همراه با شماره رهگیری دریافت می‌کنید که می‌توانید با آن وضعیت تحویل را دنبال کنید.';

  @override
  String get pagesCustomerSupportFaqItemsTrackOrderQuestion =>
      'چطور می‌توانم سفارش لایتناهی خود را پیگیری کنم؟';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiAnswer =>
      'لایتناهی یک فروشگاه فیشن ممتاز است که لباس‌ها و لوازم باکیفیت و ویژه ارائه می‌کند و هنر سنتی را با طراحی معاصر ترکیب می‌نماید.';

  @override
  String get pagesCustomerSupportFaqItemsWhatIsLayatanahiQuestion =>
      'لایتناهی چیست؟';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeAnswer =>
      'تمام محصولات لایتناهی به‌صورت اخلاقی تهیه شده و توسط صنعت‌کاران ماهر با مواد و روش‌های پایدار به‌صورت دستی ساخته می‌شوند.';

  @override
  String get pagesCustomerSupportFaqItemsWhereProductsMadeQuestion =>
      'محصولات لایتناهی کجا ساخته می‌شوند؟';

  @override
  String get pagesCustomerSupportFaqPageTitle => 'پرسش‌های متداول';

  @override
  String get pagesCustomerSupportTicketsBack => 'بازگشت به درخواست‌ها';

  @override
  String get pagesCustomerSupportTicketsCreateTitle => 'ایجاد درخواست پشتیبانی';

  @override
  String get pagesCustomerSupportTicketsCreated =>
      'درخواست پشتیبانی شما ایجاد شد.';

  @override
  String get pagesCustomerSupportTicketsEmpty =>
      'هنوز درخواست پشتیبانی ایجاد نکرده‌اید.';

  @override
  String get pagesCustomerSupportTicketsMessage => 'مشکل خود را شرح دهید';

  @override
  String get pagesCustomerSupportTicketsNew => 'درخواست جدید';

  @override
  String get pagesCustomerSupportTicketsReference => 'شماره پیگیری';

  @override
  String get pagesCustomerSupportTicketsReply => 'افزودن پاسخ';

  @override
  String get pagesCustomerSupportTicketsReplySent => 'پاسخ شما ارسال شد.';

  @override
  String get pagesCustomerSupportTicketsSendReply => 'ارسال پاسخ';

  @override
  String get pagesCustomerSupportTicketsSending => 'در حال ارسال...';

  @override
  String get pagesCustomerSupportTicketsStatusClosed => 'بسته‌شده';

  @override
  String get pagesCustomerSupportTicketsStatusInProgress => 'در حال بررسی';

  @override
  String get pagesCustomerSupportTicketsStatusOpen => 'باز';

  @override
  String get pagesCustomerSupportTicketsStatusResolved => 'حل‌شده';

  @override
  String get pagesCustomerSupportTicketsStatusWaitingOnCustomer =>
      'منتظر پاسخ شما';

  @override
  String get pagesCustomerSupportTicketsStatusLabel => 'وضعیت';

  @override
  String get pagesCustomerSupportTicketsSubject => 'موضوع';

  @override
  String get pagesCustomerSupportTicketsSubmit => 'ارسال درخواست';

  @override
  String get pagesCustomerSupportTicketsSupportTeam => 'تیم پشتیبانی';

  @override
  String get pagesCustomerSupportTicketsTitle => 'درخواست‌های پشتیبانی من';

  @override
  String get pagesCustomerSupportTicketsUpdatedAt => 'آخرین به‌روزرسانی';

  @override
  String get productList => 'محصولات';

  @override
  String get recordsDate => 'date';

  @override
  String get recordsNumber => 'نمبر انوایس';

  @override
  String get recordsSupplier => 'supplier';

  @override
  String get recordsTotal => 'total';

  @override
  String get searchBusinessBranch => 'نمایندگی ها را جستجو کنید...';

  @override
  String get searchEssential => 'لوازم دفتر را جستجو کنید...';

  @override
  String get searchInventoryBranch => 'گدام ها را جستجو کنید...';

  @override
  String get storeCart => 'سبد خرید شما';

  @override
  String get storeProductCardAddToCart => 'افزودن به سبد خرید';

  @override
  String get storeProductCardBuyNow => 'سفارش';

  @override
  String get storeProductCardLike => 'لایک';

  @override
  String get storeProductCardProduct => 'محصول';

  @override
  String get storeProductCardRemoveFromCart => 'حذف از سبد خرید';

  @override
  String get storeProductCardView => 'نمایش جزئیات';

  @override
  String get storeProductCardViewBusiness => 'مشاهده پروفایل کسب‌وکار';

  @override
  String get storeProducts => 'محصولات ما';

  @override
  String get tableActions => 'عملیات';

  @override
  String get tableNoData => 'هیچ داده‌ای برای نمایش وجود ندارد';

  @override
  String get userActivity => 'فعالیت ها';

  @override
  String get userRole => 'صلاحیت';

  @override
  String get view_2 => 'نمایش';

  @override
  String get viewAll_2 => 'دیدن همه';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get organizationName => 'نام سازمان';

  @override
  String get chooseFromGallery => 'انتخاب از گالری';

  @override
  String get chooseFromGallerySubtitle =>
      'یک تصویر انتخاب کنید و به صورت مربع (۱:۱) برش دهید';

  @override
  String get squareCropBadge => 'مربع ۱:۱';

  @override
  String get galleryPermissionDenied =>
      'برای انتخاب عکس پروفایل، اجازه دسترسی به گالری لازم است.';

  @override
  String get galleryPermissionTitle => 'اجازه دسترسی به گالری لازم است';

  @override
  String get galleryPermissionSettingsBody =>
      'لطفاً دسترسی به گالری را در تنظیمات فعال کنید تا بتوانید عکس پروفایل خود را انتخاب کنید.';

  @override
  String get openSettings => 'باز کردن تنظیمات';

  @override
  String get avatarUpdatedSuccess => 'عکس پروفایل به‌روزرسانی شد!';

  @override
  String get uploadingPhoto => 'در حال آپلود عکس...';

  @override
  String get accountFieldReadOnlyHint =>
      'ایمیل و نام کاربری در این بخش قابل تغییر نیستند.';
}
