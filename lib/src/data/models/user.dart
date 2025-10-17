class UserModel {
  final int id;
  final String name;
  final String? avatarUrl;

  UserModel({required this.id, required this.name, this.avatarUrl});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? 0) as int,
      name: (json['name'] ?? json['username'] ?? '').toString(),
      avatarUrl: (json['avatar'] ?? json['profile'] ?? json['photo'] ?? json['image'])?.toString(),
    );
  }
}
