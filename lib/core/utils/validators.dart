
class Validators {
  Validators._();

  static bool isValidEmail(String value) {
    final email = value.trim();

    return RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    ).hasMatch(email);
  }

  static bool isValidPairingCode(String value) {
    return RegExp(r'^\d{6}$').hasMatch(value.trim());
  }

  static bool isNotEmpty(String value) {
    return value.trim().isNotEmpty;
  }

  static bool isValidDeviceName(String value) {
    final name = value.trim();

    return name.isNotEmpty &&
        name.length <= 50 &&
        !RegExp(r'[\x00-\x1F]').hasMatch(name);
  }

  static bool isValidPassword(String value) {
    return value.length >= 8;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required.';
    }

    if (!isValidEmail(value)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  static String? validatePairingCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Pairing code is required.';
    }

    if (!isValidPairingCode(value)) {
      return 'Pairing code must contain exactly 6 digits.';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }

    if (!isValidPassword(value)) {
      return 'Password must contain at least 8 characters.';
    }

    return null;
  }
}
