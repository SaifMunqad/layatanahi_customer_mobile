import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/edit_profile_layout.dart';
import 'package:layatanahi_mobile/layouts/home/home_header_widgets.dart';
import 'package:layatanahi_mobile/layouts/image_cropper_dialog.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/image_cache/app_cached_image.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';
import 'package:layatanahi_mobile/services/profile/profile_media_picker_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/widgets/app_nav_rail.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

Widget _wrapApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

Future<Uint8List> _createSolidPngBytes(int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFF00BCD4),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

Future<({int width, int height})> _decodeDimensions(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  try {
    return (width: frame.image.width, height: frame.image.height);
  } finally {
    frame.image.dispose();
  }
}

Future<void> _drainCropAndUploadAndSettle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byType(ImageCropperDialog).evaluate().isEmpty &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  late Directory cacheTempDir;

  setUp(() async {
    cacheTempDir = await Directory.systemTemp.createTemp('profile_feature_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: cacheTempDir);
    await AppController.instance.debugResetAccountRegistry();
    SecureTokenStorage.instance.clearMemoryForTesting();
    ProfileMediaPickerService.instance.resetForTesting();
    AppController.instance.debugSetLoggedIn(false);
    AppToast.dismiss();
  });

  tearDown(() async {
    AppToast.dismiss();
    ProfileMediaPickerService.instance.resetForTesting();
    SecureTokenStorage.instance.clearMemoryForTesting();
    AppController.instance.debugSetLoggedIn(false);
    ApiService.instance.setClientForTesting(http.Client());
    if (await cacheTempDir.exists()) {
      await cacheTempDir.delete(recursive: true);
    }
  });

  group('On-demand gallery permission & picker trigger', () {
    testWidgets(
      'Never requests gallery permission on ProfileLayout, EditProfileLayout, or photo sheet open — only on Gallery tap',
      (tester) async {
        var galleryCalls = 0;
        ProfileMediaPickerService.instance.debugPickFromGalleryOverride =
            () async {
          galleryCalls++;
          return const GalleryPickResult(status: GalleryPickStatus.cancelled);
        };

        await SecureTokenStorage.instance.writeToken('test_sanctum_token');
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: 'Ahmad',
            lastName: 'Karimi',
            username: 'ahmad_k',
            phone: '+93701234567',
            email: 'ahmad@example.com',
            organizationName: 'Kabul Trading',
          ),
        );
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Ahmad',
                      'last_name': 'Karimi',
                      'user_name': 'ahmad_k',
                      'email': 'ahmad@example.com',
                      'phone': '+93701234567',
                    },
                    'customer': {
                      'organization_name': 'Kabul Trading',
                    },
                  },
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        await tester.pumpWidget(_wrapApp(const ProfileLayout()));
        await tester.pumpAndSettle();
        expect(galleryCalls, 0);

        // Navigate into EditProfileLayout via Profile Info tile.
        await tester.tap(find.text('Profile Info').last);
        await tester.pumpAndSettle();
        expect(find.byType(EditProfileLayout), findsOneWidget);
        expect(galleryCalls, 0);

        // Open the Profile Photo Options sheet. Still zero permission/picker calls.
        await tester.tap(
          find.byKey(const ValueKey('edit_profile_change_photo_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('profile_photo_gallery_option')),
          findsOneWidget,
        );
        expect(galleryCalls, 0);

        // Tap "Choose from Gallery" -> triggers permission + gallery picker once.
        await tester.tap(
          find.byKey(const ValueKey('profile_photo_gallery_option')),
        );
        await tester.pumpAndSettle();
        expect(galleryCalls, 1);
      },
    );

    testWidgets(
      'Shows Open Settings dialog on permanent permission denial and opens settings when confirmed',
      (tester) async {
        var openSettingsCalls = 0;
        ProfileMediaPickerService.instance.debugPickFromGalleryOverride =
            () async => const GalleryPickResult(
                  status: GalleryPickStatus.permanentlyDenied,
                );
        ProfileMediaPickerService.instance.debugOpenAppSettingsOverride =
            () async {
          openSettingsCalls++;
          return true;
        };

        await tester.pumpWidget(_wrapApp(const EditProfileLayout()));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('edit_profile_change_photo_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('profile_photo_gallery_option')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('gallery_open_settings_button')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('gallery_open_settings_button')),
        );
        await tester.pumpAndSettle();

        expect(openSettingsCalls, 1);
      },
    );
  });

  group('Square-only (1:1) ImageCropperDialog & upload flow', () {
    testWidgets(
      'ImageCropperDialog crops a rectangular image into a guaranteed 1:1 square PNG under 5 MB',
      (tester) async {
        final rectBytes = await tester.runAsync(
          () => _createSolidPngBytes(240, 120),
        );
        Uint8List? poppedBytes;

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open_cropper'),
                    onPressed: () async {
                      poppedBytes = await Navigator.of(context).push<Uint8List>(
                        MaterialPageRoute(
                          builder: (_) =>
                              ImageCropperDialog(rawImageBytes: rectBytes!),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const ValueKey('open_cropper')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        // Allow async image decoding inside ImageCropperDialog.
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('square_crop_overlay')),
          findsOneWidget,
        );
        expect(find.text('1:1 Square'), findsOneWidget);

        // Exercise rotation before cropping.
        await tester.tap(find.byKey(const ValueKey('crop_rotate_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('crop_confirm_button')));
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });
        await tester.pumpAndSettle();

        expect(poppedBytes, isNotNull);
        expect(
          poppedBytes!.lengthInBytes,
          lessThanOrEqualTo(ProfileMediaPickerService.maxAvatarBytes),
        );
        final dims = await tester.runAsync(
          () => _decodeDimensions(poppedBytes!),
        );
        expect(dims!.width, dims.height);
        expect(dims.width, 512);
      },
    );

    testWidgets(
      'Selecting from gallery crops to square and uploads multipart avatar to /v1/customer/profile/avatar',
      (tester) async {
        final rawGalleryBytes = await tester.runAsync(
          () => _createSolidPngBytes(180, 100),
        );
        String? capturedMethod;
        String? capturedPath;
        String? capturedAuth;
        String? capturedBodySnippet;

        await SecureTokenStorage.instance.writeToken('sanctum_avatar_tok');
        AppController.instance.debugSetLoggedIn(true);

        ProfileMediaPickerService.instance.debugPickFromGalleryOverride =
            () async => GalleryPickResult(
                  status: GalleryPickStatus.picked,
                  bytes: rawGalleryBytes,
                  fileName: 'portrait.jpg',
                  mimeType: 'image/jpeg',
                );

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Ahmad',
                      'last_name': 'Karimi',
                      'user_name': 'ahmad_k',
                      'email': 'ahmad@example.com',
                      'phone': '+93701234567',
                    },
                    'customer': {'organization_name': 'Kabul Trading'},
                  },
                }),
                200,
              );
            }
            if (request.url.path.endsWith('/v1/customer/profile/avatar')) {
              capturedMethod = request.method;
              capturedPath = request.url.path;
              capturedAuth = request.headers['Authorization'];
              capturedBodySnippet = utf8.decode(
                request.bodyBytes.take(300).toList(),
                allowMalformed: true,
              );
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'photo_link': '/storage/avatars/ahmad_square.png',
                    },
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 200);
          }),
        );

        await tester.pumpWidget(_wrapApp(const EditProfileLayout()));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('edit_profile_change_photo_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('profile_photo_gallery_option')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pumpAndSettle();

        expect(find.byType(ImageCropperDialog), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('crop_confirm_button')));
        await _drainCropAndUploadAndSettle(tester);

        expect(capturedMethod, 'POST');
        expect(capturedPath, '/api/v1/customer/profile/avatar');
        expect(capturedAuth, 'Bearer sanctum_avatar_tok');
        expect(capturedBodySnippet, contains('name="avatar"'));
        expect(
          AppController.instance.userProfile.avatarUrl,
          'https://layatanahi.store/storage/avatars/ahmad_square.png',
        );
        expect(AppController.instance.userProfile.avatarBytes, isNotNull);
      },
    );
  });

  group('CustomerProfileService & EditProfileLayout backend contract', () {
    testWidgets(
      'uploadAvatar validates square dimensions, <= 5 MB size, and image mime before HTTP call',
      (tester) async {
        var httpCalled = false;
        ApiService.instance.setClientForTesting(
          MockClient((_) async {
            httpCalled = true;
            return http.Response('{}', 200);
          }),
        );

        final nonSquareBytes = await tester.runAsync(
          () => _createSolidPngBytes(120, 80),
        );
        final resNonSquare = await tester.runAsync(
          () => CustomerProfileService.instance.uploadAvatar(
            nonSquareBytes!,
            fileName: 'avatar.png',
          ),
        );
        expect(resNonSquare!.isSuccess, isFalse);
        expect(resNonSquare.statusCode, 422);
        expect(httpCalled, isFalse);

        final squareBytes = await tester.runAsync(
          () => _createSolidPngBytes(64, 64),
        );
        final resBadExt = await CustomerProfileService.instance.uploadAvatar(
          squareBytes!,
          fileName: 'avatar.gif',
        );
        expect(resBadExt.isSuccess, isFalse);
        expect(resBadExt.statusCode, 422);
        expect(httpCalled, isFalse);

        final oversized = Uint8List(
          ProfileMediaPickerService.maxAvatarBytes + 1,
        );
        final resLarge = await CustomerProfileService.instance.uploadAvatar(
          oversized,
          fileName: 'avatar.png',
        );
        expect(resLarge.isSuccess, isFalse);
        expect(resLarge.statusCode, 422);
        expect(httpCalled, isFalse);
      },
    );

    test(
      'fetchProfile populates UserProfile including organizationName/avatarUrl and serves 7-day offline cache',
      () async {
        await SecureTokenStorage.instance.writeToken('tok_profile_1');
        AppController.instance.debugSetLoggedIn(true);

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Sami',
                      'last_name': 'Noori',
                      'user_name': 'sami_n',
                      'email': 'sami@example.com',
                      'phone': '+93700000111',
                      'photo_link': '/storage/avatars/sami.webp',
                    },
                    'customer': {
                      'customer_first_name': 'Sami',
                      'customer_last_name': 'Noori',
                      'customer_phone': '+93700000111',
                      'organization_name': 'Herat Imports',
                    },
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        final res = await CustomerProfileService.instance.fetchProfile();
        expect(res.isSuccess, isTrue);
        expect(AppController.instance.userProfile.firstName, 'Sami');
        expect(AppController.instance.userProfile.lastName, 'Noori');
        expect(AppController.instance.userProfile.username, 'sami_n');
        expect(
          AppController.instance.userProfile.organizationName,
          'Herat Imports',
        );
        expect(
          AppController.instance.userProfile.avatarUrl,
          'https://layatanahi.store/storage/avatars/sami.webp',
        );

        // Simulate fresh cold start offline (active account username retained from
        // session storage, profile fields cleared) and verify 7-day cache restores it.
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: '',
            lastName: '',
            username: 'sami_n',
            phone: '',
            email: '',
          ),
        );
        final loaded = await CustomerProfileService.instance.loadCachedProfile();
        expect(loaded, isTrue);
        expect(AppController.instance.userProfile.firstName, 'Sami');
        expect(
          AppController.instance.userProfile.organizationName,
          'Herat Imports',
        );
        expect(
          AppController.instance.userProfile.avatarUrl,
          'https://layatanahi.store/storage/avatars/sami.webp',
        );
      },
    );

    testWidgets(
      'uploadAvatar fetches and caches the saved avatar URL when upload response omits it',
      (tester) async {
        await SecureTokenStorage.instance.writeToken('tok_avatar_cache');
        AppController.instance.debugSetLoggedIn(true);
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: 'Sami',
            lastName: 'Noori',
            username: 'sami_n',
            phone: '',
            email: 'sami@example.com',
          ),
        );

        var profileFetches = 0;
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.method == 'POST' &&
                request.url.path.endsWith('/v1/customer/profile/avatar')) {
              return http.Response(jsonEncode({'success': true}), 200);
            }
            if (request.method == 'GET' &&
                request.url.path.endsWith('/v1/customer/profile')) {
              profileFetches++;
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Sami',
                      'last_name': 'Noori',
                      'user_name': 'sami_n',
                      'email': 'sami@example.com',
                      'photo_link': '/storage/avatars/sami_new.webp',
                    },
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        final avatarBytes = await tester.runAsync(
          () => _createSolidPngBytes(64, 64),
        );
        final uploadResponse = await tester.runAsync(
          () => CustomerProfileService.instance.uploadAvatar(
            avatarBytes!,
            fileName: 'avatar.png',
          ),
        );

        expect(uploadResponse!.isSuccess, isTrue);
        expect(profileFetches, 1);
        expect(
          AppController.instance.userProfile.avatarUrl,
          'https://layatanahi.store/storage/avatars/sami_new.webp',
        );

        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: '',
            lastName: '',
            username: 'sami_n',
            phone: '',
            email: '',
          ),
        );
        expect(
          await CustomerProfileService.instance.loadCachedProfile(),
          isTrue,
        );
        expect(
          AppController.instance.userProfile.avatarUrl,
          'https://layatanahi.store/storage/avatars/sami_new.webp',
        );
      },
    );

    testWidgets(
      'EditProfileLayout enforces read-only email/username, sends PUT /v1/customer/profile, and stays open on 422 error',
      (tester) async {
        Map<String, dynamic>? sentBody;
        var returnError = true;

        await SecureTokenStorage.instance.writeToken('tok_edit_1');
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: 'Ahmad',
            lastName: 'Karimi',
            username: 'ahmad_k',
            phone: '+93701234567',
            email: 'ahmad@example.com',
            organizationName: 'Kabul Trading',
          ),
        );

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.method == 'GET' &&
                request.url.path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Ahmad',
                      'last_name': 'Karimi',
                      'user_name': 'ahmad_k',
                      'email': 'ahmad@example.com',
                      'phone': '+93701234567',
                    },
                    'customer': {'organization_name': 'Kabul Trading'},
                  },
                }),
                200,
              );
            }
            if (request.method == 'PUT' &&
                request.url.path.endsWith('/v1/customer/profile')) {
              sentBody = jsonDecode(request.body) as Map<String, dynamic>;
              if (returnError) {
                return http.Response(
                  jsonEncode({'message': 'The first name field is invalid.'}),
                  422,
                );
              }
              return http.Response(
                jsonEncode({'success': true, 'data': {}}),
                200,
              );
            }
            return http.Response('{}', 200);
          }),
        );

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('push_edit'),
                    onPressed: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EditProfileLayout(),
                        ),
                      );
                    },
                    child: const Text('Edit'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('push_edit')));
        await tester.pumpAndSettle();

        // Attempt to type into read-only email and username fields -> unchanged.
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_email_field')),
          'hacked@example.com',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_username_field')),
          'hacked_user',
        );

        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_first_name_field')),
          'Zabi',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_organization_field')),
          'Balkh Logistics',
        );

        // Tap Save while backend returns 422 -> page remains mounted.
        await tester.tap(
          find.byKey(const ValueKey('edit_profile_appbar_save')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(EditProfileLayout), findsOneWidget);
        expect(sentBody, {
          'first_name': 'Zabi',
          'last_name': 'Karimi',
          'phone': '+93701234567',
          'organization_name': 'Balkh Logistics',
        });
        expect(sentBody!.containsKey('email'), isFalse);
        expect(sentBody!.containsKey('username'), isFalse);
        expect(sentBody!.containsKey('user_name'), isFalse);

        // Now succeed -> pops EditProfileLayout and updates AppController.
        returnError = false;
        await tester.tap(
          find.byKey(const ValueKey('edit_profile_appbar_save')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(EditProfileLayout), findsNothing);
        expect(AppController.instance.userProfile.firstName, 'Zabi');
        expect(
          AppController.instance.userProfile.organizationName,
          'Balkh Logistics',
        );
      },
    );

    test(
      'syncLanguagePreference maps en->1, fa->2, ps->3 on PUT /v1/customer/profile/preferences when logged in',
      () async {
        final sentLangIds = <int>[];
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.method == 'PUT' &&
                request.url.path.endsWith('/v1/customer/profile/preferences')) {
              final map = jsonDecode(request.body) as Map<String, dynamic>;
              sentLangIds.add(map['language_id'] as int);
              return http.Response(jsonEncode({'success': true}), 200);
            }
            return http.Response('{}', 200);
          }),
        );

        // Guests must not trigger an authenticated preference request.
        final guestRes = await CustomerProfileService.instance
            .syncLanguagePreference(const Locale('ps'));
        expect(guestRes, isNull);
        expect(sentLangIds, isEmpty);

        await SecureTokenStorage.instance.writeToken('tok_lang_1');
        AppController.instance.debugSetLoggedIn(true);

        await CustomerProfileService.instance
            .syncLanguagePreference(const Locale('en'));
        await CustomerProfileService.instance
            .syncLanguagePreference(const Locale('fa', 'AF'));
        await CustomerProfileService.instance
            .syncLanguagePreference(const Locale('ps'));

        expect(sentLangIds, [1, 2, 3]);
      },
    );

    testWidgets(
      'UserAvatar renders 1:1 square fully-rounded circle with BoxFit.cover and no distortion for non-square images across header, nav rail, profile, and edit profile',
      (tester) async {
        final wideBytes = await tester.runAsync(
          () => _createSolidPngBytes(240, 100),
        );
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: 'Ahmad',
            lastName: 'Karimi',
            username: 'ahmad_k',
            phone: '+93701234567',
            email: 'ahmad@example.com',
            avatarBytes: wideBytes,
          ),
        );

        await tester.pumpWidget(
          _wrapApp(
            DefaultTabController(
              length: 4,
              child: Builder(
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      HomeTopAppBar(
                        brandColor: Colors.cyan,
                        scaffoldBg: Colors.white,
                        tabController: DefaultTabController.of(context),
                        barKey: const ValueKey('test_header_bar'),
                      ),
                      const Expanded(
                        child: Row(
                          children: [
                            AppNavRail(
                              currentIndex: 0,
                              onItemSelected: _noopInt,
                            ),
                            Expanded(child: ProfileLayout()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Check every rendered UserAvatar is strictly square (width == height)
        // and clipped with ClipOval + BoxFit.cover.
        final avatars = find.byType(UserAvatar);
        expect(avatars, findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          final avatarFinder = avatars.at(i);
          final size = tester.getSize(avatarFinder);
          expect(size.width, size.height);
          expect(
            find.descendant(of: avatarFinder, matching: find.byType(ClipOval)),
            findsOneWidget,
          );
          final img = tester.widget<Image>(
            find.descendant(of: avatarFinder, matching: find.byType(Image)),
          );
          expect(img.fit, BoxFit.cover);
          expect(img.alignment, Alignment.center);
        }

        // Also verify remote-URL UserAvatar passes no distorting cacheWidth/cacheHeight.
        await tester.pumpWidget(
          _wrapApp(
            const Scaffold(
              body: Center(
                child: UserAvatar(
                  imageUrl: 'https://layatanahi.store/storage/avatars/wide.jpg',
                  name: 'Ahmad Karimi',
                  radius: 24,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final cached = tester.widget<AppCachedImage>(
          find.byType(AppCachedImage),
        );
        expect(cached.fit, BoxFit.cover);
        expect(cached.width, 48);
        expect(cached.height, 48);
        expect(cached.cacheWidth, isNull);
        expect(cached.cacheHeight, isNull);
      },
    );

    testWidgets(
      'EditProfileLayout sends multipart image Content-Type and reverts local preview if upload fails',
      (tester) async {
        final rawGalleryBytes = await tester.runAsync(
          () => _createSolidPngBytes(120, 120),
        );
        final previousAvatar = await tester.runAsync(
          () => _createSolidPngBytes(40, 40),
        );
        String? capturedBody;

        await SecureTokenStorage.instance.writeToken('sanctum_avatar_tok');
        AppController.instance.debugSetLoggedIn(true);
        AppController.instance.updateUserProfile(
          UserProfile(
            firstName: 'Ahmad',
            lastName: 'Karimi',
            username: 'ahmad_k',
            phone: '+93701234567',
            email: 'ahmad@example.com',
            avatarBytes: previousAvatar,
          ),
        );

        ProfileMediaPickerService.instance.debugPickFromGalleryOverride =
            () async => GalleryPickResult(
                  status: GalleryPickStatus.picked,
                  bytes: rawGalleryBytes,
                  fileName: 'photo.png',
                  mimeType: 'image/png',
                );

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Ahmad',
                      'last_name': 'Karimi',
                      'user_name': 'ahmad_k',
                      'email': 'ahmad@example.com',
                    },
                  },
                }),
                200,
              );
            }
            if (request.url.path.endsWith('/v1/customer/profile/avatar')) {
              capturedBody = utf8.decode(
                request.bodyBytes.take(400).toList(),
                allowMalformed: true,
              );
              return http.Response(
                jsonEncode({'message': 'The avatar field must be an image.'}),
                422,
              );
            }
            return http.Response('{}', 200);
          }),
        );

        await tester.pumpWidget(_wrapApp(const EditProfileLayout()));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('edit_profile_change_photo_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('profile_photo_gallery_option')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pumpAndSettle();

        expect(find.byType(ImageCropperDialog), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('crop_confirm_button')));
        await _drainCropAndUploadAndSettle(tester);

        expect(capturedBody, contains('content-type: image/png'));
        expect(AppController.instance.userProfile.avatarBytes, previousAvatar);
        expect(AppToast.toastNotifier.value?.type, ToastType.error);
        expect(
          AppToast.toastNotifier.value?.message,
          contains('must be an image'),
        );
      },
    );
  });
}

void _noopInt(int _) {}
