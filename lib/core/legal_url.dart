/// Adds `?language=<code>` so the site opens in the app's language.
String legalUrl(String base, String languageCode) {
  if (base.isEmpty) return base;
  final uri = Uri.parse(base);
  return uri
      .replace(
        queryParameters: {...uri.queryParameters, 'language': languageCode},
      )
      .toString();
}
