import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'package:maintenance_pro/domain/entities/auth_entity.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginResponseModel {
  final String token;
  final UserModel user;

  LoginResponseModel({
    required this.token,
    required this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseModelToJson(this);

  AuthEntity toEntity() {
    return AuthEntity(
      token: token,
      user: user.toEntity(),
    );
  }
}
