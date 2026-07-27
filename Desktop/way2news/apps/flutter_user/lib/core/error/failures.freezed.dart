// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Failure {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FailureCopyWith<$Res> {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) then) =
      _$FailureCopyWithImpl<$Res, Failure>;
}

/// @nodoc
class _$FailureCopyWithImpl<$Res, $Val extends Failure>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$ServerFailureImplCopyWith<$Res> {
  factory _$$ServerFailureImplCopyWith(
          _$ServerFailureImpl value, $Res Function(_$ServerFailureImpl) then) =
      __$$ServerFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message, String? code});
}

/// @nodoc
class __$$ServerFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ServerFailureImpl>
    implements _$$ServerFailureImplCopyWith<$Res> {
  __$$ServerFailureImplCopyWithImpl(
      _$ServerFailureImpl _value, $Res Function(_$ServerFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
    Object? code = freezed,
  }) {
    return _then(_$ServerFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
      code: freezed == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ServerFailureImpl implements ServerFailure {
  const _$ServerFailureImpl({this.message, this.code});

  @override
  final String? message;
  @override
  final String? code;

  @override
  String toString() {
    return 'Failure.server(message: $message, code: $code)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.code, code) || other.code == code));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, code);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerFailureImplCopyWith<_$ServerFailureImpl> get copyWith =>
      __$$ServerFailureImplCopyWithImpl<_$ServerFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return server(message, code);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return server?.call(message, code);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(message, code);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return server(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return server?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(this);
    }
    return orElse();
  }
}

abstract class ServerFailure implements Failure {
  const factory ServerFailure({final String? message, final String? code}) =
      _$ServerFailureImpl;

  String? get message;
  String? get code;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServerFailureImplCopyWith<_$ServerFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NetworkFailureImplCopyWith<$Res> {
  factory _$$NetworkFailureImplCopyWith(_$NetworkFailureImpl value,
          $Res Function(_$NetworkFailureImpl) then) =
      __$$NetworkFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$NetworkFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$NetworkFailureImpl>
    implements _$$NetworkFailureImplCopyWith<$Res> {
  __$$NetworkFailureImplCopyWithImpl(
      _$NetworkFailureImpl _value, $Res Function(_$NetworkFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$NetworkFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$NetworkFailureImpl implements NetworkFailure {
  const _$NetworkFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.network(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetworkFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NetworkFailureImplCopyWith<_$NetworkFailureImpl> get copyWith =>
      __$$NetworkFailureImplCopyWithImpl<_$NetworkFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return network(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return network?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return network(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return network?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(this);
    }
    return orElse();
  }
}

abstract class NetworkFailure implements Failure {
  const factory NetworkFailure({final String? message}) = _$NetworkFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NetworkFailureImplCopyWith<_$NetworkFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UnauthorizedFailureImplCopyWith<$Res> {
  factory _$$UnauthorizedFailureImplCopyWith(_$UnauthorizedFailureImpl value,
          $Res Function(_$UnauthorizedFailureImpl) then) =
      __$$UnauthorizedFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$UnauthorizedFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$UnauthorizedFailureImpl>
    implements _$$UnauthorizedFailureImplCopyWith<$Res> {
  __$$UnauthorizedFailureImplCopyWithImpl(_$UnauthorizedFailureImpl _value,
      $Res Function(_$UnauthorizedFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$UnauthorizedFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$UnauthorizedFailureImpl implements UnauthorizedFailure {
  const _$UnauthorizedFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.unauthorized(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnauthorizedFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UnauthorizedFailureImplCopyWith<_$UnauthorizedFailureImpl> get copyWith =>
      __$$UnauthorizedFailureImplCopyWithImpl<_$UnauthorizedFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return unauthorized(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return unauthorized?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return unauthorized(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return unauthorized?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized(this);
    }
    return orElse();
  }
}

abstract class UnauthorizedFailure implements Failure {
  const factory UnauthorizedFailure({final String? message}) =
      _$UnauthorizedFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UnauthorizedFailureImplCopyWith<_$UnauthorizedFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ForbiddenFailureImplCopyWith<$Res> {
  factory _$$ForbiddenFailureImplCopyWith(_$ForbiddenFailureImpl value,
          $Res Function(_$ForbiddenFailureImpl) then) =
      __$$ForbiddenFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$ForbiddenFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ForbiddenFailureImpl>
    implements _$$ForbiddenFailureImplCopyWith<$Res> {
  __$$ForbiddenFailureImplCopyWithImpl(_$ForbiddenFailureImpl _value,
      $Res Function(_$ForbiddenFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$ForbiddenFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ForbiddenFailureImpl implements ForbiddenFailure {
  const _$ForbiddenFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.forbidden(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ForbiddenFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ForbiddenFailureImplCopyWith<_$ForbiddenFailureImpl> get copyWith =>
      __$$ForbiddenFailureImplCopyWithImpl<_$ForbiddenFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return forbidden(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return forbidden?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (forbidden != null) {
      return forbidden(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return forbidden(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return forbidden?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (forbidden != null) {
      return forbidden(this);
    }
    return orElse();
  }
}

abstract class ForbiddenFailure implements Failure {
  const factory ForbiddenFailure({final String? message}) =
      _$ForbiddenFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ForbiddenFailureImplCopyWith<_$ForbiddenFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotFoundFailureImplCopyWith<$Res> {
  factory _$$NotFoundFailureImplCopyWith(_$NotFoundFailureImpl value,
          $Res Function(_$NotFoundFailureImpl) then) =
      __$$NotFoundFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$NotFoundFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$NotFoundFailureImpl>
    implements _$$NotFoundFailureImplCopyWith<$Res> {
  __$$NotFoundFailureImplCopyWithImpl(
      _$NotFoundFailureImpl _value, $Res Function(_$NotFoundFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$NotFoundFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$NotFoundFailureImpl implements NotFoundFailure {
  const _$NotFoundFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.notFound(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotFoundFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotFoundFailureImplCopyWith<_$NotFoundFailureImpl> get copyWith =>
      __$$NotFoundFailureImplCopyWithImpl<_$NotFoundFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return notFound(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return notFound?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (notFound != null) {
      return notFound(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return notFound(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return notFound?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (notFound != null) {
      return notFound(this);
    }
    return orElse();
  }
}

abstract class NotFoundFailure implements Failure {
  const factory NotFoundFailure({final String? message}) =
      _$NotFoundFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotFoundFailureImplCopyWith<_$NotFoundFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ValidationFailureImplCopyWith<$Res> {
  factory _$$ValidationFailureImplCopyWith(_$ValidationFailureImpl value,
          $Res Function(_$ValidationFailureImpl) then) =
      __$$ValidationFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message, String? field});
}

/// @nodoc
class __$$ValidationFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ValidationFailureImpl>
    implements _$$ValidationFailureImplCopyWith<$Res> {
  __$$ValidationFailureImplCopyWithImpl(_$ValidationFailureImpl _value,
      $Res Function(_$ValidationFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
    Object? field = freezed,
  }) {
    return _then(_$ValidationFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
      field: freezed == field
          ? _value.field
          : field // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ValidationFailureImpl implements ValidationFailure {
  const _$ValidationFailureImpl({this.message, this.field});

  @override
  final String? message;
  @override
  final String? field;

  @override
  String toString() {
    return 'Failure.validation(message: $message, field: $field)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.field, field) || other.field == field));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, field);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationFailureImplCopyWith<_$ValidationFailureImpl> get copyWith =>
      __$$ValidationFailureImplCopyWithImpl<_$ValidationFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return validation(message, field);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return validation?.call(message, field);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(message, field);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return validation(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return validation?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(this);
    }
    return orElse();
  }
}

abstract class ValidationFailure implements Failure {
  const factory ValidationFailure(
      {final String? message, final String? field}) = _$ValidationFailureImpl;

  String? get message;
  String? get field;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ValidationFailureImplCopyWith<_$ValidationFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ConflictFailureImplCopyWith<$Res> {
  factory _$$ConflictFailureImplCopyWith(_$ConflictFailureImpl value,
          $Res Function(_$ConflictFailureImpl) then) =
      __$$ConflictFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$ConflictFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ConflictFailureImpl>
    implements _$$ConflictFailureImplCopyWith<$Res> {
  __$$ConflictFailureImplCopyWithImpl(
      _$ConflictFailureImpl _value, $Res Function(_$ConflictFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$ConflictFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ConflictFailureImpl implements ConflictFailure {
  const _$ConflictFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.conflict(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConflictFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConflictFailureImplCopyWith<_$ConflictFailureImpl> get copyWith =>
      __$$ConflictFailureImplCopyWithImpl<_$ConflictFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return conflict(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return conflict?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (conflict != null) {
      return conflict(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return conflict(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return conflict?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (conflict != null) {
      return conflict(this);
    }
    return orElse();
  }
}

abstract class ConflictFailure implements Failure {
  const factory ConflictFailure({final String? message}) =
      _$ConflictFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConflictFailureImplCopyWith<_$ConflictFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RateLimitFailureImplCopyWith<$Res> {
  factory _$$RateLimitFailureImplCopyWith(_$RateLimitFailureImpl value,
          $Res Function(_$RateLimitFailureImpl) then) =
      __$$RateLimitFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$RateLimitFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$RateLimitFailureImpl>
    implements _$$RateLimitFailureImplCopyWith<$Res> {
  __$$RateLimitFailureImplCopyWithImpl(_$RateLimitFailureImpl _value,
      $Res Function(_$RateLimitFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$RateLimitFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$RateLimitFailureImpl implements RateLimitFailure {
  const _$RateLimitFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.rateLimit(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RateLimitFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RateLimitFailureImplCopyWith<_$RateLimitFailureImpl> get copyWith =>
      __$$RateLimitFailureImplCopyWithImpl<_$RateLimitFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return rateLimit(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return rateLimit?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (rateLimit != null) {
      return rateLimit(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return rateLimit(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return rateLimit?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (rateLimit != null) {
      return rateLimit(this);
    }
    return orElse();
  }
}

abstract class RateLimitFailure implements Failure {
  const factory RateLimitFailure({final String? message}) =
      _$RateLimitFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RateLimitFailureImplCopyWith<_$RateLimitFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$CacheFailureImplCopyWith<$Res> {
  factory _$$CacheFailureImplCopyWith(
          _$CacheFailureImpl value, $Res Function(_$CacheFailureImpl) then) =
      __$$CacheFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$CacheFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$CacheFailureImpl>
    implements _$$CacheFailureImplCopyWith<$Res> {
  __$$CacheFailureImplCopyWithImpl(
      _$CacheFailureImpl _value, $Res Function(_$CacheFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$CacheFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$CacheFailureImpl implements CacheFailure {
  const _$CacheFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.cache(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CacheFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CacheFailureImplCopyWith<_$CacheFailureImpl> get copyWith =>
      __$$CacheFailureImplCopyWithImpl<_$CacheFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return cache(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return cache?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (cache != null) {
      return cache(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return cache(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return cache?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (cache != null) {
      return cache(this);
    }
    return orElse();
  }
}

abstract class CacheFailure implements Failure {
  const factory CacheFailure({final String? message}) = _$CacheFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CacheFailureImplCopyWith<_$CacheFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MfaRequiredFailureImplCopyWith<$Res> {
  factory _$$MfaRequiredFailureImplCopyWith(_$MfaRequiredFailureImpl value,
          $Res Function(_$MfaRequiredFailureImpl) then) =
      __$$MfaRequiredFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String mfaToken, List<String> methods});
}

/// @nodoc
class __$$MfaRequiredFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$MfaRequiredFailureImpl>
    implements _$$MfaRequiredFailureImplCopyWith<$Res> {
  __$$MfaRequiredFailureImplCopyWithImpl(_$MfaRequiredFailureImpl _value,
      $Res Function(_$MfaRequiredFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mfaToken = null,
    Object? methods = null,
  }) {
    return _then(_$MfaRequiredFailureImpl(
      mfaToken: null == mfaToken
          ? _value.mfaToken
          : mfaToken // ignore: cast_nullable_to_non_nullable
              as String,
      methods: null == methods
          ? _value._methods
          : methods // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class _$MfaRequiredFailureImpl implements MfaRequiredFailure {
  const _$MfaRequiredFailureImpl(
      {required this.mfaToken, required final List<String> methods})
      : _methods = methods;

  @override
  final String mfaToken;
  final List<String> _methods;
  @override
  List<String> get methods {
    if (_methods is EqualUnmodifiableListView) return _methods;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_methods);
  }

  @override
  String toString() {
    return 'Failure.mfaRequired(mfaToken: $mfaToken, methods: $methods)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MfaRequiredFailureImpl &&
            (identical(other.mfaToken, mfaToken) ||
                other.mfaToken == mfaToken) &&
            const DeepCollectionEquality().equals(other._methods, _methods));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, mfaToken, const DeepCollectionEquality().hash(_methods));

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MfaRequiredFailureImplCopyWith<_$MfaRequiredFailureImpl> get copyWith =>
      __$$MfaRequiredFailureImplCopyWithImpl<_$MfaRequiredFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return mfaRequired(mfaToken, methods);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return mfaRequired?.call(mfaToken, methods);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (mfaRequired != null) {
      return mfaRequired(mfaToken, methods);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return mfaRequired(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return mfaRequired?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (mfaRequired != null) {
      return mfaRequired(this);
    }
    return orElse();
  }
}

abstract class MfaRequiredFailure implements Failure {
  const factory MfaRequiredFailure(
      {required final String mfaToken,
      required final List<String> methods}) = _$MfaRequiredFailureImpl;

  String get mfaToken;
  List<String> get methods;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MfaRequiredFailureImplCopyWith<_$MfaRequiredFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RefreshTokenExpiredFailureImplCopyWith<$Res> {
  factory _$$RefreshTokenExpiredFailureImplCopyWith(
          _$RefreshTokenExpiredFailureImpl value,
          $Res Function(_$RefreshTokenExpiredFailureImpl) then) =
      __$$RefreshTokenExpiredFailureImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$RefreshTokenExpiredFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$RefreshTokenExpiredFailureImpl>
    implements _$$RefreshTokenExpiredFailureImplCopyWith<$Res> {
  __$$RefreshTokenExpiredFailureImplCopyWithImpl(
      _$RefreshTokenExpiredFailureImpl _value,
      $Res Function(_$RefreshTokenExpiredFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$RefreshTokenExpiredFailureImpl implements RefreshTokenExpiredFailure {
  const _$RefreshTokenExpiredFailureImpl();

  @override
  String toString() {
    return 'Failure.refreshTokenExpired()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RefreshTokenExpiredFailureImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return refreshTokenExpired();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return refreshTokenExpired?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (refreshTokenExpired != null) {
      return refreshTokenExpired();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return refreshTokenExpired(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return refreshTokenExpired?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (refreshTokenExpired != null) {
      return refreshTokenExpired(this);
    }
    return orElse();
  }
}

abstract class RefreshTokenExpiredFailure implements Failure {
  const factory RefreshTokenExpiredFailure() = _$RefreshTokenExpiredFailureImpl;
}

/// @nodoc
abstract class _$$UnknownFailureImplCopyWith<$Res> {
  factory _$$UnknownFailureImplCopyWith(_$UnknownFailureImpl value,
          $Res Function(_$UnknownFailureImpl) then) =
      __$$UnknownFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$UnknownFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$UnknownFailureImpl>
    implements _$$UnknownFailureImplCopyWith<$Res> {
  __$$UnknownFailureImplCopyWithImpl(
      _$UnknownFailureImpl _value, $Res Function(_$UnknownFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$UnknownFailureImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$UnknownFailureImpl implements UnknownFailure {
  const _$UnknownFailureImpl({this.message});

  @override
  final String? message;

  @override
  String toString() {
    return 'Failure.unknown(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnknownFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UnknownFailureImplCopyWith<_$UnknownFailureImpl> get copyWith =>
      __$$UnknownFailureImplCopyWithImpl<_$UnknownFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message, String? code) server,
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message) forbidden,
    required TResult Function(String? message) notFound,
    required TResult Function(String? message, String? field) validation,
    required TResult Function(String? message) conflict,
    required TResult Function(String? message) rateLimit,
    required TResult Function(String? message) cache,
    required TResult Function(String mfaToken, List<String> methods)
        mfaRequired,
    required TResult Function() refreshTokenExpired,
    required TResult Function(String? message) unknown,
  }) {
    return unknown(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message, String? code)? server,
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message)? forbidden,
    TResult? Function(String? message)? notFound,
    TResult? Function(String? message, String? field)? validation,
    TResult? Function(String? message)? conflict,
    TResult? Function(String? message)? rateLimit,
    TResult? Function(String? message)? cache,
    TResult? Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult? Function()? refreshTokenExpired,
    TResult? Function(String? message)? unknown,
  }) {
    return unknown?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message, String? code)? server,
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message)? forbidden,
    TResult Function(String? message)? notFound,
    TResult Function(String? message, String? field)? validation,
    TResult Function(String? message)? conflict,
    TResult Function(String? message)? rateLimit,
    TResult Function(String? message)? cache,
    TResult Function(String mfaToken, List<String> methods)? mfaRequired,
    TResult Function()? refreshTokenExpired,
    TResult Function(String? message)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerFailure value) server,
    required TResult Function(NetworkFailure value) network,
    required TResult Function(UnauthorizedFailure value) unauthorized,
    required TResult Function(ForbiddenFailure value) forbidden,
    required TResult Function(NotFoundFailure value) notFound,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(ConflictFailure value) conflict,
    required TResult Function(RateLimitFailure value) rateLimit,
    required TResult Function(CacheFailure value) cache,
    required TResult Function(MfaRequiredFailure value) mfaRequired,
    required TResult Function(RefreshTokenExpiredFailure value)
        refreshTokenExpired,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return unknown(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerFailure value)? server,
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(UnauthorizedFailure value)? unauthorized,
    TResult? Function(ForbiddenFailure value)? forbidden,
    TResult? Function(NotFoundFailure value)? notFound,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(ConflictFailure value)? conflict,
    TResult? Function(RateLimitFailure value)? rateLimit,
    TResult? Function(CacheFailure value)? cache,
    TResult? Function(MfaRequiredFailure value)? mfaRequired,
    TResult? Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return unknown?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerFailure value)? server,
    TResult Function(NetworkFailure value)? network,
    TResult Function(UnauthorizedFailure value)? unauthorized,
    TResult Function(ForbiddenFailure value)? forbidden,
    TResult Function(NotFoundFailure value)? notFound,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(ConflictFailure value)? conflict,
    TResult Function(RateLimitFailure value)? rateLimit,
    TResult Function(CacheFailure value)? cache,
    TResult Function(MfaRequiredFailure value)? mfaRequired,
    TResult Function(RefreshTokenExpiredFailure value)? refreshTokenExpired,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(this);
    }
    return orElse();
  }
}

abstract class UnknownFailure implements Failure {
  const factory UnknownFailure({final String? message}) = _$UnknownFailureImpl;

  String? get message;

  /// Create a copy of Failure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UnknownFailureImplCopyWith<_$UnknownFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
