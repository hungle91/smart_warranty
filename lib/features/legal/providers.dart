import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/env.dart';
import 'application/legal_loader.dart';
import 'data/legal_io.dart';
import 'domain/legal_doc.dart';

final legalLoaderProvider = Provider<LegalLoader>(
  (ref) => LegalLoader(
    bundled: (name) => rootBundle.loadString('docs/legal/$name.md'),
    cache: FileLegalCache(
      () async =>
          Directory('${(await getApplicationSupportDirectory()).path}/legal'),
    ),
    fetcher: HttpLegalFetcher(Env.supportCdnBase),
  ),
);

typedef LegalKey = ({LegalDoc doc, String locale});

final legalTextProvider = StreamProvider.autoDispose.family<String, LegalKey>(
  (ref, key) => ref.watch(legalLoaderProvider).watch(key.doc, key.locale),
);
