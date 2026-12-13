// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parsed_receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParsedReceipt {

 ParsedField<String>? get brand; ParsedField<String>? get model; ParsedField<String>? get serial; ParsedField<String>? get invoiceNo; ParsedField<DateTime>? get date; ParsedField<int>? get total; ParsedField<String>? get currency; ParsedField<String>? get retailer; ParsedField<String>? get suggestedName; ParsedField<String>? get categoryId; ParsedField<int>? get warranty;
/// Create a copy of ParsedReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedReceiptCopyWith<ParsedReceipt> get copyWith => _$ParsedReceiptCopyWithImpl<ParsedReceipt>(this as ParsedReceipt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParsedReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedReceipt&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.invoiceNo, _this.invoiceNo) || other.invoiceNo == _this.invoiceNo)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.retailer, _this.retailer) || other.retailer == _this.retailer)&&(identical(other.suggestedName, _this.suggestedName) || other.suggestedName == _this.suggestedName)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.warranty, _this.warranty) || other.warranty == _this.warranty));
}


@override
int get hashCode {
  final _this = this as ParsedReceipt;
  return Object.hash(runtimeType,_this.brand,_this.model,_this.serial,_this.invoiceNo,_this.date,_this.total,_this.currency,_this.retailer,_this.suggestedName,_this.categoryId,_this.warranty);
}

@override
String toString() {
  final _this = this as ParsedReceipt;
  return 'ParsedReceipt(brand: ${_this.brand}, model: ${_this.model}, serial: ${_this.serial}, invoiceNo: ${_this.invoiceNo}, date: ${_this.date}, total: ${_this.total}, currency: ${_this.currency}, retailer: ${_this.retailer}, suggestedName: ${_this.suggestedName}, categoryId: ${_this.categoryId}, warranty: ${_this.warranty})';
}


}

/// @nodoc
abstract mixin class $ParsedReceiptCopyWith<$Res>  {
  factory $ParsedReceiptCopyWith(ParsedReceipt value, $Res Function(ParsedReceipt) _then) = _$ParsedReceiptCopyWithImpl;
@useResult
$Res call({
 ParsedField<String>? brand, ParsedField<String>? model, ParsedField<String>? serial, ParsedField<String>? invoiceNo, ParsedField<DateTime>? date, ParsedField<int>? total, ParsedField<String>? currency, ParsedField<String>? retailer, ParsedField<String>? suggestedName, ParsedField<String>? categoryId, ParsedField<int>? warranty
});




}
/// @nodoc
class _$ParsedReceiptCopyWithImpl<$Res>
    implements $ParsedReceiptCopyWith<$Res> {
  _$ParsedReceiptCopyWithImpl(this._self, this._then);

  final ParsedReceipt _self;
  final $Res Function(ParsedReceipt) _then;

/// Create a copy of ParsedReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? brand = freezed,Object? model = freezed,Object? serial = freezed,Object? invoiceNo = freezed,Object? date = freezed,Object? total = freezed,Object? currency = freezed,Object? retailer = freezed,Object? suggestedName = freezed,Object? categoryId = freezed,Object? warranty = freezed,}) {
  return _then(ParsedReceipt(
brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,invoiceNo: freezed == invoiceNo ? _self.invoiceNo : invoiceNo // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as ParsedField<DateTime>?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as ParsedField<int>?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,retailer: freezed == retailer ? _self.retailer : retailer // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,suggestedName: freezed == suggestedName ? _self.suggestedName : suggestedName // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,warranty: freezed == warranty ? _self.warranty : warranty // ignore: cast_nullable_to_non_nullable
as ParsedField<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedReceipt].
extension ParsedReceiptPatterns on ParsedReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedReceipt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedReceipt value)  $default,){
final _that = this;
switch (_that) {
case _ParsedReceipt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedReceipt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ParsedField<String>? brand,  ParsedField<String>? model,  ParsedField<String>? serial,  ParsedField<String>? invoiceNo,  ParsedField<DateTime>? date,  ParsedField<int>? total,  ParsedField<String>? currency,  ParsedField<String>? retailer,  ParsedField<String>? suggestedName,  ParsedField<String>? categoryId,  ParsedField<int>? warranty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedReceipt() when $default != null:
return $default(_that.brand,_that.model,_that.serial,_that.invoiceNo,_that.date,_that.total,_that.currency,_that.retailer,_that.suggestedName,_that.categoryId,_that.warranty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ParsedField<String>? brand,  ParsedField<String>? model,  ParsedField<String>? serial,  ParsedField<String>? invoiceNo,  ParsedField<DateTime>? date,  ParsedField<int>? total,  ParsedField<String>? currency,  ParsedField<String>? retailer,  ParsedField<String>? suggestedName,  ParsedField<String>? categoryId,  ParsedField<int>? warranty)  $default,) {final _that = this;
switch (_that) {
case _ParsedReceipt():
return $default(_that.brand,_that.model,_that.serial,_that.invoiceNo,_that.date,_that.total,_that.currency,_that.retailer,_that.suggestedName,_that.categoryId,_that.warranty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ParsedField<String>? brand,  ParsedField<String>? model,  ParsedField<String>? serial,  ParsedField<String>? invoiceNo,  ParsedField<DateTime>? date,  ParsedField<int>? total,  ParsedField<String>? currency,  ParsedField<String>? retailer,  ParsedField<String>? suggestedName,  ParsedField<String>? categoryId,  ParsedField<int>? warranty)?  $default,) {final _that = this;
switch (_that) {
case _ParsedReceipt() when $default != null:
return $default(_that.brand,_that.model,_that.serial,_that.invoiceNo,_that.date,_that.total,_that.currency,_that.retailer,_that.suggestedName,_that.categoryId,_that.warranty);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedReceipt extends ParsedReceipt {
  const _ParsedReceipt({this.brand, this.model, this.serial, this.invoiceNo, this.date, this.total, this.currency, this.retailer, this.suggestedName, this.categoryId, this.warranty}): super._();
  

@override final  ParsedField<String>? brand;
@override final  ParsedField<String>? model;
@override final  ParsedField<String>? serial;
@override final  ParsedField<String>? invoiceNo;
@override final  ParsedField<DateTime>? date;
@override final  ParsedField<int>? total;
@override final  ParsedField<String>? currency;
@override final  ParsedField<String>? retailer;
@override final  ParsedField<String>? suggestedName;
@override final  ParsedField<String>? categoryId;
@override final  ParsedField<int>? warranty;

/// Create a copy of ParsedReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedReceiptCopyWith<_ParsedReceipt> get copyWith => __$ParsedReceiptCopyWithImpl<_ParsedReceipt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedReceipt&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.model, model) || other.model == model)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.invoiceNo, invoiceNo) || other.invoiceNo == invoiceNo)&&(identical(other.date, date) || other.date == date)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.retailer, retailer) || other.retailer == retailer)&&(identical(other.suggestedName, suggestedName) || other.suggestedName == suggestedName)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.warranty, warranty) || other.warranty == warranty));
}


@override
int get hashCode {
    return Object.hash(runtimeType,brand,model,serial,invoiceNo,date,total,currency,retailer,suggestedName,categoryId,warranty);
}

@override
String toString() {
    return 'ParsedReceipt(brand: $brand, model: $model, serial: $serial, invoiceNo: $invoiceNo, date: $date, total: $total, currency: $currency, retailer: $retailer, suggestedName: $suggestedName, categoryId: $categoryId, warranty: $warranty)';
}


}

/// @nodoc
abstract mixin class _$ParsedReceiptCopyWith<$Res> implements $ParsedReceiptCopyWith<$Res> {
  factory _$ParsedReceiptCopyWith(_ParsedReceipt value, $Res Function(_ParsedReceipt) _then) = __$ParsedReceiptCopyWithImpl;
@override @useResult
$Res call({
 ParsedField<String>? brand, ParsedField<String>? model, ParsedField<String>? serial, ParsedField<String>? invoiceNo, ParsedField<DateTime>? date, ParsedField<int>? total, ParsedField<String>? currency, ParsedField<String>? retailer, ParsedField<String>? suggestedName, ParsedField<String>? categoryId, ParsedField<int>? warranty
});




}
/// @nodoc
class __$ParsedReceiptCopyWithImpl<$Res>
    implements _$ParsedReceiptCopyWith<$Res> {
  __$ParsedReceiptCopyWithImpl(this._self, this._then);

  final _ParsedReceipt _self;
  final $Res Function(_ParsedReceipt) _then;

/// Create a copy of ParsedReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? brand = freezed,Object? model = freezed,Object? serial = freezed,Object? invoiceNo = freezed,Object? date = freezed,Object? total = freezed,Object? currency = freezed,Object? retailer = freezed,Object? suggestedName = freezed,Object? categoryId = freezed,Object? warranty = freezed,}) {
  return _then(_ParsedReceipt(
brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,invoiceNo: freezed == invoiceNo ? _self.invoiceNo : invoiceNo // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as ParsedField<DateTime>?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as ParsedField<int>?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,retailer: freezed == retailer ? _self.retailer : retailer // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,suggestedName: freezed == suggestedName ? _self.suggestedName : suggestedName // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as ParsedField<String>?,warranty: freezed == warranty ? _self.warranty : warranty // ignore: cast_nullable_to_non_nullable
as ParsedField<int>?,
  ));
}


}

// dart format on
