/// What a category, room or member picker or filter ended up with: no constraint,
/// "nothing assigned", or one specific id.
class ClassifierChoice {
  const ClassifierChoice._(this.narrows, this.id);

  static const any = ClassifierChoice._(false, null);
  static const unassigned = ClassifierChoice._(true, null);
  factory ClassifierChoice.only(String id) => ClassifierChoice._(true, id);

  /// False only for [any].
  final bool narrows;
  final String? id;

  @override
  bool operator ==(Object other) =>
      other is ClassifierChoice && other.narrows == narrows && other.id == id;

  @override
  int get hashCode => Object.hash(narrows, id);
}
