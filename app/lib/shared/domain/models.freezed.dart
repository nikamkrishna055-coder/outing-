// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserProfile {

 String get id; String get name; String get phone; String get upiId;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.upiId, upiId) || other.upiId == upiId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,phone,upiId);

@override
String toString() {
  return 'UserProfile(id: $id, name: $name, phone: $phone, upiId: $upiId)';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, String phone, String upiId
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? upiId = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,upiId: null == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String phone,  String upiId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.upiId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String phone,  String upiId)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.id,_that.name,_that.phone,_that.upiId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String phone,  String upiId)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.upiId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile implements UserProfile {
  const _UserProfile({required this.id, required this.name, this.phone = '', this.upiId = ''});
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String upiId;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.upiId, upiId) || other.upiId == upiId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,phone,upiId);

@override
String toString() {
  return 'UserProfile(id: $id, name: $name, phone: $phone, upiId: $upiId)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String phone, String upiId
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? upiId = null,}) {
  return _then(_UserProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,upiId: null == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Workspace {

 UserProfile get user; List<Group> get groups; List<PlanEvent> get events; List<AppNotice> get notifications;
/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceCopyWith<Workspace> get copyWith => _$WorkspaceCopyWithImpl<Workspace>(this as Workspace, _$identity);

  /// Serializes this Workspace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Workspace&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.groups, groups)&&const DeepCollectionEquality().equals(other.events, events)&&const DeepCollectionEquality().equals(other.notifications, notifications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(groups),const DeepCollectionEquality().hash(events),const DeepCollectionEquality().hash(notifications));

@override
String toString() {
  return 'Workspace(user: $user, groups: $groups, events: $events, notifications: $notifications)';
}


}

/// @nodoc
abstract mixin class $WorkspaceCopyWith<$Res>  {
  factory $WorkspaceCopyWith(Workspace value, $Res Function(Workspace) _then) = _$WorkspaceCopyWithImpl;
@useResult
$Res call({
 UserProfile user, List<Group> groups, List<PlanEvent> events, List<AppNotice> notifications
});


$UserProfileCopyWith<$Res> get user;

}
/// @nodoc
class _$WorkspaceCopyWithImpl<$Res>
    implements $WorkspaceCopyWith<$Res> {
  _$WorkspaceCopyWithImpl(this._self, this._then);

  final Workspace _self;
  final $Res Function(Workspace) _then;

/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? groups = null,Object? events = null,Object? notifications = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserProfile,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<Group>,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<PlanEvent>,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<AppNotice>,
  ));
}
/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get user {
  
  return $UserProfileCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [Workspace].
extension WorkspacePatterns on Workspace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Workspace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Workspace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Workspace value)  $default,){
final _that = this;
switch (_that) {
case _Workspace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Workspace value)?  $default,){
final _that = this;
switch (_that) {
case _Workspace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserProfile user,  List<Group> groups,  List<PlanEvent> events,  List<AppNotice> notifications)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Workspace() when $default != null:
return $default(_that.user,_that.groups,_that.events,_that.notifications);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserProfile user,  List<Group> groups,  List<PlanEvent> events,  List<AppNotice> notifications)  $default,) {final _that = this;
switch (_that) {
case _Workspace():
return $default(_that.user,_that.groups,_that.events,_that.notifications);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserProfile user,  List<Group> groups,  List<PlanEvent> events,  List<AppNotice> notifications)?  $default,) {final _that = this;
switch (_that) {
case _Workspace() when $default != null:
return $default(_that.user,_that.groups,_that.events,_that.notifications);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Workspace implements Workspace {
  const _Workspace({required this.user, final  List<Group> groups = const [], final  List<PlanEvent> events = const [], final  List<AppNotice> notifications = const []}): _groups = groups,_events = events,_notifications = notifications;
  factory _Workspace.fromJson(Map<String, dynamic> json) => _$WorkspaceFromJson(json);

@override final  UserProfile user;
 final  List<Group> _groups;
@override@JsonKey() List<Group> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<PlanEvent> _events;
@override@JsonKey() List<PlanEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

 final  List<AppNotice> _notifications;
@override@JsonKey() List<AppNotice> get notifications {
  if (_notifications is EqualUnmodifiableListView) return _notifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notifications);
}


/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceCopyWith<_Workspace> get copyWith => __$WorkspaceCopyWithImpl<_Workspace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkspaceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Workspace&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other._groups, _groups)&&const DeepCollectionEquality().equals(other._events, _events)&&const DeepCollectionEquality().equals(other._notifications, _notifications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_notifications));

@override
String toString() {
  return 'Workspace(user: $user, groups: $groups, events: $events, notifications: $notifications)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceCopyWith<$Res> implements $WorkspaceCopyWith<$Res> {
  factory _$WorkspaceCopyWith(_Workspace value, $Res Function(_Workspace) _then) = __$WorkspaceCopyWithImpl;
@override @useResult
$Res call({
 UserProfile user, List<Group> groups, List<PlanEvent> events, List<AppNotice> notifications
});


@override $UserProfileCopyWith<$Res> get user;

}
/// @nodoc
class __$WorkspaceCopyWithImpl<$Res>
    implements _$WorkspaceCopyWith<$Res> {
  __$WorkspaceCopyWithImpl(this._self, this._then);

  final _Workspace _self;
  final $Res Function(_Workspace) _then;

/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? groups = null,Object? events = null,Object? notifications = null,}) {
  return _then(_Workspace(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserProfile,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<Group>,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<PlanEvent>,notifications: null == notifications ? _self._notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<AppNotice>,
  ));
}

/// Create a copy of Workspace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get user {
  
  return $UserProfileCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$Group {

 String get id; String get name; String get emoji; String get description; String get inviteCode; List<Member> get members;
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCopyWith<Group> get copyWith => _$GroupCopyWithImpl<Group>(this as Group, _$identity);

  /// Serializes this Group to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Group&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.description, description) || other.description == description)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&const DeepCollectionEquality().equals(other.members, members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,emoji,description,inviteCode,const DeepCollectionEquality().hash(members));

@override
String toString() {
  return 'Group(id: $id, name: $name, emoji: $emoji, description: $description, inviteCode: $inviteCode, members: $members)';
}


}

/// @nodoc
abstract mixin class $GroupCopyWith<$Res>  {
  factory $GroupCopyWith(Group value, $Res Function(Group) _then) = _$GroupCopyWithImpl;
@useResult
$Res call({
 String id, String name, String emoji, String description, String inviteCode, List<Member> members
});




}
/// @nodoc
class _$GroupCopyWithImpl<$Res>
    implements $GroupCopyWith<$Res> {
  _$GroupCopyWithImpl(this._self, this._then);

  final Group _self;
  final $Res Function(Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? description = null,Object? inviteCode = null,Object? members = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}

}


/// Adds pattern-matching-related methods to [Group].
extension GroupPatterns on Group {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Group value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Group value)  $default,){
final _that = this;
switch (_that) {
case _Group():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Group value)?  $default,){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String description,  String inviteCode,  List<Member> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.description,_that.inviteCode,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String description,  String inviteCode,  List<Member> members)  $default,) {final _that = this;
switch (_that) {
case _Group():
return $default(_that.id,_that.name,_that.emoji,_that.description,_that.inviteCode,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String emoji,  String description,  String inviteCode,  List<Member> members)?  $default,) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.description,_that.inviteCode,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Group implements Group {
  const _Group({required this.id, required this.name, this.emoji = '👋', this.description = '', this.inviteCode = '', final  List<Member> members = const []}): _members = members;
  factory _Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String emoji;
@override@JsonKey() final  String description;
@override@JsonKey() final  String inviteCode;
 final  List<Member> _members;
@override@JsonKey() List<Member> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCopyWith<_Group> get copyWith => __$GroupCopyWithImpl<_Group>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Group&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.description, description) || other.description == description)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&const DeepCollectionEquality().equals(other._members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,emoji,description,inviteCode,const DeepCollectionEquality().hash(_members));

@override
String toString() {
  return 'Group(id: $id, name: $name, emoji: $emoji, description: $description, inviteCode: $inviteCode, members: $members)';
}


}

/// @nodoc
abstract mixin class _$GroupCopyWith<$Res> implements $GroupCopyWith<$Res> {
  factory _$GroupCopyWith(_Group value, $Res Function(_Group) _then) = __$GroupCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String emoji, String description, String inviteCode, List<Member> members
});




}
/// @nodoc
class __$GroupCopyWithImpl<$Res>
    implements _$GroupCopyWith<$Res> {
  __$GroupCopyWithImpl(this._self, this._then);

  final _Group _self;
  final $Res Function(_Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? description = null,Object? inviteCode = null,Object? members = null,}) {
  return _then(_Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}


}


/// @nodoc
mixin _$Member {

 String get id; String get name; String get role; String get responseStatus;
/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberCopyWith<Member> get copyWith => _$MemberCopyWithImpl<Member>(this as Member, _$identity);

  /// Serializes this Member to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Member&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.responseStatus, responseStatus) || other.responseStatus == responseStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,role,responseStatus);

@override
String toString() {
  return 'Member(id: $id, name: $name, role: $role, responseStatus: $responseStatus)';
}


}

/// @nodoc
abstract mixin class $MemberCopyWith<$Res>  {
  factory $MemberCopyWith(Member value, $Res Function(Member) _then) = _$MemberCopyWithImpl;
@useResult
$Res call({
 String id, String name, String role, String responseStatus
});




}
/// @nodoc
class _$MemberCopyWithImpl<$Res>
    implements $MemberCopyWith<$Res> {
  _$MemberCopyWithImpl(this._self, this._then);

  final Member _self;
  final $Res Function(Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? role = null,Object? responseStatus = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,responseStatus: null == responseStatus ? _self.responseStatus : responseStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Member].
extension MemberPatterns on Member {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Member value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Member value)  $default,){
final _that = this;
switch (_that) {
case _Member():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Member value)?  $default,){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String role,  String responseStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.id,_that.name,_that.role,_that.responseStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String role,  String responseStatus)  $default,) {final _that = this;
switch (_that) {
case _Member():
return $default(_that.id,_that.name,_that.role,_that.responseStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String role,  String responseStatus)?  $default,) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.id,_that.name,_that.role,_that.responseStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Member implements Member {
  const _Member({required this.id, required this.name, this.role = 'member', this.responseStatus = 'pending'});
  factory _Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String role;
@override@JsonKey() final  String responseStatus;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberCopyWith<_Member> get copyWith => __$MemberCopyWithImpl<_Member>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Member&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.responseStatus, responseStatus) || other.responseStatus == responseStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,role,responseStatus);

@override
String toString() {
  return 'Member(id: $id, name: $name, role: $role, responseStatus: $responseStatus)';
}


}

/// @nodoc
abstract mixin class _$MemberCopyWith<$Res> implements $MemberCopyWith<$Res> {
  factory _$MemberCopyWith(_Member value, $Res Function(_Member) _then) = __$MemberCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String role, String responseStatus
});




}
/// @nodoc
class __$MemberCopyWithImpl<$Res>
    implements _$MemberCopyWith<$Res> {
  __$MemberCopyWithImpl(this._self, this._then);

  final _Member _self;
  final $Res Function(_Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? role = null,Object? responseStatus = null,}) {
  return _then(_Member(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,responseStatus: null == responseStatus ? _self.responseStatus : responseStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlanEvent {

 String get id; String get groupId; String get title; String get emoji; String get category; EventStatus get status; int get headcount; DateTime get date; DateTime get votingDeadline; DateTime get rsvpDeadline; String get location; double get costPerPerson; double get fitScore; Set<String> get checklist; List<Idea> get ideas; Recommendation? get recommendation; Plan? get plan; Map<String, String> get rsvps; List<Payment> get payments; bool get isFavorite; String get payeeUpiId; DateTime? get endDate;
/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanEventCopyWith<PlanEvent> get copyWith => _$PlanEventCopyWithImpl<PlanEvent>(this as PlanEvent, _$identity);

  /// Serializes this PlanEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.title, title) || other.title == title)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.headcount, headcount) || other.headcount == headcount)&&(identical(other.date, date) || other.date == date)&&(identical(other.votingDeadline, votingDeadline) || other.votingDeadline == votingDeadline)&&(identical(other.rsvpDeadline, rsvpDeadline) || other.rsvpDeadline == rsvpDeadline)&&(identical(other.location, location) || other.location == location)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.fitScore, fitScore) || other.fitScore == fitScore)&&const DeepCollectionEquality().equals(other.checklist, checklist)&&const DeepCollectionEquality().equals(other.ideas, ideas)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation)&&(identical(other.plan, plan) || other.plan == plan)&&const DeepCollectionEquality().equals(other.rsvps, rsvps)&&const DeepCollectionEquality().equals(other.payments, payments)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.payeeUpiId, payeeUpiId) || other.payeeUpiId == payeeUpiId)&&(identical(other.endDate, endDate) || other.endDate == endDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,groupId,title,emoji,category,status,headcount,date,votingDeadline,rsvpDeadline,location,costPerPerson,fitScore,const DeepCollectionEquality().hash(checklist),const DeepCollectionEquality().hash(ideas),recommendation,plan,const DeepCollectionEquality().hash(rsvps),const DeepCollectionEquality().hash(payments),isFavorite,payeeUpiId,endDate]);

@override
String toString() {
  return 'PlanEvent(id: $id, groupId: $groupId, title: $title, emoji: $emoji, category: $category, status: $status, headcount: $headcount, date: $date, votingDeadline: $votingDeadline, rsvpDeadline: $rsvpDeadline, location: $location, costPerPerson: $costPerPerson, fitScore: $fitScore, checklist: $checklist, ideas: $ideas, recommendation: $recommendation, plan: $plan, rsvps: $rsvps, payments: $payments, isFavorite: $isFavorite, payeeUpiId: $payeeUpiId, endDate: $endDate)';
}


}

/// @nodoc
abstract mixin class $PlanEventCopyWith<$Res>  {
  factory $PlanEventCopyWith(PlanEvent value, $Res Function(PlanEvent) _then) = _$PlanEventCopyWithImpl;
@useResult
$Res call({
 String id, String groupId, String title, String emoji, String category, EventStatus status, int headcount, DateTime date, DateTime votingDeadline, DateTime rsvpDeadline, String location, double costPerPerson, double fitScore, Set<String> checklist, List<Idea> ideas, Recommendation? recommendation, Plan? plan, Map<String, String> rsvps, List<Payment> payments, bool isFavorite, String payeeUpiId, DateTime? endDate
});


$RecommendationCopyWith<$Res>? get recommendation;$PlanCopyWith<$Res>? get plan;

}
/// @nodoc
class _$PlanEventCopyWithImpl<$Res>
    implements $PlanEventCopyWith<$Res> {
  _$PlanEventCopyWithImpl(this._self, this._then);

  final PlanEvent _self;
  final $Res Function(PlanEvent) _then;

/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupId = null,Object? title = null,Object? emoji = null,Object? category = null,Object? status = null,Object? headcount = null,Object? date = null,Object? votingDeadline = null,Object? rsvpDeadline = null,Object? location = null,Object? costPerPerson = null,Object? fitScore = null,Object? checklist = null,Object? ideas = null,Object? recommendation = freezed,Object? plan = freezed,Object? rsvps = null,Object? payments = null,Object? isFavorite = null,Object? payeeUpiId = null,Object? endDate = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,headcount: null == headcount ? _self.headcount : headcount // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,votingDeadline: null == votingDeadline ? _self.votingDeadline : votingDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,rsvpDeadline: null == rsvpDeadline ? _self.rsvpDeadline : rsvpDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,fitScore: null == fitScore ? _self.fitScore : fitScore // ignore: cast_nullable_to_non_nullable
as double,checklist: null == checklist ? _self.checklist : checklist // ignore: cast_nullable_to_non_nullable
as Set<String>,ideas: null == ideas ? _self.ideas : ideas // ignore: cast_nullable_to_non_nullable
as List<Idea>,recommendation: freezed == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as Recommendation?,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as Plan?,rsvps: null == rsvps ? _self.rsvps : rsvps // ignore: cast_nullable_to_non_nullable
as Map<String, String>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<Payment>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,payeeUpiId: null == payeeUpiId ? _self.payeeUpiId : payeeUpiId // ignore: cast_nullable_to_non_nullable
as String,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecommendationCopyWith<$Res>? get recommendation {
    if (_self.recommendation == null) {
    return null;
  }

  return $RecommendationCopyWith<$Res>(_self.recommendation!, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanEvent].
extension PlanEventPatterns on PlanEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanEvent value)  $default,){
final _that = this;
switch (_that) {
case _PlanEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanEvent value)?  $default,){
final _that = this;
switch (_that) {
case _PlanEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String groupId,  String title,  String emoji,  String category,  EventStatus status,  int headcount,  DateTime date,  DateTime votingDeadline,  DateTime rsvpDeadline,  String location,  double costPerPerson,  double fitScore,  Set<String> checklist,  List<Idea> ideas,  Recommendation? recommendation,  Plan? plan,  Map<String, String> rsvps,  List<Payment> payments,  bool isFavorite,  String payeeUpiId,  DateTime? endDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanEvent() when $default != null:
return $default(_that.id,_that.groupId,_that.title,_that.emoji,_that.category,_that.status,_that.headcount,_that.date,_that.votingDeadline,_that.rsvpDeadline,_that.location,_that.costPerPerson,_that.fitScore,_that.checklist,_that.ideas,_that.recommendation,_that.plan,_that.rsvps,_that.payments,_that.isFavorite,_that.payeeUpiId,_that.endDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String groupId,  String title,  String emoji,  String category,  EventStatus status,  int headcount,  DateTime date,  DateTime votingDeadline,  DateTime rsvpDeadline,  String location,  double costPerPerson,  double fitScore,  Set<String> checklist,  List<Idea> ideas,  Recommendation? recommendation,  Plan? plan,  Map<String, String> rsvps,  List<Payment> payments,  bool isFavorite,  String payeeUpiId,  DateTime? endDate)  $default,) {final _that = this;
switch (_that) {
case _PlanEvent():
return $default(_that.id,_that.groupId,_that.title,_that.emoji,_that.category,_that.status,_that.headcount,_that.date,_that.votingDeadline,_that.rsvpDeadline,_that.location,_that.costPerPerson,_that.fitScore,_that.checklist,_that.ideas,_that.recommendation,_that.plan,_that.rsvps,_that.payments,_that.isFavorite,_that.payeeUpiId,_that.endDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String groupId,  String title,  String emoji,  String category,  EventStatus status,  int headcount,  DateTime date,  DateTime votingDeadline,  DateTime rsvpDeadline,  String location,  double costPerPerson,  double fitScore,  Set<String> checklist,  List<Idea> ideas,  Recommendation? recommendation,  Plan? plan,  Map<String, String> rsvps,  List<Payment> payments,  bool isFavorite,  String payeeUpiId,  DateTime? endDate)?  $default,) {final _that = this;
switch (_that) {
case _PlanEvent() when $default != null:
return $default(_that.id,_that.groupId,_that.title,_that.emoji,_that.category,_that.status,_that.headcount,_that.date,_that.votingDeadline,_that.rsvpDeadline,_that.location,_that.costPerPerson,_that.fitScore,_that.checklist,_that.ideas,_that.recommendation,_that.plan,_that.rsvps,_that.payments,_that.isFavorite,_that.payeeUpiId,_that.endDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanEvent implements PlanEvent {
  const _PlanEvent({required this.id, required this.groupId, required this.title, this.emoji = '🎳', this.category = 'Activity', this.status = EventStatus.collecting, this.headcount = 5, required this.date, required this.votingDeadline, required this.rsvpDeadline, this.location = 'To be decided', this.costPerPerson = 0, this.fitScore = 0, final  Set<String> checklist = const {}, final  List<Idea> ideas = const [], this.recommendation, this.plan, final  Map<String, String> rsvps = const {}, final  List<Payment> payments = const [], this.isFavorite = false, this.payeeUpiId = '', this.endDate}): _checklist = checklist,_ideas = ideas,_rsvps = rsvps,_payments = payments;
  factory _PlanEvent.fromJson(Map<String, dynamic> json) => _$PlanEventFromJson(json);

@override final  String id;
@override final  String groupId;
@override final  String title;
@override@JsonKey() final  String emoji;
@override@JsonKey() final  String category;
@override@JsonKey() final  EventStatus status;
@override@JsonKey() final  int headcount;
@override final  DateTime date;
@override final  DateTime votingDeadline;
@override final  DateTime rsvpDeadline;
@override@JsonKey() final  String location;
@override@JsonKey() final  double costPerPerson;
@override@JsonKey() final  double fitScore;
 final  Set<String> _checklist;
@override@JsonKey() Set<String> get checklist {
  if (_checklist is EqualUnmodifiableSetView) return _checklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_checklist);
}

 final  List<Idea> _ideas;
@override@JsonKey() List<Idea> get ideas {
  if (_ideas is EqualUnmodifiableListView) return _ideas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ideas);
}

@override final  Recommendation? recommendation;
@override final  Plan? plan;
 final  Map<String, String> _rsvps;
@override@JsonKey() Map<String, String> get rsvps {
  if (_rsvps is EqualUnmodifiableMapView) return _rsvps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_rsvps);
}

 final  List<Payment> _payments;
@override@JsonKey() List<Payment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

@override@JsonKey() final  bool isFavorite;
@override@JsonKey() final  String payeeUpiId;
@override final  DateTime? endDate;

/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanEventCopyWith<_PlanEvent> get copyWith => __$PlanEventCopyWithImpl<_PlanEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.title, title) || other.title == title)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.headcount, headcount) || other.headcount == headcount)&&(identical(other.date, date) || other.date == date)&&(identical(other.votingDeadline, votingDeadline) || other.votingDeadline == votingDeadline)&&(identical(other.rsvpDeadline, rsvpDeadline) || other.rsvpDeadline == rsvpDeadline)&&(identical(other.location, location) || other.location == location)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.fitScore, fitScore) || other.fitScore == fitScore)&&const DeepCollectionEquality().equals(other._checklist, _checklist)&&const DeepCollectionEquality().equals(other._ideas, _ideas)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation)&&(identical(other.plan, plan) || other.plan == plan)&&const DeepCollectionEquality().equals(other._rsvps, _rsvps)&&const DeepCollectionEquality().equals(other._payments, _payments)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.payeeUpiId, payeeUpiId) || other.payeeUpiId == payeeUpiId)&&(identical(other.endDate, endDate) || other.endDate == endDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,groupId,title,emoji,category,status,headcount,date,votingDeadline,rsvpDeadline,location,costPerPerson,fitScore,const DeepCollectionEquality().hash(_checklist),const DeepCollectionEquality().hash(_ideas),recommendation,plan,const DeepCollectionEquality().hash(_rsvps),const DeepCollectionEquality().hash(_payments),isFavorite,payeeUpiId,endDate]);

@override
String toString() {
  return 'PlanEvent(id: $id, groupId: $groupId, title: $title, emoji: $emoji, category: $category, status: $status, headcount: $headcount, date: $date, votingDeadline: $votingDeadline, rsvpDeadline: $rsvpDeadline, location: $location, costPerPerson: $costPerPerson, fitScore: $fitScore, checklist: $checklist, ideas: $ideas, recommendation: $recommendation, plan: $plan, rsvps: $rsvps, payments: $payments, isFavorite: $isFavorite, payeeUpiId: $payeeUpiId, endDate: $endDate)';
}


}

/// @nodoc
abstract mixin class _$PlanEventCopyWith<$Res> implements $PlanEventCopyWith<$Res> {
  factory _$PlanEventCopyWith(_PlanEvent value, $Res Function(_PlanEvent) _then) = __$PlanEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String groupId, String title, String emoji, String category, EventStatus status, int headcount, DateTime date, DateTime votingDeadline, DateTime rsvpDeadline, String location, double costPerPerson, double fitScore, Set<String> checklist, List<Idea> ideas, Recommendation? recommendation, Plan? plan, Map<String, String> rsvps, List<Payment> payments, bool isFavorite, String payeeUpiId, DateTime? endDate
});


@override $RecommendationCopyWith<$Res>? get recommendation;@override $PlanCopyWith<$Res>? get plan;

}
/// @nodoc
class __$PlanEventCopyWithImpl<$Res>
    implements _$PlanEventCopyWith<$Res> {
  __$PlanEventCopyWithImpl(this._self, this._then);

  final _PlanEvent _self;
  final $Res Function(_PlanEvent) _then;

/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? groupId = null,Object? title = null,Object? emoji = null,Object? category = null,Object? status = null,Object? headcount = null,Object? date = null,Object? votingDeadline = null,Object? rsvpDeadline = null,Object? location = null,Object? costPerPerson = null,Object? fitScore = null,Object? checklist = null,Object? ideas = null,Object? recommendation = freezed,Object? plan = freezed,Object? rsvps = null,Object? payments = null,Object? isFavorite = null,Object? payeeUpiId = null,Object? endDate = freezed,}) {
  return _then(_PlanEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,headcount: null == headcount ? _self.headcount : headcount // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,votingDeadline: null == votingDeadline ? _self.votingDeadline : votingDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,rsvpDeadline: null == rsvpDeadline ? _self.rsvpDeadline : rsvpDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,fitScore: null == fitScore ? _self.fitScore : fitScore // ignore: cast_nullable_to_non_nullable
as double,checklist: null == checklist ? _self._checklist : checklist // ignore: cast_nullable_to_non_nullable
as Set<String>,ideas: null == ideas ? _self._ideas : ideas // ignore: cast_nullable_to_non_nullable
as List<Idea>,recommendation: freezed == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as Recommendation?,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as Plan?,rsvps: null == rsvps ? _self._rsvps : rsvps // ignore: cast_nullable_to_non_nullable
as Map<String, String>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<Payment>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,payeeUpiId: null == payeeUpiId ? _self.payeeUpiId : payeeUpiId // ignore: cast_nullable_to_non_nullable
as String,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecommendationCopyWith<$Res>? get recommendation {
    if (_self.recommendation == null) {
    return null;
  }

  return $RecommendationCopyWith<$Res>(_self.recommendation!, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}/// Create a copy of PlanEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}


/// @nodoc
mixin _$Idea {

 String get id; String get title; String get category; double get cost; String get location; String get duration; String get source; String get proposedBy; String get notes; String get preferredTime;
/// Create a copy of Idea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdeaCopyWith<Idea> get copyWith => _$IdeaCopyWithImpl<Idea>(this as Idea, _$identity);

  /// Serializes this Idea to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Idea&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.location, location) || other.location == location)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.source, source) || other.source == source)&&(identical(other.proposedBy, proposedBy) || other.proposedBy == proposedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.preferredTime, preferredTime) || other.preferredTime == preferredTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,category,cost,location,duration,source,proposedBy,notes,preferredTime);

@override
String toString() {
  return 'Idea(id: $id, title: $title, category: $category, cost: $cost, location: $location, duration: $duration, source: $source, proposedBy: $proposedBy, notes: $notes, preferredTime: $preferredTime)';
}


}

/// @nodoc
abstract mixin class $IdeaCopyWith<$Res>  {
  factory $IdeaCopyWith(Idea value, $Res Function(Idea) _then) = _$IdeaCopyWithImpl;
@useResult
$Res call({
 String id, String title, String category, double cost, String location, String duration, String source, String proposedBy, String notes, String preferredTime
});




}
/// @nodoc
class _$IdeaCopyWithImpl<$Res>
    implements $IdeaCopyWith<$Res> {
  _$IdeaCopyWithImpl(this._self, this._then);

  final Idea _self;
  final $Res Function(Idea) _then;

/// Create a copy of Idea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? category = null,Object? cost = null,Object? location = null,Object? duration = null,Object? source = null,Object? proposedBy = null,Object? notes = null,Object? preferredTime = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as double,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,proposedBy: null == proposedBy ? _self.proposedBy : proposedBy // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,preferredTime: null == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Idea].
extension IdeaPatterns on Idea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Idea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Idea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Idea value)  $default,){
final _that = this;
switch (_that) {
case _Idea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Idea value)?  $default,){
final _that = this;
switch (_that) {
case _Idea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String category,  double cost,  String location,  String duration,  String source,  String proposedBy,  String notes,  String preferredTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Idea() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.cost,_that.location,_that.duration,_that.source,_that.proposedBy,_that.notes,_that.preferredTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String category,  double cost,  String location,  String duration,  String source,  String proposedBy,  String notes,  String preferredTime)  $default,) {final _that = this;
switch (_that) {
case _Idea():
return $default(_that.id,_that.title,_that.category,_that.cost,_that.location,_that.duration,_that.source,_that.proposedBy,_that.notes,_that.preferredTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String category,  double cost,  String location,  String duration,  String source,  String proposedBy,  String notes,  String preferredTime)?  $default,) {final _that = this;
switch (_that) {
case _Idea() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.cost,_that.location,_that.duration,_that.source,_that.proposedBy,_that.notes,_that.preferredTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Idea implements Idea {
  const _Idea({required this.id, required this.title, this.category = 'Activity', this.cost = 0, this.location = '', this.duration = '2 hours', this.source = 'member', this.proposedBy = 'You', this.notes = '', this.preferredTime = ''});
  factory _Idea.fromJson(Map<String, dynamic> json) => _$IdeaFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey() final  String category;
@override@JsonKey() final  double cost;
@override@JsonKey() final  String location;
@override@JsonKey() final  String duration;
@override@JsonKey() final  String source;
@override@JsonKey() final  String proposedBy;
@override@JsonKey() final  String notes;
@override@JsonKey() final  String preferredTime;

/// Create a copy of Idea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdeaCopyWith<_Idea> get copyWith => __$IdeaCopyWithImpl<_Idea>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IdeaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Idea&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.location, location) || other.location == location)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.source, source) || other.source == source)&&(identical(other.proposedBy, proposedBy) || other.proposedBy == proposedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.preferredTime, preferredTime) || other.preferredTime == preferredTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,category,cost,location,duration,source,proposedBy,notes,preferredTime);

@override
String toString() {
  return 'Idea(id: $id, title: $title, category: $category, cost: $cost, location: $location, duration: $duration, source: $source, proposedBy: $proposedBy, notes: $notes, preferredTime: $preferredTime)';
}


}

/// @nodoc
abstract mixin class _$IdeaCopyWith<$Res> implements $IdeaCopyWith<$Res> {
  factory _$IdeaCopyWith(_Idea value, $Res Function(_Idea) _then) = __$IdeaCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String category, double cost, String location, String duration, String source, String proposedBy, String notes, String preferredTime
});




}
/// @nodoc
class __$IdeaCopyWithImpl<$Res>
    implements _$IdeaCopyWith<$Res> {
  __$IdeaCopyWithImpl(this._self, this._then);

  final _Idea _self;
  final $Res Function(_Idea) _then;

/// Create a copy of Idea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? category = null,Object? cost = null,Object? location = null,Object? duration = null,Object? source = null,Object? proposedBy = null,Object? notes = null,Object? preferredTime = null,}) {
  return _then(_Idea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as double,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,proposedBy: null == proposedBy ? _self.proposedBy : proposedBy // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,preferredTime: null == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Recommendation {

 String get title; double get score; double get costPerPerson; DateTime get date; String get location; int get attendeeCount; Map<String, double> get breakdown; List<String> get explanations; List<Idea> get runnerUps; bool get stale; bool get deadlock;
/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendationCopyWith<Recommendation> get copyWith => _$RecommendationCopyWithImpl<Recommendation>(this as Recommendation, _$identity);

  /// Serializes this Recommendation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recommendation&&(identical(other.title, title) || other.title == title)&&(identical(other.score, score) || other.score == score)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.attendeeCount, attendeeCount) || other.attendeeCount == attendeeCount)&&const DeepCollectionEquality().equals(other.breakdown, breakdown)&&const DeepCollectionEquality().equals(other.explanations, explanations)&&const DeepCollectionEquality().equals(other.runnerUps, runnerUps)&&(identical(other.stale, stale) || other.stale == stale)&&(identical(other.deadlock, deadlock) || other.deadlock == deadlock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,score,costPerPerson,date,location,attendeeCount,const DeepCollectionEquality().hash(breakdown),const DeepCollectionEquality().hash(explanations),const DeepCollectionEquality().hash(runnerUps),stale,deadlock);

@override
String toString() {
  return 'Recommendation(title: $title, score: $score, costPerPerson: $costPerPerson, date: $date, location: $location, attendeeCount: $attendeeCount, breakdown: $breakdown, explanations: $explanations, runnerUps: $runnerUps, stale: $stale, deadlock: $deadlock)';
}


}

/// @nodoc
abstract mixin class $RecommendationCopyWith<$Res>  {
  factory $RecommendationCopyWith(Recommendation value, $Res Function(Recommendation) _then) = _$RecommendationCopyWithImpl;
@useResult
$Res call({
 String title, double score, double costPerPerson, DateTime date, String location, int attendeeCount, Map<String, double> breakdown, List<String> explanations, List<Idea> runnerUps, bool stale, bool deadlock
});




}
/// @nodoc
class _$RecommendationCopyWithImpl<$Res>
    implements $RecommendationCopyWith<$Res> {
  _$RecommendationCopyWithImpl(this._self, this._then);

  final Recommendation _self;
  final $Res Function(Recommendation) _then;

/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? score = null,Object? costPerPerson = null,Object? date = null,Object? location = null,Object? attendeeCount = null,Object? breakdown = null,Object? explanations = null,Object? runnerUps = null,Object? stale = null,Object? deadlock = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,attendeeCount: null == attendeeCount ? _self.attendeeCount : attendeeCount // ignore: cast_nullable_to_non_nullable
as int,breakdown: null == breakdown ? _self.breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<String, double>,explanations: null == explanations ? _self.explanations : explanations // ignore: cast_nullable_to_non_nullable
as List<String>,runnerUps: null == runnerUps ? _self.runnerUps : runnerUps // ignore: cast_nullable_to_non_nullable
as List<Idea>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,deadlock: null == deadlock ? _self.deadlock : deadlock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Recommendation].
extension RecommendationPatterns on Recommendation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recommendation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recommendation value)  $default,){
final _that = this;
switch (_that) {
case _Recommendation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recommendation value)?  $default,){
final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  double score,  double costPerPerson,  DateTime date,  String location,  int attendeeCount,  Map<String, double> breakdown,  List<String> explanations,  List<Idea> runnerUps,  bool stale,  bool deadlock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
return $default(_that.title,_that.score,_that.costPerPerson,_that.date,_that.location,_that.attendeeCount,_that.breakdown,_that.explanations,_that.runnerUps,_that.stale,_that.deadlock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  double score,  double costPerPerson,  DateTime date,  String location,  int attendeeCount,  Map<String, double> breakdown,  List<String> explanations,  List<Idea> runnerUps,  bool stale,  bool deadlock)  $default,) {final _that = this;
switch (_that) {
case _Recommendation():
return $default(_that.title,_that.score,_that.costPerPerson,_that.date,_that.location,_that.attendeeCount,_that.breakdown,_that.explanations,_that.runnerUps,_that.stale,_that.deadlock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  double score,  double costPerPerson,  DateTime date,  String location,  int attendeeCount,  Map<String, double> breakdown,  List<String> explanations,  List<Idea> runnerUps,  bool stale,  bool deadlock)?  $default,) {final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
return $default(_that.title,_that.score,_that.costPerPerson,_that.date,_that.location,_that.attendeeCount,_that.breakdown,_that.explanations,_that.runnerUps,_that.stale,_that.deadlock);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recommendation implements Recommendation {
  const _Recommendation({required this.title, required this.score, required this.costPerPerson, required this.date, required this.location, required this.attendeeCount, final  Map<String, double> breakdown = const {}, final  List<String> explanations = const [], final  List<Idea> runnerUps = const [], this.stale = false, this.deadlock = false}): _breakdown = breakdown,_explanations = explanations,_runnerUps = runnerUps;
  factory _Recommendation.fromJson(Map<String, dynamic> json) => _$RecommendationFromJson(json);

@override final  String title;
@override final  double score;
@override final  double costPerPerson;
@override final  DateTime date;
@override final  String location;
@override final  int attendeeCount;
 final  Map<String, double> _breakdown;
@override@JsonKey() Map<String, double> get breakdown {
  if (_breakdown is EqualUnmodifiableMapView) return _breakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_breakdown);
}

 final  List<String> _explanations;
@override@JsonKey() List<String> get explanations {
  if (_explanations is EqualUnmodifiableListView) return _explanations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_explanations);
}

 final  List<Idea> _runnerUps;
@override@JsonKey() List<Idea> get runnerUps {
  if (_runnerUps is EqualUnmodifiableListView) return _runnerUps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_runnerUps);
}

@override@JsonKey() final  bool stale;
@override@JsonKey() final  bool deadlock;

/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendationCopyWith<_Recommendation> get copyWith => __$RecommendationCopyWithImpl<_Recommendation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecommendationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recommendation&&(identical(other.title, title) || other.title == title)&&(identical(other.score, score) || other.score == score)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.attendeeCount, attendeeCount) || other.attendeeCount == attendeeCount)&&const DeepCollectionEquality().equals(other._breakdown, _breakdown)&&const DeepCollectionEquality().equals(other._explanations, _explanations)&&const DeepCollectionEquality().equals(other._runnerUps, _runnerUps)&&(identical(other.stale, stale) || other.stale == stale)&&(identical(other.deadlock, deadlock) || other.deadlock == deadlock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,score,costPerPerson,date,location,attendeeCount,const DeepCollectionEquality().hash(_breakdown),const DeepCollectionEquality().hash(_explanations),const DeepCollectionEquality().hash(_runnerUps),stale,deadlock);

@override
String toString() {
  return 'Recommendation(title: $title, score: $score, costPerPerson: $costPerPerson, date: $date, location: $location, attendeeCount: $attendeeCount, breakdown: $breakdown, explanations: $explanations, runnerUps: $runnerUps, stale: $stale, deadlock: $deadlock)';
}


}

/// @nodoc
abstract mixin class _$RecommendationCopyWith<$Res> implements $RecommendationCopyWith<$Res> {
  factory _$RecommendationCopyWith(_Recommendation value, $Res Function(_Recommendation) _then) = __$RecommendationCopyWithImpl;
@override @useResult
$Res call({
 String title, double score, double costPerPerson, DateTime date, String location, int attendeeCount, Map<String, double> breakdown, List<String> explanations, List<Idea> runnerUps, bool stale, bool deadlock
});




}
/// @nodoc
class __$RecommendationCopyWithImpl<$Res>
    implements _$RecommendationCopyWith<$Res> {
  __$RecommendationCopyWithImpl(this._self, this._then);

  final _Recommendation _self;
  final $Res Function(_Recommendation) _then;

/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? score = null,Object? costPerPerson = null,Object? date = null,Object? location = null,Object? attendeeCount = null,Object? breakdown = null,Object? explanations = null,Object? runnerUps = null,Object? stale = null,Object? deadlock = null,}) {
  return _then(_Recommendation(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,attendeeCount: null == attendeeCount ? _self.attendeeCount : attendeeCount // ignore: cast_nullable_to_non_nullable
as int,breakdown: null == breakdown ? _self._breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<String, double>,explanations: null == explanations ? _self._explanations : explanations // ignore: cast_nullable_to_non_nullable
as List<String>,runnerUps: null == runnerUps ? _self._runnerUps : runnerUps // ignore: cast_nullable_to_non_nullable
as List<Idea>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,deadlock: null == deadlock ? _self.deadlock : deadlock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Plan {

 String get id; String get title; DateTime get date; String get location; double get costPerPerson; double get fitScore; String get splitMode;
/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanCopyWith<Plan> get copyWith => _$PlanCopyWithImpl<Plan>(this as Plan, _$identity);

  /// Serializes this Plan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Plan&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.fitScore, fitScore) || other.fitScore == fitScore)&&(identical(other.splitMode, splitMode) || other.splitMode == splitMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,date,location,costPerPerson,fitScore,splitMode);

@override
String toString() {
  return 'Plan(id: $id, title: $title, date: $date, location: $location, costPerPerson: $costPerPerson, fitScore: $fitScore, splitMode: $splitMode)';
}


}

/// @nodoc
abstract mixin class $PlanCopyWith<$Res>  {
  factory $PlanCopyWith(Plan value, $Res Function(Plan) _then) = _$PlanCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime date, String location, double costPerPerson, double fitScore, String splitMode
});




}
/// @nodoc
class _$PlanCopyWithImpl<$Res>
    implements $PlanCopyWith<$Res> {
  _$PlanCopyWithImpl(this._self, this._then);

  final Plan _self;
  final $Res Function(Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? date = null,Object? location = null,Object? costPerPerson = null,Object? fitScore = null,Object? splitMode = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,fitScore: null == fitScore ? _self.fitScore : fitScore // ignore: cast_nullable_to_non_nullable
as double,splitMode: null == splitMode ? _self.splitMode : splitMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Plan].
extension PlanPatterns on Plan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Plan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Plan value)  $default,){
final _that = this;
switch (_that) {
case _Plan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Plan value)?  $default,){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime date,  String location,  double costPerPerson,  double fitScore,  String splitMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.id,_that.title,_that.date,_that.location,_that.costPerPerson,_that.fitScore,_that.splitMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime date,  String location,  double costPerPerson,  double fitScore,  String splitMode)  $default,) {final _that = this;
switch (_that) {
case _Plan():
return $default(_that.id,_that.title,_that.date,_that.location,_that.costPerPerson,_that.fitScore,_that.splitMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime date,  String location,  double costPerPerson,  double fitScore,  String splitMode)?  $default,) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.id,_that.title,_that.date,_that.location,_that.costPerPerson,_that.fitScore,_that.splitMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Plan implements Plan {
  const _Plan({required this.id, required this.title, required this.date, required this.location, required this.costPerPerson, required this.fitScore, this.splitMode = 'equal'});
  factory _Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime date;
@override final  String location;
@override final  double costPerPerson;
@override final  double fitScore;
@override@JsonKey() final  String splitMode;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanCopyWith<_Plan> get copyWith => __$PlanCopyWithImpl<_Plan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Plan&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.costPerPerson, costPerPerson) || other.costPerPerson == costPerPerson)&&(identical(other.fitScore, fitScore) || other.fitScore == fitScore)&&(identical(other.splitMode, splitMode) || other.splitMode == splitMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,date,location,costPerPerson,fitScore,splitMode);

@override
String toString() {
  return 'Plan(id: $id, title: $title, date: $date, location: $location, costPerPerson: $costPerPerson, fitScore: $fitScore, splitMode: $splitMode)';
}


}

/// @nodoc
abstract mixin class _$PlanCopyWith<$Res> implements $PlanCopyWith<$Res> {
  factory _$PlanCopyWith(_Plan value, $Res Function(_Plan) _then) = __$PlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime date, String location, double costPerPerson, double fitScore, String splitMode
});




}
/// @nodoc
class __$PlanCopyWithImpl<$Res>
    implements _$PlanCopyWith<$Res> {
  __$PlanCopyWithImpl(this._self, this._then);

  final _Plan _self;
  final $Res Function(_Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? date = null,Object? location = null,Object? costPerPerson = null,Object? fitScore = null,Object? splitMode = null,}) {
  return _then(_Plan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,costPerPerson: null == costPerPerson ? _self.costPerPerson : costPerPerson // ignore: cast_nullable_to_non_nullable
as double,fitScore: null == fitScore ? _self.fitScore : fitScore // ignore: cast_nullable_to_non_nullable
as double,splitMode: null == splitMode ? _self.splitMode : splitMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Payment {

 String get id; String get userId; String get name; double get amount; String get status; String get reference;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  /// Serializes this Payment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.reference, reference) || other.reference == reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,name,amount,status,reference);

@override
String toString() {
  return 'Payment(id: $id, userId: $userId, name: $name, amount: $amount, status: $status, reference: $reference)';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String name, double amount, String status, String reference
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? amount = null,Object? status = null,Object? reference = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String name,  double amount,  String status,  String reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.amount,_that.status,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String name,  double amount,  String status,  String reference)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.id,_that.userId,_that.name,_that.amount,_that.status,_that.reference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String name,  double amount,  String status,  String reference)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.amount,_that.status,_that.reference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Payment implements Payment {
  const _Payment({required this.id, required this.userId, required this.name, required this.amount, this.status = 'pending', this.reference = ''});
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String name;
@override final  double amount;
@override@JsonKey() final  String status;
@override@JsonKey() final  String reference;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.reference, reference) || other.reference == reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,name,amount,status,reference);

@override
String toString() {
  return 'Payment(id: $id, userId: $userId, name: $name, amount: $amount, status: $status, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String name, double amount, String status, String reference
});




}
/// @nodoc
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? amount = null,Object? status = null,Object? reference = null,}) {
  return _then(_Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AppNotice {

 String get id; String get title; String get body; String get route; bool get read; DateTime get createdAt;
/// Create a copy of AppNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNoticeCopyWith<AppNotice> get copyWith => _$AppNoticeCopyWithImpl<AppNotice>(this as AppNotice, _$identity);

  /// Serializes this AppNotice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotice&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.route, route) || other.route == route)&&(identical(other.read, read) || other.read == read)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,body,route,read,createdAt);

@override
String toString() {
  return 'AppNotice(id: $id, title: $title, body: $body, route: $route, read: $read, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AppNoticeCopyWith<$Res>  {
  factory $AppNoticeCopyWith(AppNotice value, $Res Function(AppNotice) _then) = _$AppNoticeCopyWithImpl;
@useResult
$Res call({
 String id, String title, String body, String route, bool read, DateTime createdAt
});




}
/// @nodoc
class _$AppNoticeCopyWithImpl<$Res>
    implements $AppNoticeCopyWith<$Res> {
  _$AppNoticeCopyWithImpl(this._self, this._then);

  final AppNotice _self;
  final $Res Function(AppNotice) _then;

/// Create a copy of AppNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? body = null,Object? route = null,Object? read = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AppNotice].
extension AppNoticePatterns on AppNotice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotice value)  $default,){
final _that = this;
switch (_that) {
case _AppNotice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotice value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String body,  String route,  bool read,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotice() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.route,_that.read,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String body,  String route,  bool read,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AppNotice():
return $default(_that.id,_that.title,_that.body,_that.route,_that.read,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String body,  String route,  bool read,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AppNotice() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.route,_that.read,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppNotice implements AppNotice {
  const _AppNotice({required this.id, required this.title, required this.body, required this.route, this.read = false, required this.createdAt});
  factory _AppNotice.fromJson(Map<String, dynamic> json) => _$AppNoticeFromJson(json);

@override final  String id;
@override final  String title;
@override final  String body;
@override final  String route;
@override@JsonKey() final  bool read;
@override final  DateTime createdAt;

/// Create a copy of AppNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNoticeCopyWith<_AppNotice> get copyWith => __$AppNoticeCopyWithImpl<_AppNotice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppNoticeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotice&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.route, route) || other.route == route)&&(identical(other.read, read) || other.read == read)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,body,route,read,createdAt);

@override
String toString() {
  return 'AppNotice(id: $id, title: $title, body: $body, route: $route, read: $read, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AppNoticeCopyWith<$Res> implements $AppNoticeCopyWith<$Res> {
  factory _$AppNoticeCopyWith(_AppNotice value, $Res Function(_AppNotice) _then) = __$AppNoticeCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String body, String route, bool read, DateTime createdAt
});




}
/// @nodoc
class __$AppNoticeCopyWithImpl<$Res>
    implements _$AppNoticeCopyWith<$Res> {
  __$AppNoticeCopyWithImpl(this._self, this._then);

  final _AppNotice _self;
  final $Res Function(_AppNotice) _then;

/// Create a copy of AppNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? body = null,Object? route = null,Object? read = null,Object? createdAt = null,}) {
  return _then(_AppNotice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ConstraintItem {

 String get id; String get type; String get value; bool get hard;
/// Create a copy of ConstraintItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConstraintItemCopyWith<ConstraintItem> get copyWith => _$ConstraintItemCopyWithImpl<ConstraintItem>(this as ConstraintItem, _$identity);

  /// Serializes this ConstraintItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConstraintItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.hard, hard) || other.hard == hard));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,value,hard);

@override
String toString() {
  return 'ConstraintItem(id: $id, type: $type, value: $value, hard: $hard)';
}


}

/// @nodoc
abstract mixin class $ConstraintItemCopyWith<$Res>  {
  factory $ConstraintItemCopyWith(ConstraintItem value, $Res Function(ConstraintItem) _then) = _$ConstraintItemCopyWithImpl;
@useResult
$Res call({
 String id, String type, String value, bool hard
});




}
/// @nodoc
class _$ConstraintItemCopyWithImpl<$Res>
    implements $ConstraintItemCopyWith<$Res> {
  _$ConstraintItemCopyWithImpl(this._self, this._then);

  final ConstraintItem _self;
  final $Res Function(ConstraintItem) _then;

/// Create a copy of ConstraintItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? value = null,Object? hard = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,hard: null == hard ? _self.hard : hard // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConstraintItem].
extension ConstraintItemPatterns on ConstraintItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConstraintItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConstraintItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConstraintItem value)  $default,){
final _that = this;
switch (_that) {
case _ConstraintItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConstraintItem value)?  $default,){
final _that = this;
switch (_that) {
case _ConstraintItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String value,  bool hard)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConstraintItem() when $default != null:
return $default(_that.id,_that.type,_that.value,_that.hard);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String value,  bool hard)  $default,) {final _that = this;
switch (_that) {
case _ConstraintItem():
return $default(_that.id,_that.type,_that.value,_that.hard);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String value,  bool hard)?  $default,) {final _that = this;
switch (_that) {
case _ConstraintItem() when $default != null:
return $default(_that.id,_that.type,_that.value,_that.hard);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConstraintItem implements ConstraintItem {
  const _ConstraintItem({required this.id, required this.type, required this.value, this.hard = false});
  factory _ConstraintItem.fromJson(Map<String, dynamic> json) => _$ConstraintItemFromJson(json);

@override final  String id;
@override final  String type;
@override final  String value;
@override@JsonKey() final  bool hard;

/// Create a copy of ConstraintItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConstraintItemCopyWith<_ConstraintItem> get copyWith => __$ConstraintItemCopyWithImpl<_ConstraintItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConstraintItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConstraintItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.hard, hard) || other.hard == hard));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,value,hard);

@override
String toString() {
  return 'ConstraintItem(id: $id, type: $type, value: $value, hard: $hard)';
}


}

/// @nodoc
abstract mixin class _$ConstraintItemCopyWith<$Res> implements $ConstraintItemCopyWith<$Res> {
  factory _$ConstraintItemCopyWith(_ConstraintItem value, $Res Function(_ConstraintItem) _then) = __$ConstraintItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String value, bool hard
});




}
/// @nodoc
class __$ConstraintItemCopyWithImpl<$Res>
    implements _$ConstraintItemCopyWith<$Res> {
  __$ConstraintItemCopyWithImpl(this._self, this._then);

  final _ConstraintItem _self;
  final $Res Function(_ConstraintItem) _then;

/// Create a copy of ConstraintItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? value = null,Object? hard = null,}) {
  return _then(_ConstraintItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,hard: null == hard ? _self.hard : hard // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$QuickPlan {

 String get id; String get title; DateTime get date; double get costMin; double get costMax; int get travelMinutes; double get score; Map<String, double> get breakdown;
/// Create a copy of QuickPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickPlanCopyWith<QuickPlan> get copyWith => _$QuickPlanCopyWithImpl<QuickPlan>(this as QuickPlan, _$identity);

  /// Serializes this QuickPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.costMin, costMin) || other.costMin == costMin)&&(identical(other.costMax, costMax) || other.costMax == costMax)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.breakdown, breakdown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,date,costMin,costMax,travelMinutes,score,const DeepCollectionEquality().hash(breakdown));

@override
String toString() {
  return 'QuickPlan(id: $id, title: $title, date: $date, costMin: $costMin, costMax: $costMax, travelMinutes: $travelMinutes, score: $score, breakdown: $breakdown)';
}


}

/// @nodoc
abstract mixin class $QuickPlanCopyWith<$Res>  {
  factory $QuickPlanCopyWith(QuickPlan value, $Res Function(QuickPlan) _then) = _$QuickPlanCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime date, double costMin, double costMax, int travelMinutes, double score, Map<String, double> breakdown
});




}
/// @nodoc
class _$QuickPlanCopyWithImpl<$Res>
    implements $QuickPlanCopyWith<$Res> {
  _$QuickPlanCopyWithImpl(this._self, this._then);

  final QuickPlan _self;
  final $Res Function(QuickPlan) _then;

/// Create a copy of QuickPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? date = null,Object? costMin = null,Object? costMax = null,Object? travelMinutes = null,Object? score = null,Object? breakdown = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,costMin: null == costMin ? _self.costMin : costMin // ignore: cast_nullable_to_non_nullable
as double,costMax: null == costMax ? _self.costMax : costMax // ignore: cast_nullable_to_non_nullable
as double,travelMinutes: null == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,breakdown: null == breakdown ? _self.breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}

}


/// Adds pattern-matching-related methods to [QuickPlan].
extension QuickPlanPatterns on QuickPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuickPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuickPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuickPlan value)  $default,){
final _that = this;
switch (_that) {
case _QuickPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuickPlan value)?  $default,){
final _that = this;
switch (_that) {
case _QuickPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime date,  double costMin,  double costMax,  int travelMinutes,  double score,  Map<String, double> breakdown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuickPlan() when $default != null:
return $default(_that.id,_that.title,_that.date,_that.costMin,_that.costMax,_that.travelMinutes,_that.score,_that.breakdown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime date,  double costMin,  double costMax,  int travelMinutes,  double score,  Map<String, double> breakdown)  $default,) {final _that = this;
switch (_that) {
case _QuickPlan():
return $default(_that.id,_that.title,_that.date,_that.costMin,_that.costMax,_that.travelMinutes,_that.score,_that.breakdown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime date,  double costMin,  double costMax,  int travelMinutes,  double score,  Map<String, double> breakdown)?  $default,) {final _that = this;
switch (_that) {
case _QuickPlan() when $default != null:
return $default(_that.id,_that.title,_that.date,_that.costMin,_that.costMax,_that.travelMinutes,_that.score,_that.breakdown);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuickPlan implements QuickPlan {
  const _QuickPlan({required this.id, required this.title, required this.date, required this.costMin, required this.costMax, required this.travelMinutes, required this.score, final  Map<String, double> breakdown = const {}}): _breakdown = breakdown;
  factory _QuickPlan.fromJson(Map<String, dynamic> json) => _$QuickPlanFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime date;
@override final  double costMin;
@override final  double costMax;
@override final  int travelMinutes;
@override final  double score;
 final  Map<String, double> _breakdown;
@override@JsonKey() Map<String, double> get breakdown {
  if (_breakdown is EqualUnmodifiableMapView) return _breakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_breakdown);
}


/// Create a copy of QuickPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuickPlanCopyWith<_QuickPlan> get copyWith => __$QuickPlanCopyWithImpl<_QuickPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuickPlanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuickPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.costMin, costMin) || other.costMin == costMin)&&(identical(other.costMax, costMax) || other.costMax == costMax)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other._breakdown, _breakdown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,date,costMin,costMax,travelMinutes,score,const DeepCollectionEquality().hash(_breakdown));

@override
String toString() {
  return 'QuickPlan(id: $id, title: $title, date: $date, costMin: $costMin, costMax: $costMax, travelMinutes: $travelMinutes, score: $score, breakdown: $breakdown)';
}


}

/// @nodoc
abstract mixin class _$QuickPlanCopyWith<$Res> implements $QuickPlanCopyWith<$Res> {
  factory _$QuickPlanCopyWith(_QuickPlan value, $Res Function(_QuickPlan) _then) = __$QuickPlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime date, double costMin, double costMax, int travelMinutes, double score, Map<String, double> breakdown
});




}
/// @nodoc
class __$QuickPlanCopyWithImpl<$Res>
    implements _$QuickPlanCopyWith<$Res> {
  __$QuickPlanCopyWithImpl(this._self, this._then);

  final _QuickPlan _self;
  final $Res Function(_QuickPlan) _then;

/// Create a copy of QuickPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? date = null,Object? costMin = null,Object? costMax = null,Object? travelMinutes = null,Object? score = null,Object? breakdown = null,}) {
  return _then(_QuickPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,costMin: null == costMin ? _self.costMin : costMin // ignore: cast_nullable_to_non_nullable
as double,costMax: null == costMax ? _self.costMax : costMax // ignore: cast_nullable_to_non_nullable
as double,travelMinutes: null == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,breakdown: null == breakdown ? _self._breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}


}


/// @nodoc
mixin _$WhatIfResult {

 String get title; List<Map<String, dynamic>> get options; Recommendation get recommendation;
/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhatIfResultCopyWith<WhatIfResult> get copyWith => _$WhatIfResultCopyWithImpl<WhatIfResult>(this as WhatIfResult, _$identity);

  /// Serializes this WhatIfResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhatIfResult&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.options, options)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,const DeepCollectionEquality().hash(options),recommendation);

@override
String toString() {
  return 'WhatIfResult(title: $title, options: $options, recommendation: $recommendation)';
}


}

/// @nodoc
abstract mixin class $WhatIfResultCopyWith<$Res>  {
  factory $WhatIfResultCopyWith(WhatIfResult value, $Res Function(WhatIfResult) _then) = _$WhatIfResultCopyWithImpl;
@useResult
$Res call({
 String title, List<Map<String, dynamic>> options, Recommendation recommendation
});


$RecommendationCopyWith<$Res> get recommendation;

}
/// @nodoc
class _$WhatIfResultCopyWithImpl<$Res>
    implements $WhatIfResultCopyWith<$Res> {
  _$WhatIfResultCopyWithImpl(this._self, this._then);

  final WhatIfResult _self;
  final $Res Function(WhatIfResult) _then;

/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? options = null,Object? recommendation = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,recommendation: null == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as Recommendation,
  ));
}
/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecommendationCopyWith<$Res> get recommendation {
  
  return $RecommendationCopyWith<$Res>(_self.recommendation, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhatIfResult].
extension WhatIfResultPatterns on WhatIfResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhatIfResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhatIfResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhatIfResult value)  $default,){
final _that = this;
switch (_that) {
case _WhatIfResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhatIfResult value)?  $default,){
final _that = this;
switch (_that) {
case _WhatIfResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  List<Map<String, dynamic>> options,  Recommendation recommendation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhatIfResult() when $default != null:
return $default(_that.title,_that.options,_that.recommendation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  List<Map<String, dynamic>> options,  Recommendation recommendation)  $default,) {final _that = this;
switch (_that) {
case _WhatIfResult():
return $default(_that.title,_that.options,_that.recommendation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  List<Map<String, dynamic>> options,  Recommendation recommendation)?  $default,) {final _that = this;
switch (_that) {
case _WhatIfResult() when $default != null:
return $default(_that.title,_that.options,_that.recommendation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WhatIfResult implements WhatIfResult {
  const _WhatIfResult({required this.title, final  List<Map<String, dynamic>> options = const [], required this.recommendation}): _options = options;
  factory _WhatIfResult.fromJson(Map<String, dynamic> json) => _$WhatIfResultFromJson(json);

@override final  String title;
 final  List<Map<String, dynamic>> _options;
@override@JsonKey() List<Map<String, dynamic>> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  Recommendation recommendation;

/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhatIfResultCopyWith<_WhatIfResult> get copyWith => __$WhatIfResultCopyWithImpl<_WhatIfResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WhatIfResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhatIfResult&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,const DeepCollectionEquality().hash(_options),recommendation);

@override
String toString() {
  return 'WhatIfResult(title: $title, options: $options, recommendation: $recommendation)';
}


}

/// @nodoc
abstract mixin class _$WhatIfResultCopyWith<$Res> implements $WhatIfResultCopyWith<$Res> {
  factory _$WhatIfResultCopyWith(_WhatIfResult value, $Res Function(_WhatIfResult) _then) = __$WhatIfResultCopyWithImpl;
@override @useResult
$Res call({
 String title, List<Map<String, dynamic>> options, Recommendation recommendation
});


@override $RecommendationCopyWith<$Res> get recommendation;

}
/// @nodoc
class __$WhatIfResultCopyWithImpl<$Res>
    implements _$WhatIfResultCopyWith<$Res> {
  __$WhatIfResultCopyWithImpl(this._self, this._then);

  final _WhatIfResult _self;
  final $Res Function(_WhatIfResult) _then;

/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? options = null,Object? recommendation = null,}) {
  return _then(_WhatIfResult(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,recommendation: null == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as Recommendation,
  ));
}

/// Create a copy of WhatIfResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecommendationCopyWith<$Res> get recommendation {
  
  return $RecommendationCopyWith<$Res>(_self.recommendation, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}
}


/// @nodoc
mixin _$ImportJob {

 String get id; String get status; List<Idea> get ideas; List<String> get availabilityHints; List<String> get preferences; List<String> get nonResponders; int get messageCount;
/// Create a copy of ImportJob
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportJobCopyWith<ImportJob> get copyWith => _$ImportJobCopyWithImpl<ImportJob>(this as ImportJob, _$identity);

  /// Serializes this ImportJob to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportJob&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.ideas, ideas)&&const DeepCollectionEquality().equals(other.availabilityHints, availabilityHints)&&const DeepCollectionEquality().equals(other.preferences, preferences)&&const DeepCollectionEquality().equals(other.nonResponders, nonResponders)&&(identical(other.messageCount, messageCount) || other.messageCount == messageCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(ideas),const DeepCollectionEquality().hash(availabilityHints),const DeepCollectionEquality().hash(preferences),const DeepCollectionEquality().hash(nonResponders),messageCount);

@override
String toString() {
  return 'ImportJob(id: $id, status: $status, ideas: $ideas, availabilityHints: $availabilityHints, preferences: $preferences, nonResponders: $nonResponders, messageCount: $messageCount)';
}


}

/// @nodoc
abstract mixin class $ImportJobCopyWith<$Res>  {
  factory $ImportJobCopyWith(ImportJob value, $Res Function(ImportJob) _then) = _$ImportJobCopyWithImpl;
@useResult
$Res call({
 String id, String status, List<Idea> ideas, List<String> availabilityHints, List<String> preferences, List<String> nonResponders, int messageCount
});




}
/// @nodoc
class _$ImportJobCopyWithImpl<$Res>
    implements $ImportJobCopyWith<$Res> {
  _$ImportJobCopyWithImpl(this._self, this._then);

  final ImportJob _self;
  final $Res Function(ImportJob) _then;

/// Create a copy of ImportJob
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? ideas = null,Object? availabilityHints = null,Object? preferences = null,Object? nonResponders = null,Object? messageCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ideas: null == ideas ? _self.ideas : ideas // ignore: cast_nullable_to_non_nullable
as List<Idea>,availabilityHints: null == availabilityHints ? _self.availabilityHints : availabilityHints // ignore: cast_nullable_to_non_nullable
as List<String>,preferences: null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as List<String>,nonResponders: null == nonResponders ? _self.nonResponders : nonResponders // ignore: cast_nullable_to_non_nullable
as List<String>,messageCount: null == messageCount ? _self.messageCount : messageCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportJob].
extension ImportJobPatterns on ImportJob {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportJob value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportJob() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportJob value)  $default,){
final _that = this;
switch (_that) {
case _ImportJob():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportJob value)?  $default,){
final _that = this;
switch (_that) {
case _ImportJob() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status,  List<Idea> ideas,  List<String> availabilityHints,  List<String> preferences,  List<String> nonResponders,  int messageCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportJob() when $default != null:
return $default(_that.id,_that.status,_that.ideas,_that.availabilityHints,_that.preferences,_that.nonResponders,_that.messageCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status,  List<Idea> ideas,  List<String> availabilityHints,  List<String> preferences,  List<String> nonResponders,  int messageCount)  $default,) {final _that = this;
switch (_that) {
case _ImportJob():
return $default(_that.id,_that.status,_that.ideas,_that.availabilityHints,_that.preferences,_that.nonResponders,_that.messageCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status,  List<Idea> ideas,  List<String> availabilityHints,  List<String> preferences,  List<String> nonResponders,  int messageCount)?  $default,) {final _that = this;
switch (_that) {
case _ImportJob() when $default != null:
return $default(_that.id,_that.status,_that.ideas,_that.availabilityHints,_that.preferences,_that.nonResponders,_that.messageCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImportJob implements ImportJob {
  const _ImportJob({required this.id, this.status = 'ready', final  List<Idea> ideas = const [], final  List<String> availabilityHints = const [], final  List<String> preferences = const [], final  List<String> nonResponders = const [], this.messageCount = 0}): _ideas = ideas,_availabilityHints = availabilityHints,_preferences = preferences,_nonResponders = nonResponders;
  factory _ImportJob.fromJson(Map<String, dynamic> json) => _$ImportJobFromJson(json);

@override final  String id;
@override@JsonKey() final  String status;
 final  List<Idea> _ideas;
@override@JsonKey() List<Idea> get ideas {
  if (_ideas is EqualUnmodifiableListView) return _ideas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ideas);
}

 final  List<String> _availabilityHints;
@override@JsonKey() List<String> get availabilityHints {
  if (_availabilityHints is EqualUnmodifiableListView) return _availabilityHints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availabilityHints);
}

 final  List<String> _preferences;
@override@JsonKey() List<String> get preferences {
  if (_preferences is EqualUnmodifiableListView) return _preferences;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_preferences);
}

 final  List<String> _nonResponders;
@override@JsonKey() List<String> get nonResponders {
  if (_nonResponders is EqualUnmodifiableListView) return _nonResponders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nonResponders);
}

@override@JsonKey() final  int messageCount;

/// Create a copy of ImportJob
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportJobCopyWith<_ImportJob> get copyWith => __$ImportJobCopyWithImpl<_ImportJob>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImportJobToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportJob&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._ideas, _ideas)&&const DeepCollectionEquality().equals(other._availabilityHints, _availabilityHints)&&const DeepCollectionEquality().equals(other._preferences, _preferences)&&const DeepCollectionEquality().equals(other._nonResponders, _nonResponders)&&(identical(other.messageCount, messageCount) || other.messageCount == messageCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(_ideas),const DeepCollectionEquality().hash(_availabilityHints),const DeepCollectionEquality().hash(_preferences),const DeepCollectionEquality().hash(_nonResponders),messageCount);

@override
String toString() {
  return 'ImportJob(id: $id, status: $status, ideas: $ideas, availabilityHints: $availabilityHints, preferences: $preferences, nonResponders: $nonResponders, messageCount: $messageCount)';
}


}

/// @nodoc
abstract mixin class _$ImportJobCopyWith<$Res> implements $ImportJobCopyWith<$Res> {
  factory _$ImportJobCopyWith(_ImportJob value, $Res Function(_ImportJob) _then) = __$ImportJobCopyWithImpl;
@override @useResult
$Res call({
 String id, String status, List<Idea> ideas, List<String> availabilityHints, List<String> preferences, List<String> nonResponders, int messageCount
});




}
/// @nodoc
class __$ImportJobCopyWithImpl<$Res>
    implements _$ImportJobCopyWith<$Res> {
  __$ImportJobCopyWithImpl(this._self, this._then);

  final _ImportJob _self;
  final $Res Function(_ImportJob) _then;

/// Create a copy of ImportJob
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? ideas = null,Object? availabilityHints = null,Object? preferences = null,Object? nonResponders = null,Object? messageCount = null,}) {
  return _then(_ImportJob(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ideas: null == ideas ? _self._ideas : ideas // ignore: cast_nullable_to_non_nullable
as List<Idea>,availabilityHints: null == availabilityHints ? _self._availabilityHints : availabilityHints // ignore: cast_nullable_to_non_nullable
as List<String>,preferences: null == preferences ? _self._preferences : preferences // ignore: cast_nullable_to_non_nullable
as List<String>,nonResponders: null == nonResponders ? _self._nonResponders : nonResponders // ignore: cast_nullable_to_non_nullable
as List<String>,messageCount: null == messageCount ? _self.messageCount : messageCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
