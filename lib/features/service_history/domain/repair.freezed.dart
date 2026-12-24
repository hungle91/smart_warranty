// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'repair.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Repair {

 String get id; String get itemId; DateTime get date; String get description; String? get provider; Money? get cost; DateTime? get warrantyEnd; DateTime get createdAt; DateTime get updatedAt; int get rev;
/// Create a copy of Repair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RepairCopyWith<Repair> get copyWith => _$RepairCopyWithImpl<Repair>(this as Repair, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Repair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Repair&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.warrantyEnd, _this.warrantyEnd) || other.warrantyEnd == _this.warrantyEnd)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.rev, _this.rev) || other.rev == _this.rev));
}


@override
int get hashCode {
  final _this = this as Repair;
  return Object.hash(runtimeType,_this.id,_this.itemId,_this.date,_this.description,_this.provider,_this.cost,_this.warrantyEnd,_this.createdAt,_this.updatedAt,_this.rev);
}

@override
String toString() {
  final _this = this as Repair;
  return 'Repair(id: ${_this.id}, itemId: ${_this.itemId}, date: ${_this.date}, description: ${_this.description}, provider: ${_this.provider}, cost: ${_this.cost}, warrantyEnd: ${_this.warrantyEnd}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, rev: ${_this.rev})';
}


}

/// @nodoc
abstract mixin class $RepairCopyWith<$Res>  {
  factory $RepairCopyWith(Repair value, $Res Function(Repair) _then) = _$RepairCopyWithImpl;
@useResult
$Res call({
 String id, String itemId, DateTime date, String description, String? provider, Money? cost, DateTime? warrantyEnd, DateTime createdAt, DateTime updatedAt, int rev
});




}
/// @nodoc
class _$RepairCopyWithImpl<$Res>
    implements $RepairCopyWith<$Res> {
  _$RepairCopyWithImpl(this._self, this._then);

  final Repair _self;
  final $Res Function(Repair) _then;

/// Create a copy of Repair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemId = null,Object? date = null,Object? description = null,Object? provider = freezed,Object? cost = freezed,Object? warrantyEnd = freezed,Object? createdAt = null,Object? updatedAt = null,Object? rev = null,}) {
  return _then(Repair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,warrantyEnd: freezed == warrantyEnd ? _self.warrantyEnd : warrantyEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Repair].
extension RepairPatterns on Repair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Repair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Repair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Repair value)  $default,){
final _that = this;
switch (_that) {
case _Repair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Repair value)?  $default,){
final _that = this;
switch (_that) {
case _Repair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String itemId,  DateTime date,  String description,  String? provider,  Money? cost,  DateTime? warrantyEnd,  DateTime createdAt,  DateTime updatedAt,  int rev)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Repair() when $default != null:
return $default(_that.id,_that.itemId,_that.date,_that.description,_that.provider,_that.cost,_that.warrantyEnd,_that.createdAt,_that.updatedAt,_that.rev);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String itemId,  DateTime date,  String description,  String? provider,  Money? cost,  DateTime? warrantyEnd,  DateTime createdAt,  DateTime updatedAt,  int rev)  $default,) {final _that = this;
switch (_that) {
case _Repair():
return $default(_that.id,_that.itemId,_that.date,_that.description,_that.provider,_that.cost,_that.warrantyEnd,_that.createdAt,_that.updatedAt,_that.rev);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String itemId,  DateTime date,  String description,  String? provider,  Money? cost,  DateTime? warrantyEnd,  DateTime createdAt,  DateTime updatedAt,  int rev)?  $default,) {final _that = this;
switch (_that) {
case _Repair() when $default != null:
return $default(_that.id,_that.itemId,_that.date,_that.description,_that.provider,_that.cost,_that.warrantyEnd,_that.createdAt,_that.updatedAt,_that.rev);case _:
  return null;

}
}

}

/// @nodoc


class _Repair implements Repair {
  const _Repair({required this.id, required this.itemId, required this.date, required this.description, this.provider, this.cost, this.warrantyEnd, required this.createdAt, required this.updatedAt, this.rev = 0});
  

@override final  String id;
@override final  String itemId;
@override final  DateTime date;
@override final  String description;
@override final  String? provider;
@override final  Money? cost;
@override final  DateTime? warrantyEnd;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  int rev;

/// Create a copy of Repair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RepairCopyWith<_Repair> get copyWith => __$RepairCopyWithImpl<_Repair>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Repair&&(identical(other.id, id) || other.id == id)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.date, date) || other.date == date)&&(identical(other.description, description) || other.description == description)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.warrantyEnd, warrantyEnd) || other.warrantyEnd == warrantyEnd)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.rev, rev) || other.rev == rev));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,itemId,date,description,provider,cost,warrantyEnd,createdAt,updatedAt,rev);
}

@override
String toString() {
    return 'Repair(id: $id, itemId: $itemId, date: $date, description: $description, provider: $provider, cost: $cost, warrantyEnd: $warrantyEnd, createdAt: $createdAt, updatedAt: $updatedAt, rev: $rev)';
}


}

/// @nodoc
abstract mixin class _$RepairCopyWith<$Res> implements $RepairCopyWith<$Res> {
  factory _$RepairCopyWith(_Repair value, $Res Function(_Repair) _then) = __$RepairCopyWithImpl;
@override @useResult
$Res call({
 String id, String itemId, DateTime date, String description, String? provider, Money? cost, DateTime? warrantyEnd, DateTime createdAt, DateTime updatedAt, int rev
});




}
/// @nodoc
class __$RepairCopyWithImpl<$Res>
    implements _$RepairCopyWith<$Res> {
  __$RepairCopyWithImpl(this._self, this._then);

  final _Repair _self;
  final $Res Function(_Repair) _then;

/// Create a copy of Repair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemId = null,Object? date = null,Object? description = null,Object? provider = freezed,Object? cost = freezed,Object? warrantyEnd = freezed,Object? createdAt = null,Object? updatedAt = null,Object? rev = null,}) {
  return _then(_Repair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,warrantyEnd: freezed == warrantyEnd ? _self.warrantyEnd : warrantyEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
