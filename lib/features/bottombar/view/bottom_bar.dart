import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/bottombar/controller/bottom_bar_controller.dart';
import 'package:tracivo/features/profile/controller/profile_controller.dart';
import 'package:tracivo/features/profile/view/profile.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:tracivo/widgets/exit_dialog.dart';

class BottomBar extends StatefulWidget {
  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  late BottomBarController bottomBarController;
  late ProfileController profileController;

  @override
  void initState() {
    if (Get.isRegistered<BottomBarController>()) {
      bottomBarController = Get.find<BottomBarController>();
    } else {
      bottomBarController = Get.put(BottomBarController(), permanent: true);
    }
    if (Get.isRegistered<ProfileController>()) {
      profileController = Get.find<ProfileController>();
    } else {
      profileController = Get.put(ProfileController(), permanent: true);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userName = UserDataManager.name ?? "Sales Person";

    String initialsFor(String name) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.isEmpty || parts.first.isEmpty) return "U";
      if (parts.length == 1) return parts.first[0].toUpperCase();
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }

    return Obx(
      () => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          await ExitDialog.showExitDialog(context, isOnboarding: false);
        },
        child: SafeArea(
          top: true,
          bottom: false,
          child: Scaffold(
            body: Column(
              children: [
                Container(
                  height: context.h * 0.073,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  color: AppColors.blueDark_2,
                  child: Row(
                    children: [
                      Image.asset(AssetPath.icon, height: context.h * 0.05),
                      SizedBox(width: context.w * 0.02),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: context.sp(16),
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                children: [
                                  const TextSpan(text: "Traci"),
                                  TextSpan(
                                    text: "vo",
                                    style: const TextStyle(
                                      color: AppColors.blueLight_1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppText(
                              "Field Sales Management",
                              fontSize: context.sp(11),
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => ProfileScreen());
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            height: context.h * 0.05,
                            width: context.h * 0.05,
                            decoration: BoxDecoration(
                              color: AppColors.blueDark_1,
                            ),
                            child: Center(
                              child: AppText(
                                initialsFor(userName),
                                fontSize: context.sp(14),
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: KeyedSubtree(
                      key: ValueKey<int>(
                        bottomBarController.currentIndex.value,
                      ),
                      child: bottomBarController.currentPage,
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: Container(
                color: AppColors.white,
                child: SizedBox(
                  height: context.h * 0.085,
                  child: Obx(() {
                    final selectedIndex =
                        bottomBarController.currentIndex.value;
                    return Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Row(
                          children: List.generate(
                            bottomBarController.tabs.length,
                            (index) {
                              final tab = bottomBarController.tabs[index];
                              final isSelected = selectedIndex == index;
                              final isHome = tab.title == AppStrings.home;
                              if (isHome) {
                                return Expanded(
                                  child: SizedBox(
                                    height: double.infinity,
                                    child: GestureDetector(
                                      onTap: () => bottomBarController
                                          .onBottomTap(index),
                                      behavior: HitTestBehavior.opaque,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          SizedBox(height: context.h * 0.034),
                                          AppText(
                                            tab.title,
                                            fontSize: context.sp(11),
                                            color: isSelected
                                                ? AppColors.blueDark_1
                                                : AppColors.sub,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          SizedBox(height: context.h * 0.006),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      bottomBarController.onBottomTap(index),
                                  behavior: HitTestBehavior.opaque,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        tab.icon,
                                        color: isSelected
                                            ? AppColors.blueDark_1
                                            : AppColors.sub,
                                        size: 27,
                                      ),
                                      SizedBox(height: context.h * 0.004),
                                      AppText(
                                        tab.title,
                                        fontSize: context.sp(11),
                                        color: isSelected
                                            ? AppColors.blueDark_1
                                            : AppColors.sub,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                      if (isSelected && !isHome)
                                        Container(
                                          margin: EdgeInsets.only(
                                            top: context.h * 0.004,
                                          ),
                                          height: 3,
                                          width: context.w * 0.06,
                                          decoration: BoxDecoration(
                                            color: AppColors.blueDark_1,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 0,
                          child: GestureDetector(
                            onTap: () => bottomBarController.onBottomTap(
                              bottomBarController.tabs.indexWhere(
                                (t) => t.title == AppStrings.home,
                              ),
                            ),
                            child: Container(
                              height: context.h * 0.058,
                              width: context.h * 0.058,
                              decoration: BoxDecoration(
                                color: AppColors.blue,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.blueRing,
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.home_outlined,
                                color: AppColors.white,
                                size: 27,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
