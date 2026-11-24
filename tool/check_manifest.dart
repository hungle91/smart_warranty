import 'dart:io';

Set<String> usedPermissions(String manifest) => {
  for (final m in RegExp(
    r'<uses-permission(?:-sdk-23)?\b[^>]*?android:name="([^"]+)"',
  ).allMatches(manifest))
    m.group(1)!,
};

bool backupDisabled(String manifest) =>
    RegExp(r'<application\b[^>]*android:allowBackup="false"')
        .hasMatch(manifest);

Set<String> readAllowlist(String text) => {
  for (final raw in text.split('\n'))
    if (raw.trim().isNotEmpty && !raw.trim().startsWith('#')) raw.trim(),
};

/// Problems between a merged manifest and the reviewed permission list.
List<String> manifestProblems(String manifest, Set<String> allowed) {
  final used = usedPermissions(manifest);
  return [
    for (final p in (used.toList()..sort()))
      if (!allowed.contains(p)) 'permission not in the allowlist: $p',
    for (final p in (allowed.toList()..sort()))
      if (!used.contains(p)) 'allowlisted permission is gone: $p',
    if (!backupDisabled(manifest)) 'android:allowBackup is not "false"',
  ];
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'usage: dart run tool/check_manifest.dart <merged AndroidManifest.xml> <allowlist>',
    );
    exit(2);
  }
  final problems = manifestProblems(
    File(args[0]).readAsStringSync(),
    readAllowlist(File(args[1]).readAsStringSync()),
  );
  if (problems.isEmpty) {
    stdout.writeln('Manifest permissions match ${args[1]}.');
    return;
  }
  problems.forEach(stderr.writeln);
  stderr.writeln(
    'Review the new permission against design section 13 and NFR-08, then '
    'update the allowlist and docs/ANDROID_PERMISSIONS.md.',
  );
  exit(1);
}
