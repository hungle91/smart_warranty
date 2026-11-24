typedef BackupTables = Map<String, List<Map<String, dynamic>>>;

/// Brings the rows of an older backup up to the current schema. [steps] maps
/// a schema version to the step that turns it into the next one; a version
/// without a step needs no change.
class BackupMigrator {
  const BackupMigrator([this.steps = const {}]);

  final Map<int, BackupTables Function(BackupTables)> steps;

  BackupTables migrate(BackupTables tables, int from, int to) {
    var current = tables;
    for (var v = from; v < to; v++) {
      final step = steps[v];
      if (step != null) current = step(current);
    }
    return current;
  }
}
