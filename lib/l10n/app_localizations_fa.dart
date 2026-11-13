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
}
