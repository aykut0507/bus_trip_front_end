class UserRegisterModel {
  final String email;
  final String password;
  final int userType;

  UserRegisterModel({
    required this.email,
    required this.password,
    required this.userType
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'userType': userType
    };
  }

  // JSON'dan obje oluştur
  factory UserRegisterModel.fromJson(Map<String, dynamic> json) {
    return UserRegisterModel(
      email: json['email'],
      password: json['password'],
      userType: json['userType']
    );
  }
}