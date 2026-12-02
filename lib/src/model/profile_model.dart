class ProfileModel {
  final String username;
  final String email;
  final String password;

  const ProfileModel({
    required this.username,
    required this.email,
    required this.password,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        username: json['username'] as String,
        email: json['email'] as String,
        password: json['password'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': 1,
        'username': username,
        'email': email,
        'password': password,
      };
}
