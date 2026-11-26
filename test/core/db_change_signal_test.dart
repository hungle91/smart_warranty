import 'dart:async';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/db_change_signal.dart';

void main() {
  test('a change sent from another isolate reaches the listener', () async {
    final heard = Completer<void>();
    final port = listenForDbChanges(heard.complete);
    addTearDown(port.close);
    await Isolate.run(notifyDbChanged);
    await heard.future.timeout(const Duration(seconds: 5));
  });

  test('a newer listener replaces an older one', () async {
    var old = 0;
    final first = listenForDbChanges(() => old++);
    addTearDown(first.close);
    final heard = Completer<void>();
    final second = listenForDbChanges(heard.complete);
    addTearDown(second.close);
    notifyDbChanged();
    await heard.future.timeout(const Duration(seconds: 5));
    expect(old, 0);
  });

  test('notifying with nobody listening is harmless', () {
    listenForDbChanges(() {}).close();
    expect(notifyDbChanged, returnsNormally);
  });
}
