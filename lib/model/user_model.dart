class UserModel {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  factory UserModel.fromMap(Map<String, Object?> map) => UserModel(
    id: map['id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password_hash': passwordHash,
  };
}
