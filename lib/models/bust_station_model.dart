class BustStationModel {
  final int id;
  final String name;
  final double longtitude;
  final double latitude;

  BustStationModel({
    required this.id,
    required this.name,
    required this.longtitude,
    required this.latitude,
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'longtitude': longtitude,
      'latitude': latitude
    };
  }

  // JSON'dan obje oluştur
  factory BustStationModel.fromJson(Map<String, dynamic> json) {
    return BustStationModel(
      id: json['id'],
      name: json['name'],
      longtitude: json['longtitude'],
      latitude: json['latitude'],
    );
  }
}