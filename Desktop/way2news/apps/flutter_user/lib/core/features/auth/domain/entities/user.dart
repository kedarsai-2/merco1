import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String name,
    @Default([]) List<String> interests,
    @Default([]) List<String> preferredLanguages,
    String? district,
    String? state,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _User;
}
