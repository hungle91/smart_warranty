// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room_sweep_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoomSweepState {

 SweepStage get stage; String? get roomId; String? get categoryId; String get name;/// The name the category filled in, so another category may replace it.
 String get autoName; ItemError? get nameError; bool get saving;/// Null until the Free item limit is checked.
 GateResult? get gate;/// Items added since the page opened, oldest first.
 List<String> get savedIds;
/// Create a copy of RoomSweepState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSweepStateCopyWith<RoomSweepState> get copyWith => _$RoomSweepStateCopyWithImpl<RoomSweepState>(this as RoomSweepState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomSweepState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSweepState&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.autoName, _this.autoName) || other.autoName == _this.autoName)&&(identical(other.nameError, _this.nameError) || other.nameError == _this.nameError)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.gate, _this.gate) || other.gate == _this.gate)&&const DeepCollectionEquality().equals(other.savedIds, _this.savedIds));
}


@override
int get hashCode {
  final _this = this as RoomSweepState;
  return Object.hash(runtimeType,_this.stage,_this.roomId,_this.categoryId,_this.name,_this.autoName,_this.nameError,_this.saving,_this.gate,const DeepCollectionEquality().hash(_this.savedIds));
}

@override
String toString() {
  final _this = this as RoomSweepState;
  return 'RoomSweepState(stage: ${_this.stage}, roomId: ${_this.roomId}, categoryId: ${_this.categoryId}, name: ${_this.name}, autoName: ${_this.autoName}, nameError: ${_this.nameError}, saving: ${_this.saving}, gate: ${_this.gate}, savedIds: ${_this.savedIds})';
}


}

/// @nodoc
abstract mixin class $RoomSweepStateCopyWith<$Res>  {
  factory $RoomSweepStateCopyWith(RoomSweepState value, $Res Function(RoomSweepState) _then) = _$RoomSweepStateCopyWithImpl;
@useResult
$Res call({
 SweepStage stage, String? roomId, String? categoryId, String name, String autoName, ItemError? nameError, bool saving, GateResult? gate, List<String> savedIds
});




}
/// @nodoc
class _$RoomSweepStateCopyWithImpl<$Res>
    implements $RoomSweepStateCopyWith<$Res> {
  _$RoomSweepStateCopyWithImpl(this._self, this._then);

  final RoomSweepState _self;
  final $Res Function(RoomSweepState) _then;

/// Create a copy of RoomSweepState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? roomId = freezed,Object? categoryId = freezed,Object? name = null,Object? autoName = null,Object? nameError = freezed,Object? saving = null,Object? gate = freezed,Object? savedIds = null,}) {
  return _then(RoomSweepState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as SweepStage,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,autoName: null == autoName ? _self.autoName : autoName // ignore: cast_nullable_to_non_nullable
as String,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ItemError?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as GateResult?,savedIds: null == savedIds ? _self.savedIds : savedIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomSweepState].
extension RoomSweepStatePatterns on RoomSweepState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomSweepState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomSweepState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomSweepState value)  $default,){
final _that = this;
switch (_that) {
case _RoomSweepState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomSweepState value)?  $default,){
final _that = this;
switch (_that) {
case _RoomSweepState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SweepStage stage,  String? roomId,  String? categoryId,  String name,  String autoName,  ItemError? nameError,  bool saving,  GateResult? gate,  List<String> savedIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomSweepState() when $default != null:
return $default(_that.stage,_that.roomId,_that.categoryId,_that.name,_that.autoName,_that.nameError,_that.saving,_that.gate,_that.savedIds);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SweepStage stage,  String? roomId,  String? categoryId,  String name,  String autoName,  ItemError? nameError,  bool saving,  GateResult? gate,  List<String> savedIds)  $default,) {final _that = this;
switch (_that) {
case _RoomSweepState():
return $default(_that.stage,_that.roomId,_that.categoryId,_that.name,_that.autoName,_that.nameError,_that.saving,_that.gate,_that.savedIds);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SweepStage stage,  String? roomId,  String? categoryId,  String name,  String autoName,  ItemError? nameError,  bool saving,  GateResult? gate,  List<String> savedIds)?  $default,) {final _that = this;
switch (_that) {
case _RoomSweepState() when $default != null:
return $default(_that.stage,_that.roomId,_that.categoryId,_that.name,_that.autoName,_that.nameError,_that.saving,_that.gate,_that.savedIds);case _:
  return null;

}
}

}

/// @nodoc


class _RoomSweepState extends RoomSweepState {
  const _RoomSweepState({this.stage = SweepStage.room, this.roomId, this.categoryId, this.name = '', this.autoName = '', this.nameError, this.saving = false, this.gate,  List<String> savedIds = const <String>[]}): _savedIds = savedIds,super._();
  

@override@JsonKey() final  SweepStage stage;
@override final  String? roomId;
@override final  String? categoryId;
@override@JsonKey() final  String name;
/// The name the category filled in, so another category may replace it.
@override@JsonKey() final  String autoName;
@override final  ItemError? nameError;
@override@JsonKey() final  bool saving;
/// Null until the Free item limit is checked.
@override final  GateResult? gate;
/// Items added since the page opened, oldest first.
 final  List<String> _savedIds;
/// Items added since the page opened, oldest first.
@override@JsonKey() List<String> get savedIds {
  if (_savedIds is EqualUnmodifiableListView) return _savedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_savedIds);
}


/// Create a copy of RoomSweepState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomSweepStateCopyWith<_RoomSweepState> get copyWith => __$RoomSweepStateCopyWithImpl<_RoomSweepState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomSweepState&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.autoName, autoName) || other.autoName == autoName)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.gate, gate) || other.gate == gate)&&const DeepCollectionEquality().equals(other.savedIds, _savedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stage,roomId,categoryId,name,autoName,nameError,saving,gate,const DeepCollectionEquality().hash(_savedIds));
}

@override
String toString() {
    return 'RoomSweepState(stage: $stage, roomId: $roomId, categoryId: $categoryId, name: $name, autoName: $autoName, nameError: $nameError, saving: $saving, gate: $gate, savedIds: $savedIds)';
}


}

/// @nodoc
abstract mixin class _$RoomSweepStateCopyWith<$Res> implements $RoomSweepStateCopyWith<$Res> {
  factory _$RoomSweepStateCopyWith(_RoomSweepState value, $Res Function(_RoomSweepState) _then) = __$RoomSweepStateCopyWithImpl;
@override @useResult
$Res call({
 SweepStage stage, String? roomId, String? categoryId, String name, String autoName, ItemError? nameError, bool saving, GateResult? gate, List<String> savedIds
});




}
/// @nodoc
class __$RoomSweepStateCopyWithImpl<$Res>
    implements _$RoomSweepStateCopyWith<$Res> {
  __$RoomSweepStateCopyWithImpl(this._self, this._then);

  final _RoomSweepState _self;
  final $Res Function(_RoomSweepState) _then;

/// Create a copy of RoomSweepState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? roomId = freezed,Object? categoryId = freezed,Object? name = null,Object? autoName = null,Object? nameError = freezed,Object? saving = null,Object? gate = freezed,Object? savedIds = null,}) {
  return _then(_RoomSweepState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as SweepStage,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,autoName: null == autoName ? _self.autoName : autoName // ignore: cast_nullable_to_non_nullable
as String,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ItemError?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as GateResult?,savedIds: null == savedIds ? _self._savedIds : savedIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
