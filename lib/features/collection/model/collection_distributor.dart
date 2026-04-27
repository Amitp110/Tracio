class CollectionDistributor {
  final String? id;
  final String? ledgerId;
  final String name;
  final double outstandingAmount;
  final String? balanceType;
  final String? cityName;
  final String? villageName;
  final String? contactNo;

  const CollectionDistributor({
    this.id,
    this.ledgerId,
    required this.name,
    required this.outstandingAmount,
    this.balanceType,
    this.cityName,
    this.villageName,
    this.contactNo,
  });

  String get addressLabel {
    final parts = <String>[];
    final city = cityName?.trim();
    final village = villageName?.trim();
    if (city != null && city.isNotEmpty) parts.add(city);
    if (village != null && village.isNotEmpty) parts.add(village);
    return parts.isEmpty ? 'Address unavailable' : parts.join(', ');
  }
}
