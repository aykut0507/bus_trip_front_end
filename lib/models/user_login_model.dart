class UserLoginModel {
  final String email;
  final String password;

  UserLoginModel({
    required this.email,
    required this.password,
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  // JSON'dan obje oluştur
  factory UserLoginModel.fromJson(Map<String, dynamic> json) {
    return UserLoginModel(
      email: json['email'],
      password: json['password'],
    );
  }
}