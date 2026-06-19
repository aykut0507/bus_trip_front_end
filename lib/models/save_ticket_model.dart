class SaveTicketModel {
  final int tripId;

  SaveTicketModel({
    required this.tripId
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId
    };
  }

  // JSON'dan obje oluştur
  factory SaveTicketModel.fromJson(Map<String, dynamic> json) {
    return SaveTicketModel(
        tripId: json['tripId']
    );
  }
}