import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/collection/model/collection_distributor.dart';
import 'package:tracivo/features/order/controller/order_controller.dart';
import 'package:tracivo/features/order/model/order_item.dart';
import 'package:tracivo/features/order/model/order_product.dart';
import 'package:tracivo/features/order/model/order_stock_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  OrderController get controller {
    if (Get.isRegistered<OrderController>()) {
      return Get.find<OrderController>();
    }
    return Get.put(OrderController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.w * 0.025,
          context.h * 0.02,
          context.w * 0.025,
          context.h * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    icon: Icons.person_outline,
                    title: 'Select Distributor',
                    isRequired: true,
                  ),
                  SizedBox(height: context.h * 0.014),
                  _buildDistributorField(context),
                ],
              ),
            ),
            SizedBox(height: context.h * 0.02),
            _buildSectionCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    icon: Icons.search_rounded,
                    title: 'Search Product',
                  ),
                  SizedBox(height: context.h * 0.014),
                  _buildSearchArea(context),
                ],
              ),
            ),
            SizedBox(height: context.h * 0.02),
            _buildSectionCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderItemsHeader(context),
                  SizedBox(height: context.h * 0.012),
                  _buildOrderTable(context),
                ],
              ),
            ),
            SizedBox(height: context.h * 0.02),
            _buildSectionCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    icon: Icons.receipt_long_outlined,
                    title: 'Order Preview',
                  ),
                  SizedBox(height: context.h * 0.012),
                  _buildPreviewCard(context),
                ],
              ),
            ),
            SizedBox(height: context.h * 0.022),
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorDropdown(BuildContext context) {
    final selectedVendor = controller.selectedVendor.value;

    return SizedBox(
      height: context.h * 0.06,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDistributorSheet(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: context.w * 0.035),
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.sub, size: 20),
              SizedBox(width: context.w * 0.02),
              Expanded(
                child: AppText(
                  selectedVendor?.name ?? 'Search distributor...',
                  fontSize: context.sp(14),
                  color: selectedVendor == null
                      ? AppColors.hint
                      : AppColors.text,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (selectedVendor != null)
                IconButton(
                  onPressed: controller.clearVendor,
                  icon: const Icon(Icons.close_rounded, color: AppColors.sub),
                )
              else
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.sub,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistributorField(BuildContext context) {
    final vendor = controller.selectedVendor.value;
    if (vendor == null) {
      return _buildVendorDropdown(context);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openDistributorSheet(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.015,
        ),
        decoration: BoxDecoration(
          color: AppColors.greenLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.green.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.045,
              width: context.h * 0.045,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.storefront_outlined,
                color: AppColors.green,
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: AppText(
                vendor.name,
                fontSize: context.sp(14),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AppText(
              'Change',
              fontSize: context.sp(12.5),
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDistributorSheet(BuildContext context) async {
    final searchController = TextEditingController();
    controller.vendorQuery.value = '';
    controller.vendors.clear();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final mediaQuery = MediaQuery.of(sheetContext);
        final topGap = context.h * 0.06;
        final usableHeight = mediaQuery.size.height - topGap;

        return SafeArea(
          child: Container(
            height: usableHeight,
            width: double.infinity,
            margin: EdgeInsets.only(top: topGap),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Obx(() {
              final vendors = controller.vendors;
              final remainingChars =
                  OrderController.minSearchLength -
                  controller.vendorQuery.value.trim().length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Center(
                    child: AppText(
                      'Select Distributor',
                      textAlign: TextAlign.center,
                      fontSize: context.sp(16),
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.h * 0.015),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      autofocus: true,
                      controller: searchController,
                      onChanged: controller.distributorSearchOption,
                      decoration: _inputDecoration(
                        hint: 'Search by name or number...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.sub,
                        ),
                        suffixIcon: searchController.text.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  controller.distributorSearchOption('');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.sub,
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.h * 0.015),
                  Expanded(
                    child: controller.isDistributorLoading.value
                        ? const Center(child: CircularProgressIndicator())
                        : controller.vendorQuery.value.trim().isEmpty
                        ? Center(
                            child: AppText(
                              'Search distributor to continue.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : !controller.hasMinVendorQuery
                        ? Center(
                            child: AppText(
                              'Type $remainingChars more character${remainingChars > 1 ? 's' : ''} to search.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : vendors.isEmpty
                        ? Center(
                            child: AppText(
                              'No distributor found.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: vendors.length,
                            itemBuilder: (context, index) {
                              final vendor = vendors[index];
                              return Container(
                                margin: EdgeInsets.only(
                                  bottom: index == vendors.length - 1 ? 0 : 8,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    controller.selectVendor(vendor);
                                    Navigator.pop(sheetContext);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.w * 0.035,
                                      vertical: context.h * 0.014,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: context.h * 0.05,
                                          width: context.h * 0.05,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors.blueLight,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.person_outline_rounded,
                                            color: AppColors.blue,
                                            size: 22,
                                          ),
                                        ),
                                        SizedBox(width: context.w * 0.03),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AppText(
                                                vendor.name,
                                                fontSize: context.sp(14),
                                                color: AppColors.text,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              SizedBox(
                                                height: context.h * 0.004,
                                              ),
                                              AppText(
                                                _buildVendorSubtitle(vendor),
                                                fontSize: context.sp(12),
                                                color: AppColors.sub,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: context.w * 0.02),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: context.w * 0.05,
                                            vertical: context.h * 0.012,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.blue,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: AppText(
                                            'Select',
                                            fontSize: context.sp(13),
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildSearchArea(BuildContext context) {
    final hasVendor = controller.selectedVendor.value != null;
    final suggestions = controller.filteredProducts;
    final hasMinSearchQuery = controller.hasMinSearchQuery;
    final remainingChars =
        OrderController.minSearchLength -
        controller.searchQuery.value.trim().length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextFieldCard(
          context: context,
          child: TextField(
            controller: controller.searchController,
            enabled: hasVendor,
            onChanged: controller.onSearchChanged,
            decoration: _inputDecoration(
              hint: hasVendor
                  ? 'Search product...'
                  : 'Select distributor first...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.sub,
              ),
              suffixIcon: controller.searchQuery.value.isEmpty
                  ? null
                  : IconButton(
                      onPressed: controller.clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.sub,
                      ),
                    ),
            ),
          ),
        ),
        SizedBox(height: context.h * 0.012),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.white,
            border: Border.all(color: AppColors.border),
          ),
          child: controller.searchQuery.value.trim().isEmpty
              ? Padding(
                  padding: EdgeInsets.all(context.w * 0.04),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.sub,
                        size: 18,
                      ),
                      SizedBox(width: context.w * 0.02),
                      Expanded(
                        child: AppText(
                          'Type at least 3 characters to search products',
                          fontSize: context.sp(13),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : !hasMinSearchQuery
              ? Padding(
                  padding: EdgeInsets.all(context.w * 0.04),
                  child: AppText(
                    'Type $remainingChars more character${remainingChars > 1 ? 's' : ''} to search.',
                    fontSize: context.sp(13),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                  ),
                )
              : controller.isProductsLoading.value
              ? Padding(
                  padding: EdgeInsets.all(context.w * 0.04),
                  child: const Center(child: CircularProgressIndicator()),
                )
              : suggestions.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(context.w * 0.04),
                  child: AppText(
                    'No matching product found for this vendor.',
                    fontSize: context.sp(13),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  children: suggestions
                      .asMap()
                      .entries
                      .map(
                        (entry) => _buildSuggestionTile(
                          context: context,
                          product: entry.value,
                          isLast: entry.key == suggestions.length - 1,
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  String _buildVendorSubtitle(CollectionDistributor vendor) {
    final address = vendor.addressLabel;
    final contact = vendor.contactNo?.trim();
    if (contact != null && contact.isNotEmpty) {
      return '$address • $contact';
    }
    return address;
  }

  Widget _buildSuggestionTile({
    required BuildContext context,
    required OrderProduct product,
    required bool isLast,
  }) {
    final isOutOfStock = product.currentStock == 0;
    final isAdded = controller.isProductAdded(product);

    return InkWell(
      onTap: () => controller.addProduct(product),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.035,
          vertical: context.h * 0.012,
        ),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: AppColors.border, width: 0.8),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    "${product.name} ${product.packSize}",
                    fontSize: context.sp(12.5),
                    color: AppColors.text,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(height: context.h * 0.003),

                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w500,
                        color: AppColors.text,
                      ),
                      children: isOutOfStock
                          ? [
                              TextSpan(
                                text: 'Out of Stock  ',
                                style: const TextStyle(color: AppColors.orange),
                              ),
                              TextSpan(
                                text: controller.formatCurrency(product.price),
                              ),
                            ]
                          : [
                              TextSpan(
                                text: 'Stock: ${product.currentStock}   ',
                              ),
                              TextSpan(
                                text: controller.formatCurrency(product.price),
                              ),
                            ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.w * 0.04,
                vertical: context.h * 0.01,
              ),
              decoration: BoxDecoration(
                color: isAdded ? AppColors.green : AppColors.blue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isAdded ? AppColors.green : AppColors.blue,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAdded ? Icons.check_rounded : Icons.add_rounded,
                    size: context.sp(14),
                    color: AppColors.white,
                  ),
                  SizedBox(width: context.w * 0.012),
                  AppText(
                    isAdded ? 'Added' : 'Add',
                    fontSize: context.sp(12),
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTable(BuildContext context) {
    final items = controller.orderItems;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (items.isEmpty)
            _buildEmptyOrderItems(context)
          else
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(color: AppColors.blueDark_2),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: _OrderHeaderCell(
                          'Product',
                          textAlign: TextAlign.left,
                          color: AppColors.white,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: _OrderHeaderCell(
                          'Stock',
                          color: AppColors.white,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: _OrderHeaderCell('Qty', color: AppColors.white),
                      ),
                      Expanded(
                        flex: 3,
                        child: _OrderHeaderCell(
                          'Total',
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                ...items.asMap().entries.map(
                  (entry) => _OrderTableRow(
                    item: entry.value,
                    isLast: entry.key == items.length - 1,
                    onIncrement: () => controller.incrementQuantity(entry.key),
                    onDecrement: () => controller.decrementQuantity(entry.key),
                    onRemove: () => controller.removeProduct(entry.key),
                    onStockTap: () =>
                        _openStockAvailabilitySheet(context, entry.value),
                    currencyText: controller.formatCurrency,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildOrderItemsHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          height: context.h * 0.042,
          width: context.h * 0.042,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.blue,
            size: 18,
          ),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: AppText(
            'Order Items',
            fontSize: context.sp(15),
            color: AppColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.w * 0.03,
            vertical: context.h * 0.004,
          ),
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: AppText(
            '${controller.selectedProductCount} products',
            fontSize: context.sp(12),
            color: AppColors.blue,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  void _openStockAvailabilitySheet(BuildContext context, OrderItem item) {
    final packSize = item.product.packSize.trim();
    final title =
        '${item.product.name.toUpperCase()}${packSize.isNotEmpty ? ' $packSize' : ''}';
    final totalStock = item.product.currentStock;
    final hasStock = totalStock > 0;
    controller.resetStockDetails();
    if (hasStock) {
      controller.loadStockAvailability(
        productId: item.product.id,
        variantId: item.product.variantId,
      );
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Obx(
          () {
            final stockData = controller.stockDetails.value;
            final isLoading = controller.isStockLoading.value;
            final error = controller.stockError.value;
            final warehouses = stockData?.warehouses ?? [];
            final resolvedTotalStock = stockData?.totalStock ?? totalStock;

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
                    SizedBox(height: context.h * 0.015),
                    AppText(
                      title,
                      fontSize: context.sp(15.5),
                      color: AppColors.text,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: context.h * 0.001),
                    AppText(
                      'Warehouse-wise stock availability',
                      fontSize: context.sp(13),
                      color: AppColors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                    SizedBox(height: context.h * 0.016),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w * 0.03,
                        vertical: context.h * 0.008,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blueLight,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: AppColors.blueDark_1,
                          ),
                          SizedBox(width: context.w * 0.015),
                          AppText(
                            'Total Stock: $resolvedTotalStock units',
                            fontSize: context.sp(13),
                            color: AppColors.blueDark_1,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: context.h * 0.02),
                    if (!hasStock) ...[
                      _buildNoStockView(context),
                    ] else if (isLoading) ...[
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: context.h * 0.03,
                          ),
                          child: const CircularProgressIndicator(
                            color: AppColors.blue,
                          ),
                        ),
                      ),
                    ] else if (error.isNotEmpty) ...[
                      _buildNoStockView(
                        context,
                        message: error,
                      ),
                    ] else if (warehouses.isEmpty) ...[
                      _buildNoStockView(context),
                    ] else ...[
                      ...warehouses.map(
                        (warehouse) => Container(
                          margin: EdgeInsets.only(bottom: context.h * 0.012),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w * 0.035,
                            vertical: context.h * 0.014,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.colorF0F4F8,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.blueLight.withValues(
                                  alpha: 0.6,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: context.h * 0.045,
                                width: context.h * 0.045,
                                decoration: BoxDecoration(
                                  color: AppColors.blueE8F2FB,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.local_shipping_outlined,
                                  color: AppColors.blue,
                                ),
                              ),
                              SizedBox(width: context.w * 0.03),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      warehouse.warehouseName ?? '--',
                                      fontSize: context.sp(13),
                                      color: AppColors.text,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    SizedBox(height: context.h * 0.004),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: AppColors.sub,
                                        ),
                                        SizedBox(width: context.w * 0.01),
                                        Expanded(
                                          child: AppText(
                                            _buildWarehouseLocation(warehouse),
                                            fontSize: context.sp(11.5),
                                            color: AppColors.sub,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Builder(
                                builder: (context) {
                                  final stock = warehouse.stock;
                                  final inStock = stock > 0;
                                  return Container(
                                    height: context.h * 0.04,
                                    width: context.h * 0.06,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: inStock
                                          ? AppColors.greenLight
                                          : AppColors.redLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: AppText(
                                      inStock ? '$stock' : 'Out',
                                      fontSize: context.sp(11.5),
                                      color: inStock
                                          ? AppColors.green
                                          : AppColors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: context.h * 0.01),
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
      },
    );
  }

  Widget _buildNoStockView(
    BuildContext context, {
    String message = 'No stocks available',
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.02,
      ),
      margin: EdgeInsets.only(bottom: context.h * 0.01),
      decoration: BoxDecoration(
        color: AppColors.colorF0F4F8,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.sub,
          ),
          SizedBox(width: context.w * 0.03),
          Expanded(
            child: AppText(
              message,
              fontSize: context.sp(12.5),
              color: AppColors.sub,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _buildWarehouseLocation(OrderWarehouse warehouse) {
    final parts = <String>[];
    if ((warehouse.tehsil ?? '').trim().isNotEmpty) {
      parts.add(warehouse.tehsil!.trim());
    }
    if ((warehouse.district ?? '').trim().isNotEmpty) {
      parts.add(warehouse.district!.trim());
    }
    if ((warehouse.state ?? '').trim().isNotEmpty) {
      parts.add(warehouse.state!.trim());
    }
    if (parts.isEmpty) return '--';
    return parts.join(' · ');
  }

  Widget _buildEmptyOrderItems(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.035,
      ),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: context.sp(40),
            color: AppColors.border,
          ),
          SizedBox(height: context.h * 0.01),
          Center(
            child: AppText(
              'Search and add products above\nThey\'ll appear here',
              fontSize: context.sp(13),
              color: AppColors.sub,
              fontWeight: FontWeight.w500,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context) {
    return Column(
      children: [
        _buildSummaryRow(
          context: context,
          label: 'Selected Products',
          value: controller.selectedProductCount.toString(),
        ),
        Divider(height: context.h * 0.02, color: AppColors.border),

        _buildSummaryRow(
          context: context,
          label: 'Total Items (Qty)',
          value: controller.totalQuantity.toString(),
        ),
        Divider(height: context.h * 0.02, color: AppColors.border),
        _buildSummaryRow(
          context: context,
          label: 'Sub Total',
          value: controller.formatCurrency(controller.totalAmount),
        ),
        Divider(height: context.h * 0.02, color: AppColors.border),

        _buildSummaryRow(
          context: context,
          label: 'Total GST',
          value: controller.formatCurrency(controller.estimatedGst),
          valueColor: AppColors.blue,
        ),
        SizedBox(height: context.h * 0.02),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: context.w * 0.04,
            vertical: context.h * 0.018,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.blueDark_2, AppColors.blueDark],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              AppText(
                'Grand Total',
                fontSize: context.sp(14),
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
              const Spacer(),
              AppText(
                controller.formatCurrency(controller.grandTotal),
                fontSize: context.sp(18),
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ],
          ),
        ),
        SizedBox(height: context.h * 0.012),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: context.w * 0.03,
            vertical: context.h * 0.012,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6DB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF2D08A)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.orange,
                size: 18,
              ),
              SizedBox(width: context.w * 0.02),
              Expanded(
                child: AppText(
                  'GST calculated per product rate (5% / 12% / 18% as applicable)',
                  fontSize: context.sp(12),
                  color: AppColors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow({
    required BuildContext context,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.h * 0.001),
      child: Row(
        children: [
          Expanded(
            child: AppText(
              label,
              fontSize: context.sp(13),
              color: AppColors.sub,
              fontWeight: FontWeight.w600,
            ),
          ),
          AppText(
            value,
            fontSize: context.sp(14),
            color: valueColor ?? AppColors.text,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: context.h * 0.065,
        child: ElevatedButton(
          onPressed: controller.canSubmit ? controller.submitOrder : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.blue,
            disabledBackgroundColor: AppColors.blue,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: controller.isSubmitting.value
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_rounded, color: AppColors.white),
                    SizedBox(width: context.w * 0.02),
                    AppText(
                      'Submit Order',
                      fontSize: context.sp(15),
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: context.w * 0.045,
        horizontal: context.w * 0.02,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.blueRing,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isRequired = false,
  }) {
    return Row(
      children: [
        Container(
          height: context.h * 0.042,
          width: context.h * 0.042,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.blue),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: Row(
            children: [
              AppText(
                title,
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
              if (isRequired)
                AppText(
                  ' *',
                  fontSize: context.sp(14),
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextFieldCard({
    required BuildContext context,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.hint, fontWeight: FontWeight.w500),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.blueLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class _OrderHeaderCell extends StatelessWidget {
  final String label;
  final TextAlign textAlign;
  final Color color;

  const _OrderHeaderCell(
    this.label, {
    this.textAlign = TextAlign.center,
    this.color = AppColors.sub,
  });

  @override
  Widget build(BuildContext context) {
    return AppText(
      label,
      fontSize: context.sp(12),
      color: color,
      fontWeight: FontWeight.w600,
      textAlign: textAlign,
    );
  }
}

class _OrderTableRow extends StatelessWidget {
  final OrderItem item;
  final bool isLast;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onStockTap;
  final String Function(double amount) currencyText;

  const _OrderTableRow({
    required this.item,
    required this.isLast,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onStockTap,
    required this.currencyText,
  });

  @override
  Widget build(BuildContext context) {
    final stockColor = item.product.currentStock > 0
        ? AppColors.green
        : AppColors.orange;
    final stockBg = item.product.currentStock > 0
        ? AppColors.greenLight
        : AppColors.orange.withValues(alpha: 0.2);
    final priceLabel = _formatNoDecimals(item.product.price);

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.w * 0.012,
        context.h * 0.015,
        context.w * 0.015,
        context.h * 0.015,
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    item.product.name.toUpperCase(),
                    fontSize: context.sp(11),
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                    textAlign: TextAlign.left,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: context.h * 0.005),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        if (item.product.packSize.isNotEmpty) ...[
                          _buildTag(
                            context,
                            item.product.packSize,
                            AppColors.blueLight,
                            AppColors.sub,
                          ),
                          SizedBox(width: context.w * 0.005),
                        ],
                        _buildTag(
                          context,
                          priceLabel,
                          AppColors.blueLight,
                          AppColors.sub,
                        ),
                        SizedBox(width: context.w * 0.005),
                        _buildTag(
                          context,
                          // '${item.product.gstRate.toStringAsFixed(0)}%',
                          "18%",
                          const Color(0xFFFFE7BF),
                          AppColors.orange,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: InkWell(
                onTap: onStockTap,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w * 0.03,
                    vertical: context.h * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: stockBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: AppText(
                    '${item.product.currentStock}',
                    fontSize: context.sp(12),
                    color: stockColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: SizedBox(
                width: context.w * 0.3,
                height: context.h * 0.04,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      color: AppColors.white,
                    ),
                    child: Row(
                      children: [
                        _buildQtySegment(
                          context: context,
                          icon: Icons.remove_rounded,
                          bgColor: AppColors.redLight,
                          iconColor: AppColors.red,
                          onTap: onDecrement,
                        ),
                        Expanded(
                          child: Center(
                            child: AppText(
                              item.quantity.toString(),
                              fontSize: context.sp(12),
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _buildQtySegment(
                          context: context,
                          icon: Icons.add_rounded,
                          bgColor: AppColors.blueLight,
                          iconColor: AppColors.blue,
                          onTap: onIncrement,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: context.w * 0.1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: AppText(
                          _formatNoDecimals(item.subTotal),
                          fontSize: context.sp(12),
                          color: AppColors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: context.w * 0.008),
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(8),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: context.sp(16),
                        color: AppColors.sub,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(BuildContext context, String label, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.015,
        vertical: context.h * 0.003,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: AppText(
        label,
        fontSize: context.sp(10),
        color: fg,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _formatNoDecimals(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  Widget _buildQtySegment({
    required BuildContext context,
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: context.w * 0.06,
        height: double.infinity,
        color: bgColor,
        alignment: Alignment.center,
        child: Icon(icon, size: context.sp(16), color: iconColor),
      ),
    );
  }
}
