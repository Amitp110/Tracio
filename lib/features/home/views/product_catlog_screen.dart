import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/home/controller/home_controller.dart';
import 'package:tracivo/features/home/models/product_catlog_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class ProductCatlogScreen extends StatefulWidget {
  const ProductCatlogScreen({super.key});

  @override
  State<ProductCatlogScreen> createState() => _ProductCatlogScreenState();
}

class _ProductCatlogScreenState extends State<ProductCatlogScreen> {
  @override
  void initState() {
    super.initState();
    controller.getProductCatlogData();
  }

  HomeController get controller {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>();
    }
    return Get.put(HomeController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.blueDark_2,
        leading: Padding(
          padding: EdgeInsets.all(context.w * 0.02),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.blueDark_2, width: 0.1),
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.white,
                size: context.sp(22),
              ),
            ),
          ),
        ),
        title: AppText(
          'Product Catlog',
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Obx(() {
        if (controller.isProductsLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          );
        }

        if (controller.productCatlogItems.isEmpty) {
          return Center(
            child: AppText(
              'No products found.',
              fontSize: context.sp(13),
              color: AppColors.sub,
              fontWeight: FontWeight.w500,
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            context.w * 0.025,
            context.h * 0.02,
            context.w * 0.025,
            context.h * 0.02,
          ),
          itemCount: controller.productCatlogItems.length,
          separatorBuilder: (_, __) => SizedBox(height: context.h * 0.015),
          itemBuilder: (context, index) {
            final item = controller.productCatlogItems[index];
            return _buildProductCard(context, item);
          },
        );
      }),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductCatlogItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openProductDetailsSheet(context, item),
      child: Container(
        padding: EdgeInsets.all(context.w * 0.04),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.blueLight.withValues(alpha: 0.6),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(context, item.productImage),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    (item.productName ?? '--').toUpperCase(),
                    fontSize: context.sp(13.5),
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.004),
                  AppText(
                    item.categoryName ?? 'Uncategorized',
                    fontSize: context.sp(12),
                    color: AppColors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                  if (item.variants.isNotEmpty) ...[
                    SizedBox(height: context.h * 0.008),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: item.variants.asMap().entries.map((entry) {
                          final pack = (entry.value.packSize ?? '').trim();
                          if (pack.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Container(
                            margin: EdgeInsets.only(
                              right: entry.key == item.variants.length - 1
                                  ? 0
                                  : context.w * 0.02,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w * 0.025,
                              vertical: context.h * 0.005,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.blueLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: AppText(
                              pack,
                              fontSize: context.sp(10.5),
                              color: AppColors.blueDark_1,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context, String? url) {
    final imageUrl = (url ?? '').trim();
    return SizedBox(
      height: context.h * 0.09,
      width: context.h * 0.08,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: imageUrl.isEmpty
            ? const Icon(Icons.image_outlined, color: AppColors.sub)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.sub,
                ),
              ),
      ),
    );
  }

  void _openProductDetailsSheet(BuildContext context, ProductCatlogItem item) {
    final description = (item.productDescription ?? '').trim();
    final hasDescription = description.isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: EdgeInsets.only(
            left: context.w * 0.045,
            right: context.w * 0.045,
            top: context.h * 0.015,
            bottom: context.h * 0.03,
          ),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: context.w * 0.12,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                SizedBox(height: context.h * 0.02),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductImage(context, item.productImage),
                    SizedBox(width: context.w * 0.03),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            (item.productName ?? '--').toUpperCase(),
                            fontSize: context.sp(14.5),
                            color: AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: context.h * 0.004),
                          AppText(
                            item.categoryName ?? 'Uncategorized',
                            fontSize: context.sp(12.5),
                            color: AppColors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (hasDescription) ...[
                  SizedBox(height: context.h * 0.015),
                  AppText(
                    description,
                    fontSize: context.sp(12.5),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
                SizedBox(height: context.h * 0.02),
                AppText(
                  'Available Pack Sizes',
                  fontSize: context.sp(13),
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: context.h * 0.01),
                if (item.variants.isEmpty)
                  AppText(
                    'No variants available.',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  )
                else
                  Wrap(
                    spacing: context.w * 0.02,
                    runSpacing: context.h * 0.01,
                    children: item.variants.map((variant) {
                      final pack = (variant.packSize ?? '').trim();
                      final price = variant.price;
                      final label = pack.isEmpty
                          ? '₹$price'
                          : '$pack  •  ₹$price';
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.w * 0.03,
                          vertical: context.h * 0.007,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.blueLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: AppText(
                          label,
                          fontSize: context.sp(11.5),
                          color: AppColors.blueDark_1,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: context.h * 0.02),
                SizedBox(
                  width: double.infinity,
                  height: context.h * 0.06,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blueDark_2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: AppText(
                      'Close',
                      fontSize: context.sp(14),
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
