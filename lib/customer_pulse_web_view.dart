import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'customer_pulse_event_dispatcher.dart';

class CustomerPulseWebView extends StatefulWidget {
  final String url;

  /// Dispatches survey lifecycle events to the host app. When omitted the
  /// web view still closes itself on `so-widget-completed`/`so-widget-closed`
  /// exactly as before, the callbacks are simply no-ops.
  final CustomerPulseEventDispatcher? dispatcher;

  const CustomerPulseWebView({super.key, required this.url, this.dispatcher});

  @override
  State<CustomerPulseWebView> createState() => _CustomerPulseWebViewState();
}

class _CustomerPulseWebViewState extends State<CustomerPulseWebView> {
  @override
  Widget build(BuildContext context) {
    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(widget.url)),
      onWebViewCreated: (controller) {
        final webViewController = controller;

        // Register JavaScript handler
        webViewController.addJavaScriptHandler(
          handlerName: 'Android',
          callback: (args) {
            log("JavaScript sent: ${args.isNotEmpty ? args[0] : null}");
            final event = CustomerPulseSurveyEvent.fromJs(
                args.isNotEmpty ? args[0] : null);
            switch (event) {
              case CustomerPulseSurveyEvent.completed:
                widget.dispatcher?.fireCompleted();
                close(context);
                break;
              case CustomerPulseSurveyEvent.error:
                // Mirror native: errors surface to the host but do not tear
                // down the survey.
                widget.dispatcher?.fireError();
                break;
              case CustomerPulseSurveyEvent.closed:
                widget.dispatcher?.fireDismissedIfNeeded();
                close(context);
                break;
              case CustomerPulseSurveyEvent.open:
                break;
              case CustomerPulseSurveyEvent.unknown:
                log("JsEvent: Event Case Not Implemented");
                break;
            }
            // Handle the event or perform any operation you need here
            return 'Event Received!';
          },
        );
      },
    );
  }

  void close(BuildContext context) {
    Navigator.of(context).pop();
  }
}
