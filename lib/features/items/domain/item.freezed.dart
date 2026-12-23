// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Item {

 String get id; String get name; String? get categoryId; String? get roomId; String? get responsibleMemberId; String? get brand; String? get model; String? get serial; String? get barcode; DateTime? get purchaseDate; Money? get price; String? get retailer; String? get invoiceNo; WarrantyPeriod? get warranty; String? get notes; List<Coverage> get coverages; bool get remindersEnabled; List<int>? get reminderOffsetsOverride; DateTime? get createdAt; DateTime? get updatedAt; DateTime? get deletedAt; int get rev; bool get encryptedFieldsLoaded;
/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemCopyWith<Item> get copyWith => _$ItemCopyWithImpl<Item>(this as Item, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Item;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Item&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.responsibleMemberId, _this.responsibleMemberId) || other.responsibleMemberId == _this.responsibleMemberId)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.purchaseDate, _this.purchaseDate) || other.purchaseDate == _this.purchaseDate)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.retailer, _this.retailer) || other.retailer == _this.retailer)&&(identical(other.invoiceNo, _this.invoiceNo) || other.invoiceNo == _this.invoiceNo)&&(identical(other.warranty, _this.warranty) || other.warranty == _this.warranty)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.coverages, _this.coverages)&&(identical(other.remindersEnabled, _this.remindersEnabled) || other.remindersEnabled == _this.remindersEnabled)&&const DeepCollectionEquality().equals(other.reminderOffsetsOverride, _this.reminderOffsetsOverride)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.rev, _this.rev) || other.rev == _this.rev)&&(identical(other.encryptedFieldsLoaded, _this.encryptedFieldsLoaded) || other.encryptedFieldsLoaded == _this.encryptedFieldsLoaded));
}


@override
int get hashCode {
  final _this = this as Item;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.categoryId,_this.roomId,_this.responsibleMemberId,_this.brand,_this.model,_this.serial,_this.barcode,_this.purchaseDate,_this.price,_this.retailer,_this.invoiceNo,_this.warranty,_this.notes,const DeepCollectionEquality().hash(_this.coverages),_this.remindersEnabled,const DeepCollectionEquality().hash(_this.reminderOffsetsOverride),_this.createdAt,_this.updatedAt,_this.deletedAt,_this.rev,_this.encryptedFieldsLoaded]);
}

@override
String toString() {
  final _this = this as Item;
  return 'Item(id: ${_this.id}, name: ${_this.name}, categoryId: ${_this.categoryId}, roomId: ${_this.roomId}, responsibleMemberId: ${_this.responsibleMemberId}, brand: ${_this.brand}, model: ${_this.model}, serial: ${_this.serial}, barcode: ${_this.barcode}, purchaseDate: ${_this.purchaseDate}, price: ${_this.price}, retailer: ${_this.retailer}, invoiceNo: ${_this.invoiceNo}, warranty: ${_this.warranty}, notes: ${_this.notes}, coverages: ${_this.coverages}, remindersEnabled: ${_this.remindersEnabled}, reminderOffsetsOverride: ${_this.reminderOffsetsOverride}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, deletedAt: ${_this.deletedAt}, rev: ${_this.rev}, encryptedFieldsLoaded: ${_this.encryptedFieldsLoaded})';
}


}

/// @nodoc
abstract mixin class $ItemCopyWith<$Res>  {
  factory $ItemCopyWith(Item value, $Res Function(Item) _then) = _$ItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? categoryId, String? roomId, String? responsibleMemberId, String? brand, String? model, String? serial, String? barcode, DateTime? purchaseDate, Money? price, String? retailer, String? invoiceNo, WarrantyPeriod? warranty, String? notes, List<Coverage> coverages, bool remindersEnabled, List<int>? reminderOffsetsOverride, DateTime? createdAt, DateTime? updatedAt, DateTime? deletedAt, int rev, bool encryptedFieldsLoaded
});




}
/// @nodoc
class _$ItemCopyWithImpl<$Res>
    implements $ItemCopyWith<$Res> {
  _$ItemCopyWithImpl(this._self, this._then);

  final Item _self;
  final $Res Function(Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? categoryId = freezed,Object? roomId = freezed,Object? responsibleMemberId = freezed,Object? brand = freezed,Object? model = freezed,Object? serial = freezed,Object? barcode = freezed,Object? purchaseDate = freezed,Object? price = freezed,Object? retailer = freezed,Object? invoiceNo = freezed,Object? warranty = freezed,Object? notes = freezed,Object? coverages = null,Object? remindersEnabled = null,Object? reminderOffsetsOverride = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deletedAt = freezed,Object? rev = null,Object? encryptedFieldsLoaded = null,}) {
  return _then(Item(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,responsibleMemberId: freezed == responsibleMemberId ? _self.responsibleMemberId : responsibleMemberId // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money?,retailer: freezed == retailer ? _self.retailer : retailer // ignore: cast_nullable_to_non_nullable
as String?,invoiceNo: freezed == invoiceNo ? _self.invoiceNo : invoiceNo // ignore: cast_nullable_to_non_nullable
as String?,warranty: freezed == warranty ? _self.warranty : warranty // ignore: cast_nullable_to_non_nullable
as WarrantyPeriod?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,coverages: null == coverages ? _self.coverages : coverages // ignore: cast_nullable_to_non_nullable
as List<Coverage>,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderOffsetsOverride: freezed == reminderOffsetsOverride ? _self.reminderOffsetsOverride : reminderOffsetsOverride // ignore: cast_nullable_to_non_nullable
as List<int>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,encryptedFieldsLoaded: null == encryptedFieldsLoaded ? _self.encryptedFieldsLoaded : encryptedFieldsLoaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Item].
extension ItemPatterns on Item {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Item value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Item() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Item value)  $default,){
final _that = this;
switch (_that) {
case _Item():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Item value)?  $default,){
final _that = this;
switch (_that) {
case _Item() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? categoryId,  String? roomId,  String? responsibleMemberId,  String? brand,  String? model,  String? serial,  String? barcode,  DateTime? purchaseDate,  Money? price,  String? retailer,  String? invoiceNo,  WarrantyPeriod? warranty,  String? notes,  List<Coverage> coverages,  bool remindersEnabled,  List<int>? reminderOffsetsOverride,  DateTime? createdAt,  DateTime? updatedAt,  DateTime? deletedAt,  int rev,  bool encryptedFieldsLoaded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.name,_that.categoryId,_that.roomId,_that.responsibleMemberId,_that.brand,_that.model,_that.serial,_that.barcode,_that.purchaseDate,_that.price,_that.retailer,_that.invoiceNo,_that.warranty,_that.notes,_that.coverages,_that.remindersEnabled,_that.reminderOffsetsOverride,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.rev,_that.encryptedFieldsLoaded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? categoryId,  String? roomId,  String? responsibleMemberId,  String? brand,  String? model,  String? serial,  String? barcode,  DateTime? purchaseDate,  Money? price,  String? retailer,  String? invoiceNo,  WarrantyPeriod? warranty,  String? notes,  List<Coverage> coverages,  bool remindersEnabled,  List<int>? reminderOffsetsOverride,  DateTime? createdAt,  DateTime? updatedAt,  DateTime? deletedAt,  int rev,  bool encryptedFieldsLoaded)  $default,) {final _that = this;
switch (_that) {
case _Item():
return $default(_that.id,_that.name,_that.categoryId,_that.roomId,_that.responsibleMemberId,_that.brand,_that.model,_that.serial,_that.barcode,_that.purchaseDate,_that.price,_that.retailer,_that.invoiceNo,_that.warranty,_that.notes,_that.coverages,_that.remindersEnabled,_that.reminderOffsetsOverride,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.rev,_that.encryptedFieldsLoaded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? categoryId,  String? roomId,  String? responsibleMemberId,  String? brand,  String? model,  String? serial,  String? barcode,  DateTime? purchaseDate,  Money? price,  String? retailer,  String? invoiceNo,  WarrantyPeriod? warranty,  String? notes,  List<Coverage> coverages,  bool remindersEnabled,  List<int>? reminderOffsetsOverride,  DateTime? createdAt,  DateTime? updatedAt,  DateTime? deletedAt,  int rev,  bool encryptedFieldsLoaded)?  $default,) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.name,_that.categoryId,_that.roomId,_that.responsibleMemberId,_that.brand,_that.model,_that.serial,_that.barcode,_that.purchaseDate,_that.price,_that.retailer,_that.invoiceNo,_that.warranty,_that.notes,_that.coverages,_that.remindersEnabled,_that.reminderOffsetsOverride,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.rev,_that.encryptedFieldsLoaded);case _:
  return null;

}
}

}

/// @nodoc


class _Item extends Item {
  const _Item({required this.id, required this.name, this.categoryId, this.roomId, this.responsibleMemberId, this.brand, this.model, this.serial, this.barcode, this.purchaseDate, this.price, this.retailer, this.invoiceNo, this.warranty, this.notes,  List<Coverage> coverages = const <Coverage>[], this.remindersEnabled = true,  List<int>? reminderOffsetsOverride, this.createdAt, this.updatedAt, this.deletedAt, this.rev = 0, this.encryptedFieldsLoaded = true}): _coverages = coverages,_reminderOffsetsOverride = reminderOffsetsOverride,super._();
  

@override final  String id;
@override final  String name;
@override final  String? categoryId;
@override final  String? roomId;
@override final  String? responsibleMemberId;
@override final  String? brand;
@override final  String? model;
@override final  String? serial;
@override final  String? barcode;
@override final  DateTime? purchaseDate;
@override final  Money? price;
@override final  String? retailer;
@override final  String? invoiceNo;
@override final  WarrantyPeriod? warranty;
@override final  String? notes;
 final  List<Coverage> _coverages;
@override@JsonKey() List<Coverage> get coverages {
  if (_coverages is EqualUnmodifiableListView) return _coverages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coverages);
}

@override@JsonKey() final  bool remindersEnabled;
 final  List<int>? _reminderOffsetsOverride;
@override List<int>? get reminderOffsetsOverride {
  final value = _reminderOffsetsOverride;
  if (value == null) return null;
  if (_reminderOffsetsOverride is EqualUnmodifiableListView) return _reminderOffsetsOverride;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
@override final  DateTime? deletedAt;
@override@JsonKey() final  int rev;
@override@JsonKey() final  bool encryptedFieldsLoaded;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemCopyWith<_Item> get copyWith => __$ItemCopyWithImpl<_Item>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Item&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.responsibleMemberId, responsibleMemberId) || other.responsibleMemberId == responsibleMemberId)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.model, model) || other.model == model)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.purchaseDate, purchaseDate) || other.purchaseDate == purchaseDate)&&(identical(other.price, price) || other.price == price)&&(identical(other.retailer, retailer) || other.retailer == retailer)&&(identical(other.invoiceNo, invoiceNo) || other.invoiceNo == invoiceNo)&&(identical(other.warranty, warranty) || other.warranty == warranty)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.coverages, _coverages)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&const DeepCollectionEquality().equals(other.reminderOffsetsOverride, _reminderOffsetsOverride)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.rev, rev) || other.rev == rev)&&(identical(other.encryptedFieldsLoaded, encryptedFieldsLoaded) || other.encryptedFieldsLoaded == encryptedFieldsLoaded));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,categoryId,roomId,responsibleMemberId,brand,model,serial,barcode,purchaseDate,price,retailer,invoiceNo,warranty,notes,const DeepCollectionEquality().hash(_coverages),remindersEnabled,const DeepCollectionEquality().hash(_reminderOffsetsOverride),createdAt,updatedAt,deletedAt,rev,encryptedFieldsLoaded]);
}

@override
String toString() {
    return 'Item(id: $id, name: $name, categoryId: $categoryId, roomId: $roomId, responsibleMemberId: $responsibleMemberId, brand: $brand, model: $model, serial: $serial, barcode: $barcode, purchaseDate: $purchaseDate, price: $price, retailer: $retailer, invoiceNo: $invoiceNo, warranty: $warranty, notes: $notes, coverages: $coverages, remindersEnabled: $remindersEnabled, reminderOffsetsOverride: $reminderOffsetsOverride, createdAt: $createdAt, updatedAt: $updatedAt, deletedAt: $deletedAt, rev: $rev, encryptedFieldsLoaded: $encryptedFieldsLoaded)';
}


}

/// @nodoc
abstract mixin class _$ItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory _$ItemCopyWith(_Item value, $Res Function(_Item) _then) = __$ItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? categoryId, String? roomId, String? responsibleMemberId, String? brand, String? model, String? serial, String? barcode, DateTime? purchaseDate, Money? price, String? retailer, String? invoiceNo, WarrantyPeriod? warranty, String? notes, List<Coverage> coverages, bool remindersEnabled, List<int>? reminderOffsetsOverride, DateTime? createdAt, DateTime? updatedAt, DateTime? deletedAt, int rev, bool encryptedFieldsLoaded
});




}
/// @nodoc
class __$ItemCopyWithImpl<$Res>
    implements _$ItemCopyWith<$Res> {
  __$ItemCopyWithImpl(this._self, this._then);

  final _Item _self;
  final $Res Function(_Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? categoryId = freezed,Object? roomId = freezed,Object? responsibleMemberId = freezed,Object? brand = freezed,Object? model = freezed,Object? serial = freezed,Object? barcode = freezed,Object? purchaseDate = freezed,Object? price = freezed,Object? retailer = freezed,Object? invoiceNo = freezed,Object? warranty = freezed,Object? notes = freezed,Object? coverages = null,Object? remindersEnabled = null,Object? reminderOffsetsOverride = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deletedAt = freezed,Object? rev = null,Object? encryptedFieldsLoaded = null,}) {
  return _then(_Item(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,responsibleMemberId: freezed == responsibleMemberId ? _self.responsibleMemberId : responsibleMemberId // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money?,retailer: freezed == retailer ? _self.retailer : retailer // ignore: cast_nullable_to_non_nullable
as String?,invoiceNo: freezed == invoiceNo ? _self.invoiceNo : invoiceNo // ignore: cast_nullable_to_non_nullable
as String?,warranty: freezed == warranty ? _self.warranty : warranty // ignore: cast_nullable_to_non_nullable
as WarrantyPeriod?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,coverages: null == coverages ? _self._coverages : coverages // ignore: cast_nullable_to_non_nullable
as List<Coverage>,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderOffsetsOverride: freezed == reminderOffsetsOverride ? _self._reminderOffsetsOverride : reminderOffsetsOverride // ignore: cast_nullable_to_non_nullable
as List<int>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as int,encryptedFieldsLoaded: null == encryptedFieldsLoaded ? _self.encryptedFieldsLoaded : encryptedFieldsLoaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
