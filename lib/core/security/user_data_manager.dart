@Deprecated('Do not use this file directly. Use core.dart instead.')
library;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracivo/resource/resource.dart';

/// Manages secure storage and retrieval of authentication tokens
/// Replaces the anti-pattern UserData global static state
class UserDataManager {
  static String? mobileNumber;
  static String? password;
  static String? userId;
  static String? name;
  static String? email;
  static String? contactNoAlt;
  static String? profilePhoto;
  static String? regDate;
  static String? reportingManager;
  static bool isLoggedIn = false;

  late SharedPreferences _prefs;

  static final UserDataManager _instance = UserDataManager._internal();

  factory UserDataManager() {
    return _instance;
  }

  UserDataManager._internal();

  /// Initialize the TokenManager with SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    ///
    _setUserData();
  }

  Future<void> saveUserData({
    required String mobileNumberL,
    required String userIdL,
    required String accessTokenL,
    required String refreshTokenL,
  }) async {
    ///
    await Future.wait([
      _prefs.setString(AppSharedPrefKeys.mobileNumberKey, mobileNumberL),
      _prefs.setString(AppSharedPrefKeys.userIdKey, userIdL),
    ]);

    ///
    mobileNumber = mobileNumberL;
    userId = userIdL;
  }

  Future<void> clearUserData() async {
    await _prefs.clear();
    mobileNumber = null;
    password = null;
    userId = null;
    name = null;
    email = null;
    contactNoAlt = null;
    profilePhoto = null;
    regDate = null;
    reportingManager = null;
    isLoggedIn = false;
  }

  /// Get user ID
  String? getUserId() {
    return _prefs.getString(AppSharedPrefKeys.userIdKey);
  }

  Future<void> _setUserData() async {
    final mobileNumberL = _prefs.getString(AppSharedPrefKeys.mobileNumberKey);
    final userIdL = _prefs.getString(AppSharedPrefKeys.userIdKey);
    final nameL = _prefs.getString(AppSharedPrefKeys.nameKey);
    final emailL = _prefs.getString(AppSharedPrefKeys.emailKey);
    final contactAltL = _prefs.getString(AppSharedPrefKeys.contactAltKey);
    final profilePhotoL = _prefs.getString(AppSharedPrefKeys.profileIconKey);
    final regDateL = _prefs.getString(AppSharedPrefKeys.regDateKey);
    final reportingManagerL = _prefs.getString(
      AppSharedPrefKeys.reportingManKey,
    );
    final isLoggedInL =
        _prefs.getBool(AppSharedPrefKeys.isloggedInKey) ?? false;

    ///
    if (mobileNumberL != null) mobileNumber = mobileNumberL;
    if (userIdL != null) userId = userIdL;
    if (nameL != null) name = nameL;
    if (emailL != null) email = emailL;
    if (contactAltL != null) contactNoAlt = contactAltL;
    if (profilePhotoL != null) profilePhoto = profilePhotoL;
    if (regDateL != null) regDate = regDateL;
    if (reportingManagerL != null) reportingManager = reportingManagerL;
    isLoggedIn = isLoggedInL;
  }

  Future<void> setLoginStatus(bool value) async {
    await _prefs.setBool(AppSharedPrefKeys.isloggedInKey, value);
    isLoggedIn = value;
  }

  bool getLoginStatus() {
    return _prefs.getBool(AppSharedPrefKeys.isloggedInKey) ?? false;
  }

  Future<void> saveLoginSession({
    required String mobileNumberL,
    required String passwordL,
  }) async {
    await Future.wait([
      _prefs.setString(AppSharedPrefKeys.mobileNumberKey, mobileNumberL),
      _prefs.setString(AppSharedPrefKeys.passwordKey, passwordL),
      _prefs.setBool(AppSharedPrefKeys.isloggedInKey, true),
    ]);

    mobileNumber = mobileNumberL;
    password = passwordL;
    isLoggedIn = true;
  }

  Future<void> saveLoginUserData({
    required String mobileNumberL,
    required String passwordL,
    required String userIdL,
    required String nameL,
    required bool rememberMe,
    String? contactNoAltL,
    String? emailL,
    String? profilePhotoL,
    String? regDateL,
    String? reportingManager,
  }) async {
    await Future.wait([
      _prefs.setString(AppSharedPrefKeys.mobileNumberKey, mobileNumberL),
      if (rememberMe)
        _prefs.setString(AppSharedPrefKeys.passwordKey, passwordL)
      else
        _prefs.remove(AppSharedPrefKeys.passwordKey),
      _prefs.setString(AppSharedPrefKeys.userIdKey, userIdL),
      _prefs.setString(AppSharedPrefKeys.nameKey, nameL),
      if (contactNoAltL != null)
        _prefs.setString(AppSharedPrefKeys.contactAltKey, contactNoAltL),
      if (emailL != null) _prefs.setString(AppSharedPrefKeys.emailKey, emailL),
      if (profilePhotoL != null)
        _prefs.setString(AppSharedPrefKeys.profileIconKey, profilePhotoL),
      if (regDateL != null)
        _prefs.setString(AppSharedPrefKeys.regDateKey, regDateL),
      if (reportingManager != null)
        _prefs.setString(AppSharedPrefKeys.reportingManKey, reportingManager),
      _prefs.setBool(AppSharedPrefKeys.isloggedInKey, rememberMe),
    ]);

    mobileNumber = mobileNumberL;
    password = rememberMe ? passwordL : null;
    userId = userIdL;
    name = nameL;
    contactNoAlt = contactNoAltL;
    email = emailL;
    profilePhoto = profilePhotoL;
    regDate = regDateL;
    UserDataManager.reportingManager = reportingManager;
    isLoggedIn = rememberMe;
  }
}
