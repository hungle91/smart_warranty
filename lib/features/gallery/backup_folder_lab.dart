import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/spacing.dart';
import '../../core/crypto/backup_cipher.dart';
import '../../core/utils/result.dart';
import '../backup/data/secure_backup_key_vault.dart';
import '../backup/data/workmanager_auto_backup_trigger.dart';
import '../backup/domain/auto_backup.dart';
import '../backup/domain/backup.dart';
import '../backup/domain/backup_folder.dart';
import '../backup/providers.dart';
import '../reminders/providers.dart';
import 'backup_folder_probe.dart';

const _mib = 1024 * 1024;

/// What the lab keys automatic backups with, so a tester can restore one.
const _labPassword = 'backup-lab-password';

/// Dev flavor only, and not translated: tries the backup folder on a real
/// device before automatic backups are built on it (design section 6.6).
class BackupFolderLabPage extends ConsumerStatefulWidget {
  const BackupFolderLabPage({super.key});

  @override
  ConsumerState<BackupFolderLabPage> createState() => _LabState();
}

class _LabState extends ConsumerState<BackupFolderLabPage> {
  BackupProbeFiles? _files;
  BackupFolderInfo? _folder;
  List<BackupFolderFile> _listed = const [];
  String _log = '';
  String _status = '';
  String _auto = '';
  bool _busy = false;

  BackupFolder get _api => ref.read(backupFolderProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _act(_open));
  }

  Future<String> _open() async {
    final files = await BackupProbeFiles.open();
    _files = files;
    if (!await files.token.exists()) return '';
    final folder = await _api.describe(await files.token.readAsString());
    if (folder case Err(:final failure)) {
      return 'Saved folder: ${failureText(failure)}';
    }
    _folder = (folder as Ok<BackupFolderInfo>).value;
    return '';
  }

  /// Runs one action at a time and shows what it returns.
  Future<void> _act(Future<String> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    String status;
    try {
      status = await action();
      await _reload();
    } on Object catch (e) {
      status = 'Failed: $e';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _status = status;
      });
    }
  }

  Future<void> _reload() async {
    final files = _files;
    final folder = _folder;
    if (files != null && await files.log.exists()) {
      final lines = await files.log.readAsLines();
      _log = lines.reversed.take(40).join('\n');
    } else {
      _log = '';
    }
    final listed = folder == null ? null : await _api.list(folder.token);
    _listed = listed is Ok<List<BackupFolderFile>> ? listed.value : const [];
    final (:config, :state) = await _store.read();
    _auto = [
      config.enabled ? 'on, ${config.frequency.name}' : 'off',
      if (config.paused) 'paused',
      'folder: ${config.folder?.name ?? 'none'}',
      'tag: ${config.installTag}',
      'last: ${state.lastSuccessAt?.toLocal() ?? 'never'}',
      '${state.versions} kept, ${state.lastBytes} B',
      if (state.problem case final problem?)
        'failing since ${state.failingSince?.toLocal()}: ${problem.name}, '
            '${state.detail}; tells at ${state.alertAt?.toLocal()}',
    ].join('\n');
  }

  AutoBackupStore get _store => ref.read(autoBackupStoreProvider);

  /// What the settings page will do, with a password the tester knows.
  Future<String> _turnOn() async {
    final key = await BackupCipher().deriveKey(_labPassword);
    if (await SecureBackupKeyVault().write(key) case Err(:final failure)) {
      return failureText(failure);
    }
    final tag = (await _store.read()).config.installTag;
    await _store.writeConfig(
      AutoBackupConfig(
        enabled: true,
        folder: _folder,
        installTag: tag.isEmpty ? newInstallTag(Random.secure()) : tag,
      ),
    );
    return 'Automatic backups are on. Password: $_labPassword';
  }

  Future<String> _turnOff() async {
    final tag = (await _store.read()).config.installTag;
    await _store.writeConfig(AutoBackupConfig(installTag: tag));
    await SecureBackupKeyVault().delete();
    await ref.read(autoBackupTriggerProvider).cancel();
    return 'Automatic backups are off';
  }

  Future<String> _backUpNow() async {
    final outcome = await ref.read(autoBackupRunnerProvider).run(asked: true);
    await ref.read(rescheduleNotificationsProvider)();
    return switch (outcome) {
      AutoBackupWritten(:final name, :final bytes, :final versions) =>
        'Wrote $name ($bytes B), $versions kept',
      AutoBackupSkipped(:final reason) => 'Nothing written: ${reason.name}',
      AutoBackupFailed(:final problem, :final failure) =>
        'Failed (${problem.name}): ${failureText(failure)}',
    };
  }

  /// Makes the next run due today, without waiting for tomorrow.
  Future<String> _forgetLast() async {
    await _store.writeState(const AutoBackupState());
    return 'As if no backup had been made yet';
  }

  Future<String> _askForRun(Duration delay) async {
    await WorkmanagerAutoBackupTrigger(delay: delay).request();
    return 'Asked for a background backup in ${delay.inMinutes} min. '
        'Leave the app, then come back and refresh.';
  }

  Future<String> _pick() async {
    final picked = await _api.pick();
    if (picked case Err(:final failure)) return failureText(failure);
    final folder = (picked as Ok<BackupFolderInfo?>).value;
    if (folder == null) return 'No folder picked';
    await _files!.token.writeAsString(folder.token, flush: true);
    _folder = folder;
    return 'Picked ${folder.name}';
  }

  Future<String> _release() async {
    await _api.release(_folder!.token);
    if (await _files!.token.exists()) await _files!.token.delete();
    _folder = null;
    return 'Access given back';
  }

  Future<String> _write(int bytes) => runBackupProbe(
    folder: _api,
    token: _folder!.token,
    bytes: bytes,
    files: _files!,
    now: DateTime.now(),
    origin: 'app',
  );

  Future<String> _schedule(Duration delay) async {
    await scheduleBackupProbe(
      token: _folder!.token,
      delay: delay,
      bytes: _mib,
      now: DateTime.now(),
    );
    return 'Asked for a background write in ${delay.inMinutes} min. '
        'Leave the app, then come back and refresh.';
  }

  Future<String> _removeProbes() async {
    final token = _folder!.token;
    final listed = await _api.list(token);
    if (listed case Err(:final failure)) return failureText(failure);
    var removed = 0;
    for (final f in (listed as Ok<List<BackupFolderFile>>).value) {
      if (!f.name.startsWith(backupProbePrefix)) continue;
      if (await _api.delete(token, f.name) is Ok) removed++;
    }
    return 'Removed $removed probe files';
  }

  Future<String> _clearLog() async {
    if (await _files!.log.exists()) await _files!.log.delete();
    return 'Log cleared';
  }

  /// A real backup of this app's data, timed, then removed again. Its
  /// password is random and thrown away, so the file that passes through the
  /// folder cannot be opened by anyone.
  Future<String> _measure() async {
    final random = Random.secure();
    final password = base64Url.encode([
      for (var i = 0; i < 18; i++) random.nextInt(256),
    ]);
    final watch = Stopwatch()..start();
    final job = ref
        .read(backupWriterProvider)
        .start(password, const BackupOptions());
    final last = await job.events.last;
    final made = watch.elapsed;
    if (last is! BackupReady) {
      return last is BackupFailed
          ? 'Backup failed: ${failureText(last.failure)}'
          : 'Backup stopped';
    }
    final file = File(last.path);
    try {
      watch.reset();
      final copied = await _api.copyIn(
        _folder!.token,
        file,
        'SmartWarranty-speed-test.swbackup',
      );
      final copy = watch.elapsed;
      if (copied case Err(:final failure)) {
        return 'Made ${_rate(last.bytes, made)}, '
            'copy failed: ${failureText(failure)}';
      }
      await _api.delete(
        _folder!.token,
        (copied as Ok<BackupFolderFile>).value.name,
      );
      return 'Backup of ${_mb(last.bytes)} MB: '
          'made ${_rate(last.bytes, made)}, copied ${_rate(last.bytes, copy)}';
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  static String _mb(int bytes) => (bytes / _mib).toStringAsFixed(1);

  static String _rate(int bytes, Duration time) {
    final seconds = max(time.inMilliseconds, 1) / 1000;
    return 'in ${seconds.toStringAsFixed(1)} s '
        '(${(bytes / _mib / seconds).toStringAsFixed(1)} MB/s)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final folder = _folder;
    final ready = !_busy && _files != null;
    final usable = ready && folder != null;

    Widget button(String label, Future<String> Function() action, bool on) =>
        FilledButton.tonal(
          onPressed: on ? () => _act(action) : null,
          child: Text(label),
        );
    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: Space.sm),
          ...children,
        ],
      ),
    );
    Widget row(List<Widget> buttons) =>
        Wrap(spacing: Space.sm, runSpacing: Space.sm, children: buttons);

    return Scaffold(
      appBar: AppBar(title: const Text('Backup folder lab')),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: SelectableText(_status),
            ),
          section('Folder', [
            Text(
              folder == null
                  ? 'None picked'
                  : '${folder.name}\n'
                        'place: ${folder.place.name}\n'
                        'provider: ${folder.provider}',
            ),
            const SizedBox(height: Space.sm),
            row([
              button('Pick a folder', _pick, ready),
              button('Give access back', _release, usable),
            ]),
          ]),
          section('Write now', [
            row([
              button('1 MB', () => _write(_mib), usable),
              button('64 MB', () => _write(64 * _mib), usable),
              button('Remove probe files', _removeProbes, usable),
            ]),
          ]),
          section('Write from a background job', [
            row([
              for (final minutes in const [1, 10, 30])
                button(
                  'In $minutes min',
                  () => _schedule(Duration(minutes: minutes)),
                  usable,
                ),
            ]),
          ]),
          section('Speed', [
            row([button('Time a real backup', _measure, usable)]),
          ]),
          section('Automatic backup', [
            Text(_auto),
            const SizedBox(height: Space.sm),
            row([
              button('Turn on here', _turnOn, usable),
              button('Turn off', _turnOff, ready),
              button('Back up now', _backUpNow, ready),
              button('Forget last backup', _forgetLast, ready),
              button('Job now', () => _askForRun(Duration.zero), ready),
              button(
                'Job as on leaving',
                () => _askForRun(autoBackupDelay),
                ready,
              ),
            ]),
          ]),
          section('Files in the folder (${_listed.length})', [
            for (final f in _listed)
              Text(
                '${f.name}  ${f.bytes == null ? '?' : _mb(f.bytes!)} MB',
                style: theme.textTheme.bodySmall,
              ),
          ]),
          section('Log, newest first', [
            row([
              button('Refresh', () async => '', ready),
              button('Clear', _clearLog, ready),
            ]),
            const SizedBox(height: Space.sm),
            SelectableText(_log, style: theme.textTheme.bodySmall),
          ]),
        ],
      ),
    );
  }
}
