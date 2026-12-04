import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_google_ads/smart_google_ads.dart';

void main() {
  group('SmartBannerAdWidget failure fallback', () {
    const config = AdsConfig(
      bannerIds: PlatformAdIds(debug: 'banner-id', android: 'banner-id'),
      bannerEnabled: true,
      interstitialEnabled: false,
      nativeEnabled: false,
      appOpenEnabled: false,
      rewardedEnabled: false,
      directInterstitialEnabled: false,
      preloadEnabled: false,
    );

    setUp(() async {
      AdsService.reset();
      await AdsService.initialize(
        keyProvider: const DirectAdsKeyProvider(config),
        consentChecker: () async => true,
        sdkInitializer: () async {},
      );
      BannerAdController().reset();
    });

    tearDown(() {
      BannerAdController().reset();
      AdsService.reset();
    });

    testWidgets(
      'shows BannerAdShimmer by default when banner load fails, and hides on overlay',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: SmartBannerAdWidget()),
          ),
        );
        await tester.pump(const Duration(seconds: 31));
        await tester.pump();

        // Load failed in test environment -> shimmer stays visible by default.
        expect(find.byType(BannerAdShimmer), findsOneWidget);

        // Opening a drawer/dialog still hides the banner area for policy safety.
        BannerAdController().onDrawerChanged(true);
        await tester.pump();
        expect(find.byType(BannerAdShimmer), findsNothing);

        BannerAdController().onDrawerChanged(false);
        await tester.pump();
        expect(find.byType(BannerAdShimmer), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'uses custom errorWidget when provided on failure',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SmartBannerAdWidget(
                errorWidget: Text('Custom Fallback'),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 31));
        await tester.pump();

        expect(find.text('Custom Fallback'), findsOneWidget);
        expect(find.byType(BannerAdShimmer), findsNothing);
      },
    );
  });
}
