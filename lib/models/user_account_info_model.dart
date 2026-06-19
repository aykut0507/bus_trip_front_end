class UserAccountInfoModel {
  final String email;
  final int userType;

  UserAccountInfoModel({
    required this.email,
    required this.userType,
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'userType': userType,
    };
  }

  // JSON'dan obje oluştur
  factory UserAccountInfoModel.fromJson(Map<String, dynamic> json) {
    return UserAccountInfoModel(
      email: json['email'],
      userType: json['userType'],
    );
  }
}