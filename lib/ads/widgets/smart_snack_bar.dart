import 'package:material_ui/material_ui.dart';

import 'banner_ad_controller.dart';

/// Displays a [SnackBar] that listens to [BannerAdController] and adjusts its
/// bottom offset in real time whenever a banner ad loads, resizes, or hides.
class SmartSnackBar {
  const SmartSnackBar._();

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show({
    required BuildContext context,
    required Widget content,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
    Color? backgroundColor,
    EdgeInsetsGeometry margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ShapeBorder? shape,
    double? elevation,
    BannerAdController? bannerController,
  }) {
    final controller = bannerController ?? BannerAdController();
    final theme = Theme.of(context);
    final snackTheme = theme.snackBarTheme;
    final resolvedBg =
        backgroundColor ??
        snackTheme.backgroundColor ??
        theme.colorScheme.inverseSurface;
    final resolvedShape =
        shape ??
        snackTheme.shape ??
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        behavior: SnackBarBehavior.floating,
        content: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final bannerOffset = controller.effectiveBannerHeight;
            return AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: bannerOffset),
              child: Padding(
                padding: margin,
                child: Material(
                  color: resolvedBg,
                  elevation: elevation ?? snackTheme.elevation ?? 6,
                  shape: resolvedShape,
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultTextStyle(
                            style:
                                snackTheme.contentTextStyle ??
                                theme.textTheme.bodyMedium!.copyWith(
                                  color: theme.colorScheme.onInverseSurface,
                                ),
                            child: content,
                          ),
                        ),
                        if (action != null) ...[
                          const SizedBox(width: 8),
                          action,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Extension on [BuildContext] for displaying a banner-aware [SnackBar].
extension SmartSnackBarExtension on BuildContext {
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSmartSnackBar({
    required Widget content,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
    Color? backgroundColor,
    EdgeInsetsGeometry margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ShapeBorder? shape,
    double? elevation,
    BannerAdController? bannerController,
  }) {
    return SmartSnackBar.show(
      context: this,
      content: content,
      duration: duration,
      action: action,
      backgroundColor: backgroundColor,
      margin: margin,
      shape: shape,
      elevation: elevation,
      bannerController: bannerController,
    );
  }
}
