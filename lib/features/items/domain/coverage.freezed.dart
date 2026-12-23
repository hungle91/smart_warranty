// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coverage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Coverage {

 String get id; CoverageKind get kind; String? get label; DateTime get start; DateTime get end; String? get provider; Money? get cost;
/// Create a copy of Coverage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoverageCopyWith<Coverage> get copyWith => _$CoverageCopyWithImpl<Coverage>(this as Coverage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Coverage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Coverage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.cost, _this.cost) || other.cost == _this.cost));
}


@override
int get hashCode {
  final _this = this as Coverage;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.label,_this.start,_this.end,_this.provider,_this.cost);
}

@override
String toString() {
  final _this = this as Coverage;
  return 'Coverage(id: ${_this.id}, kind: ${_this.kind}, label: ${_this.label}, start: ${_this.start}, end: ${_this.end}, provider: ${_this.provider}, cost: ${_this.cost})';
}


}

/// @nodoc
abstract mixin class $CoverageCopyWith<$Res>  {
  factory $CoverageCopyWith(Coverage value, $Res Function(Coverage) _then) = _$CoverageCopyWithImpl;
@useResult
$Res call({
 String id, CoverageKind kind, String? label, DateTime start, DateTime end, String? provider, Money? cost
});




}
/// @nodoc
class _$CoverageCopyWithImpl<$Res>
    implements $CoverageCopyWith<$Res> {
  _$CoverageCopyWithImpl(this._self, this._then);

  final Coverage _self;
  final $Res Function(Coverage) _then;

/// Create a copy of Coverage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? label = freezed,Object? start = null,Object? end = null,Object? provider = freezed,Object? cost = freezed,}) {
  return _then(Coverage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CoverageKind,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}

}


/// Adds pattern-matching-related methods to [Coverage].
extension CoveragePatterns on Coverage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Coverage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Coverage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Coverage value)  $default,){
final _that = this;
switch (_that) {
case _Coverage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Coverage value)?  $default,){
final _that = this;
switch (_that) {
case _Coverage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CoverageKind kind,  String? label,  DateTime start,  DateTime end,  String? provider,  Money? cost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Coverage() when $default != null:
return $default(_that.id,_that.kind,_that.label,_that.start,_that.end,_that.provider,_that.cost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CoverageKind kind,  String? label,  DateTime start,  DateTime end,  String? provider,  Money? cost)  $default,) {final _that = this;
switch (_that) {
case _Coverage():
return $default(_that.id,_that.kind,_that.label,_that.start,_that.end,_that.provider,_that.cost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CoverageKind kind,  String? label,  DateTime start,  DateTime end,  String? provider,  Money? cost)?  $default,) {final _that = this;
switch (_that) {
case _Coverage() when $default != null:
return $default(_that.id,_that.kind,_that.label,_that.start,_that.end,_that.provider,_that.cost);case _:
  return null;

}
}

}

/// @nodoc


class _Coverage implements Coverage {
  const _Coverage({required this.id, required this.kind, this.label, required this.start, required this.end, this.provider, this.cost});
  

@override final  String id;
@override final  CoverageKind kind;
@override final  String? label;
@override final  DateTime start;
@override final  DateTime end;
@override final  String? provider;
@override final  Money? cost;

/// Create a copy of Coverage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoverageCopyWith<_Coverage> get copyWith => __$CoverageCopyWithImpl<_Coverage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Coverage&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.cost, cost) || other.cost == cost));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,label,start,end,provider,cost);
}

@override
String toString() {
    return 'Coverage(id: $id, kind: $kind, label: $label, start: $start, end: $end, provider: $provider, cost: $cost)';
}


}

/// @nodoc
abstract mixin class _$CoverageCopyWith<$Res> implements $CoverageCopyWith<$Res> {
  factory _$CoverageCopyWith(_Coverage value, $Res Function(_Coverage) _then) = __$CoverageCopyWithImpl;
@override @useResult
$Res call({
 String id, CoverageKind kind, String? label, DateTime start, DateTime end, String? provider, Money? cost
});




}
/// @nodoc
class __$CoverageCopyWithImpl<$Res>
    implements _$CoverageCopyWith<$Res> {
  __$CoverageCopyWithImpl(this._self, this._then);

  final _Coverage _self;
  final $Res Function(_Coverage) _then;

/// Create a copy of Coverage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? label = freezed,Object? start = null,Object? end = null,Object? provider = freezed,Object? cost = freezed,}) {
  return _then(_Coverage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CoverageKind,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}


}

// dart format on
