import 'package:flutter/material.dart';
import 'customerpulse_flutter_platform_interface.dart';

class CustomerPulseFlutter {
  /// Presents the survey in a full page route.
  ///
  /// Optional lifecycle callbacks let the host app observe the survey:
  /// - [onCompleted] fires once when the survey is submitted successfully.
  /// - [onError] fires when the survey reports an error (the survey stays
  ///   open, mirroring the native SDKs).
  /// - [onDismissed] fires exactly once when the survey is closed without
  ///   completing (back button, AppBar, or in-survey close), and never after
  ///   [onCompleted].
  Future<bool> showSurveyPage(BuildContext context,
      {required String appId,
      required String linkOrToken,
      Map<String, String>? options,
      VoidCallback? onCompleted,
      VoidCallback? onError,
      VoidCallback? onDismissed}) {
    return CustomerpulseFlutterPlatform.instance.showSurveyPage(
      context,
      appId: appId,
      linkOrToken: linkOrToken,
      options: options,
      onCompleted: onCompleted,
      onError: onError,
      onDismissed: onDismissed,
    );
  }

  /// Presents the survey in a modal bottom sheet.
  ///
  /// Optional lifecycle callbacks let the host app observe the survey:
  /// - [onCompleted] fires once when the survey is submitted successfully.
  /// - [onError] fires when the survey reports an error (the survey stays
  ///   open, mirroring the native SDKs).
  /// - [onDismissed] fires exactly once when the survey is closed without
  ///   completing (drag-down, barrier tap, or in-survey close), and never
  ///   after [onCompleted].
  Future<bool> showSurveyBottomSheet(BuildContext context,
      {required String appId,
      required String linkOrToken,
      Map<String, String>? options,
      VoidCallback? onCompleted,
      VoidCallback? onError,
      VoidCallback? onDismissed}) {
    return CustomerpulseFlutterPlatform.instance.showSurveyBottomSheet(
      context,
      appId: appId,
      linkOrToken: linkOrToken,
      options: options,
      onCompleted: onCompleted,
      onError: onError,
      onDismissed: onDismissed,
    );
  }
}
