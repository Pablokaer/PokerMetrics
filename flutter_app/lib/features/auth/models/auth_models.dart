class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserModel user;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken:  json['accessToken']  as String,
    refreshToken: json['refreshToken'] as String,
    tokenType:    json['tokenType']    as String,
    expiresIn:    json['expiresIn']    as int,
    user:         UserModel.fromJson(json['user'] as Map<String, dynamic>),
  );
}

class UserModel {
  final String id;
  final String name;
  final String email;

  const UserModel({required this.id, required this.name, required this.email});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:    json['id']    as String,
    name:  json['name']  as String? ?? '',
    email: json['email'] as String,
  );
}
