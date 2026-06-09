import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'customer_pulse_event_dispatcher.dart';
import 'customer_pulse_page.dart';
import 'customer_pulse_web_view.dart';
import 'customerpulse_flutter_platform_interface.dart';

/// An implementation of [CustomerpulseFlutterPlatform] that uses method channels.
class MethodChannelCustomerpulseFlutter extends CustomerpulseFlutterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('customerpulse_flutter');
  static const _baseUrl = 'https://survey.customerpulse.gov.ae/v2/';

  @override
  Future<bool> showSurveyPage(
    BuildContext context, {
    required String appId,
    required String linkOrToken,
    Map<String, String>? options,
    VoidCallback? onCompleted,
    VoidCallback? onError,
    VoidCallback? onDismissed,
  }) async {
    String url = "$_baseUrl$linkOrToken/${getParams(options)}";

    final dispatcher = CustomerPulseEventDispatcher(
      onCompleted: onCompleted,
      onError: onError,
      onDismissed: onDismissed,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            CustomerPulsePage(url: url, dispatcher: dispatcher),
      ),
    );
    // The route has popped. If the survey was not completed and the in-web-view
    // close event did not already fire the dismiss, treat the route pop (back
    // button, AppBar, programmatic pop) as a user-driven dismiss.
    dispatcher.fireDismissedIfNeeded();
    return true;
  }

  @override
  Future<bool> showSurveyBottomSheet(
    BuildContext context, {
    required String appId,
    required String linkOrToken,
    Map<String, String>? options,
    VoidCallback? onCompleted,
    VoidCallback? onError,
    VoidCallback? onDismissed,
  }) async {
    String url = "$_baseUrl$linkOrToken/${getParams(options)}";

    final dispatcher = CustomerPulseEventDispatcher(
      onCompleted: onCompleted,
      onError: onError,
      onDismissed: onDismissed,
    );

    // Do not await the sheet — preserve the original Future<bool> timing.
    // Attach a completion callback so a drag-down / barrier-tap dismiss fires
    // onDismissed exactly once (unless already completed/dismissed).
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return CustomerPulseWebView(url: url, dispatcher: dispatcher);
      },
    ).whenComplete(dispatcher.fireDismissedIfNeeded);
    return true;
  }

  String getParams(Map<String, String>? params) {
    if (params == null) return '';

    StringBuffer paramStr = StringBuffer('?');

    params.forEach((key, value) {
      if (paramStr.length > 1) paramStr.write('&');
      paramStr.write('$key=$value');
    });

    return paramStr.toString();
  }
}
