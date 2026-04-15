class MarketPrice {
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String variety;
  final double modalPrice;
  final String arrivalDate;
  final String weightUnit; // "kg" or "quintal"

  MarketPrice({
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    required this.variety,
    required this.modalPrice,
    required this.arrivalDate,

    // ADD THIS
    required this.weightUnit,
  });

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    return MarketPrice(
      state: json['state'] ?? "",
      district: json['district'] ?? "",
      market: json['market'] ?? "",
      commodity: json['commodity'] ?? "",
      variety: json['variety'] ?? "",
      modalPrice: double.tryParse(json['modal_price']?.toString() ?? "0") ?? 0,
      weightUnit: json['weight_unit'] ?? "quintal",
      arrivalDate: json['arrival_date'] ?? "",
    );
  }
}
