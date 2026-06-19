class SaveTripModel {
  final int departureCity;
  final int arrivalCity;
  final String departureDateTime;
  final String arrivalDateTime;
  final double price;
  final String seatCount;

  SaveTripModel({
    required this.departureCity,
    required this.arrivalCity,
    required this.departureDateTime,
    required this.arrivalDateTime,
    required this.price,
    required this.seatCount
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'departureCity': departureCity,
      'arrivalCity': arrivalCity,
      'departureDateTime': departureDateTime,
      'arrivalDateTime': arrivalDateTime,
      'price': price,
      'seatCount': seatCount
    };
  }

  // JSON'dan obje oluştur
  factory SaveTripModel.fromJson(Map<String, dynamic> json) {
    return SaveTripModel(
        departureCity: json['departureCity'],
        arrivalCity: json['arrivalCity'],
        departureDateTime: json['departureDateTime'],
        arrivalDateTime: json['arrivalDateTime'],
        price: json['price'],
        seatCount: json['seatCount']
    );
  }
}