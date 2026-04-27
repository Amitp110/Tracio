// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_farmer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchFarmerModel _$SearchFarmerModelFromJson(
  Map<String, dynamic> json,
) => SearchFarmerModel(
  id: SearchFarmerModel._readId(json, 'id') as String?,
  ledgerId: SearchFarmerModel._readLedgerId(json, 'ledgerId') as String?,
  farmerName: SearchFarmerModel._readFarmerName(json, 'farmerName') as String?,
  contactNo: SearchFarmerModel._readContactNo(json, 'contactNo') as String?,
  stateName: SearchFarmerModel._readStateName(json, 'stateName') as String?,
  districtName:
      SearchFarmerModel._readDistrictName(json, 'districtName') as String?,
  cityName: SearchFarmerModel._readCityName(json, 'cityName') as String?,
  villageName:
      SearchFarmerModel._readVillageName(json, 'villageName') as String?,
  balance: (SearchFarmerModel._readBalance(json, 'balance') as num?)?.toInt(),
  balanceType:
      SearchFarmerModel._readBalanceType(json, 'balanceType') as String?,
);

Map<String, dynamic> _$SearchFarmerModelToJson(SearchFarmerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ledgerId': instance.ledgerId,
      'farmerName': instance.farmerName,
      'contactNo': instance.contactNo,
      'stateName': instance.stateName,
      'districtName': instance.districtName,
      'cityName': instance.cityName,
      'villageName': instance.villageName,
      'balance': instance.balance,
      'balanceType': instance.balanceType,
    };
