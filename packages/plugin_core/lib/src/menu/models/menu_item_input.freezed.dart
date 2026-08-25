// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'menu_item_input.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MenuItemInput {

 String get name; int get priceCents; String get category; bool get isAvailable;/// New bytes for create/replace. Null preserves an existing stored image.
 Uint8List? get imageBytes;// Temporary legacy input until the URL field is removed from the form.
 String? get imageUrl;
/// Create a copy of MenuItemInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuItemInputCopyWith<MenuItemInput> get copyWith => _$MenuItemInputCopyWithImpl<MenuItemInput>(this as MenuItemInput, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuItemInput&&(identical(other.name, name) || other.name == name)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.category, category) || other.category == category)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&const DeepCollectionEquality().equals(other.imageBytes, imageBytes)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,priceCents,category,isAvailable,const DeepCollectionEquality().hash(imageBytes),imageUrl);

@override
String toString() {
  return 'MenuItemInput(name: $name, priceCents: $priceCents, category: $category, isAvailable: $isAvailable, imageBytes: $imageBytes, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $MenuItemInputCopyWith<$Res>  {
  factory $MenuItemInputCopyWith(MenuItemInput value, $Res Function(MenuItemInput) _then) = _$MenuItemInputCopyWithImpl;
@useResult
$Res call({
 String name, int priceCents, String category, bool isAvailable, Uint8List? imageBytes, String? imageUrl
});




}
/// @nodoc
class _$MenuItemInputCopyWithImpl<$Res>
    implements $MenuItemInputCopyWith<$Res> {
  _$MenuItemInputCopyWithImpl(this._self, this._then);

  final MenuItemInput _self;
  final $Res Function(MenuItemInput) _then;

/// Create a copy of MenuItemInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? priceCents = null,Object? category = null,Object? isAvailable = null,Object? imageBytes = freezed,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,imageBytes: freezed == imageBytes ? _self.imageBytes : imageBytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuItemInput].
extension MenuItemInputPatterns on MenuItemInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuItemInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuItemInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuItemInput value)  $default,){
final _that = this;
switch (_that) {
case _MenuItemInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuItemInput value)?  $default,){
final _that = this;
switch (_that) {
case _MenuItemInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int priceCents,  String category,  bool isAvailable,  Uint8List? imageBytes,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuItemInput() when $default != null:
return $default(_that.name,_that.priceCents,_that.category,_that.isAvailable,_that.imageBytes,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int priceCents,  String category,  bool isAvailable,  Uint8List? imageBytes,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _MenuItemInput():
return $default(_that.name,_that.priceCents,_that.category,_that.isAvailable,_that.imageBytes,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int priceCents,  String category,  bool isAvailable,  Uint8List? imageBytes,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _MenuItemInput() when $default != null:
return $default(_that.name,_that.priceCents,_that.category,_that.isAvailable,_that.imageBytes,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _MenuItemInput implements MenuItemInput {
  const _MenuItemInput({required this.name, required this.priceCents, required this.category, required this.isAvailable, this.imageBytes, this.imageUrl});
  

@override final  String name;
@override final  int priceCents;
@override final  String category;
@override final  bool isAvailable;
/// New bytes for create/replace. Null preserves an existing stored image.
@override final  Uint8List? imageBytes;
// Temporary legacy input until the URL field is removed from the form.
@override final  String? imageUrl;

/// Create a copy of MenuItemInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuItemInputCopyWith<_MenuItemInput> get copyWith => __$MenuItemInputCopyWithImpl<_MenuItemInput>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuItemInput&&(identical(other.name, name) || other.name == name)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.category, category) || other.category == category)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&const DeepCollectionEquality().equals(other.imageBytes, imageBytes)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,priceCents,category,isAvailable,const DeepCollectionEquality().hash(imageBytes),imageUrl);

@override
String toString() {
  return 'MenuItemInput(name: $name, priceCents: $priceCents, category: $category, isAvailable: $isAvailable, imageBytes: $imageBytes, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$MenuItemInputCopyWith<$Res> implements $MenuItemInputCopyWith<$Res> {
  factory _$MenuItemInputCopyWith(_MenuItemInput value, $Res Function(_MenuItemInput) _then) = __$MenuItemInputCopyWithImpl;
@override @useResult
$Res call({
 String name, int priceCents, String category, bool isAvailable, Uint8List? imageBytes, String? imageUrl
});




}
/// @nodoc
class __$MenuItemInputCopyWithImpl<$Res>
    implements _$MenuItemInputCopyWith<$Res> {
  __$MenuItemInputCopyWithImpl(this._self, this._then);

  final _MenuItemInput _self;
  final $Res Function(_MenuItemInput) _then;

/// Create a copy of MenuItemInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? priceCents = null,Object? category = null,Object? isAvailable = null,Object? imageBytes = freezed,Object? imageUrl = freezed,}) {
  return _then(_MenuItemInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,imageBytes: freezed == imageBytes ? _self.imageBytes : imageBytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
