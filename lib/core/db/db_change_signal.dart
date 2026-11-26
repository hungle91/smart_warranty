import 'dart:isolate';
import 'dart:ui';

const _portName = 'smart_warranty/db_changed';

/// Notification actions and the daily job write the database from their own
/// isolates, which Drift streams in the UI isolate cannot see. They call
/// [notifyDbChanged] afterwards so the open screens refresh.
ReceivePort listenForDbChanges(void Function() onChange) {
  final port = ReceivePort();
  // A mapping left by a UI isolate that has since died would point nowhere.
  IsolateNameServer.removePortNameMapping(_portName);
  IsolateNameServer.registerPortWithName(port.sendPort, _portName);
  port.listen((_) => onChange());
  return port;
}

/// Does nothing when the app is not running.
void notifyDbChanged() =>
    IsolateNameServer.lookupPortByName(_portName)?.send(null);
