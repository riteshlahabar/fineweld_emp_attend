class User {
  final String token;
  final String employeeName;

  User({
    required this.token,
    required this.employeeName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      token: json['token'],
      employeeName: json['user']['employee_name'] ?? '',
    );
  }
}
