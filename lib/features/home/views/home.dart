import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/bottombar/controller/bottom_bar_controller.dart';
import 'package:tracivo/features/home/controller/home_controller.dart';
import 'package:tracivo/features/home/views/product_catlog_screen.dart';
import 'package:tracivo/features/home/views/attendance_details.dart';
import 'package:tracivo/features/collection/view/todays_collection.dart';
import 'package:tracivo/features/expense/view/todays_expense.dart';
import 'package:tracivo/features/visit/view/todays_visit.dart';
import 'package:tracivo/features/order/view/todays_order.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/features/home/widgets/attendance_table.dart';
import 'package:tracivo/widgets/app_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeController get homeController {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>();
    }
    return Get.put(HomeController(), permanent: true);
  }

  @override
  void initState() {
    homeController.getHomeData(force: true);
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    homeController.getHomeData();
  }

  @override
  Widget build(BuildContext context) {
    final userName = (UserDataManager.name?.trim().isNotEmpty ?? false)
        ? UserDataManager.name!.trim()
        : "User";

    return Stack(
      children: [
        Obx(() {
          final showInitialLoader =
              homeController.isHomeLoading.value && !homeController.hasHomeData;
          if (!showInitialLoader) return const SizedBox.shrink();
          return const Center(child: CircularProgressIndicator());
        }),
        SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              _buildHeaderSection(context, userName),
              Container(
                color: AppColors.background,
                padding: EdgeInsets.fromLTRB(
                  context.w * 0.025,
                  context.h * 0.015,
                  context.w * 0.025,
                  context.h * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActions(context),
                    SizedBox(height: context.h * 0.012),

                    _buildProductCatlog(context),
                    SizedBox(height: context.h * 0.012),

                    _buildSectionHeader(
                      context,
                      title: "Today's Overview",
                      onViewAllTap: () {},
                    ),
                    SizedBox(height: context.h * 0.012),
                    Obx(
                      () => Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildOverviewCard(
                                  context: context,
                                  title: AppStrings.myOrders,
                                  value: homeController.myTodaysOrder.value,
                                  icon: Icons.inventory_2_outlined,
                                  color: AppColors.blue,
                                  onTap: () => Get.to(
                                    () => const TodaysOrderScreen(
                                      isMonthly: false,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: context.w * 0.025),
                              Expanded(
                                child: _buildOverviewCard(
                                  context: context,
                                  title: AppStrings.myVisits,
                                  value: homeController.myTodaysVisits.value,
                                  icon: Icons.place_outlined,
                                  color: AppColors.green,
                                  onTap: () => Get.to(
                                    () => const TodaysVisitScreen(
                                      isMonthly: false,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.h * 0.012),
                          Row(
                            children: [
                              Expanded(
                                child: _buildOverviewCard(
                                  context: context,
                                  title: AppStrings.myExpenses,
                                  value: homeController.myTodaysExpenses.value,
                                  icon: Icons.receipt_long_outlined,
                                  color: AppColors.orange,
                                  onTap: () => Get.to(
                                    () => const TodaysExpenseScreen(
                                      isMonthly: false,
                                    ),
                                  ),
                                  showCurrency: true,
                                ),
                              ),

                              SizedBox(width: context.w * 0.025),

                              Expanded(
                                child: _buildOverviewCard(
                                  context: context,
                                  title: AppStrings.myCollections,
                                  value:
                                      homeController.myTodaysCollections.value,
                                  icon: Icons.account_balance_wallet_outlined,
                                  color: AppColors.purple,
                                  onTap: () => Get.to(
                                    () => const TodaysCollectionScreen(
                                      isMonthly: false,
                                    ),
                                  ),
                                  showCurrency: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: context.h * 0.02),
                    _buildSectionHeader(
                      context,
                      title: AppStrings.last5DaysAttendance,
                      onViewAllTap: () {
                        Get.to(() => const AttendanceDetailsScreen());
                      },
                    ),
                    SizedBox(height: context.h * 0.012),
                    Obx(() {
                      final rows = homeController.last5DaysAttendance.toList();
                      return AttendanceTable(rows: rows);
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCatlog(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(() => const ProductCatlogScreen()),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.018,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.05,
              width: context.h * 0.05,
              decoration: BoxDecoration(
                color: AppColors.redLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.list_alt_sharp,
                color: AppColors.red,
                size: context.sp(20),
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'Product Catlog',
                    fontSize: context.sp(14),
                    color: AppColors.red,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.003),
                  AppText(
                    'Check your all the products here',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.red,
              size: context.sp(16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, String userName) {
    final now = DateTime.now();
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    final dateLabel = "${now.day} ${months[now.month - 1]} ${now.year}";

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.w * 0.025,
        context.h * 0.015,
        context.w * 0.025,
        context.h * 0.02,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomRight,
          colors: [AppColors.blueDark_2, AppColors.blue_1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final isPunchedIn = homeController.isPunchedIn.value;
            final isPunchedOut = homeController.punchOutTime.value != null;
            final statusText = isPunchedOut
                ? "✓ Day Complete"
                : isPunchedIn
                ? "• Punched In"
                : "Not Punched In";
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Hello, ",
                              style: TextStyle(
                                fontSize: context.sp(18),
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: userName,
                              style: TextStyle(
                                fontSize: context.sp(18),
                                color: AppColors.textBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: " 👋",
                              style: TextStyle(
                                fontSize: context.sp(18),
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppText(
                        dateLabel,
                        fontSize: context.sp(13),
                        color: AppColors.white.withValues(alpha: 0.5),
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w * 0.04,
                    vertical: context.h * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: (isPunchedIn || isPunchedOut)
                        ? AppColors.green.withValues(alpha: 0.18)
                        : AppColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (isPunchedIn || isPunchedOut)
                          ? AppColors.green.withValues(alpha: 0.5)
                          : AppColors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: AppText(
                    statusText,
                    fontSize: context.sp(11),
                    color: (isPunchedIn || isPunchedOut)
                        ? AppColors.green
                        : AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          }),
          SizedBox(height: context.h * 0.02),
          _buildPunchCard(context),
        ],
      ),
    );
  }

  Widget _buildPunchCard(BuildContext context) {
    return Obx(() {
      final isPunchedIn = homeController.isPunchedIn.value;
      final isPunchedOut = homeController.punchOutTime.value != null;
      final punchInLabel = homeController.punchInTime.value == null
          ? "--:--"
          : _formatTime(homeController.punchInTime.value!);
      final punchOutLabel = homeController.punchOutTime.value == null
          ? "--:--"
          : _formatTime(homeController.punchOutTime.value!);

      return Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          context.w * 0.04,
          context.h * 0.005,
          context.w * 0.04,
          context.h * 0.02,
        ),
        decoration: BoxDecoration(
          // color: AppColors.blueDark,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [
              AppColors.blueDark_2.withValues(alpha: 0.1),
              AppColors.blue_1.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: context.w * 0.01,
                vertical: context.h * 0.01,
              ),
              decoration: BoxDecoration(
                color: AppColors.blueDark_2.withValues(alpha: 0.15),
                border: Border.all(color: AppColors.blueDark_2, width: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  AppText(
                    "WORKING HOURS",
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w700,
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: context.w * 0.24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppText(
                              "PUNCH IN",
                              fontSize: context.sp(10),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w600,
                            ),
                            AppText(
                              punchInLabel,
                              fontSize: context.sp(16),
                              color: isPunchedIn
                                  ? AppColors.green
                                  : AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: context.w * 0.012),
                      Container(
                        width: 1,
                        height: context.h * 0.055,
                        color: AppColors.white.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppText(
                              homeController.timerText,
                              fontSize: context.sp(26),
                              color: isPunchedOut
                                  ? AppColors.green
                                  : AppColors.blueLight_1,
                              fontWeight: FontWeight.w800,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: context.h * 0.055,
                        color: AppColors.white.withValues(alpha: 0.2),
                      ),
                      SizedBox(width: context.w * 0.012),
                      SizedBox(
                        width: context.w * 0.24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppText(
                              "PUNCH OUT",
                              fontSize: context.sp(10),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w600,
                            ),
                            AppText(
                              punchOutLabel,
                              fontSize: context.sp(16),
                              color: isPunchedOut
                                  ? AppColors.red
                                  : AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  AppText(
                    isPunchedOut
                        ? "Completed ✓"
                        : isPunchedIn
                        ? "Running..."
                        : "Not started",
                    fontSize: context.sp(12),
                    color: AppColors.greenLight,
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: context.h * 0.018),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap:
                        (!isPunchedIn && !homeController.isPunchOutLocked.value)
                        ? homeController.punchIn
                        : null,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: context.h * 0.018,
                      ),
                      decoration: BoxDecoration(
                        color: punchInLabel != "--:--"
                            ? AppColors.green.withValues(alpha: 0.2)
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: punchInLabel != "--:--"
                              ? AppColors.green.withValues(alpha: 0.5)
                              : AppColors.white,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            punchInLabel != "--:--"
                                ? Icons.check
                                : Icons.access_time_rounded,
                            color: punchInLabel != "--:--"
                                ? AppColors.green
                                : AppColors.blue,
                            size: 20,
                          ),
                          SizedBox(width: context.w * 0.02),
                          AppText(
                            punchInLabel != "--:--" ? punchInLabel : "Punch In",
                            fontSize: context.sp(14),
                            color: punchInLabel != "--:--"
                                ? AppColors.green
                                : AppColors.blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: context.w * 0.03),
                Expanded(
                  child: GestureDetector(
                    onTap: isPunchedIn && !isPunchedOut
                        ? homeController.punchOut
                        : null,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: context.h * 0.018,
                      ),
                      decoration: BoxDecoration(
                        color: punchOutLabel != "--:--"
                            ? AppColors.error.withValues(alpha: 0.15)
                            : isPunchedIn
                            ? AppColors.error
                            : AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: punchOutLabel != "--:--"
                              ? AppColors.error.withValues(alpha: 0.4)
                              : isPunchedIn
                              ? AppColors.error
                              : AppColors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            punchOutLabel != "--:--"
                                ? Icons.check
                                : Icons.logout_rounded,
                            color: punchOutLabel != "--:--"
                                ? AppColors.error
                                : AppColors.white,
                            size: 20,
                          ),
                          SizedBox(width: context.w * 0.02),
                          AppText(
                            punchOutLabel != "--:--"
                                ? punchOutLabel
                                : "Punch Out",
                            fontSize: context.sp(14),
                            color: punchOutLabel != "--:--"
                                ? AppColors.error
                                : AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  String _formatTime(DateTime time) {
    int hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return "$hour:$minute $period";
  }

  Widget _buildQuickActions(BuildContext context) {
    final bottomController = Get.find<BottomBarController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          "Quick Actions",
          fontSize: context.sp(16),
          color: AppColors.text,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: context.h * 0.012),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionItem(
                context: context,
                title: "New Order",
                icon: Icons.add_box_outlined,
                color: AppColors.blue,
                onTap: () => bottomController.selectTab(0),
              ),
            ),
            SizedBox(width: context.w * 0.02),
            Expanded(
              child: _buildQuickActionItem(
                context: context,
                title: "New Visit",
                icon: Icons.location_on_outlined,
                color: AppColors.green,
                onTap: () => bottomController.selectTab(1),
              ),
            ),
            SizedBox(width: context.w * 0.02),
            Expanded(
              child: _buildQuickActionItem(
                context: context,
                title: "Expense",
                icon: Icons.receipt_long_outlined,
                color: AppColors.orange,
                onTap: () => bottomController.selectTab(3),
              ),
            ),
            SizedBox(width: context.w * 0.02),
            Expanded(
              child: _buildQuickActionItem(
                context: context,
                title: "Collection",
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.purple,
                onTap: () => bottomController.selectTab(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: context.h * 0.01),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              height: context.h * 0.05,
              width: context.h * 0.05,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(height: context.h * 0.008),
            AppText(
              title,
              fontSize: context.sp(11),
              color: AppColors.sub,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    VoidCallback? onViewAllTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          title,
          fontSize: context.sp(16),
          color: AppColors.text,
          fontWeight: FontWeight.w700,
        ),
        GestureDetector(
          onTap: onViewAllTap,
          child: Row(
            children: [
              AppText(
                "View All",
                fontSize: context.sp(12),
                color: AppColors.blue,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.blue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
    bool showCurrency = false,
  }) {
    final displayValue = showCurrency ? "₹$value" : value;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(context.w * 0.04),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: context.h * 0.012),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: context.h * 0.045,
                width: context.h * 0.045,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
            ),
            SizedBox(height: context.h * 0.012),
            Align(
              alignment: Alignment.centerLeft,
              child: AppText(
                displayValue,
                fontSize: context.sp(20),
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: context.h * 0.004),
            Align(
              alignment: Alignment.centerLeft,
              child: AppText(
                title,
                fontSize: context.sp(12),
                color: AppColors.sub,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
