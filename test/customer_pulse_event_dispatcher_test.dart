import 'package:customerpulse_flutter/customer_pulse_event_dispatcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomerPulseSurveyEvent.fromJs', () {
    test('maps known event strings', () {
      expect(CustomerPulseSurveyEvent.fromJs('so-widget-completed'),
          CustomerPulseSurveyEvent.completed);
      expect(CustomerPulseSurveyEvent.fromJs('so-widget-error'),
          CustomerPulseSurveyEvent.error);
      expect(CustomerPulseSurveyEvent.fromJs('so-widget-closed'),
          CustomerPulseSurveyEvent.closed);
      expect(CustomerPulseSurveyEvent.fromJs('open'),
          CustomerPulseSurveyEvent.open);
    });

    test('maps unknown / null to unknown', () {
      expect(CustomerPulseSurveyEvent.fromJs('something-else'),
          CustomerPulseSurveyEvent.unknown);
      expect(CustomerPulseSurveyEvent.fromJs(null),
          CustomerPulseSurveyEvent.unknown);
    });
  });

  group('CustomerPulseEventDispatcher dispatch', () {
    late int completed;
    late int errored;
    late int dismissed;
    late CustomerPulseEventDispatcher dispatcher;

    setUp(() {
      completed = 0;
      errored = 0;
      dismissed = 0;
      dispatcher = CustomerPulseEventDispatcher(
        onCompleted: () => completed++,
        onError: () => errored++,
        onDismissed: () => dismissed++,
      );
    });

    test('fireCompleted fires onCompleted once and marks completed', () {
      dispatcher.fireCompleted();
      expect(completed, 1);
      expect(dispatcher.completed, isTrue);

      // Idempotent: a second completion does not re-fire.
      dispatcher.fireCompleted();
      expect(completed, 1);
    });

    test('fireError fires onError and never closes/guards', () {
      dispatcher.fireError();
      dispatcher.fireError();
      expect(errored, 2);
      expect(dispatcher.completed, isFalse);
      expect(dispatcher.dismissedFired, isFalse);
      // Dismiss is still possible after an error.
      dispatcher.fireDismissedIfNeeded();
      expect(dismissed, 1);
    });

    test('fireDismissedIfNeeded fires onDismissed exactly once', () {
      dispatcher.fireDismissedIfNeeded();
      expect(dismissed, 1);
      expect(dispatcher.dismissedFired, isTrue);

      // Second call (e.g. so-widget-closed then route pop) does not re-fire.
      dispatcher.fireDismissedIfNeeded();
      expect(dismissed, 1);
    });

    test('dismiss does NOT fire after completion', () {
      dispatcher.fireCompleted();
      dispatcher.fireDismissedIfNeeded();
      expect(completed, 1);
      expect(dismissed, 0);
    });

    test('completion after a dismiss still fires (guards are independent)', () {
      dispatcher.fireDismissedIfNeeded();
      dispatcher.fireCompleted();
      expect(dismissed, 1);
      expect(completed, 1);
    });

    test('null callbacks are safe no-ops', () {
      final bare = CustomerPulseEventDispatcher();
      // Purpose of this test: a dispatcher with null callbacks never throws.
      // (State-transition behavior is covered by the dispatch tests above.)
      expect(bare.fireCompleted, returnsNormally);
      expect(bare.fireError, returnsNormally);
      expect(bare.fireDismissedIfNeeded, returnsNormally);
    });
  });
}
