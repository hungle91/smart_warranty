import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'application/manage_classifier.dart';
import 'data/drift_classifier_repository.dart';
import 'domain/classifier.dart';
import 'domain/classifier_repository.dart';

final classifierRepositoryProvider =
    Provider.family<ClassifierRepository, ClassifierKind>(
      (ref, kind) => DriftClassifierRepository(
        ref.watch(appDatabaseProvider),
        kind,
        ref.watch(clockProvider),
      ),
    );

final manageClassifierProvider =
    Provider.family<ManageClassifier, ClassifierKind>(
      (ref, kind) =>
          ManageClassifier(ref.watch(classifierRepositoryProvider(kind))),
    );

final classifiersProvider =
    StreamProvider.family<List<Classifier>, (ClassifierKind, bool)>(
      (ref, args) => ref
          .watch(classifierRepositoryProvider(args.$1))
          .watchAll(includeHidden: args.$2),
    );
