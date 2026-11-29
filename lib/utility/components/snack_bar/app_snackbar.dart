// utility/components/common/app_snackbar.dart
import 'package:flutter/material.dart';
import 'package:one_ai/model/enums/snackbar_type.dart';
import 'package:one_ai/utility/components/snack_bar/app_snackbar_view.dart';
import 'package:stacked_services/stacked_services.dart';

class AppSnackbar {
  OverlayEntry? _entry;
  GlobalKey<AppSnackbarViewState>? _viewKey;

  // ---- Simple API for ViewModels ----
  void showNormal(String message, {String? title}) =>
      show(message: message, title: title, type: SnackbarType.normal);

  void showSuccess(String message, {String? title}) =>
      show(message: message, title: title, type: SnackbarType.success);

  void showError(String message, {String? title}) =>
      show(message: message, title: title, type: SnackbarType.error);

  // ---- Full API (kept for the rare custom case) ----
  void show({
    required String message,
    String? title,
    SnackbarType type = SnackbarType.normal,
    Duration duration = const Duration(seconds: 3),
    Color? backgroundColor,
    BorderSide? border,
    double? borderRadius,
    TextStyle? textStyle,
    TextStyle? titleStyle,
  }) {
    final overlay = StackedService.navigatorKey?.currentState?.overlay;
    if (overlay == null) return;

    _removeImmediately();

    final key = GlobalKey<AppSnackbarViewState>();
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder:
          (_) => AppSnackbarView(
            key: key,
            message: message,
            title: title,
            type: type,
            duration: duration,
            backgroundColor: backgroundColor,
            border: border,
            borderRadius: borderRadius,
            textStyle: textStyle,
            titleStyle: titleStyle,
            onClosed: () {
              // Only clear if this entry is still the active one
              if (_entry == entry) {
                entry.remove();
                _entry = null;
                _viewKey = null;
              }
            },
          ),
    );

    _entry = entry;
    _viewKey = key;
    overlay.insert(entry);
  }

  void dismiss() => _viewKey?.currentState?.dismiss();

  void _removeImmediately() {
    _entry?.remove();
    _entry = null;
    _viewKey = null;
  }
}
