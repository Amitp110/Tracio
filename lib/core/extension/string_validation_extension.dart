@Deprecated('Do not use this file directly. Use core.dart instead.')
library;

extension StringValidation on String? {
  bool get isNullOrEmpty {
    return this?.trim().isEmpty ?? true;
  }

  bool get isNotNullOrEmpty {
    return this?.trim().isNotEmpty ?? false;
  }

  /// PHONE NUMBER VALIDATION
  bool get isValidPhone {
    final value = this?.trim() ?? '';
    return RegExp(r'^\d{10}$').hasMatch(value);
  }

  /// EMAIL VALIDATION
  bool get isValidEmail {
    final value = this?.trim() ?? '';
    if (value.isEmpty) return false;
    return RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(value);
  }

  bool get isInvalidEmail {
    final value = this?.trim() ?? '';
    if (value.isEmpty) return true;

    return !RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(value);
  }

  /// PASSWORD VALIDATION
  bool get isInvalidPassword {
    final value = this?.trim() ?? '';
    return value.isEmpty || value.length < 6;
  }

  /// USERNAME VALIDATION
  bool get isInvalidUsername {
    final value = this?.trim() ?? '';

    if (value.isEmpty) return true;
    if (value.length < 2 || value.length > 15) return true;

    final usernameRegex = RegExp(r'^[a-zA-Z0-9._-]+$');

    return !usernameRegex.hasMatch(value);
  }

  /// GENERIC STRING VALIDATION
  bool isInvalidString({int minLength = 3, int? maxLength}) {
    final value = this?.trim() ?? '';
    if (value.isEmpty) return true;

    if (maxLength != null && value.length > maxLength) return true;

    if (value.length < minLength) return true;

    return false;
  }
}
