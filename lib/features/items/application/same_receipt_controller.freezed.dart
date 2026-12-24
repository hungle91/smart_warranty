// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'same_receipt_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SameReceiptState {

 String get currency; String get sourcePriceText; ItemError? get sourcePriceError; String get name; String get priceText; String get monthsText;/// Asked only when the source has none; stays from item to item.
 DateTime? get purchaseDate; Map<ItemField, ItemError> get errors; bool get saving;/// Null until the Free item limit is checked.
 GateResult? get gate;/// Items added since the page opened.
 int get added;
/// Create a copy of SameReceiptState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SameReceiptStateCopyWith<SameReceiptState> get copyWith => _$SameReceiptStateCopyWithImpl<SameReceiptState>(this as SameReceiptState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SameReceiptState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SameReceiptState&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.sourcePriceText, _this.sourcePriceText) || other.sourcePriceText == _this.sourcePriceText)&&(identical(other.sourcePriceError, _this.sourcePriceError) || other.sourcePriceError == _this.sourcePriceError)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.priceText, _this.priceText) || other.priceText == _this.priceText)&&(identical(other.monthsText, _this.monthsText) || other.monthsText == _this.monthsText)&&(identical(other.purchaseDate, _this.purchaseDate) || other.purchaseDate == _this.purchaseDate)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.gate, _this.gate) || other.gate == _this.gate)&&(identical(other.added, _this.added) || other.added == _this.added));
}


@override
int get hashCode {
  final _this = this as SameReceiptState;
  return Object.hash(runtimeType,_this.currency,_this.sourcePriceText,_this.sourcePriceError,_this.name,_this.priceText,_this.monthsText,_this.purchaseDate,const DeepCollectionEquality().hash(_this.errors),_this.saving,_this.gate,_this.added);
}

@override
String toString() {
  final _this = this as SameReceiptState;
  return 'SameReceiptState(currency: ${_this.currency}, sourcePriceText: ${_this.sourcePriceText}, sourcePriceError: ${_this.sourcePriceError}, name: ${_this.name}, priceText: ${_this.priceText}, monthsText: ${_this.monthsText}, purchaseDate: ${_this.purchaseDate}, errors: ${_this.errors}, saving: ${_this.saving}, gate: ${_this.gate}, added: ${_this.added})';
}


}

/// @nodoc
abstract mixin class $SameReceiptStateCopyWith<$Res>  {
  factory $SameReceiptStateCopyWith(SameReceiptState value, $Res Function(SameReceiptState) _then) = _$SameReceiptStateCopyWithImpl;
@useResult
$Res call({
 String currency, String sourcePriceText, ItemError? sourcePriceError, String name, String priceText, String monthsText, DateTime? purchaseDate, Map<ItemField, ItemError> errors, bool saving, GateResult? gate, int added
});




}
/// @nodoc
class _$SameReceiptStateCopyWithImpl<$Res>
    implements $SameReceiptStateCopyWith<$Res> {
  _$SameReceiptStateCopyWithImpl(this._self, this._then);

  final SameReceiptState _self;
  final $Res Function(SameReceiptState) _then;

/// Create a copy of SameReceiptState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? sourcePriceText = null,Object? sourcePriceError = freezed,Object? name = null,Object? priceText = null,Object? monthsText = null,Object? purchaseDate = freezed,Object? errors = null,Object? saving = null,Object? gate = freezed,Object? added = null,}) {
  return _then(SameReceiptState(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,sourcePriceText: null == sourcePriceText ? _self.sourcePriceText : sourcePriceText // ignore: cast_nullable_to_non_nullable
as String,sourcePriceError: freezed == sourcePriceError ? _self.sourcePriceError : sourcePriceError // ignore: cast_nullable_to_non_nullable
as ItemError?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceText: null == priceText ? _self.priceText : priceText // ignore: cast_nullable_to_non_nullable
as String,monthsText: null == monthsText ? _self.monthsText : monthsText // ignore: cast_nullable_to_non_nullable
as String,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<ItemField, ItemError>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as GateResult?,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SameReceiptState].
extension SameReceiptStatePatterns on SameReceiptState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SameReceiptState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SameReceiptState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SameReceiptState value)  $default,){
final _that = this;
switch (_that) {
case _SameReceiptState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SameReceiptState value)?  $default,){
final _that = this;
switch (_that) {
case _SameReceiptState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency,  String sourcePriceText,  ItemError? sourcePriceError,  String name,  String priceText,  String monthsText,  DateTime? purchaseDate,  Map<ItemField, ItemError> errors,  bool saving,  GateResult? gate,  int added)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SameReceiptState() when $default != null:
return $default(_that.currency,_that.sourcePriceText,_that.sourcePriceError,_that.name,_that.priceText,_that.monthsText,_that.purchaseDate,_that.errors,_that.saving,_that.gate,_that.added);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency,  String sourcePriceText,  ItemError? sourcePriceError,  String name,  String priceText,  String monthsText,  DateTime? purchaseDate,  Map<ItemField, ItemError> errors,  bool saving,  GateResult? gate,  int added)  $default,) {final _that = this;
switch (_that) {
case _SameReceiptState():
return $default(_that.currency,_that.sourcePriceText,_that.sourcePriceError,_that.name,_that.priceText,_that.monthsText,_that.purchaseDate,_that.errors,_that.saving,_that.gate,_that.added);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency,  String sourcePriceText,  ItemError? sourcePriceError,  String name,  String priceText,  String monthsText,  DateTime? purchaseDate,  Map<ItemField, ItemError> errors,  bool saving,  GateResult? gate,  int added)?  $default,) {final _that = this;
switch (_that) {
case _SameReceiptState() when $default != null:
return $default(_that.currency,_that.sourcePriceText,_that.sourcePriceError,_that.name,_that.priceText,_that.monthsText,_that.purchaseDate,_that.errors,_that.saving,_that.gate,_that.added);case _:
  return null;

}
}

}

/// @nodoc


class _SameReceiptState extends SameReceiptState {
  const _SameReceiptState({required this.currency, required this.sourcePriceText, this.sourcePriceError, this.name = '', this.priceText = '', this.monthsText = '', this.purchaseDate,  Map<ItemField, ItemError> errors = const <ItemField, ItemError>{}, this.saving = false, this.gate, this.added = 0}): _errors = errors,super._();
  

@override final  String currency;
@override final  String sourcePriceText;
@override final  ItemError? sourcePriceError;
@override@JsonKey() final  String name;
@override@JsonKey() final  String priceText;
@override@JsonKey() final  String monthsText;
/// Asked only when the source has none; stays from item to item.
@override final  DateTime? purchaseDate;
 final  Map<ItemField, ItemError> _errors;
@override@JsonKey() Map<ItemField, ItemError> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

@override@JsonKey() final  bool saving;
/// Null until the Free item limit is checked.
@override final  GateResult? gate;
/// Items added since the page opened.
@override@JsonKey() final  int added;

/// Create a copy of SameReceiptState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SameReceiptStateCopyWith<_SameReceiptState> get copyWith => __$SameReceiptStateCopyWithImpl<_SameReceiptState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SameReceiptState&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.sourcePriceText, sourcePriceText) || other.sourcePriceText == sourcePriceText)&&(identical(other.sourcePriceError, sourcePriceError) || other.sourcePriceError == sourcePriceError)&&(identical(other.name, name) || other.name == name)&&(identical(other.priceText, priceText) || other.priceText == priceText)&&(identical(other.monthsText, monthsText) || other.monthsText == monthsText)&&(identical(other.purchaseDate, purchaseDate) || other.purchaseDate == purchaseDate)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.gate, gate) || other.gate == gate)&&(identical(other.added, added) || other.added == added));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currency,sourcePriceText,sourcePriceError,name,priceText,monthsText,purchaseDate,const DeepCollectionEquality().hash(_errors),saving,gate,added);
}

@override
String toString() {
    return 'SameReceiptState(currency: $currency, sourcePriceText: $sourcePriceText, sourcePriceError: $sourcePriceError, name: $name, priceText: $priceText, monthsText: $monthsText, purchaseDate: $purchaseDate, errors: $errors, saving: $saving, gate: $gate, added: $added)';
}


}

/// @nodoc
abstract mixin class _$SameReceiptStateCopyWith<$Res> implements $SameReceiptStateCopyWith<$Res> {
  factory _$SameReceiptStateCopyWith(_SameReceiptState value, $Res Function(_SameReceiptState) _then) = __$SameReceiptStateCopyWithImpl;
@override @useResult
$Res call({
 String currency, String sourcePriceText, ItemError? sourcePriceError, String name, String priceText, String monthsText, DateTime? purchaseDate, Map<ItemField, ItemError> errors, bool saving, GateResult? gate, int added
});




}
/// @nodoc
class __$SameReceiptStateCopyWithImpl<$Res>
    implements _$SameReceiptStateCopyWith<$Res> {
  __$SameReceiptStateCopyWithImpl(this._self, this._then);

  final _SameReceiptState _self;
  final $Res Function(_SameReceiptState) _then;

/// Create a copy of SameReceiptState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? sourcePriceText = null,Object? sourcePriceError = freezed,Object? name = null,Object? priceText = null,Object? monthsText = null,Object? purchaseDate = freezed,Object? errors = null,Object? saving = null,Object? gate = freezed,Object? added = null,}) {
  return _then(_SameReceiptState(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,sourcePriceText: null == sourcePriceText ? _self.sourcePriceText : sourcePriceText // ignore: cast_nullable_to_non_nullable
as String,sourcePriceError: freezed == sourcePriceError ? _self.sourcePriceError : sourcePriceError // ignore: cast_nullable_to_non_nullable
as ItemError?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceText: null == priceText ? _self.priceText : priceText // ignore: cast_nullable_to_non_nullable
as String,monthsText: null == monthsText ? _self.monthsText : monthsText // ignore: cast_nullable_to_non_nullable
as String,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<ItemField, ItemError>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as GateResult?,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
