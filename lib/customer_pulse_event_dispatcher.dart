import 'package:flutter/foundation.dart';

/// The lifecycle event a survey can emit to the host app.
///
/// The web survey posts string events through the `Android` JavaScript
/// handler (e.g. `so-widget-completed`). [CustomerPulseSurveyEvent.fromJs]
/// maps those raw strings onto this enum so the routing logic has a single,
/// testable surface.
enum CustomerPulseSurveyEvent {
  /// `so-widget-completed` — the survey was submitted successfully.
  completed,

  /// `so-widget-error` — the survey reported an error. The survey is *not*
  /// torn down on this event (mirrors the native SDKs).
  error,

  /// `so-widget-closed` — the survey requested to be closed from inside the
  /// web content (as opposed to the user dismissing the host route/sheet).
  closed,

  /// `open` — the survey signalled it is open. No host action required.
  open,

  /// Any event string we do not recognise. Logged, otherwise ignored.
  unknown;

  /// Maps a raw JavaScript event string onto a [CustomerPulseSurveyEvent].
  ///
  /// Unrecognised strings (including `null`) map to
  /// [CustomerPulseSurveyEvent.unknown].
  static CustomerPulseSurveyEvent fromJs(Object? raw) {
    switch (raw) {
      case 'so-widget-completed':
        return CustomerPulseSurveyEvent.completed;
      case 'so-widget-error':
        return CustomerPulseSurveyEvent.error;
      case 'so-widget-closed':
        return CustomerPulseSurveyEvent.closed;
      case 'open':
        return CustomerPulseSurveyEvent.open;
      default:
        return CustomerPulseSurveyEvent.unknown;
    }
  }
}

/// Owns the lifecycle callbacks for a single survey presentation and the flags
/// that guarantee correct, single-fire dispatch.
///
/// This is the single source of truth for "has `onDismissed` fired?". Both the
/// in-web-view JavaScript handler ([CustomerPulseWebView]) and the host
/// route/sheet-close path ([MethodChannelCustomerpulseFlutter]) consult the
/// same instance, so a dismiss can never double-fire and never fires after a
/// completion.
///
/// Dispatch rules:
/// - `onCompleted` fires once, and marks the survey completed so a subsequent
///   dismiss is suppressed.
/// - `onError` fires every time an error event arrives and never closes the
///   survey or affects the dismiss guard.
/// - `onDismissed` fires at most once, and never after a completion.
class CustomerPulseEventDispatcher {
  CustomerPulseEventDispatcher({
    this.onCompleted,
    this.onError,
    this.onDismissed,
  });

  /// Called once when the survey is submitted successfully.
  final VoidCallback? onCompleted;

  /// Called whenever the survey reports an error. Does not tear down the
  /// survey.
  final VoidCallback? onError;

  /// Called at most once when the survey is dismissed without completing.
  final VoidCallback? onDismissed;

  bool _completed = false;
  bool _dismissedFired = false;

  /// Whether the survey has been completed. Once set, [fireDismissedIfNeeded]
  /// becomes a no-op.
  bool get completed => _completed;

  /// Whether [onDismissed] has already fired.
  bool get dismissedFired => _dismissedFired;

  /// Fires [onCompleted] exactly once and marks the survey completed.
  void fireCompleted() {
    if (_completed) return;
    _completed = true;
    onCompleted?.call();
  }

  /// Fires [onError]. Errors may occur repeatedly and never affect the
  /// completion or dismiss guards.
  void fireError() {
    onError?.call();
  }

  /// Fires [onDismissed] at most once, and never after a completion.
  ///
  /// Used by both the `so-widget-closed` JavaScript event and the host
  /// route/sheet-close path, so it is safe to call from either (or both).
  void fireDismissedIfNeeded() {
    if (_completed || _dismissedFired) return;
    _dismissedFired = true;
    onDismissed?.call();
  }
}
