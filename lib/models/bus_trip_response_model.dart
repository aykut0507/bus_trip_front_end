class BusTripResponseModel {
  final int id;
  final int departureCity;
  final int arrivalCity;
  final String departureDateTime;
  final String arrivalDateTime;
  final double price;
  final int seatCount;
  final String arrivalBusStationName;
  final String departureBusStationName;

  BusTripResponseModel({
    required this.id,
    required this.departureCity,
    required this.arrivalCity,
    required this.departureDateTime,
    required this.arrivalDateTime,
    required this.price,
    required this.seatCount,
    required this.arrivalBusStationName,
    required this.departureBusStationName
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departureCity': departureCity,
      'arrivalCity': arrivalCity,
      'departureDateTime': departureDateTime,
      'arrivalDateTime': arrivalDateTime,
      'price': price,
      'seatCount': seatCount,
      'arrivalBusStationName': arrivalBusStationName,
      'departureBusStationName': departureBusStationName
    };
  }

  // JSON'dan obje oluştur
  factory BusTripResponseModel.fromJson(Map<String, dynamic> json) {
    return BusTripResponseModel(
        id: json['id'],
        departureCity: json['departureBusStationId'],
        arrivalCity: json['arrivalBusStationId'],
        departureDateTime: json['departureDate'],
        arrivalDateTime: json['arrivalDate'],
        price: json['price'],
        seatCount: json['availableSeatCount'],
        arrivalBusStationName: json['arrivalBusStationName'],
        departureBusStationName: json['departureBusStationName']
    );
  }
}