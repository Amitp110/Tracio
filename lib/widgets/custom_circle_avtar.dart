import 'package:flutter/material.dart';
import 'package:tracivo/core/core.dart';

import '../resource/resource.dart';

class CustomCircleAvtar extends StatelessWidget {
  final double avtarRadius;
  final Color? backgroundColor;
  final String? imageUrl;
  const CustomCircleAvtar({
    super.key,
    required this.avtarRadius,
    this.backgroundColor,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: avtarRadius,
      backgroundColor: backgroundColor ?? AppColors.blue,
      backgroundImage: (imageUrl.isNullOrEmpty)
          ? const AssetImage(AssetPath.defaultProfile) as ImageProvider
          : NetworkImage(imageUrl!),
      child: const Icon(Icons.person, color: AppColors.blue),
    );
  }
}
