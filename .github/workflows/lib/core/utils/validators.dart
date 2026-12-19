class Validators {
  Validators._();

  static String? requiredField(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? freeFireUid(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Free Fire UID is required';
    }
    final cleaned = value.trim();
    if (!RegExp(r'^\d{6,12}$').hasMatch(cleaned)) {
      return 'Enter a valid 6-12 digit Free Fire UID';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String label = 'Amount', double min = 0}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < min) {
      return '$label must be at least $min';
    }
    return null;
  }

  static String? nepalPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final cleaned = value.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^(98|97)\d{8}$').hasMatch(cleaned)) {
      return 'Enter a valid 10-digit Nepal mobile number (98/97...)';
    }
    return null;
  }
}
