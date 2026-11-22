const _dots = '••••••';

/// Always six dots, so the length of the serial is not revealed.
String maskSerial(String serial) =>
    serial.length <= 4 ? _dots : '$_dots${serial.substring(serial.length - 4)}';
