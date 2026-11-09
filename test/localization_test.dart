import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<CupertinoLocalizations> old) => false;
}

void main() {
  group('System Default Locale Resolution', () {
    test('Directly matches supported system languages', () {
      // English variants
      expect(AppController.resolveDefaultLocale(const Locale('en')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('en', 'US')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('en', 'GB')), const Locale('en'));

      // Persian / Dari variants
      expect(AppController.resolveDefaultLocale(const Locale('fa')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('fa', 'AF')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('fa', 'IR')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('prs')), const Locale('fa', 'AF'));

      // Pashto variants
      expect(AppController.resolveDefaultLocale(const Locale('ps')), const Locale('ps'));
      expect(AppController.resolveDefaultLocale(const Locale('ps', 'AF')), const Locale('ps'));
      expect(AppController.resolveDefaultLocale(const Locale('ps', 'PK')), const Locale('ps'));
    });

    test('Falls back to fa_AF for unsupported RTL languages', () {
      // Arabic
      expect(AppController.resolveDefaultLocale(const Locale('ar')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('ar', 'SA')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('ar', 'AE')), const Locale('fa', 'AF'));

      // Urdu
      expect(AppController.resolveDefaultLocale(const Locale('ur')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('ur', 'PK')), const Locale('fa', 'AF'));

      // Hebrew
      expect(AppController.resolveDefaultLocale(const Locale('he')), const Locale('fa', 'AF'));
      expect(AppController.resolveDefaultLocale(const Locale('iw')), const Locale('fa', 'AF'));

      // Kurdish (Sorani)
      expect(AppController.resolveDefaultLocale(const Locale('ckb')), const Locale('fa', 'AF'));

      // Uyghur
      expect(AppController.resolveDefaultLocale(const Locale('ug')), const Locale('fa', 'AF'));
    });

    test('Falls back to en for unsupported LTR languages', () {
      // European languages
      expect(AppController.resolveDefaultLocale(const Locale('fr', 'FR')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('es', 'ES')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('de', 'DE')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('ru', 'RU')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('it', 'IT')), const Locale('en'));

      // Asian languages
      expect(AppController.resolveDefaultLocale(const Locale('zh', 'CN')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('ja', 'JP')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('hi', 'IN')), const Locale('en'));
      expect(AppController.resolveDefaultLocale(const Locale('tr', 'TR')), const Locale('en'));
    });
  });

  testWidgets('AppLocalizations loads correctly for en, fa_AF, and ps', (tester) async {
    for (final locale in [
      const Locale('en'),
      const Locale('fa', 'AF'),
      const Locale('ps'),
    ]) {
      late AppLocalizations localizations;

      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            const FallbackCupertinoLocalizationsDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              localizations = AppLocalizations.of(context)!;
              return Text(localizations.settings);
            },
          ),
        ),
      );

      expect(localizations, isNotNull);
      if (locale.languageCode == 'en') {
        expect(localizations.settings, 'Settings');
        expect(localizations.navHome, 'Home');
        expect(localizations.profileInfo, 'Profile Info');
        expect(localizations.viewProduct, 'View Product');
        expect(localizations.addToCart, 'Add to Cart');
        expect(localizations.trendingItems, 'Trending Items');
        expect(find.text('Settings'), findsOneWidget);
      } else if (locale.languageCode == 'fa') {
        expect(localizations.settings, 'تنظیمات');
        expect(localizations.navHome, 'صفحه اصلی');
        expect(localizations.profileInfo, 'معلومات پروفایل');
        expect(localizations.viewProduct, 'مشاهده محصول');
        expect(localizations.addToCart, 'افزودن به سبد');
        expect(localizations.trendingItems, 'اجناس پرطرفدار');
        expect(find.text('تنظیمات'), findsOneWidget);
      } else if (locale.languageCode == 'ps') {
        expect(localizations.settings, 'ترتیبات');
        expect(localizations.navHome, 'کورپاڼه');
        expect(localizations.profileInfo, 'د پروفایل معلومات');
        expect(localizations.viewProduct, 'محصول کتل');
        expect(localizations.addToCart, 'ټوکرۍ ته ورزیاتول');
        expect(localizations.trendingItems, 'مشهور توکي');
        expect(find.text('ترتیبات'), findsOneWidget);
      }
    }
  });
}
