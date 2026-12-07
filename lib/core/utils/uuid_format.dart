final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// True for the 8-4-4-4-12 hex form; such an id is safe in a file name.
bool isUuid(String s) => _uuid.hasMatch(s);
