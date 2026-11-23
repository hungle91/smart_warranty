import '../../../core/utils/text_fold.dart';

class Brand {
  Brand(this.name, List<String> aliases)
    : needles = {
        foldChars(name),
        for (final a in aliases) foldChars(a),
      }.toList();

  final String name;
  final List<String> needles;
}

class BrandCatalog {
  BrandCatalog(this.brands);

  factory BrandCatalog.fromJson(Map<String, dynamic> j) => BrandCatalog([
    for (final b in (j['brands'] as List).cast<Map<String, dynamic>>())
      Brand(
        b['name'] as String,
        (b['aliases'] as List?)?.cast<String>() ?? const [],
      ),
  ]);

  final List<Brand> brands;
}
