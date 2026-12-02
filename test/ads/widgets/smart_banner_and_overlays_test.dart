import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:smart_google_ads/smart_google_ads.dart';

@GenerateNiceMocks([MockSpec<DrawerCallbackObserver>()])
import 'smart_banner_and_overlays_test.mocks.dart';

abstract class DrawerCallbackObserver {
  void onDrawerChanged(bool isOpened);
  void onEndDrawerChanged(bool isOpened);
}

void main() {
  group('SmartScaffold & SmartSnackBar & SmartDialog', () {
    late BannerAdController controller;
    late MockDrawerCallbackObserver mockObserver;

    setUp(() {
      controller = BannerAdController();
      controller.reset();
      mockObserver = MockDrawerCallbackObserver();
    });

    tearDown(() {
      controller.reset();
    });

    testWidgets(
      'SmartScaffold hides banner when drawer opens and restores when closed',
      (WidgetTester tester) async {
        final scaffoldKey = GlobalKey<ScaffoldState>();

        await tester.pumpWidget(
          MaterialApp(
            home: SmartScaffold(
              scaffoldKey: scaffoldKey,
              bannerController: controller,
              onDrawerChanged: mockObserver.onDrawerChanged,
              drawer: const Drawer(child: Text('Menu')),
              body: const Center(child: Text('Home')),
            ),
          ),
        );

        expect(controller.shouldHideBanner, isFalse);

        scaffoldKey.currentState!.openDrawer();
        await tester.pumpAndSettle();

        expect(controller.shouldHideBanner, isTrue);
        verify(mockObserver.onDrawerChanged(true)).called(1);

        scaffoldKey.currentState!.closeDrawer();
        await tester.pumpAndSettle();

        expect(controller.shouldHideBanner, isFalse);
        verify(mockObserver.onDrawerChanged(false)).called(1);
      },
    );

    testWidgets(
      'SmartScaffold hides banner when endDrawer opens and restores when closed',
      (WidgetTester tester) async {
        final scaffoldKey = GlobalKey<ScaffoldState>();

        await tester.pumpWidget(
          MaterialApp(
            home: SmartScaffold(
              scaffoldKey: scaffoldKey,
              bannerController: controller,
              onEndDrawerChanged: mockObserver.onEndDrawerChanged,
              endDrawer: const Drawer(child: Text('End Menu')),
              body: const Center(child: Text('Home')),
            ),
          ),
        );

        expect(controller.shouldHideBanner, isFalse);

        scaffoldKey.currentState!.openEndDrawer();
        await tester.pumpAndSettle();

        expect(controller.shouldHideBanner, isTrue);
        verify(mockObserver.onEndDrawerChanged(true)).called(1);

        scaffoldKey.currentState!.closeEndDrawer();
        await tester.pumpAndSettle();

        expect(controller.shouldHideBanner, isFalse);
        verify(mockObserver.onEndDrawerChanged(false)).called(1);
      },
    );

    testWidgets(
      'SmartScaffold places bannerAd above bottomNavigationBar and below SnackBar',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SmartScaffold(
              bannerController: controller,
              bannerAd: const SizedBox(
                key: Key('banner_slot'),
                height: 50,
                child: Text('Banner'),
              ),
              bottomNavigationBar: const SizedBox(
                key: Key('bottom_nav_slot'),
                height: 56,
                child: Text('BottomNav'),
              ),
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved!')),
                      );
                    },
                    child: const Text('Show SnackBar'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show SnackBar'));
        await tester.pumpAndSettle();

        final snackBarRect = tester.getRect(find.byType(SnackBar));
        final bannerRect = tester.getRect(find.byKey(const Key('banner_slot')));
        final navRect = tester.getRect(find.byKey(const Key('bottom_nav_slot')));

        // SnackBar is strictly above Banner, and Banner is above BottomNav.
        expect(snackBarRect.bottom, lessThanOrEqualTo(bannerRect.top));
        expect(bannerRect.bottom, lessThanOrEqualTo(navRect.top));
      },
    );

    testWidgets(
      'SmartSnackBar adjusts bottom offset in real time as banner height changes',
      (WidgetTester tester) async {
        controller.setBannerHeight(60.0);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () {
                      context.showSmartSnackBar(
                        content: const Text('Real-time SnackBar'),
                        bannerController: controller,
                      );
                    },
                    child: const Text('Trigger'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pumpAndSettle();

        final initialRect = tester.getRect(find.text('Real-time SnackBar'));

        // Banner grows to 100px -> SnackBar moves up by 40px in real time.
        controller.setBannerHeight(100.0);
        await tester.pumpAndSettle();
        final raisedRect = tester.getRect(find.text('Real-time SnackBar'));
        expect(raisedRect.bottom, lessThan(initialRect.bottom));

        // Banner hides (e.g. drawer opens) -> SnackBar moves down in real time.
        controller.onDrawerChanged(true);
        await tester.pumpAndSettle();
        final loweredRect = tester.getRect(find.text('Real-time SnackBar'));
        expect(loweredRect.bottom, greaterThan(initialRect.bottom));
      },
    );

    testWidgets(
      'SmartDialog.showMenu and showGeneralDialog hide banner during lifecycle',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        SmartDialog.showMenu<String>(
                          context: context,
                          position: const RelativeRect.fromLTRB(0, 0, 100, 100),
                          items: const [
                            PopupMenuItem<String>(
                              value: 'a',
                              child: Text('Item A'),
                            ),
                          ],
                        );
                      },
                      child: const Text('Open Menu'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        SmartDialog.showGeneralDialog<void>(
                          context: context,
                          barrierDismissible: true,
                          barrierLabel: 'Dismiss',
                          pageBuilder: (_, _, _) =>
                              const Center(child: Text('General Dialog')),
                        );
                      },
                      child: const Text('Open General'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(controller.shouldHideBanner, isFalse);

        await tester.tap(find.text('Open Menu'));
        await tester.pumpAndSettle();
        expect(controller.shouldHideBanner, isTrue);

        await tester.tap(find.text('Item A'));
        await tester.pumpAndSettle();
        expect(controller.shouldHideBanner, isFalse);

        await tester.tap(find.text('Open General'));
        await tester.pumpAndSettle();
        expect(controller.shouldHideBanner, isTrue);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(controller.shouldHideBanner, isFalse);
      },
    );
  });
}
