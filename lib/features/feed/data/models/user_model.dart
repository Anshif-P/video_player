import '../../domain/entities/user.dart' as domain;

class UserModel extends domain.User {
  UserModel({required super.id, required super.name, super.avatarUrl});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? 0) as int,
      name: (json['name'] ?? json['username'] ?? '').toString(),
      avatarUrl: (json['avatar'] ?? json['profile'] ?? json['photo'] ?? json['image'])?.toString(),
    );
  }
}

