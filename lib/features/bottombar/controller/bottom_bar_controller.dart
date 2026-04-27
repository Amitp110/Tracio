import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/features/bottombar/model/bottom_bar_tab.dart';
import 'package:tracivo/features/collection/controller/collection_controller.dart';
import 'package:tracivo/features/collection/view/collection.dart';
import 'package:tracivo/features/expense/controller/expense_controller.dart';
import 'package:tracivo/features/expense/view/expense.dart';
import 'package:tracivo/features/home/controller/home_controller.dart';
import 'package:tracivo/features/home/views/home.dart';
import 'package:tracivo/features/order/controller/order_controller.dart';
import 'package:tracivo/features/order/view/order.dart';
import 'package:tracivo/features/visit/controller/visit_controller.dart';
import 'package:tracivo/features/visit/view/visit.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/services/location_background_service.dart';
import 'package:tracivo/widgets/app_text.dart';

class BottomBarController extends GetxController {
  final RxInt currentIndex = 2.obs;

  final List<BottomBarTab> tabs = const [
    BottomBarTab(
      title: AppStrings.order,
      icon: Icons.shopping_bag_outlined,
      page: OrderScreen(),
    ),
    BottomBarTab(
      title: AppStrings.visit,
      icon: Icons.location_on_outlined,
      page: VisitScreen(),
    ),
    BottomBarTab(
      title: AppStrings.home,
      icon: Icons.home_outlined,
      page: HomeScreen(),
    ),
    BottomBarTab(
      title: AppStrings.expense,
      icon: Icons.receipt_long_outlined,
      page: ExpenseScreen(),
    ),
    BottomBarTab(
      title: AppStrings.collection,
      icon: Icons.account_balance_wallet_outlined,
      page: CollectionScreen(),
    ),
  ];

  void onBottomTap(int index) {
    _handleTabSelection(index);
  }

  void selectTab(int index) {
    _handleTabSelection(index);
  }

  void resetToHome() {
    _resetTabController(currentIndex.value);
    currentIndex.value = 2;
  }

  Future<void> _handleTabSelection(int index) async {
    Get.closeAllSnackbars();
    // if (await _isRestrictedTab(index)) return;
    _resetTabController(index);
    currentIndex.value = index;
  }

  Future<bool> _isRestrictedTab(int index) async {
    final isRestricted = index == 0 || index == 1 || index == 4;
    if (!isRestricted) return false;

    final now = DateTime.now();
    final punchIn = await LocationStorage.loadPunchInTime();
    final punchOut = await LocationStorage.loadPunchOutTime();

    final punchedInToday =
        punchIn != null && _isSameDay(punchIn, now) && (punchOut == null);
    final punchedOutToday = punchOut != null && _isSameDay(punchOut, now);

    if (punchedInToday) return false;

    final tabName = tabs[index].title;
    final title = punchedOutToday ? 'Already punched out' : 'Punch in required';
    final message = punchedOutToday
        ? 'You can access $tabName again after your next punch in.'
        : 'Please punch in to access $tabName.';
    _showRestrictionDialog(title, message);
    return true;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _showRestrictionDialog(String title, String message) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: AppText(
          title,
          fontSize: 16,
          color: AppColors.blue,
          fontWeight: FontWeight.w700,
        ),
        content: AppText(
          message,
          fontSize: 13,
          color: AppColors.blue,
          fontWeight: FontWeight.w500,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.blue,
                    side: BorderSide(color: AppColors.blue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: AppText(
                    'Cancel',
                    fontSize: 13,
                    color: AppColors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: AppText(
                    'Okay',
                    fontSize: 13,
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _resetTabController(int index) {
    switch (index) {
      case 0:
        Get.delete<OrderController>(force: true);
        break;
      case 1:
        Get.delete<VisitController>(force: true);
        break;
      case 2:
        Get.delete<HomeController>(force: true);
        break;
      case 3:
        Get.delete<ExpenseController>(force: true);
        break;
      case 4:
        Get.delete<CollectionController>(force: true);
        break;
    }
  }

  Widget get currentPage => tabs[currentIndex.value].page;

  String get currentHeaderTitle {
    if (currentIndex.value == 2) return AppStrings.appName;
    return tabs[currentIndex.value].title;
  }
}
