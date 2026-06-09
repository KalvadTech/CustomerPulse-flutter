import 'package:flutter/material.dart';
import 'customer_pulse_event_dispatcher.dart';
import 'customer_pulse_web_view.dart';

class CustomerPulsePage extends StatelessWidget {
  final String url;

  /// Dispatches survey lifecycle events to the host app. Forwarded to the
  /// underlying [CustomerPulseWebView].
  final CustomerPulseEventDispatcher? dispatcher;

  const CustomerPulsePage({super.key, required this.url, this.dispatcher});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      body: CustomerPulseWebView(url: url, dispatcher: dispatcher),
    );
  }
}
