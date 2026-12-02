import 'package:material_ui/material_ui.dart';

import 'banner_ad_controller.dart';

/// A drop-in [Scaffold] wrapper that automatically hides banner ads when a
/// [drawer] or [endDrawer] opens and places [bannerAd] in a policy-safe slot
/// above [bottomNavigationBar] and below any [SnackBar].
class SmartScaffold extends StatelessWidget {
  const SmartScaffold({
    super.key,
    this.scaffoldKey,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.drawer,
    this.endDrawer,
    this.onDrawerChanged,
    this.onEndDrawerChanged,
    this.bottomNavigationBar,
    this.bannerAd,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.bannerController,
  });

  final Key? scaffoldKey;
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? drawer;
  final Widget? endDrawer;
  final DrawerCallback? onDrawerChanged;
  final DrawerCallback? onEndDrawerChanged;
  final Widget? bottomNavigationBar;
  final Widget? bannerAd;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final BannerAdController? bannerController;

  BannerAdController get _controller => bannerController ?? BannerAdController();

  void _handleDrawerChanged(bool isOpened) {
    _controller.onDrawerChanged(isOpened);
    onDrawerChanged?.call(isOpened);
  }

  void _handleEndDrawerChanged(bool isOpened) {
    _controller.onEndDrawerChanged(isOpened);
    onEndDrawerChanged?.call(isOpened);
  }

  Widget? _buildBottomArea() {
    if (bannerAd == null) return bottomNavigationBar;
    if (bottomNavigationBar == null) return bannerAd;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        bannerAd!,
        bottomNavigationBar!,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      drawer: drawer,
      endDrawer: endDrawer,
      onDrawerChanged: drawer != null ? _handleDrawerChanged : onDrawerChanged,
      onEndDrawerChanged:
          endDrawer != null ? _handleEndDrawerChanged : onEndDrawerChanged,
      bottomNavigationBar: _buildBottomArea(),
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}
