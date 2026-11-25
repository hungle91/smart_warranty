import 'dart:io';

class DomainCoverage {
  const DomainCoverage({required this.found, required this.hit});

  final int found;
  final int hit;

  double get percent => found == 0 ? 0 : 100 * hit / found;
}

String normalize(String path) => path.replaceAll(r'\', '/');

bool isDomainFile(String path) {
  final p = normalize(path);
  return p.contains('/domain/') &&
      p.endsWith('.dart') &&
      !p.endsWith('.freezed.dart') &&
      !p.endsWith('.g.dart');
}

/// Line coverage over the domain files in [lcov]; [files] collects their paths.
DomainCoverage domainCoverage(String lcov, {Set<String>? files}) {
  var found = 0;
  var hit = 0;
  String? current;
  for (final raw in lcov.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('SF:')) {
      current = normalize(line.substring(3));
      if (isDomainFile(current)) files?.add(current);
    } else if (current != null && isDomainFile(current)) {
      if (line.startsWith('LF:')) found += int.parse(line.substring(3));
      if (line.startsWith('LH:')) hit += int.parse(line.substring(3));
    }
  }
  return DomainCoverage(found: found, hit: hit);
}

void main(List<String> args) {
  final lcovPath = args.isNotEmpty ? args[0] : 'coverage/lcov.info';
  final threshold = args.length > 1 ? double.parse(args[1]) : 90.0;
  final lcovFile = File(lcovPath);
  if (!lcovFile.existsSync()) {
    stderr.writeln('$lcovPath not found: run `flutter test --coverage` first.');
    exit(2);
  }
  final measured = <String>{};
  final result = domainCoverage(lcovFile.readAsStringSync(), files: measured);

  final absent = [
    for (final e in Directory('lib').listSync(recursive: true))
      if (e is File && isDomainFile(e.path))
        if (!measured.contains(normalize(e.path))) normalize(e.path),
  ]..sort();
  if (absent.isNotEmpty) {
    stdout.writeln(
      'warning: ${absent.length} domain file(s) are not in lcov '
      '(no test loads them, or they have no executable lines):',
    );
    for (final f in absent) {
      stdout.writeln('  $f');
    }
  }

  stdout.writeln(
    'Domain coverage: ${result.percent.toStringAsFixed(1)}% '
    '(${result.hit}/${result.found} lines, ${measured.length} files), '
    'threshold ${threshold.toStringAsFixed(0)}%',
  );
  if (result.found == 0 || result.percent < threshold) {
    stderr.writeln('Domain coverage is below the threshold.');
    exit(1);
  }
}
