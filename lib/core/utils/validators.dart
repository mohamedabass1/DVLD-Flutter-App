/// Simple client-side validators for form fields (Arabic error messages).
/// These are a first line of defense only — the API's FluentValidation
/// errors (see ApiErrorParser) remain the source of truth.
class Validators {
  Validators._();

  static String? required(String? value, {String field = 'هذا الحقل'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field مطلوب';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(value.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional field
    final regex = RegExp(r'^[0-9+\-\s]{7,15}$');
    if (!regex.hasMatch(value.trim())) return 'رقم الهاتف غير صحيح';
    return null;
  }

  static String? nationalNo(String? value) {
    if (value == null || value.trim().isEmpty) return 'الرقم الوطني مطلوب';
    if (value.trim().length < 5) return 'الرقم الوطني قصير جدًا';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 3) return 'كلمة المرور قصيرة جدًا';
    return null;
  }

  static String? minLength(String? value, int min,
      {String field = 'هذا الحقل'}) {
    if (value == null || value.trim().length < min) {
      return '$field يجب ألا يقل عن $min أحرف';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String field = 'القيمة'}) {
    if (value == null || value.trim().isEmpty) return '$field مطلوب';
    final n = num.tryParse(value.trim());
    if (n == null || n <= 0) return '$field يجب أن يكون رقمًا موجبًا';
    return null;
  }
}
