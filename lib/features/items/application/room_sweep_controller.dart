import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../entitlements/providers.dart';
import '../domain/item.dart';
import '../domain/item_validation.dart';
import '../providers.dart';

part 'room_sweep_controller.freezed.dart';

/// Keeps the photo apart from the one of the new-item form, also when it is
/// recovered after Android killed the app under the camera.
const roomSweepStripKey = 'sweep';

/// Its name says nothing about the item.
const _otherCategoryId = 'sys_cat_other';

enum SweepStage { room, item, done }

@freezed
abstract class RoomSweepState with _$RoomSweepState {
  const RoomSweepState._();

  const factory RoomSweepState({
    @Default(SweepStage.room) SweepStage stage,
    String? roomId,
    String? categoryId,
    @Default('') String name,

    /// The name the category filled in, so another category may replace it.
    @Default('') String autoName,
    ItemError? nameError,
    @Default(false) bool saving,

    /// Null until the Free item limit is checked.
    GateResult? gate,

    /// Items added since the page opened, oldest first.
    @Default(<String>[]) List<String> savedIds,
  }) = _RoomSweepState;

  /// Nothing entered for the current item; its photo is in the strip.
  bool get blank => name.trim().isEmpty && categoryId == null;
}

sealed class SweepOutcome {
  const SweepOutcome();
}

class SweepSaved extends SweepOutcome {
  const SweepSaved(this.item, this.failedPhotos);
  final Item item;
  final int failedPhotos;
}

class SweepInvalid extends SweepOutcome {
  const SweepInvalid(this.error);
  final ItemError error;
}

class SweepFailed extends SweepOutcome {
  const SweepFailed(this.failure);
  final AppFailure failure;
}

class SweepBusy extends SweepOutcome {
  const SweepBusy();
}

final roomSweepProvider =
    NotifierProvider.autoDispose<RoomSweepController, RoomSweepState>(
      RoomSweepController.new,
    );

/// Adds items one after another, room by room (#274). Each item is saved
/// before the next one starts.
class RoomSweepController extends Notifier<RoomSweepState> {
  static final _strip = attachmentStripProvider(roomSweepStripKey);

  @override
  RoomSweepState build() {
    // Keeps the staged photo as long as this page is open.
    ref.listen(_strip, (_, _) {});
    ref.listen(entitlementProvider, (_, _) => _checkLimit());
    Future.microtask(_checkLimit);
    return const RoomSweepState();
  }

  Future<void> _checkLimit() async {
    if (!ref.mounted) return;
    GateResult gate;
    try {
      gate = await ref.read(featureGateProvider)(const AddItem());
    } on Object {
      // Fails open, as the new-item form does.
      gate = const Allowed();
    }
    if (ref.mounted) state = state.copyWith(gate: gate);
  }

  void pickRoom(String? id) =>
      state = state.copyWith(stage: SweepStage.item, roomId: id);

  void show(SweepStage stage) => state = state.copyWith(stage: stage);

  void setName(String name) =>
      state = state.copyWith(name: name, autoName: '', nameError: null);

  /// [displayName] becomes the item's name unless the user typed one.
  void pickCategory(String? id, String? displayName) {
    final typed = state.name.trim().isNotEmpty && state.name != state.autoName;
    if (typed) {
      state = state.copyWith(categoryId: id);
      return;
    }
    final name = id == null || id == _otherCategoryId ? '' : displayName ?? '';
    state = state.copyWith(
      categoryId: id,
      name: name,
      autoName: name,
      nameError: null,
    );
  }

  /// Returns the failure to show, or null on success or cancel.
  Future<AppFailure?> takePhoto(PickSource source) async {
    final strip = ref.read(_strip.notifier);
    final before = [for (final s in ref.read(_strip).staged) s.id];
    final failure = await strip.add(source, AttachmentKind.photo);
    if (!ref.mounted) return failure;
    if (ref.read(_strip).staged.length > before.length) {
      for (final id in before) {
        await strip.removeStaged(id);
      }
    }
    return failure;
  }

  Future<void> removePhoto(String id) =>
      ref.read(_strip.notifier).removeStaged(id);

  Future<SweepOutcome> save() async {
    if (state.saving || ref.read(_strip).busy) return const SweepBusy();
    state = state.copyWith(saving: true, nameError: null);
    final result = await ref.read(saveItemProvider)(
      Item(
        id: '',
        name: state.name,
        roomId: state.roomId,
        categoryId: state.categoryId,
      ),
    );
    if (!ref.mounted) return const SweepBusy();
    switch (result) {
      case Err(
        failure: ValidationFailure(errors: [final ItemError error, ...]),
      ):
        state = state.copyWith(saving: false, nameError: error);
        return SweepInvalid(error);
      case Err(:final failure):
        state = state.copyWith(saving: false);
        return SweepFailed(failure);
      case Ok(value: final item):
        final failedPhotos = await ref.read(_strip.notifier).apply(item.id);
        await _checkLimit();
        if (ref.mounted) {
          state = state.copyWith(
            saving: false,
            categoryId: null,
            name: '',
            autoName: '',
            savedIds: [...state.savedIds, item.id],
          );
        }
        return SweepSaved(item, failedPhotos);
    }
  }
}
