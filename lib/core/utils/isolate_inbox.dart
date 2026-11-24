import 'dart:async';

/// Messages from an isolate, taken one at a time with [next]. [close] ends the
/// wait, which then yields null, so a cancelled job does not hang.
class IsolateInbox {
  final _queue = <Object?>[];
  Completer<Object?>? _waiting;
  var _closed = false;

  void add(Object? message) {
    final waiting = _waiting;
    if (waiting != null) {
      _waiting = null;
      waiting.complete(message);
    } else {
      _queue.add(message);
    }
  }

  void close() {
    _closed = true;
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete(null);
  }

  Future<Object?> next() {
    if (_queue.isNotEmpty) return Future.value(_queue.removeAt(0));
    if (_closed) return Future.value();
    return (_waiting = Completer<Object?>()).future;
  }
}
