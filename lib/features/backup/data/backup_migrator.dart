typedef BackupTables = Map<String, List<Map<String, dynamic>>>;

class BackupMigrator {
  const BackupMigrator([this.steps = const {}]);

  /// Runs on a worker isolate: a step must not capture state that cannot be
  /// sent there, such as the database.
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
