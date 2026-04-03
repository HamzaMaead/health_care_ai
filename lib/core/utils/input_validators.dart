class InputValidators {
  /// Validates a required field.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    // General email regex pattern
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'يرجى إدخال بريد إلكتروني صالح';
    }
    return null;
  }

  /// Validates a phone number.
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    // Basic phone validation (allowing digits, optional plus, spaces, dashes)
    final phoneRegex = RegExp(r'^\+?[0-9\s\-]{8,15}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف صالح';
    }
    return null;
  }

  /// Validates a password with optional complexity requirements.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 8) {
      return 'يجب أن لا تقل كلمة المرور عن 8 أحرف';
    }
    // Added complexity check (requires at least one number and one letter)
    final complexityRegex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{8,}$');
    if (!complexityRegex.hasMatch(value)) {
      return 'يجب أن تحتوي كلمة المرور على حرف ورقم واحد على الأقل';
    }
    return null;
  }

  /// Validates that an input falls within a numeric range.
  static String? validateNumberRange(String? value, double min, double max, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'يرجى إدخال رقم صحيح لـ $fieldName';
    }
    if (number < min || number > max) {
      return 'يجب أن يكون $fieldName بين $min و $max';
    }
    return null;
  }

  /// Validates an integer value is greater than zero.
  static String? validatePositiveInteger(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    final number = int.tryParse(value);
    if (number == null || number <= 0) {
      return 'يرجى إدخال رقم صحيح موجب لـ $fieldName';
    }
    return null;
  }

  /// Utility to only validate if the user has provided a value (for optional fields).
  static String? validateOptional(String? value, String? Function(String?) validator) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return validator(value);
  }
}
