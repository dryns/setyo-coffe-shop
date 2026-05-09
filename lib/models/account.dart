class Account {
  final String username;
  final String email;
  final String password;
  final String? imagePath;

  const Account({
    required this.username,
    required this.email,
    required this.password,
    this.imagePath,
  });

  Account copyWith({
    String? username,
    String? email,
    String? password,
    String? imagePath,
  }) {
    return Account(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      username: json['username'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      imagePath: json['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'imagePath': imagePath,
    };
  }
}
