class UserName {
  final String firstname;
  final String lastname;

  UserName({required this.firstname, required this.lastname});

  factory UserName.fromJson(Map<String, dynamic> json) {
    return UserName(
      firstname: json['firstname'] as String? ?? '',
      lastname: json['lastname'] as String? ?? '',
    );
  }

  String get full => '$firstname $lastname'.trim();
}

class User {
  final int id;
  final String email;
  final String username;
  final UserName name;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      name: UserName.fromJson(json['name'] as Map<String, dynamic>? ?? const {}),
    );
  }
}
