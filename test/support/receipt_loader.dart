import 'dart:convert';
import 'dart:io';

import 'package:smart_warranty/features/scan/domain/brand_catalog.dart';
import 'package:smart_warranty/features/scan/domain/receipt_parser.dart';
import 'package:smart_warranty/features/scan/domain/receipt_rules.dart';

ReceiptParser loadReceiptParser() {
  final rules = <String, ReceiptRules>{};
  for (final f in Directory('assets/ocr').listSync().whereType<File>()) {
    final code = RegExp(r'rules_(.+)\.json$').firstMatch(f.path)!.group(1)!;
    rules[code] = ReceiptRules.fromJson(
      jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    );
  }
  final brands = BrandCatalog.fromJson(
    jsonDecode(File('assets/brands.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  return ReceiptParser(rules: rules, brands: brands);
}
