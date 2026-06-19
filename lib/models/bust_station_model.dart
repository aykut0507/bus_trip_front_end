class BustStationModel {
  final int id;
  final String name;

  BustStationModel({
    required this.id,
    required this.name,
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  // JSON'dan obje oluştur
  factory BustStationModel.fromJson(Map<String, dynamic> json) {
    return BustStationModel(
      id: json['id'],
      name: json['name'],
    );
  }
}