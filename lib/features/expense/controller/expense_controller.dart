import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/expense/model/expense_api_models.dart';
import 'package:tracivo/features/expense/model/expense_entry.dart';
import 'package:tracivo/features/expense/model/expense_type_item.dart';
import 'package:tracivo/features/expense/repo/expense_api_repo.dart';
import 'package:tracivo/widgets/snack_bar.dart';
import 'package:permission_handler/permission_handler.dart';

class ExpenseController extends GetxController {
  ExpenseController();
  final expenseService = ExpenseApiRepository();

  final ImagePicker _imagePicker = ImagePicker();

  final RxString selectedMonth = ''.obs;
  final RxString selectedStatus = 'All'.obs;

  final TextEditingController expenseTitleController = TextEditingController();
  final TextEditingController publicAmountController = TextEditingController();
  final TextEditingController startKmController = TextEditingController();
  final TextEditingController endKmController = TextEditingController();
  final TextEditingController expenseRemarkController = TextEditingController();

  final RxnString selectedExpenseType = RxnString();
  final RxnString selectedExpenseTypeId = RxnString();
  final RxnString selectedTransportMode = RxnString();
  final Rxn<DateTime> selectedExpenseDateTime = Rxn<DateTime>();
  final RxList<String> selectedExpenseImages = <String>[].obs;
  final RxBool isExpenseEditMode = false.obs;
  final RxnString editingExpenseId = RxnString();
  final RxBool isExpenseTypesLoading = false.obs;
  final RxnString expenseTypesError = RxnString();
  final RxBool isMonthlyExpensesLoading = false.obs;
  final RxBool isSavingExpense = false.obs;
  final RxBool isDeletingExpense = false.obs;
  final RxInt formVersion = 0.obs;
  final RxBool isTodaysExpensesLoading = false.obs;
  final RxList<ExpenseEntry> todaysExpenses = <ExpenseEntry>[].obs;

  final List<String> statusFilters = const [
    'All',
    'Pending',
    'Unpaid',
    'Paid',
    'Rejected',
  ];
  final RxList<ExpenseTypeItem> expenseTypeOptions = <ExpenseTypeItem>[].obs;
  final List<String> transportModeOptions = const ['Public', 'Private'];

  final RxMap<String, List<ExpenseEntry>> monthlyExpenses =
      <String, List<ExpenseEntry>>{}.obs;

  List<String> get monthOptions {
    final options = <String>[];
    final now = DateTime.now();
    var cursor = DateTime(2026, 1);
    while (cursor.year < now.year ||
        (cursor.year == now.year && cursor.month <= now.month)) {
      options.add(monthLabelFromDate(cursor));
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    return options.reversed.toList();
  }

  bool get isTravelExpense => selectedExpenseType.value == 'Travel';

  bool get isPublicTravel =>
      isTravelExpense && selectedTransportMode.value == 'Public';

  bool get isPrivateTravel =>
      isTravelExpense && selectedTransportMode.value == 'Private';

  bool get canSaveExpense {
    formVersion.value;
    if (isSavingExpense.value) return false;
    if (selectedExpenseType.value == null) return false;
    if (selectedExpenseDateTime.value == null) return false;
    if (expenseTitleController.text.trim().isEmpty) return false;
    if (selectedExpenseImages.isEmpty) return false;

    if (isTravelExpense) {
      if (selectedTransportMode.value == null) return false;
      if (isPublicTravel) {
        final amount = double.tryParse(publicAmountController.text.trim());
        if (amount == null || amount <= 0) return false;
      }
      if (isPrivateTravel) {
        final startKm = double.tryParse(startKmController.text.trim());
        final endKm = double.tryParse(endKmController.text.trim());
        if (startKm == null || endKm == null) return false;
        if (endKm <= startKm) return false;
        if (selectedExpenseImages.length != 2) return false;
      }
    } else {
      final amount = double.tryParse(publicAmountController.text.trim());
      if (amount == null || amount <= 0) return false;
    }

    return true;
  }

  @override
  void onInit() {
    selectedMonth.value = _currentMonthLabel();
    if (!monthlyExpenses.containsKey(selectedMonth.value)) {
      selectedMonth.value = monthOptions.isNotEmpty ? monthOptions.first : '';
    }
    super.onInit();
  }

  int get selectedMonthIndex => monthOptions.indexOf(selectedMonth.value);

  bool get canGoToPreviousMonth => selectedMonthIndex < monthOptions.length - 1;

  bool get canGoToNextMonth => selectedMonthIndex > 0;

  void goToPreviousMonth() {
    if (!canGoToPreviousMonth) return;
    selectedMonth.value = monthOptions[selectedMonthIndex + 1];
    loadMonthlyExpenseData();
  }

  void goToNextMonth() {
    if (!canGoToNextMonth) return;
    selectedMonth.value = monthOptions[selectedMonthIndex - 1];
    loadMonthlyExpenseData();
  }

  void selectStatus(String status) {
    selectedStatus.value = status;
  }

  List<ExpenseEntry> get filteredExpenses {
    final monthEntries = monthlyExpenses[selectedMonth.value] ?? const [];

    if (selectedStatus.value == 'All') {
      return monthEntries;
    }

    return monthEntries
        .where((entry) => entry.status == selectedStatus.value)
        .toList();
  }

  // Reset the shared add/edit form before opening the expense screen.
  void prepareNewExpense() {
    isExpenseEditMode.value = false;
    editingExpenseId.value = null;
    selectedExpenseType.value = null;
    selectedExpenseTypeId.value = null;
    selectedTransportMode.value = null;
    selectedExpenseDateTime.value = DateTime.now();
    selectedExpenseImages.clear();
    expenseTitleController.clear();
    publicAmountController.clear();
    startKmController.clear();
    endKmController.clear();
    expenseRemarkController.clear();
  }

  // Prefill the shared add/edit form with the selected expense data.
  void prepareEditExpense(ExpenseEntry entry) {
    isExpenseEditMode.value = true;
    editingExpenseId.value = entry.id;
    selectedExpenseType.value = entry.expenseType;
    selectedExpenseTypeId.value = _findExpenseTypeId(entry.expenseType);
    selectedTransportMode.value = entry.transportMode;
    selectedExpenseDateTime.value = entry.dateTime;
    selectedExpenseImages.assignAll(entry.imagePaths);
    expenseTitleController.text = entry.title;
    publicAmountController.text = entry.amount.toStringAsFixed(0);
    startKmController.text = entry.startKm?.toStringAsFixed(0) ?? '';
    endKmController.text = entry.endKm?.toStringAsFixed(0) ?? '';
    expenseRemarkController.text = entry.remark ?? '';
    _editingSnapshot = entry;
  }

  ExpenseEntry? _editingSnapshot;

  void selectExpenseType(String? id) {
    if (id == selectedExpenseTypeId.value) return;
    selectedExpenseTypeId.value = id;
    selectedExpenseType.value = _findExpenseTypeName(id);
    formVersion.value++;

    if (selectedExpenseType.value != 'Travel') {
      selectedTransportMode.value = null;
      publicAmountController.clear();
      startKmController.clear();
      endKmController.clear();
      selectedExpenseImages.clear();
      formVersion.value++;
    }
  }

  void selectTransportMode(String? value) {
    if (value == selectedTransportMode.value) return;
    selectedTransportMode.value = value;
    publicAmountController.clear();
    startKmController.clear();
    endKmController.clear();
    selectedExpenseImages.clear();
    formVersion.value++;
  }

  void _syncSelectedTypeId() {
    if (selectedExpenseType.value == null) return;
    selectedExpenseTypeId.value = _findExpenseTypeId(selectedExpenseType.value);
  }

  String? _findExpenseTypeId(String? name) {
    if (name == null) return null;
    for (final item in expenseTypeOptions) {
      if (item.name.toLowerCase() == name.toLowerCase()) return item.id;
    }
    return null;
  }

  String? _findExpenseTypeName(String? id) {
    if (id == null) return null;
    for (final item in expenseTypeOptions) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  void setExpenseDate(DateTime date) {
    final current = selectedExpenseDateTime.value ?? DateTime.now();
    selectedExpenseDateTime.value = DateTime(
      date.year,
      date.month,
      date.day,
      current.hour,
      current.minute,
    );
    formVersion.value++;
  }

  void setExpenseTime(TimeOfDay time) {
    final current = selectedExpenseDateTime.value ?? DateTime.now();
    selectedExpenseDateTime.value = DateTime(
      current.year,
      current.month,
      current.day,
      time.hour,
      time.minute,
    );
    formVersion.value++;
  }

  void onFormChanged([String? _]) {
    formVersion.value++;
  }

  Future<void> pickExpenseImageFromGallery() async {
    final hasPermission = await _ensureGalleryPermission();
    if (!hasPermission) return;

    if (!_canAddMoreExpenseImages()) return;

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      selectedExpenseImages.add(pickedFile.path);
      formVersion.value++;
    } on MissingPluginException {
      _showPluginRestartMessage();
    } catch (_) {
      AppSnack.error(
        'Gallery access failed',
        'Please allow gallery permission and try again.',
      );
    }
  }

  Future<void> pickExpenseImageFromCamera() async {
    final hasPermission = await _ensureCameraPermission();
    if (!hasPermission) return;

    if (!_canAddMoreExpenseImages()) return;

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      selectedExpenseImages.add(pickedFile.path);
      formVersion.value++;
    } on MissingPluginException {
      _showPluginRestartMessage();
    } catch (_) {
      AppSnack.error(
        'Camera access failed',
        'Please allow camera permission and try again.',
      );
    }
  }

  void removeExpenseImage(int index) {
    if (index < 0 || index >= selectedExpenseImages.length) return;
    selectedExpenseImages.removeAt(index);
    formVersion.value++;
  }

  Future<bool> _ensureGalleryPermission() async {
    final galleryPermission = Permission.photos;

    PermissionStatus status;
    try {
      status = await galleryPermission.status;
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted || status.isLimited) {
      return true;
    }

    try {
      status = await galleryPermission.request();
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted || status.isLimited) {
      return true;
    }

    // Fallback for older Android versions that still rely on storage.
    if (Platform.isAndroid && !status.isPermanentlyDenied) {
      try {
        final storageStatus = await Permission.storage.request();
        if (storageStatus.isGranted) return true;
      } on MissingPluginException {
        _showPluginRestartMessage();
      }
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      AppSnack.info(
        'Permission blocked',
        'Please allow gallery permission in Settings.',
      );
    }
    return false;
  }

  Future<bool> _ensureCameraPermission() async {
    PermissionStatus status;
    try {
      status = await Permission.camera.status;
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted) {
      return true;
    }

    try {
      status = await Permission.camera.request();
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted) {
      return true;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      AppSnack.info(
        'Permission blocked',
        'Please allow camera permission in Settings.',
      );
    }
    return false;
  }

  bool _canAddMoreExpenseImages() {
    final maxCount = isPrivateTravel ? 2 : 1;
    if (selectedExpenseImages.length >= maxCount) {
      AppSnack.info(
        'Image limit reached',
        isPrivateTravel
            ? 'Private travel needs only 2 images.'
            : 'Public travel needs only 1 image.',
      );
      return false;
    }
    return true;
  }

  // Permission dialog removed: we now trigger system permission prompt directly.

  void _showPluginRestartMessage() {
    AppSnack.error(
      'Plugin not ready',
      'Gallery plugin not registered. Stop the app and run it again.',
    );
  }

  /// Get Monthly Expenses
  Future<void> loadMonthlyExpenseData() async {
    if (isMonthlyExpensesLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }
    isMonthlyExpensesLoading.value = true;
    try {
      final monthYear = selectedMonth.value.isNotEmpty
          ? selectedMonth.value
          : _currentMonthLabel();
      final date = _monthLabelToDate(monthYear);
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      final response = await expenseService.getExpensesAPI(
        userId: userId,
        month: month,
        year: year,
      );
      response.fold(
        (l) {
          expenseTypesError.value = l;
          AppSnack.error('Error', l);
        },
        (r) async {
          _applyMonthlyExpenses(monthYear, r);
        },
      );
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isMonthlyExpensesLoading.value = false;
    }
  }

  Future<void> loadTodaysExpenses() async {
    if (isTodaysExpensesLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    isTodaysExpensesLoading.value = true;
    todaysExpenses.clear();
    try {
      final date = _formatDateForApi(DateTime.now());
      final response = await expenseService.getExpensesAPI(
        userId: userId,
        date: date,
      );
      response.fold(
        (l) => AppSnack.error('Error', l),
        (r) async {
          final entries = r.map(_mapExpenseApiItem).toList();
          entries.sort((a, b) => b.dateTime.compareTo(a.dateTime));
          todaysExpenses.assignAll(entries);
        },
      );
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isTodaysExpensesLoading.value = false;
    }
  }

  /// Monthly Filter
  void _applyMonthlyExpenses(
    String monthLabel,
    List<ExpenseApiItem> items,
  ) {
    final entries = items.map(_mapExpenseApiItem).toList();
    entries.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    monthlyExpenses
      ..clear()
      ..addAll({monthLabel: entries});
    monthlyExpenses.refresh();
  }

  ExpenseEntry _mapExpenseApiItem(ExpenseApiItem item) {
    final dateTime =
        _parseExpenseDate(item.expenseDatetime ?? item.datetime) ??
        DateTime.now();
    final amount = _parseDouble(item.amount) ?? _parseDouble(item.totalKm) ?? 0;
    return ExpenseEntry(
      id: item.id ?? '',
      dateTime: dateTime,
      expenseType:
          item.expenseTypeName ??
          _findExpenseTypeName(item.expenseTypeId) ??
          item.expenseTypeId ??
          'Other',
      title: item.title ?? '',
      amount: amount,
      status: item.status ?? 'Pending',
      transportMode: item.transportMode,
      startKm: _parseDouble(item.startKm),
      endKm: _parseDouble(item.endKm),
      remark: item.remark?.trim().isEmpty ?? true ? null : item.remark,
      imagePaths: item.expenseImages,
    );
  }

  DateTime? _parseExpenseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.split(' ');
    if (parts.isEmpty) return null;
    final dateParts = parts[0].split('-');
    if (dateParts.length != 3) return null;
    final year = int.tryParse(dateParts[0]);
    final month = int.tryParse(dateParts[1]);
    final day = int.tryParse(dateParts[2]);
    if (year == null || month == null || day == null) return null;
    int hour = 0;
    int minute = 0;
    int second = 0;
    if (parts.length > 1) {
      final timeParts = parts[1].split(':');
      if (timeParts.length >= 2) {
        hour = int.tryParse(timeParts[0]) ?? 0;
        minute = int.tryParse(timeParts[1]) ?? 0;
        if (timeParts.length > 2) {
          second = int.tryParse(timeParts[2]) ?? 0;
        }
      }
    }
    return DateTime(year, month, day, hour, minute, second);
  }

  double? _parseDouble(String? value) {
    if (value == null) return null;
    return double.tryParse(value.trim());
  }

  /// Load Expense Type
  Future<void> loadExpenseTypes() async {
    if (isExpenseTypesLoading.value) return;
    isExpenseTypesLoading.value = true;
    expenseTypesError.value = null;
    try {
      final response = await expenseService.getExpenseTypesAPI();
      response.fold(
        (l) {
          expenseTypesError.value = l;
          AppSnack.error('Error', l);
        },
        (r) async {
          expenseTypeOptions.assignAll(r);
          _syncSelectedTypeId();
        },
      );
    } catch (_) {
      expenseTypesError.value = 'Something went wrong. Please try again later.';
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isExpenseTypesLoading.value = false;
    }
  }

  /// Add / Edit Expense
  void saveExpense() {
    if (isSavingExpense.value) return;
    final expenseType = selectedExpenseType.value;
    final expenseTypeId = selectedExpenseTypeId.value;
    final title = expenseTitleController.text.trim();
    final dateTime = selectedExpenseDateTime.value;

    if (expenseType == null) {
      AppSnack.info('Expense type required', 'Please select expense type.');
      return;
    }

    if (isTravelExpense && selectedTransportMode.value == null) {
      AppSnack.info('Transport mode required', 'Please select transport mode.');
      return;
    }

    if (!isTravelExpense) {
      final amount = double.tryParse(publicAmountController.text.trim());
      if (amount == null || amount <= 0) {
        AppSnack.info('Amount required', 'Please enter a valid amount.');
        return;
      }
    }

    if (selectedExpenseImages.isEmpty) {
      AppSnack.info(
        'Image required',
        'Please add at least 1 gallery image.',
      );
      return;
    }

    if (isPublicTravel) {
      final publicAmount = double.tryParse(publicAmountController.text.trim());

      if (publicAmount == null || publicAmount <= 0) {
        AppSnack.info('Amount required', 'Please enter a valid amount.');
        return;
      }
    }

    if (isPrivateTravel) {
      final startKm = double.tryParse(startKmController.text.trim());
      final endKm = double.tryParse(endKmController.text.trim());

      if (startKm == null || endKm == null) {
        AppSnack.info('KM required', 'Please enter start and end km.');
        return;
      }

      if (endKm <= startKm) {
        AppSnack.info(
          'Invalid KM range',
          'End km should be greater than start km.',
        );
        return;
      }

      if (selectedExpenseImages.length != 2) {
        AppSnack.info(
          'Images required',
          'Please add exactly 2 gallery images for private travel.',
        );
        return;
      }
    }

    if (title.isEmpty) {
      AppSnack.info('Title required', 'Please enter title.');
      return;
    }

    if (dateTime == null) {
      AppSnack.info('Date & time required', 'Please select date and time.');
      return;
    }

    if (expenseTypeId == null || expenseTypeId.isEmpty) {
      AppSnack.info('Expense type required', 'Please select expense type.');
      return;
    }

    if (isExpenseEditMode.value &&
        (editingExpenseId.value == null ||
            editingExpenseId.value!.trim().isEmpty)) {
      AppSnack.error('Expense missing', 'Expense id is required to update.');
      return;
    }

    final newExpense = ExpenseEntry(
      id:
          editingExpenseId.value ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      dateTime: dateTime,
      expenseType: expenseType,
      title: title,
      amount: _resolveExpenseAmount(),
      status: isExpenseEditMode.value ? _currentEditingStatus() : 'Pending',
      transportMode: selectedTransportMode.value,
      startKm: _parseOptionalDouble(startKmController.text),
      endKm: _parseOptionalDouble(endKmController.text),
      remark: expenseRemarkController.text.trim().isEmpty
          ? null
          : expenseRemarkController.text.trim(),
      imagePaths: selectedExpenseImages.toList(),
    );

    if (isExpenseEditMode.value && !_hasExpenseChanged(newExpense)) {
      AppSnack.info('No changes', 'Please update something before saving.');
      return;
    }

    _submitExpenseApi(newExpense, expenseTypeId);
  }

  bool _hasExpenseChanged(ExpenseEntry updated) {
    final original = _editingSnapshot;
    if (original == null) return true;
    return original.expenseType != updated.expenseType ||
        original.title != updated.title ||
        original.amount != updated.amount ||
        original.transportMode != updated.transportMode ||
        original.startKm != updated.startKm ||
        original.endKm != updated.endKm ||
        original.remark != updated.remark ||
        original.dateTime != updated.dateTime ||
        !_sameList(original.imagePaths, updated.imagePaths);
  }

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// API Call for Save & Edit
  Future<void> _submitExpenseApi(
    ExpenseEntry expense,
    String expenseTypeId,
  ) async {
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    isSavingExpense.value = true;
    try {
      final expenseId = isExpenseEditMode.value ? editingExpenseId.value : null;
      final amount = isPrivateTravel
          ? ''
          : (double.tryParse(publicAmountController.text.trim()) ?? 0)
                .toString();

      final response = await expenseService.addEditExpenseAPI(
        expenseId: expenseId,
        expenseTypeId: expenseTypeId,
        title: expense.title,
        transportMode: expense.transportMode ?? '',
        startKm: expense.startKm?.toString() ?? '',
        endKm: expense.endKm?.toString() ?? '',
        remark: expense.remark ?? '',
        expenseDatetime: _formatExpenseDateTimeForApi(expense.dateTime),
        amount: amount,
        expenseImages: _buildExpenseFiles(expense.imagePaths),
        location: const [],
        userId: userId,
      );

      response.fold((l) => AppSnack.error('Error', l), (r) async {
        final newId = _extractExpenseId(r);
        final updated = expense.copyWith(
          id: newId ?? expense.id,
          status: isExpenseEditMode.value ? expense.status : 'Pending',
        );
        _upsertExpenseLocally(updated);
        AppSnack.success(
          isExpenseEditMode.value ? 'Expense updated' : 'Expense added',
          '${updated.expenseType} | ${updated.title}',
        );
        if (Get.isOverlaysOpen) {
          Get.back(result: true, closeOverlays: true);
        } else {
          Get.back(result: true);
        }
      });
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isSavingExpense.value = false;
    }
  }

  void _upsertExpenseLocally(ExpenseEntry expense) {
    final monthLabel = monthLabelFromDate(expense.dateTime);
    final monthEntries = List<ExpenseEntry>.from(
      monthlyExpenses[monthLabel] ?? [],
    );
    final existingIndex = monthEntries.indexWhere(
      (entry) => entry.id == expense.id,
    );

    if (existingIndex >= 0) {
      monthEntries[existingIndex] = expense;
    } else {
      monthEntries.insert(0, expense);
    }

    if (isExpenseEditMode.value) {
      _removeExpenseFromOtherMonths(expense.id, keepMonth: monthLabel);
    }

    monthlyExpenses[monthLabel] = monthEntries;
    monthlyExpenses.refresh();
    selectedMonth.value = monthLabel;

    final today = DateTime.now();
    final isToday =
        expense.dateTime.year == today.year &&
        expense.dateTime.month == today.month &&
        expense.dateTime.day == today.day;
    if (isToday) {
      final todayEntries = List<ExpenseEntry>.from(todaysExpenses);
      final todayIndex = todayEntries.indexWhere(
        (entry) => entry.id == expense.id,
      );
      if (todayIndex >= 0) {
        todayEntries[todayIndex] = expense;
      } else {
        todayEntries.insert(0, expense);
      }
      todaysExpenses.assignAll(todayEntries);
    }
  }

  List<File> _buildExpenseFiles(List<String> paths) {
    return paths
        .where((path) => !_isNetworkPath(path))
        .map(File.new)
        .toList();
  }

  bool _isNetworkPath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null) return false;
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  String _formatExpenseDateTimeForApi(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final m = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    final ss = dateTime.second.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm:$ss';
  }

  String _formatDateForApi(DateTime dateTime) {
    final d = dateTime.day.toString().padLeft(2, '0');
    final m = dateTime.month.toString().padLeft(2, '0');
    return '$d-$m-${dateTime.year}';
  }

  String? _extractExpenseId(Map<String, dynamic> data) {
    final direct = data['expense_id'] ?? data['expenseId'] ?? data['id'];
    if (direct == null) return null;
    final id = direct.toString().trim();
    return id.isEmpty ? null : id;
  }

  /// Delete Expense permanantely
  Future<void> deleteExpense(String expenseId) async {
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    try {
      isDeletingExpense.value = true;
      final response = await expenseService.deleteExpenseAPI(
        expenseId: expenseId,
        userId: userId,
      );
      response.fold(
        (l) => AppSnack.error('Error', l),
        (r) async {
          for (final month in monthlyExpenses.keys.toList()) {
            final entries =
                List<ExpenseEntry>.from(monthlyExpenses[month] ?? []);
            final updatedEntries = entries
                .where((entry) => entry.id != expenseId)
                .toList();

            if (updatedEntries.length != entries.length) {
              monthlyExpenses[month] = updatedEntries;
            }
          }

          monthlyExpenses.refresh();
          AppSnack.success(
            'Deleted',
            'Expense deleted successfully.',
          );
        },
      );
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isDeletingExpense.value = false;
    }
  }

  void _removeExpenseFromOtherMonths(
    String expenseId, {
    required String keepMonth,
  }) {
    for (final month in monthlyExpenses.keys.toList()) {
      if (month == keepMonth) continue;
      final entries = List<ExpenseEntry>.from(monthlyExpenses[month] ?? []);
      final updatedEntries = entries
          .where((entry) => entry.id != expenseId)
          .toList();
      if (updatedEntries.length != entries.length) {
        monthlyExpenses[month] = updatedEntries;
      }
    }
  }

  String monthLabelFromDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String formatExpenseDate(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dateTime.day.toString().padLeft(2, '0')} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  String formatExpenseTime(DateTime dateTime) {
    final hour = dateTime.hour == 0
        ? 12
        : dateTime.hour > 12
        ? dateTime.hour - 12
        : dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final meridiem = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $meridiem';
  }

  String formatExpenseDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Select date & time';
    return '${formatExpenseDate(dateTime)}, ${formatExpenseTime(dateTime)}';
  }

  String formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  double _resolveExpenseAmount() {
    if (isPublicTravel) {
      return double.tryParse(publicAmountController.text.trim()) ?? 0;
    }

    if (isPrivateTravel) {
      final startKm = double.tryParse(startKmController.text.trim()) ?? 0;
      final endKm = double.tryParse(endKmController.text.trim()) ?? 0;
      return endKm > startKm ? endKm - startKm : 0;
    }

    return double.tryParse(publicAmountController.text.trim()) ?? 0;
  }

  String _currentEditingStatus() {
    for (final monthEntries in monthlyExpenses.values) {
      for (final entry in monthEntries) {
        if (entry.id == editingExpenseId.value) {
          return entry.status;
        }
      }
    }
    return 'Pending';
  }

  double? _parseOptionalDouble(String value) {
    final parsed = double.tryParse(value.trim());
    return parsed;
  }

  String _currentMonthLabel() {
    return monthLabelFromDate(DateTime.now());
  }

  DateTime _monthLabelToDate(String label) {
    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    final parts = label.split(' ');
    final month = months[parts.first] ?? 1;
    final year = int.tryParse(parts.last) ?? 1970;
    return DateTime(year, month);
  }

  @override
  void onClose() {
    expenseTitleController.dispose();
    publicAmountController.dispose();
    startKmController.dispose();
    endKmController.dispose();
    expenseRemarkController.dispose();
    super.onClose();
  }
}
