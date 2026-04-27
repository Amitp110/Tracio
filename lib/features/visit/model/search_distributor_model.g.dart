// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_distributor_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchDistributorModel _$SearchDistributorModelFromJson(
  Map<String, dynamic> json,
) => SearchDistributorModel(
  id: SearchDistributorModel._readId(json, 'id') as String?,
  ledgerId: SearchDistributorModel._readLedgerId(json, 'ledgerId') as String?,
  businessName:
      SearchDistributorModel._readBusinessName(json, 'businessName') as String?,
  ownerName:
      SearchDistributorModel._readOwnerName(json, 'ownerName') as String?,
  contactNo:
      SearchDistributorModel._readContactNo(json, 'contactNo') as String?,
  stateName:
      SearchDistributorModel._readStateName(json, 'stateName') as String?,
  districtName:
      SearchDistributorModel._readDistrictName(json, 'districtName') as String?,
  cityName: SearchDistributorModel._readCityName(json, 'cityName') as String?,
  villageName:
      SearchDistributorModel._readVillageName(json, 'villageName') as String?,
  balance: (SearchDistributorModel._readBalance(json, 'balance') as num?)
      ?.toInt(),
  balanceType:
      SearchDistributorModel._readBalanceType(json, 'balanceType') as String?,
);

Map<String, dynamic> _$SearchDistributorModelToJson(
  SearchDistributorModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'ledgerId': instance.ledgerId,
  'businessName': instance.businessName,
  'ownerName': instance.ownerName,
  'contactNo': instance.contactNo,
  'stateName': instance.stateName,
  'districtName': instance.districtName,
  'cityName': instance.cityName,
  'villageName': instance.villageName,
  'balance': instance.balance,
  'balanceType': instance.balanceType,
};
