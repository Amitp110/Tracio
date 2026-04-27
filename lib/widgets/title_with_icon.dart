import 'package:tracivo/core/core.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:flutter/material.dart';
import 'package:tracivo/widgets/app_text.dart';

class TitleWithIcon extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? titleColor;
  final Color? blue;
  final bool showViewAll;
  final VoidCallback? onViewAllTap;
  final String viewAllText;

  const TitleWithIcon({
    super.key,
    required this.title,
    required this.icon,
    this.titleColor,
    this.blue,
    this.showViewAll = false,
    this.onViewAllTap,
    this.viewAllText = "View All",
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            title,
            fontSize: context.sp(15),
            color: titleColor ?? AppColors.blue,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (showViewAll)
          InkWell(
            onTap: onViewAllTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    viewAllText,
                    fontSize: context.sp(13),
                    color: AppColors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(width: context.w * 0.006),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: context.sp(20),
                    color: AppColors.blue,
                  ),
                ],
              ),
            ),
          )
        else
          Icon(
            icon,
            size: context.sp(20),
            color: blue ?? AppColors.blue,
          ),
      ],
    );
  }
}
