enum LegalDoc {
  privacy('privacy-policy'),
  terms('terms-of-service');

  const LegalDoc(this.base);

  final String base;

  String file(String locale) => '$base.$locale';
}

typedef LegalText = ({String text, String? etag});

abstract interface class LegalCache {
  Future<LegalText?> read(String name);
  Future<void> write(String name, LegalText value);
}

/// Null when nothing newer came back, whatever the reason.
abstract interface class LegalFetcher {
  Future<LegalText?> fetch(String name, {String? etag});
}
