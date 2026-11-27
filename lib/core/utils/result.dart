import '../entitlements/feature_gate.dart';

sealed class AppFailure {
  const AppFailure([this.message]);
  final String? message;
}

class ValidationFailure extends AppFailure {
  const ValidationFailure([super.message, this.errors = const []]);
  final List<Enum> errors;
}

class StorageFullFailure extends AppFailure {
  const StorageFullFailure([super.message]);
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.message]);
}

class CryptoFailure extends AppFailure {
  const CryptoFailure([super.message]);
}

/// The DEK is gone from storage while a database still exists, as opposed to
/// a keystore that failed to answer, which a restart may fix.
class KeyMissingFailure extends CryptoFailure {
  const KeyMissingFailure([super.message]);
}

class PermissionDeniedFailure extends AppFailure {
  const PermissionDeniedFailure([super.message]);
}

class CancelledFailure extends AppFailure {
  const CancelledFailure([super.message]);
}

class BlockedFailure extends AppFailure {
  const BlockedFailure(this.reason);
  final BlockReason reason;
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message]);
}

/// Design section 4.4. A transient problem may clear on a restart, a
/// migration one needs a fixed app version, a corrupt file needs a snapshot.
enum DbOpenProblem { transient, corrupt, migration }

class DbOpenFailure extends UnknownFailure {
  const DbOpenFailure(this.problem, [super.message]);
  final DbOpenProblem problem;
}

sealed class Result<T> {
  const Result();
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}
