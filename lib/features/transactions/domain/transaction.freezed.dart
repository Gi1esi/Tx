// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Transaction {

 String get id; String get accountId;// Split support — null means top-level transaction
 String? get parentId;// Category — null means uncategorised
 String? get categoryId; double get amount; TransactionType get transactionType;// User-editable description
 String get description;// Locked original from SMS — never modified
 String get originalDescription; DateTime get transactionDate; DateTime get createdAt; TransactionSource get source;// Raw SMS stored for re-parsing
 String? get rawSms; String? get referenceNumber;// Mobile money extras
 double? get fee; double? get vat; double? get levy; double? get balanceAfter;// Counterparty
 String? get counterpartyNumber; String? get counterpartyName;// Deduplication
 String? get deduplicationHash;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.transactionType, transactionType) || other.transactionType == transactionType)&&(identical(other.description, description) || other.description == description)&&(identical(other.originalDescription, originalDescription) || other.originalDescription == originalDescription)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.rawSms, rawSms) || other.rawSms == rawSms)&&(identical(other.referenceNumber, referenceNumber) || other.referenceNumber == referenceNumber)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.vat, vat) || other.vat == vat)&&(identical(other.levy, levy) || other.levy == levy)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.counterpartyNumber, counterpartyNumber) || other.counterpartyNumber == counterpartyNumber)&&(identical(other.counterpartyName, counterpartyName) || other.counterpartyName == counterpartyName)&&(identical(other.deduplicationHash, deduplicationHash) || other.deduplicationHash == deduplicationHash));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,accountId,parentId,categoryId,amount,transactionType,description,originalDescription,transactionDate,createdAt,source,rawSms,referenceNumber,fee,vat,levy,balanceAfter,counterpartyNumber,counterpartyName,deduplicationHash]);

@override
String toString() {
  return 'Transaction(id: $id, accountId: $accountId, parentId: $parentId, categoryId: $categoryId, amount: $amount, transactionType: $transactionType, description: $description, originalDescription: $originalDescription, transactionDate: $transactionDate, createdAt: $createdAt, source: $source, rawSms: $rawSms, referenceNumber: $referenceNumber, fee: $fee, vat: $vat, levy: $levy, balanceAfter: $balanceAfter, counterpartyNumber: $counterpartyNumber, counterpartyName: $counterpartyName, deduplicationHash: $deduplicationHash)';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, String accountId, String? parentId, String? categoryId, double amount, TransactionType transactionType, String description, String originalDescription, DateTime transactionDate, DateTime createdAt, TransactionSource source, String? rawSms, String? referenceNumber, double? fee, double? vat, double? levy, double? balanceAfter, String? counterpartyNumber, String? counterpartyName, String? deduplicationHash
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? accountId = null,Object? parentId = freezed,Object? categoryId = freezed,Object? amount = null,Object? transactionType = null,Object? description = null,Object? originalDescription = null,Object? transactionDate = null,Object? createdAt = null,Object? source = null,Object? rawSms = freezed,Object? referenceNumber = freezed,Object? fee = freezed,Object? vat = freezed,Object? levy = freezed,Object? balanceAfter = freezed,Object? counterpartyNumber = freezed,Object? counterpartyName = freezed,Object? deduplicationHash = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,transactionType: null == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as TransactionType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,originalDescription: null == originalDescription ? _self.originalDescription : originalDescription // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,rawSms: freezed == rawSms ? _self.rawSms : rawSms // ignore: cast_nullable_to_non_nullable
as String?,referenceNumber: freezed == referenceNumber ? _self.referenceNumber : referenceNumber // ignore: cast_nullable_to_non_nullable
as String?,fee: freezed == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double?,vat: freezed == vat ? _self.vat : vat // ignore: cast_nullable_to_non_nullable
as double?,levy: freezed == levy ? _self.levy : levy // ignore: cast_nullable_to_non_nullable
as double?,balanceAfter: freezed == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as double?,counterpartyNumber: freezed == counterpartyNumber ? _self.counterpartyNumber : counterpartyNumber // ignore: cast_nullable_to_non_nullable
as String?,counterpartyName: freezed == counterpartyName ? _self.counterpartyName : counterpartyName // ignore: cast_nullable_to_non_nullable
as String?,deduplicationHash: freezed == deduplicationHash ? _self.deduplicationHash : deduplicationHash // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String accountId,  String? parentId,  String? categoryId,  double amount,  TransactionType transactionType,  String description,  String originalDescription,  DateTime transactionDate,  DateTime createdAt,  TransactionSource source,  String? rawSms,  String? referenceNumber,  double? fee,  double? vat,  double? levy,  double? balanceAfter,  String? counterpartyNumber,  String? counterpartyName,  String? deduplicationHash)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.accountId,_that.parentId,_that.categoryId,_that.amount,_that.transactionType,_that.description,_that.originalDescription,_that.transactionDate,_that.createdAt,_that.source,_that.rawSms,_that.referenceNumber,_that.fee,_that.vat,_that.levy,_that.balanceAfter,_that.counterpartyNumber,_that.counterpartyName,_that.deduplicationHash);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String accountId,  String? parentId,  String? categoryId,  double amount,  TransactionType transactionType,  String description,  String originalDescription,  DateTime transactionDate,  DateTime createdAt,  TransactionSource source,  String? rawSms,  String? referenceNumber,  double? fee,  double? vat,  double? levy,  double? balanceAfter,  String? counterpartyNumber,  String? counterpartyName,  String? deduplicationHash)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.accountId,_that.parentId,_that.categoryId,_that.amount,_that.transactionType,_that.description,_that.originalDescription,_that.transactionDate,_that.createdAt,_that.source,_that.rawSms,_that.referenceNumber,_that.fee,_that.vat,_that.levy,_that.balanceAfter,_that.counterpartyNumber,_that.counterpartyName,_that.deduplicationHash);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String accountId,  String? parentId,  String? categoryId,  double amount,  TransactionType transactionType,  String description,  String originalDescription,  DateTime transactionDate,  DateTime createdAt,  TransactionSource source,  String? rawSms,  String? referenceNumber,  double? fee,  double? vat,  double? levy,  double? balanceAfter,  String? counterpartyNumber,  String? counterpartyName,  String? deduplicationHash)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.accountId,_that.parentId,_that.categoryId,_that.amount,_that.transactionType,_that.description,_that.originalDescription,_that.transactionDate,_that.createdAt,_that.source,_that.rawSms,_that.referenceNumber,_that.fee,_that.vat,_that.levy,_that.balanceAfter,_that.counterpartyNumber,_that.counterpartyName,_that.deduplicationHash);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction extends Transaction {
  const _Transaction({required this.id, required this.accountId, this.parentId, this.categoryId, required this.amount, required this.transactionType, required this.description, required this.originalDescription, required this.transactionDate, required this.createdAt, required this.source, this.rawSms, this.referenceNumber, this.fee, this.vat, this.levy, this.balanceAfter, this.counterpartyNumber, this.counterpartyName, this.deduplicationHash}): super._();
  

@override final  String id;
@override final  String accountId;
// Split support — null means top-level transaction
@override final  String? parentId;
// Category — null means uncategorised
@override final  String? categoryId;
@override final  double amount;
@override final  TransactionType transactionType;
// User-editable description
@override final  String description;
// Locked original from SMS — never modified
@override final  String originalDescription;
@override final  DateTime transactionDate;
@override final  DateTime createdAt;
@override final  TransactionSource source;
// Raw SMS stored for re-parsing
@override final  String? rawSms;
@override final  String? referenceNumber;
// Mobile money extras
@override final  double? fee;
@override final  double? vat;
@override final  double? levy;
@override final  double? balanceAfter;
// Counterparty
@override final  String? counterpartyNumber;
@override final  String? counterpartyName;
// Deduplication
@override final  String? deduplicationHash;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.transactionType, transactionType) || other.transactionType == transactionType)&&(identical(other.description, description) || other.description == description)&&(identical(other.originalDescription, originalDescription) || other.originalDescription == originalDescription)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.rawSms, rawSms) || other.rawSms == rawSms)&&(identical(other.referenceNumber, referenceNumber) || other.referenceNumber == referenceNumber)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.vat, vat) || other.vat == vat)&&(identical(other.levy, levy) || other.levy == levy)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.counterpartyNumber, counterpartyNumber) || other.counterpartyNumber == counterpartyNumber)&&(identical(other.counterpartyName, counterpartyName) || other.counterpartyName == counterpartyName)&&(identical(other.deduplicationHash, deduplicationHash) || other.deduplicationHash == deduplicationHash));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,accountId,parentId,categoryId,amount,transactionType,description,originalDescription,transactionDate,createdAt,source,rawSms,referenceNumber,fee,vat,levy,balanceAfter,counterpartyNumber,counterpartyName,deduplicationHash]);

@override
String toString() {
  return 'Transaction(id: $id, accountId: $accountId, parentId: $parentId, categoryId: $categoryId, amount: $amount, transactionType: $transactionType, description: $description, originalDescription: $originalDescription, transactionDate: $transactionDate, createdAt: $createdAt, source: $source, rawSms: $rawSms, referenceNumber: $referenceNumber, fee: $fee, vat: $vat, levy: $levy, balanceAfter: $balanceAfter, counterpartyNumber: $counterpartyNumber, counterpartyName: $counterpartyName, deduplicationHash: $deduplicationHash)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, String accountId, String? parentId, String? categoryId, double amount, TransactionType transactionType, String description, String originalDescription, DateTime transactionDate, DateTime createdAt, TransactionSource source, String? rawSms, String? referenceNumber, double? fee, double? vat, double? levy, double? balanceAfter, String? counterpartyNumber, String? counterpartyName, String? deduplicationHash
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? accountId = null,Object? parentId = freezed,Object? categoryId = freezed,Object? amount = null,Object? transactionType = null,Object? description = null,Object? originalDescription = null,Object? transactionDate = null,Object? createdAt = null,Object? source = null,Object? rawSms = freezed,Object? referenceNumber = freezed,Object? fee = freezed,Object? vat = freezed,Object? levy = freezed,Object? balanceAfter = freezed,Object? counterpartyNumber = freezed,Object? counterpartyName = freezed,Object? deduplicationHash = freezed,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,transactionType: null == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as TransactionType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,originalDescription: null == originalDescription ? _self.originalDescription : originalDescription // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,rawSms: freezed == rawSms ? _self.rawSms : rawSms // ignore: cast_nullable_to_non_nullable
as String?,referenceNumber: freezed == referenceNumber ? _self.referenceNumber : referenceNumber // ignore: cast_nullable_to_non_nullable
as String?,fee: freezed == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double?,vat: freezed == vat ? _self.vat : vat // ignore: cast_nullable_to_non_nullable
as double?,levy: freezed == levy ? _self.levy : levy // ignore: cast_nullable_to_non_nullable
as double?,balanceAfter: freezed == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as double?,counterpartyNumber: freezed == counterpartyNumber ? _self.counterpartyNumber : counterpartyNumber // ignore: cast_nullable_to_non_nullable
as String?,counterpartyName: freezed == counterpartyName ? _self.counterpartyName : counterpartyName // ignore: cast_nullable_to_non_nullable
as String?,deduplicationHash: freezed == deduplicationHash ? _self.deduplicationHash : deduplicationHash // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
