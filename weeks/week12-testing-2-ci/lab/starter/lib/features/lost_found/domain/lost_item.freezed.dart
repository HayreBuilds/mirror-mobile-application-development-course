// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lost_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LostItem {

 String get id; String get title; String get description; ItemStatus get status; String get authorUid; String get authorName; DateTime get createdAt; String? get photoUrl; String? get placeLabel; double? get latitude; double? get longitude;
/// Create a copy of LostItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LostItemCopyWith<LostItem> get copyWith => _$LostItemCopyWithImpl<LostItem>(this as LostItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LostItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.placeLabel, placeLabel) || other.placeLabel == placeLabel)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,status,authorUid,authorName,createdAt,photoUrl,placeLabel,latitude,longitude);

@override
String toString() {
  return 'LostItem(id: $id, title: $title, description: $description, status: $status, authorUid: $authorUid, authorName: $authorName, createdAt: $createdAt, photoUrl: $photoUrl, placeLabel: $placeLabel, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class $LostItemCopyWith<$Res>  {
  factory $LostItemCopyWith(LostItem value, $Res Function(LostItem) _then) = _$LostItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, ItemStatus status, String authorUid, String authorName, DateTime createdAt, String? photoUrl, String? placeLabel, double? latitude, double? longitude
});




}
/// @nodoc
class _$LostItemCopyWithImpl<$Res>
    implements $LostItemCopyWith<$Res> {
  _$LostItemCopyWithImpl(this._self, this._then);

  final LostItem _self;
  final $Res Function(LostItem) _then;

/// Create a copy of LostItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? status = null,Object? authorUid = null,Object? authorName = null,Object? createdAt = null,Object? photoUrl = freezed,Object? placeLabel = freezed,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,placeLabel: freezed == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [LostItem].
extension LostItemPatterns on LostItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LostItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LostItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LostItem value)  $default,){
final _that = this;
switch (_that) {
case _LostItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LostItem value)?  $default,){
final _that = this;
switch (_that) {
case _LostItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  ItemStatus status,  String authorUid,  String authorName,  DateTime createdAt,  String? photoUrl,  String? placeLabel,  double? latitude,  double? longitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LostItem() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.status,_that.authorUid,_that.authorName,_that.createdAt,_that.photoUrl,_that.placeLabel,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  ItemStatus status,  String authorUid,  String authorName,  DateTime createdAt,  String? photoUrl,  String? placeLabel,  double? latitude,  double? longitude)  $default,) {final _that = this;
switch (_that) {
case _LostItem():
return $default(_that.id,_that.title,_that.description,_that.status,_that.authorUid,_that.authorName,_that.createdAt,_that.photoUrl,_that.placeLabel,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  ItemStatus status,  String authorUid,  String authorName,  DateTime createdAt,  String? photoUrl,  String? placeLabel,  double? latitude,  double? longitude)?  $default,) {final _that = this;
switch (_that) {
case _LostItem() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.status,_that.authorUid,_that.authorName,_that.createdAt,_that.photoUrl,_that.placeLabel,_that.latitude,_that.longitude);case _:
  return null;

}
}

}

/// @nodoc


class _LostItem extends LostItem {
  const _LostItem({required this.id, required this.title, required this.description, required this.status, required this.authorUid, required this.authorName, required this.createdAt, this.photoUrl, this.placeLabel, this.latitude, this.longitude}): super._();
  

@override final  String id;
@override final  String title;
@override final  String description;
@override final  ItemStatus status;
@override final  String authorUid;
@override final  String authorName;
@override final  DateTime createdAt;
@override final  String? photoUrl;
@override final  String? placeLabel;
@override final  double? latitude;
@override final  double? longitude;

/// Create a copy of LostItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LostItemCopyWith<_LostItem> get copyWith => __$LostItemCopyWithImpl<_LostItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LostItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.placeLabel, placeLabel) || other.placeLabel == placeLabel)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,status,authorUid,authorName,createdAt,photoUrl,placeLabel,latitude,longitude);

@override
String toString() {
  return 'LostItem(id: $id, title: $title, description: $description, status: $status, authorUid: $authorUid, authorName: $authorName, createdAt: $createdAt, photoUrl: $photoUrl, placeLabel: $placeLabel, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class _$LostItemCopyWith<$Res> implements $LostItemCopyWith<$Res> {
  factory _$LostItemCopyWith(_LostItem value, $Res Function(_LostItem) _then) = __$LostItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, ItemStatus status, String authorUid, String authorName, DateTime createdAt, String? photoUrl, String? placeLabel, double? latitude, double? longitude
});




}
/// @nodoc
class __$LostItemCopyWithImpl<$Res>
    implements _$LostItemCopyWith<$Res> {
  __$LostItemCopyWithImpl(this._self, this._then);

  final _LostItem _self;
  final $Res Function(_LostItem) _then;

/// Create a copy of LostItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? status = null,Object? authorUid = null,Object? authorName = null,Object? createdAt = null,Object? photoUrl = freezed,Object? placeLabel = freezed,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_LostItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,placeLabel: freezed == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
