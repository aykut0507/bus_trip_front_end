class UserTypeModel {
  final int userTypeId;
  final String userTypeName;

  UserTypeModel({
    required this.userTypeId,
    required this.userTypeName,
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'userTypeId': userTypeId,
      'userTypeName': userTypeName,
    };
  }

  // JSON'dan obje oluştur
  factory UserTypeModel.fromJson(Map<String, dynamic> json) {
    return UserTypeModel(
      userTypeId: json['userTypeId'],
      userTypeName: json['userTypeName'],
    );
  }
}