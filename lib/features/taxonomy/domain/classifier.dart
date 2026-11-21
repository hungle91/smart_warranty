enum ClassifierKind { category, room }

enum ClassifierError {
  nameRequired,
  nameTooLong,
  nameDuplicate,
  systemProtected,
}

class Classifier {
  const Classifier({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isSystem,
    required this.isHidden,
    required this.sortOrder,
  });

  final String id;

  /// Null on system items means "use the localized default for [id]".
  final String? name;
  final String iconKey;
  final bool isSystem;
  final bool isHidden;
  final int sortOrder;
}

const classifierNameMaxLength = 40;

List<ClassifierError> validateClassifierName(
  String name,
  Iterable<String> otherDisplayNames,
) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return [ClassifierError.nameRequired];
  final errors = <ClassifierError>[];
  if (trimmed.length > classifierNameMaxLength) {
    errors.add(ClassifierError.nameTooLong);
  }
  final key = trimmed.toLowerCase();
  if (otherDisplayNames.any((n) => n.trim().toLowerCase() == key)) {
    errors.add(ClassifierError.nameDuplicate);
  }
  return errors;
}
