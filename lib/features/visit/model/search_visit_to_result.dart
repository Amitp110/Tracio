import 'package:tracivo/features/visit/model/search_distributor_model.dart';
import 'package:tracivo/features/visit/model/search_farmer_model.dart';

class SearchVisitToResult {
  final String? id;
  final String? ledgerId;
  final String displayName;
  final String? contactNo;
  final String? stateName;
  final String? districtName;
  final String? cityName;
  final String? villageName;
  final int? balance;
  final String? balanceType;

  const SearchVisitToResult({
    this.id,
    this.ledgerId,
    required this.displayName,
    this.contactNo,
    this.stateName,
    this.districtName,
    this.cityName,
    this.villageName,
    this.balance,
    this.balanceType,
  });

  factory SearchVisitToResult.fromDistributor(
    SearchDistributorModel model,
  ) {
    return SearchVisitToResult(
      id: model.id,
      ledgerId: model.ledgerId,
      displayName: model.displayName,
      contactNo: model.contactNo,
      stateName: model.stateName,
      districtName: model.districtName,
      cityName: model.cityName,
      villageName: model.villageName,
      balance: model.balance,
      balanceType: model.balanceType,
    );
  }

  factory SearchVisitToResult.fromFarmer(
    SearchFarmerModel model,
  ) {
    return SearchVisitToResult(
      id: model.id,
      ledgerId: model.ledgerId,
      displayName: model.displayName,
      contactNo: model.contactNo,
      stateName: model.stateName,
      districtName: model.districtName,
      cityName: model.cityName,
      villageName: model.villageName,
      balance: model.balance,
      balanceType: model.balanceType,
    );
  }
}
