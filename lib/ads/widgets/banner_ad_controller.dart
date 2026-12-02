import 'package:material_ui/material_ui.dart';

import '../d_print.dart';

/// Global controller to manage banner ad visibility and live height when
/// overlays, dialogs, or drawers open/close.
class BannerAdController extends ChangeNotifier {
  static final BannerAdController _instance = BannerAdController._internal();
  factory BannerAdController() => _instance;
  BannerAdController._internal();

  static const _drawerToken = #smart_ads_drawer;
  static const _endDrawerToken = #smart_ads_end_drawer;

  final Set<Object> _activeBlockers = <Object>{};
  int _dialogCount = 0;
  double _activeBannerHeight = 0.0;

  bool get shouldHideBanner =>
      _dialogCount > 0 || _activeBlockers.isNotEmpty;

  /// The last reported height of a loaded banner widget, regardless of
  /// whether it is currently hidden by an overlay.
  double get activeBannerHeight => _activeBannerHeight;

  /// The effective banner height currently occupying layout space.
  /// Drops to `0.0` immediately while [shouldHideBanner] is `true`.
  double get effectiveBannerHeight =>
      shouldHideBanner ? 0.0 : _activeBannerHeight;

  /// Call this when a dialog is opened.
  void onDialogOpened() {
    final wasHidden = shouldHideBanner;
    _dialogCount++;
    if (!wasHidden && shouldHideBanner) {
      notifyListeners();
      dPrint('🙈 Banner hidden: Dialog opened (count: $_dialogCount)');
    }
  }

  /// Call this when a dialog is closed.
  void onDialogClosed() {
    final wasHidden = shouldHideBanner;
    _dialogCount = (_dialogCount - 1).clamp(0, 999);
    if (wasHidden && !shouldHideBanner) {
      notifyListeners();
      dPrint('👁️ Banner shown: All overlays closed');
    }
  }

  /// Hides banners for a specific [token] (e.g., a drawer, menu, or sheet).
  void addBlocker(Object token) {
    final wasHidden = shouldHideBanner;
    final added = _activeBlockers.add(token);
    if (added && !wasHidden && shouldHideBanner) {
      notifyListeners();
      dPrint('🙈 Banner hidden: Blocker added ($token)');
    }
  }

  /// Removes a previously added blocker [token].
  void removeBlocker(Object token) {
    final wasHidden = shouldHideBanner;
    final removed = _activeBlockers.remove(token);
    if (removed && wasHidden && !shouldHideBanner) {
      notifyListeners();
      dPrint('👁️ Banner shown: Blocker removed ($token)');
    }
  }

  /// Convenience callback for `Scaffold.onDrawerChanged`.
  void onDrawerChanged(bool isOpened) {
    if (isOpened) {
      addBlocker(_drawerToken);
    } else {
      removeBlocker(_drawerToken);
    }
  }

  /// Convenience callback for `Scaffold.onEndDrawerChanged`.
  void onEndDrawerChanged(bool isOpened) {
    if (isOpened) {
      addBlocker(_endDrawerToken);
    } else {
      removeBlocker(_endDrawerToken);
    }
  }

  /// Updates the live rendered height of the active banner ad.
  void setBannerHeight(double height) {
    final normalized = height < 0 ? 0.0 : height;
    if (_activeBannerHeight == normalized) return;
    _activeBannerHeight = normalized;
    notifyListeners();
  }

  /// Reset the state (useful for testing).
  void reset() {
    _dialogCount = 0;
    _activeBlockers.clear();
    _activeBannerHeight = 0.0;
    notifyListeners();
  }
}
