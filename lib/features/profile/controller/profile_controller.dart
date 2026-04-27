import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/bottombar/controller/bottom_bar_controller.dart';
import 'package:tracivo/features/profile/view/change_password.dart';
import 'package:tracivo/features/login/view/login_screen.dart';
import 'package:tracivo/features/profile/model/profile_response.dart';
import 'package:tracivo/features/profile/repo/profile_api_repo.dart';
import 'package:tracivo/core/services/app_connectivity_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController {
  final RxString name = ''.obs;
  final RxString mobileNumber = ''.obs;
  final RxString email = ''.obs;
  final RxString altContact = ''.obs;
  final RxString userId = ''.obs;
  final RxString regDate = ''.obs;
  final RxString reportingManager = ''.obs;
  final RxnString profilePhoto = RxnString();
  final RxnString localProfilePhotoPreview = RxnString();
  final RxInt profilePhotoRefreshKey = DateTime.now().millisecondsSinceEpoch.obs;
  final RxBool isUpdatingPhoto = false.obs;
  final RxBool isChangingPassword = false.obs;
  final RxBool isLoadingProfile = false.obs;

  final ImagePicker _picker = ImagePicker();
  final ProfileApiRepository profileService = ProfileApiRepository();

  /// Forgot Password Relaetd Variables
  final Rx<ValidationState> oldPasswordState = ValidationState.initial.obs;
  final Rx<ValidationState> newPasswordState = ValidationState.initial.obs;
  final Rx<ValidationState> confirmPasswordState = ValidationState.initial.obs;
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final RxBool isPasswordVisible = false.obs;
  final RxBool isOldPasswordVisible = false.obs;
  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxString storedPassword = ''.obs;
  var isLoading = false.obs;
  final RxString summaryMonth = ''.obs;
  final RxString summaryYear = ''.obs;
  final RxInt totalOrders = 0.obs;
  final RxInt totalVisits = 0.obs;
  final RxInt totalCollectionAmount = 0.obs;
  final RxInt totalExpenseAmount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadStoredPassword();
  }

  Future<void> _loadStoredPassword() async {
    storedPassword.value = (UserDataManager.password ?? '').trim();
    if (storedPassword.value.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      storedPassword.value =
          (prefs.getString(AppSharedPrefKeys.passwordKey) ?? '').trim();
    }
  }

  Future<void> fetchProfileData({
    bool showLoader = true,
    bool showErrorSnack = true,
  }) async {
    final id = UserDataManager.userId ?? '';
    if (id.trim().isEmpty) {
      if (showErrorSnack) {
        AppSnack.error('Error', 'User not found. Please login again.');
      }
      return;
    }

    if (showLoader) {
      isLoadingProfile.value = true;
    }
    final response = await profileService.getProfileDataAPI(userId: id);
    response.fold(
      (l) {
        if (showErrorSnack) {
          AppSnack.error('Error', l);
        }
      },
      (data) => _applyProfileData(data),
    );
    if (showLoader) {
      isLoadingProfile.value = false;
    }
  }

  void _applyProfileData(ProfileData data) {
    userId.value = data.userId ?? '';
    name.value = data.name ?? '';
    mobileNumber.value = data.contactNo ?? '';
    altContact.value = data.contactNoAlt ?? '';
    email.value = data.email ?? '';
    profilePhoto.value = data.profilePic;
    reportingManager.value = data.reportingManager ?? '';
    regDate.value = data.regDate ?? '';

    summaryMonth.value = data.monthlySummary?.month ?? '';
    summaryYear.value = data.monthlySummary?.year ?? '';
    totalOrders.value = data.monthlySummary?.totalOrders ?? 0;
    totalVisits.value = data.monthlySummary?.totalVisits ?? 0;
    totalCollectionAmount.value =
        data.monthlySummary?.totalCollectionAmount ?? 0;
    totalExpenseAmount.value = data.monthlySummary?.totalExpenseAmount ?? 0;

    UserDataManager.name = name.value;
    UserDataManager.mobileNumber = mobileNumber.value;
    UserDataManager.email = email.value;
    UserDataManager.contactNoAlt = altContact.value;
    UserDataManager.profilePhoto = profilePhoto.value;
    UserDataManager.regDate = regDate.value;
    UserDataManager.reportingManager = reportingManager.value;
    profilePhotoRefreshKey.value = DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> selectPhotoFromCamera() async {
    await _pickAndSaveImage(ImageSource.camera);
  }

  Future<void> selectPhotoFromGallery() async {
    await _pickAndSaveImage(ImageSource.gallery);
  }

  Future<void> _pickAndSaveImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 75);
      if (picked == null) return;
      localProfilePhotoPreview.value = picked.path;
      isUpdatingPhoto.value = true;
      await _uploadProfileImage(File(picked.path));
    } catch (_) {
      localProfilePhotoPreview.value = null;
      AppSnack.error('Error', 'Unable to update profile photo.');
    } finally {
      isUpdatingPhoto.value = false;
    }
  }

  Future<void> _uploadProfileImage(File image) async {
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    final response = await profileService.changeProfileAPI(
      userId: userId,
      profileImage: image,
    );

    await response.fold(
      (l) async {
        localProfilePhotoPreview.value = null;
        AppSnack.error('Error', l);
      },
      (profileUrl) async {
        await _saveProfileImage(profileUrl);
        await fetchProfileData(showLoader: false, showErrorSnack: false);
        localProfilePhotoPreview.value = null;
        profilePhotoRefreshKey.value = DateTime.now().millisecondsSinceEpoch;
        AppSnack.success('Updated', 'Profile photo updated successfully.');
      },
    );
  }

  Future<void> _saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppSharedPrefKeys.profileIconKey, path);
    UserDataManager.profilePhoto = path;
    profilePhoto.value = path;
    profilePhotoRefreshKey.value = DateTime.now().millisecondsSinceEpoch;
  }

  void changePassword() {
    Get.to(() => const ChangePassword());
  }

  void toggleOldPasswordVisibility() {
    isOldPasswordVisible.value = !isOldPasswordVisible.value;
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  bool validateChangePassword() {
    final oldText = oldPasswordController.text.trim();
    final newText = newPasswordController.text.trim();
    final confirmText = confirmPasswordController.text.trim();
    final savedPassword = storedPassword.value;

    if (oldText.isEmpty) {
      oldPasswordState.value = ValidationState.invalid;
    } else if (savedPassword.isNotEmpty && oldText == savedPassword) {
      oldPasswordState.value = ValidationState.valid;
    } else {
      oldPasswordState.value = ValidationState.invalid;
    }

    if (newText.isEmpty) {
      newPasswordState.value = ValidationState.invalid;
    } else if (newText.length > 4) {
      newPasswordState.value = ValidationState.valid;
    } else {
      newPasswordState.value = ValidationState.invalid;
    }

    if (confirmText.isEmpty) {
      confirmPasswordState.value = ValidationState.invalid;
    } else if (confirmText == newText &&
        newPasswordState.value == ValidationState.valid) {
      confirmPasswordState.value = ValidationState.valid;
    } else {
      confirmPasswordState.value = ValidationState.invalid;
    }

    return oldPasswordState.value == ValidationState.valid &&
        newPasswordState.value == ValidationState.valid &&
        confirmPasswordState.value == ValidationState.valid;
  }

  Future<bool> chnagePassword() async {
    try {
      final userId = UserDataManager.userId ?? '';
      final newPassword = newPasswordController.text.trim();

      if (userId.trim().isEmpty) {
        AppSnack.error("Error", "User not found. Please login again.");
        return false;
      }

      isChangingPassword.value = true;
      final response = await profileService.changePassword(
        userId: userId,
        newPassword: newPassword,
      );
      return response.fold(
        (l) {
          AppSnack.error("Error", l);
          return false;
        },
        (r) async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(AppSharedPrefKeys.passwordKey, newPassword);
          UserDataManager.password = newPassword;
          storedPassword.value = newPassword;
          return true;
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
      return false;
    } finally {
      isChangingPassword.value = false;
    }
  }

  Future<void> logout() async {
    if (Get.isRegistered<BottomBarController>()) {
      Get.find<BottomBarController>().resetToHome();
    }
    await UserDataManager().clearUserData();
    Get.offAll(() => const LoginScreen());
  }

  ImageProvider<Object> resolveProfileImage() {
    localProfilePhotoPreview.value;
    profilePhotoRefreshKey.value;

    final previewPath = localProfilePhotoPreview.value;
    if (previewPath != null && previewPath.trim().isNotEmpty) {
      return FileImage(File(previewPath));
    }

    final path = profilePhoto.value;
    if (path == null || path.trim().isEmpty) {
      return const AssetImage(AssetPath.defaultProfile);
    }
    if (_isNetworkPath(path) && _isOffline()) {
      return const AssetImage(AssetPath.defaultProfile);
    }
    if (_isNetworkPath(path)) {
      final separator = path.contains('?') ? '&' : '?';
      return NetworkImage('$path${separator}t=${profilePhotoRefreshKey.value}');
    }
    return FileImage(File(path));
  }

  bool _isNetworkPath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null) return false;
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  bool _isOffline() {
    if (!Get.isRegistered<AppConnectivityController>()) return false;
    return !Get.find<AppConnectivityController>().isOnline.value;
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void resetChangePasswordForm() {
    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    oldPasswordState.value = ValidationState.initial;
    newPasswordState.value = ValidationState.initial;
    confirmPasswordState.value = ValidationState.initial;
    isOldPasswordVisible.value = false;
    isNewPasswordVisible.value = false;
    isConfirmPasswordVisible.value = false;
  }

  String formatCurrency(num amount) {
    final value = amount.round();
    return '₹$value';
  }

  String get summaryMonthLabel {
    final month = summaryMonth.value.trim();
    final year = summaryYear.value.trim();
    if (month.isEmpty && year.isEmpty) return '';
    if (month.isEmpty) return year;
    if (year.isEmpty) return month;
    return '$month $year';
  }
}
