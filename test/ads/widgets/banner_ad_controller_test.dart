import 'package:flutter_test/flutter_test.dart';
import 'package:smart_google_ads/smart_google_ads.dart';

void main() {
  group('BannerAdController', () {
    late BannerAdController controller;

    setUp(() {
      controller = BannerAdController();
      controller.reset();
    });

    tearDown(() {
      controller.reset();
    });

    test('starts visible with zero banner height', () {
      expect(controller.shouldHideBanner, isFalse);
      expect(controller.activeBannerHeight, equals(0.0));
      expect(controller.effectiveBannerHeight, equals(0.0));
    });

    test('addBlocker and removeBlocker manage visibility by token', () {
      const tokenA = 'menu_1';
      const tokenB = 'sheet_1';
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.addBlocker(tokenA);
      expect(controller.shouldHideBanner, isTrue);
      expect(notifications, equals(1));

      // Adding the same token twice is idempotent and does not double-notify.
      controller.addBlocker(tokenA);
      expect(controller.shouldHideBanner, isTrue);
      expect(notifications, equals(1));

      controller.addBlocker(tokenB);
      expect(controller.shouldHideBanner, isTrue);
      expect(notifications, equals(1));

      // Removing a non-existent token is a safe no-op.
      controller.removeBlocker('unknown');
      expect(controller.shouldHideBanner, isTrue);

      controller.removeBlocker(tokenA);
      expect(controller.shouldHideBanner, isTrue);
      expect(notifications, equals(1));

      controller.removeBlocker(tokenB);
      expect(controller.shouldHideBanner, isFalse);
      expect(notifications, equals(2));
    });

    test('onDrawerChanged and onEndDrawerChanged hide banner independently', () {
      controller.onDrawerChanged(true);
      expect(controller.shouldHideBanner, isTrue);

      controller.onEndDrawerChanged(true);
      expect(controller.shouldHideBanner, isTrue);

      controller.onDrawerChanged(false);
      expect(controller.shouldHideBanner, isTrue);

      controller.onEndDrawerChanged(false);
      expect(controller.shouldHideBanner, isFalse);
    });

    test('combines legacy dialog count with drawer and keyed blockers safely', () {
      controller.onDialogOpened();
      controller.onDrawerChanged(true);
      expect(controller.shouldHideBanner, isTrue);

      controller.onDialogClosed();
      expect(controller.shouldHideBanner, isTrue);

      controller.onDrawerChanged(false);
      expect(controller.shouldHideBanner, isFalse);
    });

    test('tracks activeBannerHeight and clamps negative values', () {
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setBannerHeight(60.0);
      expect(controller.activeBannerHeight, equals(60.0));
      expect(controller.effectiveBannerHeight, equals(60.0));
      expect(notifications, equals(1));

      // Setting identical height does not redundantly notify.
      controller.setBannerHeight(60.0);
      expect(notifications, equals(1));

      controller.setBannerHeight(-12.0);
      expect(controller.activeBannerHeight, equals(0.0));
      expect(notifications, equals(2));
    });

    test('effectiveBannerHeight drops to zero while banner is hidden', () {
      controller.setBannerHeight(50.0);
      expect(controller.effectiveBannerHeight, equals(50.0));

      controller.onDrawerChanged(true);
      expect(controller.activeBannerHeight, equals(50.0));
      expect(controller.effectiveBannerHeight, equals(0.0));

      controller.onDrawerChanged(false);
      expect(controller.effectiveBannerHeight, equals(50.0));
    });

    test('reset clears blockers, dialog count, and activeBannerHeight', () {
      controller.onDialogOpened();
      controller.onDrawerChanged(true);
      controller.addBlocker('custom');
      controller.setBannerHeight(64.0);

      controller.reset();

      expect(controller.shouldHideBanner, isFalse);
      expect(controller.activeBannerHeight, equals(0.0));
      expect(controller.effectiveBannerHeight, equals(0.0));
    });
  });
}
