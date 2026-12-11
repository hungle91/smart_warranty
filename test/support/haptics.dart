import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The haptic types the app asks for, in order, until the test ends.
List<Object?> recordHaptics(WidgetTester tester) {
  final buzzes = <Object?>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return buzzes;
}
