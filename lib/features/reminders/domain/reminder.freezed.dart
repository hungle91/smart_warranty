// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Reminder {

 String get id; String? get itemId; ReminderType get type; String get title; int get dueDate; int get timeOfDay; int get repeatDays; ReminderStatus get status; int? get snoozedUntil; int? get lastNotifiedOn; int get notificationId; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderCopyWith<Reminder> get copyWith => _$ReminderCopyWithImpl<Reminder>(this as Reminder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Reminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reminder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.timeOfDay, _this.timeOfDay) || other.timeOfDay == _this.timeOfDay)&&(identical(other.repeatDays, _this.repeatDays) || other.repeatDays == _this.repeatDays)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.snoozedUntil, _this.snoozedUntil) || other.snoozedUntil == _this.snoozedUntil)&&(identical(other.lastNotifiedOn, _this.lastNotifiedOn) || other.lastNotifiedOn == _this.lastNotifiedOn)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Reminder;
  return Object.hash(runtimeType,_this.id,_this.itemId,_this.type,_this.title,_this.dueDate,_this.timeOfDay,_this.repeatDays,_this.status,_this.snoozedUntil,_this.lastNotifiedOn,_this.notificationId,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Reminder;
  return 'Reminder(id: ${_this.id}, itemId: ${_this.itemId}, type: ${_this.type}, title: ${_this.title}, dueDate: ${_this.dueDate}, timeOfDay: ${_this.timeOfDay}, repeatDays: ${_this.repeatDays}, status: ${_this.status}, snoozedUntil: ${_this.snoozedUntil}, lastNotifiedOn: ${_this.lastNotifiedOn}, notificationId: ${_this.notificationId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ReminderCopyWith<$Res>  {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) _then) = _$ReminderCopyWithImpl;
@useResult
$Res call({
 String id, String? itemId, ReminderType type, String title, int dueDate, int timeOfDay, int repeatDays, ReminderStatus status, int? snoozedUntil, int? lastNotifiedOn, int notificationId, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$ReminderCopyWithImpl<$Res>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._self, this._then);

  final Reminder _self;
  final $Res Function(Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemId = freezed,Object? type = null,Object? title = null,Object? dueDate = null,Object? timeOfDay = null,Object? repeatDays = null,Object? status = null,Object? snoozedUntil = freezed,Object? lastNotifiedOn = freezed,Object? notificationId = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Reminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReminderType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as int,repeatDays: null == repeatDays ? _self.repeatDays : repeatDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReminderStatus,snoozedUntil: freezed == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as int?,lastNotifiedOn: freezed == lastNotifiedOn ? _self.lastNotifiedOn : lastNotifiedOn // ignore: cast_nullable_to_non_nullable
as int?,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Reminder].
extension ReminderPatterns on Reminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reminder value)  $default,){
final _that = this;
switch (_that) {
case _Reminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reminder value)?  $default,){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? itemId,  ReminderType type,  String title,  int dueDate,  int timeOfDay,  int repeatDays,  ReminderStatus status,  int? snoozedUntil,  int? lastNotifiedOn,  int notificationId,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.itemId,_that.type,_that.title,_that.dueDate,_that.timeOfDay,_that.repeatDays,_that.status,_that.snoozedUntil,_that.lastNotifiedOn,_that.notificationId,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? itemId,  ReminderType type,  String title,  int dueDate,  int timeOfDay,  int repeatDays,  ReminderStatus status,  int? snoozedUntil,  int? lastNotifiedOn,  int notificationId,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Reminder():
return $default(_that.id,_that.itemId,_that.type,_that.title,_that.dueDate,_that.timeOfDay,_that.repeatDays,_that.status,_that.snoozedUntil,_that.lastNotifiedOn,_that.notificationId,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? itemId,  ReminderType type,  String title,  int dueDate,  int timeOfDay,  int repeatDays,  ReminderStatus status,  int? snoozedUntil,  int? lastNotifiedOn,  int notificationId,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.itemId,_that.type,_that.title,_that.dueDate,_that.timeOfDay,_that.repeatDays,_that.status,_that.snoozedUntil,_that.lastNotifiedOn,_that.notificationId,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Reminder extends Reminder {
  const _Reminder({required this.id, this.itemId, required this.type, this.title = '', required this.dueDate, this.timeOfDay = defaultReminderTimeOfDay, this.repeatDays = 0, this.status = ReminderStatus.open, this.snoozedUntil, this.lastNotifiedOn, required this.notificationId, required this.createdAt, required this.updatedAt}): super._();
  

@override final  String id;
@override final  String? itemId;
@override final  ReminderType type;
@override@JsonKey() final  String title;
@override final  int dueDate;
@override@JsonKey() final  int timeOfDay;
@override@JsonKey() final  int repeatDays;
@override@JsonKey() final  ReminderStatus status;
@override final  int? snoozedUntil;
@override final  int? lastNotifiedOn;
@override final  int notificationId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderCopyWith<_Reminder> get copyWith => __$ReminderCopyWithImpl<_Reminder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reminder&&(identical(other.id, id) || other.id == id)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.repeatDays, repeatDays) || other.repeatDays == repeatDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.snoozedUntil, snoozedUntil) || other.snoozedUntil == snoozedUntil)&&(identical(other.lastNotifiedOn, lastNotifiedOn) || other.lastNotifiedOn == lastNotifiedOn)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,itemId,type,title,dueDate,timeOfDay,repeatDays,status,snoozedUntil,lastNotifiedOn,notificationId,createdAt,updatedAt);
}

@override
String toString() {
    return 'Reminder(id: $id, itemId: $itemId, type: $type, title: $title, dueDate: $dueDate, timeOfDay: $timeOfDay, repeatDays: $repeatDays, status: $status, snoozedUntil: $snoozedUntil, lastNotifiedOn: $lastNotifiedOn, notificationId: $notificationId, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ReminderCopyWith<$Res> implements $ReminderCopyWith<$Res> {
  factory _$ReminderCopyWith(_Reminder value, $Res Function(_Reminder) _then) = __$ReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String? itemId, ReminderType type, String title, int dueDate, int timeOfDay, int repeatDays, ReminderStatus status, int? snoozedUntil, int? lastNotifiedOn, int notificationId, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$ReminderCopyWithImpl<$Res>
    implements _$ReminderCopyWith<$Res> {
  __$ReminderCopyWithImpl(this._self, this._then);

  final _Reminder _self;
  final $Res Function(_Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemId = freezed,Object? type = null,Object? title = null,Object? dueDate = null,Object? timeOfDay = null,Object? repeatDays = null,Object? status = null,Object? snoozedUntil = freezed,Object? lastNotifiedOn = freezed,Object? notificationId = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Reminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReminderType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as int,repeatDays: null == repeatDays ? _self.repeatDays : repeatDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReminderStatus,snoozedUntil: freezed == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as int?,lastNotifiedOn: freezed == lastNotifiedOn ? _self.lastNotifiedOn : lastNotifiedOn // ignore: cast_nullable_to_non_nullable
as int?,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
