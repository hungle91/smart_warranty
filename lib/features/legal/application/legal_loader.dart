import '../domain/legal_doc.dart';

const _fallbackLocale = 'en';

/// Shows what is on the phone at once, then follows the website.
class LegalLoader {
  LegalLoader({
    required this.bundled,
    required this.cache,
    required this.fetcher,
  });

  final Future<String> Function(String name) bundled;
  final LegalCache cache;
  final LegalFetcher fetcher;

  Stream<String> watch(LegalDoc doc, String locale) async* {
    final name = doc.file(locale);
    final cached = await _cached(name);
    final shown = cached?.text ?? await _bundled(doc, locale);
    yield shown;

    final LegalText? fresh;
    try {
      fresh = await fetcher.fetch(name, etag: cached?.etag);
    } on Object {
      return;
    }
    if (fresh == null || !_plausible(fresh.text)) return;
    try {
      await cache.write(name, fresh);
    } on Object {
      // The text still shows this time.
    }
    if (fresh.text != shown) yield fresh.text;
  }

  Future<LegalText?> _cached(String name) async {
    try {
      return await cache.read(name);
    } on Object {
      return null;
    }
  }

  Future<String> _bundled(LegalDoc doc, String locale) async {
    try {
      return await bundled(doc.file(locale));
    } on Object {
      return bundled(doc.file(_fallbackLocale));
    }
  }

  /// A captive portal answers 200 with a web page.
  bool _plausible(String text) {
    final t = text.trimLeft();
    return t.isNotEmpty && !t.startsWith('<');
  }
}
