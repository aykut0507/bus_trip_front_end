class TicketResponseModel {
  final int id;
  final String arrivalBusStationName;
  final String departureBusStationName;
  final String departureDateTime;
  final String arrivalDateTime;
  final double price;

  TicketResponseModel({
    required this.id,
    required this.arrivalBusStationName,
    required this.departureBusStationName,
    required this.departureDateTime,
    required this.arrivalDateTime,
    required this.price
  });

  // Objeyi JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'arrivalBusStationName': arrivalBusStationName,
      'departureBusStationName': departureBusStationName,
      'departureDateTime': departureDateTime,
      'arrivalDateTime': arrivalDateTime,
      'price': price
    };
  }

  // JSON'dan obje oluştur
  factory TicketResponseModel.fromJson(Map<String, dynamic> json) {
    return TicketResponseModel(
      id: json['id'],
      arrivalBusStationName: json['arrivalBusStationName'],
      departureBusStationName: json['departureBusStationName'],
      departureDateTime: json['departureDate'],
      arrivalDateTime: json['arrivalDate'],
      price: json['price']
    );
  }
}