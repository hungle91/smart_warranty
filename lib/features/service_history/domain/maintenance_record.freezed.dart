// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'maintenance_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MaintenanceRecord {

 String get id; String get itemId;/// The title of the finished reminder; empty when that is gone.
 String get title; DateTime get date; String? get note; String? get provider; Money? get cost; DateTime get createdAt; DateTime get updatedAt; int get rev;
/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceRecordCopyWith<MaintenanceRecord> get copyWith => _$MaintenanceRecordCopyWithImpl<MaintenanceRecord>(this as MaintenanceRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MaintenanceRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.rev, _this.rev) || other.rev == _this.rev));
}


@override
int get hashCode {
  final _this = this as MaintenanceRecord;
  return Object.hash(runtimeType,_this.id,_this.itemId,_this.title,_this.date,_this.note,_this.provider,_this.cost,_this.createdAt,_this.updatedAt,_this.rev);
}

@override
String toString() {
  final _this = this as MaintenanceRecord;
  return 'MaintenanceRecord(id: ${_this.id}, itemId: ${_this.itemId}, title: ${_this.title}, date: ${_this.date}, note: ${_this.note}, provider: ${_this.provider}, cost: ${_this.cost}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, rev: ${_this.rev})';
}


}

/// @nodoc
abstract mixin class $MaintenanceRecordCopyWith<$Res>  {
  factory $MaintenanceRecordCopyWith(MaintenanceRecord value, $Res Function(MaintenanceRecord) _then) = _$MaintenanceRecordCopyWithImpl;
@useResult
$Res call({
 String id, String itemId, String title, DateTime date, String? note, String? provider, Money? cost, DateTime createdAt, DateTime updatedAt, int rev
});




}
/// @nodoc
class _$MaintenanceRecordCopyWithImpl<$Res>
    implements $MaintenanceRecordCopyWith<$Res> {
  _$MaintenanceRecordCopyWithImpl(this._self, this._then);

  final MaintenanceRecord _self;
  final $Res Function(MaintenanceRecord) _then;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemId = null,Object? title = null,Object? date = null,Object? note = freezed,Object? provider = freezed,Object? cost = freezed,Object? createdAt = null,Object? updatedAt = null,Object? rev = null,}) {
  return _then(MaintenanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MaintenanceRecord].
extension MaintenanceRecordPatterns on MaintenanceRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MaintenanceRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MaintenanceRecord value)  $default,){
final _that = this;
switch (_that) {
case _MaintenanceRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MaintenanceRecord value)?  $default,){
final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String itemId,  String title,  DateTime date,  String? note,  String? provider,  Money? cost,  DateTime createdAt,  DateTime updatedAt,  int rev)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
return $default(_that.id,_that.itemId,_that.title,_that.date,_that.note,_that.provider,_that.cost,_that.createdAt,_that.updatedAt,_that.rev);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String itemId,  String title,  DateTime date,  String? note,  String? provider,  Money? cost,  DateTime createdAt,  DateTime updatedAt,  int rev)  $default,) {final _that = this;
switch (_that) {
case _MaintenanceRecord():
return $default(_that.id,_that.itemId,_that.title,_that.date,_that.note,_that.provider,_that.cost,_that.createdAt,_that.updatedAt,_that.rev);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String itemId,  String title,  DateTime date,  String? note,  String? provider,  Money? cost,  DateTime createdAt,  DateTime updatedAt,  int rev)?  $default,) {final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
return $default(_that.id,_that.itemId,_that.title,_that.date,_that.note,_that.provider,_that.cost,_that.createdAt,_that.updatedAt,_that.rev);case _:
  return null;

}
}

}

/// @nodoc


class _MaintenanceRecord implements MaintenanceRecord {
  const _MaintenanceRecord({required this.id, required this.itemId, required this.title, required this.date, this.note, this.provider, this.cost, required this.createdAt, required this.updatedAt, this.rev = 0});
  

@override final  String id;
@override final  String itemId;
/// The title of the finished reminder; empty when that is gone.
@override final  String title;
@override final  DateTime date;
@override final  String? note;
@override final  String? provider;
@override final  Money? cost;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  int rev;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceRecordCopyWith<_MaintenanceRecord> get copyWith => __$MaintenanceRecordCopyWithImpl<_MaintenanceRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaintenanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.rev, rev) || other.rev == rev));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,itemId,title,date,note,provider,cost,createdAt,updatedAt,rev);
}

@override
String toString() {
    return 'MaintenanceRecord(id: $id, itemId: $itemId, title: $title, date: $date, note: $note, provider: $provider, cost: $cost, createdAt: $createdAt, updatedAt: $updatedAt, rev: $rev)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceRecordCopyWith<$Res> implements $MaintenanceRecordCopyWith<$Res> {
  factory _$MaintenanceRecordCopyWith(_MaintenanceRecord value, $Res Function(_MaintenanceRecord) _then) = __$MaintenanceRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String itemId, String title, DateTime date, String? note, String? provider, Money? cost, DateTime createdAt, DateTime updatedAt, int rev
});




}
/// @nodoc
class __$MaintenanceRecordCopyWithImpl<$Res>
    implements _$MaintenanceRecordCopyWith<$Res> {
  __$MaintenanceRecordCopyWithImpl(this._self, this._then);

  final _MaintenanceRecord _self;
  final $Res Function(_MaintenanceRecord) _then;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemId = null,Object? title = null,Object? date = null,Object? note = freezed,Object? provider = freezed,Object? cost = freezed,Object? createdAt = null,Object? updatedAt = null,Object? rev = null,}) {
  return _then(_MaintenanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
